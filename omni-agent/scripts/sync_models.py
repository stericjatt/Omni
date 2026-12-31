#!/usr/bin/env python3
"""Sync live /v1/models from OmniRoute into OpenCode and AGY, and smoke-test auto/* combos.
Kept as an importable shim name for tests; mirrors sync-models.py.
"""
import importlib.util
from pathlib import Path

_spec = importlib.util.spec_from_file_location("sync_models_impl", Path(__file__).with_name("sync-models.py"))
_mod = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_mod)
fetch_models = _mod.fetch_models
test_combo = _mod.test_combo
main = _mod.main

if __name__ == "__main__":
    main()
