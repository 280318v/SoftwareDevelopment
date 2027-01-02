"""投稿作成のAPI（設計書 7.9.1〜7.9.3）。今は文字だけの投稿に対応する。"""
from django.db import transaction
from rest_framework.response import Response

from densapo_db.models import Category, Post, PostStep, User
from lib.services.ai_draft import generate_post_draft
from lib.services.api_error import ApiError, DensapoApiView
from lib.services.current_user import get_current_poster
from lib.services.request_replay import find_replay, save_replay, validate_request_id

MAX_TITLE_LENGTH = 200
MAX_MEMO_LENGTH = 1000
AI_DRAFT_OPERATION = "post_ai_draft"
POST_CREATE_OPERATION = "post_create"


class CategoryListView(DensapoApiView):
    # Start: カテゴリ一覧取得（大峯 小春）
    def get(self, request):
        categories = Category.objects.order_by("display_order", "category_id")
        return Response({
            "categories": list(
                categories.values("category_id", "category_name", "display_order")
            ),
        })
    # End


class AIDraftView(DensapoApiView):
    # Start: AI投稿文生成（大峯 小春）
    def post(self, request):
        user = get_current_poster(request)
        body = self.get_body(request)
        request_id = validate_request_id(body.get("request_id"))
        memo = _clean_text(body.get("memo"))
        if memo is None or len(memo) > MAX_MEMO_LENGTH:
            raise ApiError(400, "INVALID_MEMO", "投稿生成用メモが正しくありません")

        payload = {"memo": memo}
        result = find_replay(user, AI_DRAFT_OPERATION, request_id, payload)
        if result is None:
            result = generate_post_draft(memo)
            save_replay(user, AI_DRAFT_OPERATION, request_id, payload, result)
        return Response(result)
    # End


class PostListCreateView(DensapoApiView):
    # Start: 投稿新規登録（大峯 小春）
    def post(self, request):
        user = get_current_poster(request)
        if user.posting_restricted:
            raise ApiError(403, "POST_RESTRICTED", "投稿が制限されています")
        body = self.get_body(request)
        request_id = validate_request_id(body.get("request_id"))
        payload = _validate_post(body)

        with transaction.atomic():
            # 同じ投稿が同時に届いても1件だけ登録されるよう、利用者ごとに順番に処理する
            User.objects.select_for_update().get(pk=user.pk)
            result = find_replay(user, POST_CREATE_OPERATION, request_id, payload)
            if result is None:
                result = _create_post(user, payload)
                save_replay(user, POST_CREATE_OPERATION, request_id, payload, result)
        return Response(result, status=201)
    # End


# Start: 投稿と手順の登録（大峯 小春）
def _create_post(user, payload):
    post = Post.objects.create(
        author=user,
        category_id=payload["category_id"],
        title=payload["title"],
        description=payload["description"],
        status="published",
    )
    PostStep.objects.bulk_create([
        PostStep(post=post, step_number=number, instruction=instruction)
        for number, instruction in enumerate(payload["steps"], start=1)
    ])
    return {"post_id": post.post_id, "message": "投稿を登録しました"}
# End


# Start: 投稿内容の検証（大峯 小春）
def _validate_post(body):
    title = _clean_text(body.get("title"))
    description = _clean_text(body.get("description"))
    if title is None or len(title) > MAX_TITLE_LENGTH or description is None:
        raise ApiError(400, "INVALID_POST", "投稿内容が正しくありません")
    steps = _validate_steps(body.get("steps"))

    # TODO: 画像・動画とタグは未対応。対応するまでは空だけを受け付ける。
    if body.get("media", []) != []:
        raise ApiError(400, "INVALID_FILE", "添付ファイルの形式またはサイズが正しくありません")
    if body.get("tag_ids", []) != []:
        raise ApiError(400, "INVALID_REQUEST", "入力内容が正しくありません")

    category_id = body.get("category_id")
    # type()で比べるのは、trueが1として扱われるのを防ぐため
    is_category = (
        type(category_id) is int and Category.objects.filter(pk=category_id).exists()
    )
    if not is_category:
        raise ApiError(400, "INVALID_CATEGORY", "カテゴリが正しくありません")
    return {
        "category_id": category_id,
        "title": title,
        "description": description,
        "steps": steps,
    }
# End


# Start: 操作手順の検証（大峯 小春）
def _validate_steps(steps):
    error = ApiError(400, "INVALID_POST", "投稿内容が正しくありません")
    if not isinstance(steps, list) or not steps:
        raise error
    instructions = []
    for number, step in enumerate(steps, start=1):
        # 手順番号は1から順番に並んでいること
        if not isinstance(step, dict) or step.get("step_number") != number:
            raise error
        instruction = _clean_text(step.get("instruction"))
        if instruction is None:
            raise error
        instructions.append(instruction)
    return instructions
# End


# Start: 前後の空白を除いた文字列の取得。使えない値ならNone（大峯 小春）
def _clean_text(value):
    # PostgreSQLはNUL文字を保存できない
    if not isinstance(value, str) or "\x00" in value:
        return None
    return value.strip() or None
# End
