"""API共通のエラー応答（設計書 7.1 異常時形式）。"""
import logging

from rest_framework.exceptions import ParseError, UnsupportedMediaType
from rest_framework.response import Response
from rest_framework.views import APIView

logger = logging.getLogger(__name__)


class ApiError(Exception):
    """error_code と利用者向けメッセージを持つエラー。"""

    # Start: エラー内容の保持（大峯 小春）
    def __init__(self, status, error_code, message):
        super().__init__(message)
        self.status = status
        self.error_code = error_code
        self.message = message
    # End


class DensapoApiView(APIView):
    """エラーを設計書の形式にそろえる、API共通の親クラス。"""

    # 認証は lib/services/current_user.py で行う
    authentication_classes = []
    permission_classes = []

    # Start: 例外をエラー応答へ変換（大峯 小春）
    def handle_exception(self, exc):
        if isinstance(exc, (ParseError, UnsupportedMediaType)):
            exc = ApiError(400, "INVALID_REQUEST", "入力内容が正しくありません")
        if isinstance(exc, ApiError):
            return Response(
                {"error_code": exc.error_code, "message": exc.message},
                status=exc.status,
            )
        if hasattr(exc, "status_code"):
            return super().handle_exception(exc)
        logger.exception("予期しないエラー", exc_info=exc)
        return Response(
            {"error_code": "INTERNAL_ERROR", "message": "サーバーでエラーが発生しました"},
            status=500,
        )
    # End

    # Start: JSONオブジェクトの本文を取得（大峯 小春）
    def get_body(self, request):
        if not isinstance(request.data, dict):
            raise ApiError(400, "INVALID_REQUEST", "入力内容が正しくありません")
        return request.data
    # End
