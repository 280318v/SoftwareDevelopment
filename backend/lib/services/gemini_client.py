"""Google Gemini APIとの通信（Interactions API）。

仕様: https://aistudio.google.com/docs/structured-output
"""
import json
import logging
import time
import urllib.error
import urllib.request

from django.conf import settings

logger = logging.getLogger(__name__)

API_URL = "https://generativelanguage.googleapis.com/v1beta/interactions"
API_REVISION = "2026-05-20"
# 上から順に試す。混雑などで使えないときは次のモデルに切り替える
MODELS = ["gemini-3.5-flash-lite", "gemini-3.8-flash"]
# 全部のモデルが混雑していたら、少し待ってもう1周試す
MAX_ROUNDS = 2
ROUND_WAIT_SECONDS = 3
# 画面側は60秒で打ち切るため、全体でその前に終わる長さにする
TIMEOUT_SECONDS = 20
TOTAL_LIMIT_SECONDS = 50
# 別のモデルなら成功する可能性があるエラー（回数制限・サーバー側の問題）
RETRYABLE_STATUSES = {404, 408, 429, 500, 502, 503, 504}


class GeminiError(Exception):
    """Geminiから結果を受け取れなかった。"""


class GeminiTimeoutError(GeminiError):
    """Geminiの応答が時間内に返らなかった。"""


# Start: 指定した形のJSONを生成（大峯 小春）
def generate_json(instruction, text, schema):
    if not settings.GEMINI_API_KEY:
        raise GeminiError("GEMINI_API_KEYが設定されていません")
    error = None
    deadline = time.monotonic() + TOTAL_LIMIT_SECONDS
    for index, model in enumerate(MODELS * MAX_ROUNDS):
        if index > 0 and index % len(MODELS) == 0:
            time.sleep(ROUND_WAIT_SECONDS)
        timeout = min(TIMEOUT_SECONDS, deadline - time.monotonic())
        if timeout <= 0:
            break
        try:
            return _parse_response(_send(model, instruction, text, schema, timeout))
        except urllib.error.HTTPError as exc:
            logger.warning("Geminiのエラー: model=%s status=%s", model, exc.code)
            error = GeminiError(f"status={exc.code}")
            if exc.code not in RETRYABLE_STATUSES:
                break
        except OSError as exc:
            # 時間切れは、TimeoutErrorのままか、URLErrorに包まれて届く
            is_timeout = isinstance(exc, TimeoutError) or isinstance(
                getattr(exc, "reason", None), TimeoutError
            )
            logger.warning("Geminiと通信できません: model=%s %s", model, type(exc).__name__)
            error = GeminiTimeoutError() if is_timeout else GeminiError("通信失敗")
    raise error
# End


# Start: リクエストの送信（大峯 小春）
def _send(model, instruction, text, schema, timeout):
    body = {
        "model": model,
        "system_instruction": instruction,
        "input": text,
        "response_format": {
            "type": "text", "mime_type": "application/json", "schema": schema,
        },
        # Google側に、後から取り出せる形で会話を残さない
        "store": False,
    }
    request = urllib.request.Request(
        API_URL,
        data=json.dumps(body).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "Api-Revision": API_REVISION,
            "x-goog-api-key": settings.GEMINI_API_KEY,
        },
    )
    with urllib.request.urlopen(request, timeout=timeout) as response:
        return response.read()
# End


# Start: 返事から生成結果を取り出す（大峯 小春）
def _parse_response(raw):
    try:
        response = json.loads(raw)
        # completed以外は、途中で切れた・止められたなどの不完全な結果
        if response["status"] != "completed":
            raise GeminiError(f"status={response['status']}")
        text = "".join(
            content["text"]
            for step in response["steps"] if step["type"] == "model_output"
            for content in step["content"] if content["type"] == "text"
        )
        return json.loads(text)
    except (KeyError, TypeError, ValueError) as exc:
        raise GeminiError("返事の形が想定と違います") from exc
# End
