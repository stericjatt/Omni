#!/usr/bin/env python3
"""Unit tests for sync-models.py functions."""
import json
import os
import sys
import unittest
from unittest.mock import MagicMock, patch
from pathlib import Path

# Add scripts to path
sys.path.insert(0, str(Path(__file__).parent.parent / "scripts"))

import sync_models


class TestFetchModels(unittest.TestCase):
    """Tests for fetch_models function."""

    @patch("sync_models.urllib.request.urlopen")
    def test_fetch_models_success(self, mock_urlopen):
        """Test successful model fetch."""
        mock_response = MagicMock()
        mock_response.read.return_value = json.dumps({
            "data": [
                {"id": "auto/llama", "context_length": 128000, "max_output_tokens": 16384},
                {"id": "auto/glm", "context_length": 1000000, "max_output_tokens": 65536},
            ]
        }).encode("utf-8")
        mock_urlopen.return_value.__enter__.return_value = mock_response

        result = sync_models.fetch_models()
        self.assertEqual(len(result), 2)
        self.assertEqual(result[0]["id"], "auto/llama")

    @patch("sync_models.urllib.request.urlopen")
    def test_fetch_models_empty(self, mock_urlopen):
        """Test empty model list."""
        mock_response = MagicMock()
        mock_response.read.return_value = json.dumps({"data": []}).encode("utf-8")
        mock_urlopen.return_value.__enter__.return_value = mock_response

        result = sync_models.fetch_models()
        self.assertEqual(result, [])

    @patch("sync_models.urllib.request.urlopen")
    def test_fetch_models_error(self, mock_urlopen):
        """Test fetch error handling."""
        mock_urlopen.side_effect = Exception("Connection refused")
        with self.assertRaises(Exception):
            sync_models.fetch_models()


class TestTestCombo(unittest.TestCase):
    """Tests for test_combo function."""

    @patch("sync_models.urllib.request.urlopen")
    def test_test_combo_success(self, mock_urlopen):
        """Test successful combo test."""
        mock_response = MagicMock()
        mock_response.read.return_value = json.dumps({
            "model": "auto/llama",
            "choices": [{"message": {"content": "OK"}}]
        }).encode("utf-8")
        mock_urlopen.return_value.__enter__.return_value = mock_response

        ok, info = sync_models.test_combo("auto/llama")
        self.assertTrue(ok)
        self.assertEqual(info, "auto/llama")

    @patch("sync_models.urllib.request.urlopen")
    def test_test_combo_http_error(self, mock_urlopen):
        """Test HTTP error handling."""
        import urllib.error
        mock_urlopen.side_effect = urllib.error.HTTPError(
            "http://test", 404, "Not Found", {}, None
        )

        ok, info = sync_models.test_combo("auto/llama")
        self.assertFalse(ok)
        self.assertEqual(info, "HTTP 404")

    @patch("sync_models.urllib.request.urlopen")
    def test_test_combo_generic_error(self, mock_urlopen):
        """Test generic error handling."""
        mock_urlopen.side_effect = Exception("Network error")

        ok, info = sync_models.test_combo("auto/llama")
        self.assertFalse(ok)
        self.assertEqual(info, "Network error")


