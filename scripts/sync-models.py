#!/usr/bin/env python3
"""Sync live /v1/models from OmniRoute (or any OpenAI-compatible router) into OpenCode and AGY, and smoke-test auto/* combos.
Cross-platform: Linux, macOS, Windows (via Git Bash/WSL).
"""
import json
import os
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

def get_home_dir():
    if os.name == "nt":
        return Path(os.environ.get("USERPROFILE", os.environ.get("HOME", "")))
    return Path.home()

def get_config_dir():
    home = get_home_dir()
    if os.name == "nt":
        return Path(os.environ.get("LOCALAPPDATA", home / "AppData" / "Local"))
    xdg = os.environ.get("XDG_CONFIG_HOME")
    if xdg:
        return Path(xdg)
    return home / ".config"

BASE_URL = os.environ.get("OMNIROUTE_URL", "http://127.0.0.1:20128").rstrip("/")
API_KEY = os.environ.get("OMNIROUTE_API_KEY", "sk_omniroute")
SMOKE_WORKERS = int(os.environ.get("SYNC_MODELS_WORKERS", "4"))
SMOKE_TIMEOUT = int(os.environ.get("SYNC_MODELS_TIMEOUT", "15"))

def fetch_models():
    req = urllib.request.Request(
        f"{BASE_URL}/v1/models",
        headers={"Authorization": f"Bearer {API_KEY}"},
    )
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.loads(r.read().decode("utf-8")).get("data", [])

def test_combo(model_id):
    payload = json.dumps({
        "model": model_id,
        "messages": [{"role": "user", "content": "Reply with: OK"}],
        "max_tokens": 32,
    }).encode("utf-8")
    req = urllib.request.Request(
        f"{BASE_URL}/v1/chat/completions",
        data=payload,
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {API_KEY}"},
    )
    try:
        with urllib.request.urlopen(req, timeout=SMOKE_TIMEOUT) as r:
            res = json.loads(r.read().decode("utf-8"))
        return True, res.get("model", model_id)
    except urllib.error.HTTPError as e:
        return False, f"HTTP {e.code}"
    except Exception as e:
        return False, str(e)

def main():
    try:
        raw_models = fetch_models()
    except Exception as e:
        print(f"[sync-models] Cannot reach {BASE_URL}/v1/models: {e}")
        print("[sync-models] Start OmniRoute first, then re-run this script.")
        sys.exit(1)

    print(f"[sync-models] Found {len(raw_models)} live models on {BASE_URL}")
    combos = [m["id"] for m in raw_models if isinstance(m, dict) and str(m.get("id", "")).startswith("auto")]
    # Cap to at most 14 candidates before smoke-testing
    combos = combos[:14]
    working = []
    
    # Parallel smoke testing
    if combos:
        print(f"[sync-models] Smoke-testing {len(combos)} auto/* models with {SMOKE_WORKERS} workers...")
        with ThreadPoolExecutor(max_workers=SMOKE_WORKERS) as executor:
            futures = {executor.submit(test_combo, cid): cid for cid in combos}
            for future in as_completed(futures):
                cid = futures[future]
                ok, info = future.result()
                status = "PASS" if ok else "SKIP"
                print(f"  [{status}] {cid} ({info})")
                if ok:
                    working.append(cid)

    # Cap AGY's synced models.list to at most 14 verified working models
    working = working[:14]
    working_default = working[0] if working else None

    if working_default is None:
        print("[sync-models] No verified working combo; defaultModelId left unchanged.")
    else:
        print(f"[sync-models] Selected default: {working_default}")

    if "--dry-run" in sys.argv:
        return

    # Build AGY model entries from working combos only
    model_index = {m.get("id"): m for m in raw_models if isinstance(m, dict)}
    agy_list = []
    for mid in working:
        m = model_index.get(mid, {})
        ctx = int(m.get("context_length") or m.get("max_input_tokens") or 128000)
        out = min(int(m.get("max_output_tokens") or 16384), ctx)
        agy_list.append({
            "modelId": mid,
            "displayName": mid,
            "maxTokens": ctx,
            "maxOutputTokens": out,
        })

    # Update OpenCode if present
    home = get_home_dir()
    config_dir = get_config_dir()
    oc_path = config_dir / "opencode" / "opencode.json"
    if oc_path.exists():
        oc = json.loads(oc_path.read_text(encoding="utf-8"))
        oc.setdefault("provider", {})
        oc_models = {}
        for m in raw_models:
            mid = m.get("id")
            if not mid:
                continue
            ctx = int(m.get("context_length") or m.get("max_input_tokens") or 128000)
            out = min(int(m.get("max_output_tokens") or 16384), ctx)
            oc_models[mid] = {"name": mid, "limit": {"context": ctx, "output": out}}
        oc["provider"]["omniroute"] = {
            "npm": "@ai-sdk/openai-compatible",
            "name": "OmniRoute",
            "options": {"baseURL": f"{BASE_URL}/v1", "apiKey": "{env:OMNIROUTE_API_KEY}"},
            "models": oc_models,
        }
        if working_default:
            oc["model"] = f"omniroute/{working_default}"
        oc_path.write_text(json.dumps(oc, indent=2) + "\n", encoding="utf-8")
        print(f"[sync-models] Updated {oc_path}")

    # Update AGY if present
    agy_path = home / ".gemini" / "config" / "config.json"
    if agy_path.exists():
        agy = json.loads(agy_path.read_text(encoding="utf-8"))
        # Only add OmniRoute gateway if no custom gateway exists
        existing_gateway = agy.get("gateway", {})
        existing_url = existing_gateway.get("url", "")
        # Preserve custom gateway (any non-OmniRoute URL)
        if not existing_url or existing_url == BASE_URL:
            agy["gateway"] = {"enabled": True, "url": BASE_URL, "apiKey": "{env:OMNIROUTE_API_KEY}", "wireProtocol": "openai"}
        else:
            print(f"[sync-models] Preserving custom gateway: {existing_url}")
        existing = agy.get("models", {})
        existing_list = existing.get("list", [])
        # Preserve native Google models (non-auto/* entries) untouched
        native_models = [e for e in existing_list if not str(e.get("modelId", "")).startswith("auto")]
        # Merged list: native Google models first, then verified working synced models
        merged_list = native_models + agy_list
        agy["models"] = {
            "defaultModelId": existing.get("defaultModelId") if working_default is None else working_default,
            "list": merged_list,
        }
        agy_path.write_text(json.dumps(agy, indent=2) + "\n", encoding="utf-8")
        print(f"[sync-models] Updated {agy_path}")


if __name__ == "__main__":
    main()
