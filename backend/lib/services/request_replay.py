"""再送識別ID（request_id）による二重処理の防止（設計書 7.1 再送）。"""
import hashlib
import json

from densapo_db.models import ApiRequestReplay
from lib.services.api_error import ApiError

MAX_REQUEST_ID_LENGTH = 64


# Start: 再送識別IDの検証（大峯 小春）
def validate_request_id(value):
    is_valid = (
        isinstance(value, str)
        and value.strip()
        and len(value) <= MAX_REQUEST_ID_LENGTH
        and "\x00" not in value
    )
    if not is_valid:
        raise ApiError(400, "INVALID_REQUEST", "入力内容が正しくありません")
    return value
# End


# Start: 処理済みなら前回の結果を返す（大峯 小春）
def find_replay(user, operation, request_id, payload):
    replay = ApiRequestReplay.objects.filter(
        user=user, operation=operation, request_id=request_id
    ).first()
    if replay is None:
        return None
    if replay.payload_hash != _hash_payload(payload):
        raise ApiError(409, "REQUEST_CONFLICT", "再送内容が一致しません")
    return replay.result
# End


# Start: 処理結果の保存（大峯 小春）
def save_replay(user, operation, request_id, payload, result):
    ApiRequestReplay.objects.get_or_create(
        user=user,
        operation=operation,
        request_id=request_id,
        defaults={"payload_hash": _hash_payload(payload), "result": result},
    )
# End


# Start: リクエスト内容のハッシュ化（大峯 小春）
def _hash_payload(payload):
    text = json.dumps(payload, ensure_ascii=False, sort_keys=True)
    return hashlib.sha256(text.encode("utf-8")).hexdigest()
# End
