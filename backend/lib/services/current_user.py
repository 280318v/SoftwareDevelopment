"""APIを呼び出した利用者の特定。"""
from django.conf import settings

from densapo_db.models import User
from lib.services.api_error import ApiError

TEMPORARY_POSTER_EMAIL = "temporary-poster@example.invalid"


# Start: 投稿者の特定と権限確認（大峯 小春）
def get_current_poster(request):
    user = _find_user(request)
    if user is None or not user.is_active:
        raise ApiError(401, "UNAUTHORIZED", "認証情報が無効です．ログインしてください")
    if user.member_type != "poster":
        raise ApiError(403, "FORBIDDEN", "操作権限がありません")
    return user
# End


# Start: 利用者の検索（大峯 小春）
def _find_user(request):
    # TODO: ログインAPIができたら、Authorizationのトークンから利用者を探す処理に替える。
    # それまでは、開発環境（DJANGO_DEBUG=1）だけ仮ユーザーを使う。
    if not settings.USE_TEMPORARY_USER:
        return None
    user, is_created = User.objects.get_or_create(
        email=TEMPORARY_POSTER_EMAIL,
        defaults={"display_name": "仮の投稿者", "member_type": "poster"},
    )
    if is_created:
        # 仮ユーザーではログインできないようにする
        user.set_unusable_password()
        user.save(update_fields=["password"])
    return user
# End