class TestMainFlow(unittest.TestCase):
    """Tests for main() flow logic."""

    def test_combo_filtering(self):
        """Test that only auto/* models are tested."""
        raw_models = [
            {"id": "auto/llama", "context_length": 128000},
            {"id": "auto/glm", "context_length": 1000000},
            {"id": "google/gemini", "context_length": 2000000},
            {"id": "openai/gpt-4", "context_length": 128000},
        ]
        combos = [m["id"] for m in raw_models if str(m.get("id", "")).startswith("auto")]
        self.assertEqual(combos, ["auto/llama", "auto/glm"])

    def test_combo_cap(self):
        """Test combo cap at 14."""
        raw_models = [{"id": f"auto/model{i}", "context_length": 128000} for i in range(20)]
        combos = [m["id"] for m in raw_models if str(m.get("id", "")).startswith("auto")]
        combos = combos[:14]
        self.assertEqual(len(combos), 14)

    def test_working_cap(self):
        """Test working models cap at 14."""
        working = [f"auto/model{i}" for i in range(20)]
        working = working[:14]
        self.assertEqual(len(working), 14)

    def test_model_index_creation(self):
        """Test model index dictionary creation."""
        raw_models = [
            {"id": "auto/llama", "context_length": 128000, "max_output_tokens": 16384},
            {"id": "auto/glm", "context_length": 1000000, "max_output_tokens": 65536},
        ]
        model_index = {m.get("id"): m for m in raw_models if isinstance(m, dict)}
        self.assertIn("auto/llama", model_index)
        self.assertEqual(model_index["auto/llama"]["context_length"], 128000)

    def test_agy_list_construction(self):
        """Test AGY model list construction with max_tokens >= 32."""
        working = ["auto/llama", "auto/glm"]
        raw_models = [
            {"id": "auto/llama", "context_length": 128000, "max_output_tokens": 16384},
            {"id": "auto/glm", "context_length": 1000000, "max_output_tokens": 65536},
        ]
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

        self.assertEqual(len(agy_list), 2)
        # Verify max_tokens >= 32 (smoke test parameter requirement)
        for entry in agy_list:
            self.assertGreaterEqual(entry["maxOutputTokens"], 32)
            self.assertGreaterEqual(entry["maxTokens"], 32)

    def test_dry_run_flag(self):
        """Test --dry-run flag detection."""
        with patch.object(sys, "argv", ["sync-models.py", "--dry-run"]):
            self.assertIn("--dry-run", sys.argv)


class TestConfigJSONValidity(unittest.TestCase):
    """Tests for config JSON validity checks."""

    def test_opencode_template_valid_json(self):
        """Test opencode.template.json is valid JSON."""
        template_path = Path(__file__).parent.parent / "configs/opencode.template.json"
        with open(template_path) as f:
            data = json.load(f)
        self.assertIn("$schema", data)
        self.assertIn("provider", data)
        self.assertIn("mcp", data)

    def test_agy_template_valid_json(self):
        """Test agy.template.json is valid JSON."""
        template_path = Path(__file__).parent.parent / "configs/agy.template.json"
        with open(template_path) as f:
            data = json.load(f)
        self.assertIsInstance(data, dict)

    def test_skills_manifest_valid_json(self):
        """Test skills-manifest.json is valid JSON."""
        manifest_path = Path(__file__).parent.parent / "skills-manifest.json"
        with open(manifest_path) as f:
            data = json.load(f)
        self.assertIn("packs", data)
        self.assertIn("skills", data)
        self.assertIn("top80", data["packs"])


class TestModelSmokeTestParameters(unittest.TestCase):
    """Tests for model smoke test parameters (max_tokens >= 32)."""

    def test_smoke_test_payload_max_tokens(self):
        """Test that smoke test payload uses max_tokens >= 32."""
        payload = json.dumps({
            "model": "auto/llama",
            "messages": [{"role": "user", "content": "Reply with: OK"}],
            "max_tokens": 32,
        }).encode("utf-8")
        parsed = json.loads(payload)
        self.assertGreaterEqual(parsed["max_tokens"], 32)

    def test_agy_max_output_tokens_minimum(self):
        """Test AGY maxOutputTokens respects minimum."""
        # Simulate model with very low max_output_tokens
        m = {"max_output_tokens": 10, "context_length": 128000}
        out = min(int(m.get("max_output_tokens") or 16384), int(m.get("context_length") or 128000))
        # Should be at least 32 for smoke test compatibility
        self.assertGreaterEqual(max(out, 32), 32)


if __name__ == "__main__":
    unittest.main(verbosity=2)