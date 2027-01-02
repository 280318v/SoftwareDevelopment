"""メモから投稿文（タイトル・説明・手順）を作るAIの窓口。

.env の AI_MODE で切り替える。
  mock   : 仮のAI。決まった形の文章を返す。
  gemini : Google Gemini（未接続）。
"""
from django.conf import settings

from lib.services.api_error import ApiError

MAX_TITLE_LENGTH = 200
MOCK_TITLE_LENGTH = 30


# Start: 投稿文の生成（大峯 小春）
def generate_post_draft(memo):
    if settings.AI_MODE == "mock":
        draft = _generate_with_mock(memo)
    elif settings.AI_MODE == "gemini":
        draft = _generate_with_gemini(memo)
    else:
        raise _generation_error()
    return _validate_draft(draft)
# End


# Start: 仮のAI（大峯 小春）
def _generate_with_mock(memo):
    first_line = memo.splitlines()[0].strip()
    return {
        "title": first_line[:MOCK_TITLE_LENGTH],
        "description": f"【仮のAIが作った文章です】\n{memo}\nこの操作のやり方を、順番に説明します。",
        "steps": [
            "スマートフォンの画面をつけます。",
            "使いたいアプリを指で1回押して開きます。",
            "画面の案内を見ながら、ゆっくり操作します。",
        ],
    }
# End


# Start: Google Geminiでの生成（大峯 小春）
def _generate_with_gemini(memo):
    # TODO: ここでGemini APIにmemoを送り、次の形の辞書を返す。
    #   {"title": str, "description": str, "steps": [str, ...]}
    # ・APIキーは .env から読む。Flutter側やGitHubには置かない。
    # ・応答が遅いときは ApiError(504, "UPSTREAM_TIMEOUT", "AI サービスの応答がありません")
    # ・失敗したときは _generation_error() を送出する。
    raise _generation_error()
# End


# Start: AIの結果の検証（大峯 小春）
def _validate_draft(draft):
    # AIの返事は形が崩れることがあるため、画面へ返す前に必ず確かめる
    if not isinstance(draft, dict):
        raise _generation_error()
    title, description, steps = (
        draft.get("title"), draft.get("description"), draft.get("steps"),
    )
    if not isinstance(steps, list) or not steps:
        raise _generation_error()
    if not all(isinstance(t, str) and t.strip() for t in [title, description, *steps]):
        raise _generation_error()
    return {
        "title": title.strip()[:MAX_TITLE_LENGTH],
        "description": description.strip(),
        "steps": [
            {"step_number": number, "instruction": text.strip()}
            for number, text in enumerate(steps, start=1)
        ],
    }
# End


# Start: 生成失敗エラーの作成（大峯 小春）
def _generation_error():
    return ApiError(502, "AI_GENERATION_FAILED", "AI による投稿生成に失敗しました")
# End
