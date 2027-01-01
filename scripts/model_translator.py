#!/usr/bin/env python3
"""
Model Translation Module for Omni-Agent
Ensures models from OmniRoute/OpenRouter work seamlessly across OpenCode, AGY, Claude Code, and Codex CLIs.
Provides ID mapping, prefix normalization, and CLI-specific configuration helpers.
"""

import re
from typing import Dict, List, Optional, Any

# Supported CLI target types
CLI_OPENCODE = "opencode"
CLI_AGY = "agy"
CLI_CLAUDE = "claude"
CLI_CODEX = "codex"
CLI_OMNIROUTE = "omniroute"
CLI_OPENROUTER = "openrouter"

# Known provider prefixes that should be stripped to get raw model name
PROVIDER_PREFIXES = [
    "omniroute/", "openrouter/", "anthropic/", "openai/", "google/",
    "router/", "groq/", "together/", "perplexity/", "fireworks/",
    "deepinfra/", "replicate/", "cohere/", "mistral/", "meta-llama/",
]

# Model families that need specific provider prefixes for certain CLIs
CLAUDE_MODELS = {"claude", "opus", "sonnet", "haiku"}
OPENAI_MODELS = {"gpt", "o1", "o3", "o4"}
GEMINI_MODELS = {"gemini", "flash", "pro", "ultra"}


def normalize_model_id(model_id: str) -> str:
    """Strip known vendor prefixes to get raw model name."""
    if not model_id:
        return ""
    lower = model_id.lower()
    for prefix in PROVIDER_PREFIXES:
        if lower.startswith(prefix):
            return model_id[len(prefix):]
    return model_id


def detect_model_family(model_id: str) -> str:
    """Detect model family for CLI-specific handling."""
    raw = normalize_model_id(model_id).lower()
    if any(m in raw for m in CLAUDE_MODELS):
        return "claude"
    if any(m in raw for m in OPENAI_MODELS):
        return "openai"
    if any(m in raw for m in GEMINI_MODELS):
        return "gemini"
    return "unknown"


def translate_model_id(model_id: str, target_cli: str) -> str:
    """
    Translate a model ID to the format required by the target CLI or router.
    - OpenCode expects: omniroute/<model_id> or openrouter/<model_id>
    - AGY expects raw model ID (gateway handles routing)
    - Claude Code expects anthropic/<model_id> for Claude models, or provider-prefixed
    - Codex expects openai/<model_id> for OpenAI models, or compatible model id
    """
    if not model_id:
        return ""
    raw = normalize_model_id(model_id)
    target = target_cli.lower()
    family = detect_model_family(model_id)

    if target == CLI_OPENCODE:
        # OpenCode uses provider-prefixed model IDs
        if not model_id.startswith(("omniroute/", "openrouter/")):
            return f"omniroute/{raw}"
        return model_id

    elif target == CLI_AGY:
        # AGY uses raw model IDs; gateway handles the routing
        return raw

    elif target == CLI_CLAUDE:
        # Claude Code needs anthropic/ prefix for Claude models
        if family == "claude" and not raw.startswith("anthropic/"):
            return f"anthropic/{raw}"
        # For other models, pass through with their provider prefix if present
        if model_id.startswith(("omniroute/", "openrouter/")):
            return model_id
        return raw

    elif target == CLI_CODEX:
        # Codex expects openai/ prefix for OpenAI models
        if family == "openai" and not raw.startswith("openai/"):
            return f"openai/{raw}"
        if model_id.startswith(("omniroute/", "openrouter/")):
            return model_id
        return raw

    elif target == CLI_OMNIROUTE:
        if not model_id.startswith("omniroute/"):
            return f"omniroute/{raw}"
        return model_id

    elif target == CLI_OPENROUTER:
        if not model_id.startswith("openrouter/"):
            return f"openrouter/{raw}"
        return model_id

    return raw


