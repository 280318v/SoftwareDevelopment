"""Gemini接続のテスト。本物のAPIは呼ばない。"""
import io
import json
import urllib.error
from unittest.mock import patch

from django.test import TestCase, override_settings

from lib.services.gemini_client import MAX_ROUNDS, MODELS

DRAFT = {"title": "題", "description": "説明", "steps": ["一", "二"]}


# Start: Geminiの返事の見本（大峯 小春）
def make_response(draft=DRAFT, status="completed"):
    return io.BytesIO(json.dumps({
        "status": status,
        "steps": [
            {"type": "thought", "signature": "x"},
            {"type": "model_output",
             "content": [{"type": "text", "text": json.dumps(draft)}]},
        ],
    }).encode())
# End


# Start: HTTPエラーの見本（大峯 小春）
def make_http_error(status):
    return urllib.error.HTTPError("url", status, "error", {}, io.BytesIO())
# End


@override_settings(USE_TEMPORARY_USER=True, AI_MODE="gemini", GEMINI_API_KEY="test-key")
@patch("lib.services.gemini_client.ROUND_WAIT_SECONDS", 0)
@patch("lib.services.gemini_client.urllib.request.urlopen")
class GeminiDraftTests(TestCase):
    def send(self):
        return self.client.post(
            "/api/posts/ai-draft", {"request_id": "ai-1", "memo": "写真のメモ"},
            content_type="application/json",
        )

    def assert_error(self, status, error_code):
        response = self.send()
        self.assertEqual(response.status_code, status)
        self.assertEqual(response.json()["error_code"], error_code)
        self.assertNotIn("test-key", response.content.decode())

    def test_success(self, urlopen):
        urlopen.return_value = make_response()
        response = self.send()
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["title"], "題")
        self.assertEqual(
            response.json()["steps"][1], {"step_number": 2, "instruction": "二"}
        )
        request = urlopen.call_args.args[0]
        body = json.loads(request.data)
        self.assertEqual(request.get_header("X-goog-api-key"), "test-key")
        self.assertNotIn("test-key", request.full_url)
        self.assertIn("写真のメモ", body["input"])
        self.assertIs(body["store"], False)

    def test_busy_model_switches_to_next(self, urlopen):
        urlopen.side_effect = [make_http_error(503), make_response()]
        self.assertEqual(self.send().status_code, 200)
        models = [json.loads(c.args[0].data)["model"] for c in urlopen.call_args_list]
        self.assertEqual(models, MODELS)

    def test_all_models_busy(self, urlopen):
        urlopen.side_effect = make_http_error(429)
        self.assert_error(502, "AI_GENERATION_FAILED")
        self.assertEqual(urlopen.call_count, len(MODELS) * MAX_ROUNDS)

    def test_second_round_succeeds(self, urlopen):
        urlopen.side_effect = [make_http_error(503)] * len(MODELS) + [make_response()]
        self.assertEqual(self.send().status_code, 200)

    def test_bad_key_is_not_retried(self, urlopen):
        urlopen.side_effect = make_http_error(400)
        self.assert_error(502, "AI_GENERATION_FAILED")
        self.assertEqual(urlopen.call_count, 1)

    def test_timeout(self, urlopen):
        for error in [TimeoutError(), urllib.error.URLError(TimeoutError())]:
            urlopen.side_effect = error
            self.assert_error(504, "UPSTREAM_TIMEOUT")

    def test_connection_failure(self, urlopen):
        urlopen.side_effect = urllib.error.URLError("x")
        self.assert_error(502, "AI_GENERATION_FAILED")

    def test_broken_response(self, urlopen):
        responses = [
            io.BytesIO(b"not json"), io.BytesIO(b"[]"), io.BytesIO(b"{}"),
            make_response(status="incomplete"), make_response(draft={"title": "題"}),
            make_response(draft="文字"),
        ]
        for response in responses:
            urlopen.side_effect = [response]
            self.assert_error(502, "AI_GENERATION_FAILED")

    @override_settings(GEMINI_API_KEY="")
    def test_missing_key(self, urlopen):
        self.assert_error(502, "AI_GENERATION_FAILED")
        urlopen.assert_not_called()
