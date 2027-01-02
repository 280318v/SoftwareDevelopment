"""投稿作成APIのテスト。"""
from unittest.mock import patch

from django.core.management import call_command
from django.test import TestCase, override_settings

from densapo_db.models import Category, Post, PostStep, User
from lib.services.current_user import TEMPORARY_POSTER_EMAIL


@override_settings(USE_TEMPORARY_USER=True, AI_MODE="mock")
class PostCreateTests(TestCase):
    @classmethod
    def setUpTestData(cls):
        cls.category = Category.objects.create(category_name="基本操作", display_order=1)

    def body(self, **changes):
        return {
            "request_id": "request-1",
            "category_id": self.category.pk,
            "title": " 写真の撮り方 ",
            "description": "説明",
            "steps": [
                {"step_number": 1, "instruction": "カメラを開く"},
                {"step_number": 2, "instruction": "ボタンを押す"},
            ],
            "media": [],
            "tag_ids": [],
            **changes,
        }

    def send(self, path, body):
        return self.client.post(path, body, content_type="application/json")

    def assert_error(self, response, status, error_code):
        self.assertEqual(response.status_code, status)
        self.assertEqual(response.json()["error_code"], error_code)
        self.assertTrue(response.json()["message"])

    def set_poster(self, **changes):
        User.objects.update_or_create(
            email=TEMPORARY_POSTER_EMAIL,
            defaults={"display_name": "仮", "member_type": "poster", **changes},
        )

    def test_categories_in_display_order(self):
        Category.objects.create(category_name="先頭", display_order=0)
        names = [
            c["category_name"]
            for c in self.client.get("/api/categories").json()["categories"]
        ]
        self.assertEqual(names, ["先頭", "基本操作"])

    def test_create_post(self):
        response = self.send("/api/posts", self.body())
        self.assertEqual(response.status_code, 201)
        post = Post.objects.get(pk=response.json()["post_id"])
        self.assertEqual((post.title, post.status), ("写真の撮り方", "published"))
        self.assertEqual(post.author.email, TEMPORARY_POSTER_EMAIL)
        self.assertEqual(
            list(PostStep.objects.filter(post=post).order_by("step_number")
                 .values_list("step_number", "instruction")),
            [(1, "カメラを開く"), (2, "ボタンを押す")],
        )

    def test_resend_creates_only_one_post(self):
        first = self.send("/api/posts", self.body())
        second = self.send("/api/posts", self.body())
        self.assertEqual(first.json(), second.json())
        self.assertEqual(Post.objects.count(), 1)
        self.assert_error(
            self.send("/api/posts", self.body(title="別")), 409, "REQUEST_CONFLICT"
        )

    def test_invalid_post_is_not_saved(self):
        cases = [
            ({"title": " "}, "INVALID_POST"),
            ({"title": "あ" * 201}, "INVALID_POST"),
            ({"title": 1}, "INVALID_POST"),
            ({"title": "a\x00"}, "INVALID_POST"),
            ({"description": ""}, "INVALID_POST"),
            ({"steps": []}, "INVALID_POST"),
            ({"steps": ["文字"]}, "INVALID_POST"),
            ({"steps": [{"step_number": 2, "instruction": "a"}]}, "INVALID_POST"),
            ({"category_id": 999999}, "INVALID_CATEGORY"),
            ({"category_id": True}, "INVALID_CATEGORY"),
            ({"category_id": None}, "INVALID_CATEGORY"),
            ({"request_id": ""}, "INVALID_REQUEST"),
            ({"request_id": "a" * 65}, "INVALID_REQUEST"),
            ({"media": [{}]}, "INVALID_FILE"),
        ]
        for changes, error_code in cases:
            with self.subTest(changes=changes):
                self.assert_error(
                    self.send("/api/posts", self.body(**changes)), 400, error_code
                )
        self.assertEqual(Post.objects.count(), 0)

    def test_broken_json(self):
        for text in ["{", "[]"]:
            self.assert_error(self.send("/api/posts", text), 400, "INVALID_REQUEST")

    def test_permissions(self):
        with override_settings(USE_TEMPORARY_USER=False):
            self.assert_error(self.send("/api/posts", self.body()), 401, "UNAUTHORIZED")
            self.assert_error(
                self.send("/api/posts/ai-draft", {"request_id": "a", "memo": "a"}),
                401, "UNAUTHORIZED",
            )
        self.set_poster(posting_restricted=True)
        self.assert_error(self.send("/api/posts", self.body()), 403, "POST_RESTRICTED")
        self.set_poster(member_type="learner")
        self.assert_error(self.send("/api/posts", self.body()), 403, "FORBIDDEN")

    def test_mock_ai_draft_does_not_create_post(self):
        response = self.send(
            "/api/posts/ai-draft", {"request_id": "ai-1", "memo": "写真の撮り方"}
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["title"], "写真の撮り方")
        self.assertEqual(response.json()["steps"][0]["step_number"], 1)
        self.assertEqual(Post.objects.count(), 0)

    def test_ai_resend_does_not_call_ai_again(self):
        body = {"request_id": "ai-1", "memo": "メモ"}
        draft = {"title": "a", "description": "b", "steps": ["c"]}
        with patch("lib.services.ai_draft._generate_with_mock", return_value=draft) as ai:
            self.send("/api/posts/ai-draft", body)
            self.send("/api/posts/ai-draft", body)
        self.assertEqual(ai.call_count, 1)

    def test_invalid_memo(self):
        for memo in [" ", None, "あ" * 1001]:
            self.assert_error(
                self.send("/api/posts/ai-draft", {"request_id": "a", "memo": memo}),
                400, "INVALID_MEMO",
            )

    def test_broken_ai_result_is_error(self):
        body = {"request_id": "ai-1", "memo": "メモ"}
        for draft in [None, {}, {"title": "a", "description": "b", "steps": []}]:
            with patch("lib.services.ai_draft._generate_with_mock", return_value=draft):
                self.assert_error(
                    self.send("/api/posts/ai-draft", body), 502, "AI_GENERATION_FAILED"
                )
        with override_settings(AI_MODE="gemini"):
            self.assert_error(
                self.send("/api/posts/ai-draft", body), 502, "AI_GENERATION_FAILED"
            )

    def test_seed_categories_twice(self):
        with open("/dev/null", "w") as output:
            call_command("seed_categories", stdout=output)
            call_command("seed_categories", stdout=output)
        self.assertEqual(Category.objects.count(), 6)