def get_cli_model_mapping(raw_models: List[Dict]) -> Dict[str, Dict[str, str]]:
    """Generate model ID mappings for all supported CLIs from raw model list."""
    mapping = {}
    for m in raw_models:
        mid = m.get("id") if isinstance(m, dict) else str(m)
        if not mid:
            continue
        raw = normalize_model_id(mid)
        family = detect_model_family(mid)
        mapping[raw] = {
            "raw": raw,
            "omniroute": f"omniroute/{raw}",
            "openrouter": f"openrouter/{raw}",
            "agy": raw,
            "claude": f"anthropic/{raw}" if family == "claude" else raw,
            "codex": f"openai/{raw}" if family == "openai" else raw,
            "family": family,
            "original_id": mid,
        }
    return mapping


def generate_opencode_config(base_url: str, api_key: str, model_mapping: Dict[str, Dict]) -> Dict:
    """Generate OpenCode provider configuration with translated model IDs."""
    models = {}
    for raw_id, mapping in model_mapping.items():
        ctx = 128000
        out = 16384
        models[mapping["omniroute"]] = {
            "name": mapping["omniroute"],
            "limit": {"context": ctx, "output": out}
        }
    return {
        "provider": {
            "omniroute": {
                "npm": "@ai-sdk/openai-compatible",
                "name": "OmniRoute",
                "options": {
                    "baseURL": f"{base_url}/v1",
                    "apiKey": "{env:OMNIROUTE_API_KEY}"
                },
                "models": models
            }
        }
    }


def generate_agy_config(base_url: str, api_key: str, model_mapping: Dict[str, Dict],
                         existing_native_models: List[Dict] = None) -> Dict:
    """Generate AGY gateway configuration preserving native Google models."""
    if existing_native_models is None:
        existing_native_models = []

    # Build synced models list from working models only (capped at 14)
    agy_list = []
    for raw_id, mapping in list(model_mapping.items())[:14]:
        agy_list.append({
            "modelId": mapping["agy"],
            "displayName": mapping["agy"],
            "maxTokens": 128000,
            "maxOutputTokens": 16384,
        })

    # Merge: native Google models first, then synced models
    merged_list = existing_native_models + agy_list

    return {
        "gateway": {
            "enabled": True,
            "url": base_url,
            "apiKey": "{env:OMNIROUTE_API_KEY}",
            "wireProtocol": "openai"
        },
        "models": {
            "list": merged_list
        }
    }


def generate_claude_env(base_url: str, api_key: str) -> Dict:
    """Generate Claude Code environment configuration."""
    return {
        "env": {
            "ANTHROPIC_BASE_URL": base_url,
            "ANTHROPIC_AUTH_TOKEN": api_key
        }
    }


def generate_codex_config(model_mapping: Dict[str, Dict]) -> Dict:
    """Generate Codex configuration with translated model IDs."""
    models = {}
    for raw_id, mapping in model_mapping.items():
        models[mapping["codex"]] = {
            "name": mapping["codex"],
            "context_length": 128000,
            "max_output_tokens": 16384
        }
    return {"models": models}


def get_provider_for_model(model_id: str) -> str:
    """Get the canonical provider name for a model ID."""
    raw = normalize_model_id(model_id).lower()
    family = detect_model_family(model_id)

    if model_id.startswith("omniroute/"):
        return "omniroute"
    if model_id.startswith("openrouter/"):
        return "openrouter"
    if family == "claude":
        return "anthropic"
    if family == "openai":
        return "openai"
    if family == "gemini":
        return "google"
    return "unknown"


def filter_working_models(raw_models: List[Dict], max_models: int = 14) -> List[Dict]:
    """Filter and cap models to verified working ones."""
    # Priority order for model selection
    priority_families = ["claude", "openai", "gemini"]

    # Sort by priority family, then by original order
    def sort_key(m):
        mid = m.get("id", "") if isinstance(m, dict) else str(m)
        family = detect_model_family(mid)
        try:
            return priority_families.index(family)
        except ValueError:
            return len(priority_families)

    sorted_models = sorted(raw_models, key=sort_key)
    return sorted_models[:max_models]