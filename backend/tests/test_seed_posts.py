"""見本の投稿を登録するコマンドのテスト。"""
from io import StringIO

from django.core.management import CommandError, call_command
from django.test import TestCase, override_settings

from densapo_db.models import Category, Post, PostStep, User


def run_seed():
    output = StringIO()
    call_command("seed_posts", stdout=output)
    return output.getvalue()


@override_settings(USE_TEMPORARY_USER=True)
class SeedPostsTest(TestCase):
    # Start: 見本の投稿の登録テスト（大峯 小春）
    def test_creates_ten_posts_with_one_deleted(self):
        run_seed()

        self.assertEqual(Post.objects.count(), 10)
        self.assertEqual(Post.objects.filter(status="published").count(), 9)
        self.assertEqual(Post.objects.filter(status="deleted").count(), 1)
        # 内容と日時がばらばらになっていること
        for field in ("title", "description", "created_at"):
            self.assertEqual(Post.objects.values(field).distinct().count(), 10, field)
        self.assertEqual(Post.objects.values("category").distinct().count(), 6)
        self.assertEqual(Post.objects.values("author").distinct().count(), 3)

    def test_steps_are_numbered_from_one(self):
        run_seed()

        for post in Post.objects.all():
            numbers = list(
                PostStep.objects.filter(post=post)
                .order_by("step_number")
                .values_list("step_number", flat=True)
            )
            self.assertTrue(numbers, post.title)
            self.assertEqual(numbers, list(range(1, len(numbers) + 1)), post.title)

    def test_running_twice_does_not_add_or_change(self):
        models = (User, Category, Post, PostStep)
        run_seed()
        before = [list(model.objects.order_by("pk").values()) for model in models]
        output = run_seed()

        after = [list(model.objects.order_by("pk").values()) for model in models]
        self.assertEqual(after, before)
        self.assertIn("0件登録しました", output)

    def test_keeps_existing_data(self):
        user = User.objects.create_user("owner@example.invalid", display_name="元の投稿者")
        category = Category.objects.create(category_name="元のカテゴリ", display_order=1)
        post = Post.objects.create(
            author=user, category=category, title="元の投稿", description="元の説明"
        )
        before = Post.objects.filter(pk=post.pk).values().get()
        run_seed()

        self.assertEqual(Post.objects.filter(pk=post.pk).values().get(), before)
        category.refresh_from_db()
        self.assertEqual(category.category_name, "元のカテゴリ")
        self.assertEqual(Category.objects.filter(display_order=1).count(), 1)
        self.assertEqual(Post.objects.count(), 11)

    def test_sample_posters_cannot_log_in(self):
        run_seed()

        for user in User.objects.all():
            self.assertFalse(user.has_usable_password())

    @override_settings(USE_TEMPORARY_USER=False)
    def test_stops_outside_development(self):
        with self.assertRaises(CommandError):
            run_seed()

        for model in (User, Category, Post):
            self.assertEqual(model.objects.count(), 0)
    # End
