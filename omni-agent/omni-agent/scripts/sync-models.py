#!/usr/bin/env python3
"""Sync live /v1/models from OmniRoute (or any OpenAI-compatible router) into OpenCode and AGY, and smoke-test auto/* combos."""
import json
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path

BASE_URL = os.environ.get("OMNIROUTE_URL", "http://127.0.0.1:20128").rstrip("/")
API_KEY = os.environ.get("OMNIROUTE_API_KEY", "sk_omniroute")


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
        with urllib.request.urlopen(req, timeout=15) as r:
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
    # Cap to 12 models to avoid overwhelming the picker
    combos = combos[:12]
    working_default = None
    for cid in combos:
        ok, info = test_combo(cid)
        status = "PASS" if ok else "SKIP"
        print(f"  [{status}] {cid} ({info})")
        if ok and working_default is None:
            working_default = cid

    if not working_default and raw_models:
        working_default = raw_models[0]["id"]
    print(f"[sync-models] Selected default: {working_default}")

    if "--dry-run" in sys.argv:
        return

    # Update OpenCode if present
    oc_path = Path.home() / ".config/opencode/opencode.json"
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
        oc["model"] = f"omniroute/{working_default}"
        oc_path.write_text(json.dumps(oc, indent=2) + "\n", encoding="utf-8")
        print(f"[sync-models] Updated {oc_path}")

    # Update AGY if present
    agy_path = Path.home() / ".gemini/config/config.json"
    if agy_path.exists():
        agy = json.loads(agy_path.read_text(encoding="utf-8"))
        agy["gateway"] = {"enabled": True, "url": BASE_URL, "apiKey": API_KEY, "wireProtocol": "openai"}
        agy["models"] = {
            "defaultModelId": working_default,
            "list": [
                {
                    "modelId": m["id"],
                    "displayName": m["id"],
                    "maxTokens": int(m.get("context_length") or m.get("max_input_tokens") or 128000),
                    "maxOutputTokens": int(m.get("max_output_tokens") or 16384),
                }
                for m in raw_models[:14] if m.get("id")
            ],
        }
        agy_path.write_text(json.dumps(agy, indent=2) + "\n", encoding="utf-8")
        print(f"[sync-models] Updated {agy_path}")


if __name__ == "__main__":
    main()
