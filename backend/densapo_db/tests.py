"""テスト用DBのみで実行されるスキーマ・制約テスト。"""
from django.apps import apps
from django.contrib.auth import get_user_model
from django.db import IntegrityError, connection, transaction
from django.test import TestCase

from .models import Category, CoinWallet, Item, Post, PostReaction, PostStep, Report


EXPECTED_TABLES = {
    "users", "user_settings", "categories", "posts", "post_steps", "post_media",
    "tags", "post_tags", "questions", "answers", "notifications", "reports",
    "inquiries", "app_versions", "coin_wallets", "coin_transactions", "items",
    "user_items", "user_equipment", "post_reactions", "api_request_replays",
    "user_activity_daily", "auth_sessions", "user_actions", "post_ai_reviews",
    "post_actions", "report_actions", "tieups", "notices", "notice_views",
}


class SchemaTests(TestCase):
    def test_all_30_tables_created(self):
        actual = {
            m._meta.db_table
            for m in apps.get_app_config("densapo_db").get_models()
        }
        self.assertEqual(actual, EXPECTED_TABLES)
        self.assertTrue(EXPECTED_TABLES.issubset(set(connection.introspection.table_names())))

    def test_removed_columns_and_password_hash_column(self):
        with connection.cursor() as cursor:
            users = {c.name for c in connection.introspection.get_table_description(cursor, "users")}
            equipment = {c.name for c in connection.introspection.get_table_description(cursor, "user_equipment")}
        self.assertNotIn("phone_number", users)
        self.assertNotIn("background_id", equipment)
        self.assertIn("password_hash", users)


class ConstraintTests(TestCase):
    @classmethod
    def setUpTestData(cls):
        cls.user = get_user_model().objects.create_user(
            email="example@example.test", password="local-test-only",
            display_name="テスト", member_type="learner",
        )
        cls.category = Category.objects.create(category_name="テストカテゴリ", display_order=1)
        cls.post = Post.objects.create(
            author=cls.user, category=cls.category, title="テスト投稿", description="説明",
        )

    def test_email_identity_and_hashed_password(self):
        self.assertTrue(self.user.check_password("local-test-only"))
        self.assertNotEqual(self.user.password, "local-test-only")
        with self.assertRaises(IntegrityError), transaction.atomic():
            get_user_model().objects.create(email="EXAMPLE@example.test", display_name="重複")

    def test_negative_coin_balance_rejected(self):
        with self.assertRaises(IntegrityError), transaction.atomic():
            CoinWallet.objects.create(user=self.user, coin_balance=-1)

    def test_duplicate_reaction_rejected(self):
        PostReaction.objects.create(user=self.user, post=self.post)
        with self.assertRaises(IntegrityError), transaction.atomic():
            PostReaction.objects.create(user=self.user, post=self.post)

    def test_duplicate_step_rejected(self):
        PostStep.objects.create(post=self.post, step_number=1, instruction="一つ目")
        with self.assertRaises(IntegrityError), transaction.atomic():
            PostStep.objects.create(post=self.post, step_number=1, instruction="重複")

    def test_report_requires_one_target(self):
        with self.assertRaises(IntegrityError), transaction.atomic():
            Report.objects.create(reporter=self.user, reason="テスト", status="pending")
        with self.assertRaises(IntegrityError), transaction.atomic():
            Report.objects.create(
                reporter=self.user, target_user=self.user, target_post=self.post,
                reason="テスト", status="pending",
            )
        report = Report.objects.create(reporter=self.user, target_post=self.post, reason="テスト", status="pending")
        self.assertIsNotNone(report.pk)

    def test_background_and_negative_price_rejected(self):
        with self.assertRaises(IntegrityError), transaction.atomic():
            Item.objects.create(item_type="background", name="背景", price=0, image_path="test.png")
        with self.assertRaises(IntegrityError), transaction.atomic():
            Item.objects.create(item_type="character", name="テスト", price=-1, image_path="test.png")
