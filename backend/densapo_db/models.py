"""でんサポ共通DBモデル（内部設計書 第7章 表49〜78 + 最新の仕様変更）。

PostgreSQL / Django 5.2 向け。API、メール認証、権限制御は別途実装する。
"""
import uuid

from django.conf import settings
from django.contrib.auth.base_user import AbstractBaseUser, BaseUserManager
from django.db import models
from django.db.models import Q
from django.db.models.functions import Lower


class UserManager(BaseUserManager):
    def get_by_natural_key(self, username):
        return self.get(email__iexact=username)

    def create_user(self, email, password=None, **extra_fields):
        if not email:
            raise ValueError("メールアドレスが必要です")
        user = self.model(email=email.strip().lower(), **extra_fields)
        user.set_password(password)
        user.save(using=self._db)
        return user


class User(AbstractBaseUser):
    """メールアドレスをログインIDとする共通ユーザー。"""
    user_id = models.BigAutoField(primary_key=True)
    display_name = models.CharField(max_length=64)
    email = models.EmailField(max_length=255, unique=True)
    password = models.CharField(max_length=255, db_column="password_hash")
    # 設計書にないDjangoの最終ログイン日時フィールドは作成しない。
    last_login = None
    role = models.CharField(max_length=20, default="user")
    account_status = models.CharField(max_length=20, default="active")
    certification_status = models.CharField(max_length=20, default="uncertified")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    full_name = models.CharField(max_length=100, null=True, blank=True)
    sex = models.CharField(max_length=20, null=True, blank=True)
    birth_date = models.DateField(null=True, blank=True)
    member_type = models.CharField(max_length=20, null=True, blank=True)
    admin_role = models.CharField(max_length=30, null=True, blank=True)
    icon_path = models.CharField(max_length=500, null=True, blank=True)
    bio = models.TextField(null=True, blank=True)
    achievements = models.TextField(null=True, blank=True)
    posting_restricted = models.BooleanField(default=False)

    USERNAME_FIELD = "email"
    EMAIL_FIELD = "email"
    REQUIRED_FIELDS = ["display_name"]
    objects = UserManager()

    @property
    def is_active(self):
        return self.account_status == "active"

    # でんサポの管理者機能はアプリ側で明示的に実装する。
    # Django標準管理サイト・権限を意図せず利用可能にしない。
    @property
    def is_staff(self):
        return False

    def has_perm(self, perm, obj=None):
        return False

    def has_module_perms(self, app_label):
        return False

    class Meta:
        db_table = "users"
        constraints = [
            models.UniqueConstraint(Lower("email"), name="users_email_lower_uniq"),
            models.CheckConstraint(condition=~Q(email=""), name="users_email_not_empty"),
        ]


class UserSetting(models.Model):
    user = models.OneToOneField(settings.AUTH_USER_MODEL, primary_key=True, on_delete=models.PROTECT)
    notifications_enabled = models.BooleanField(default=True)
    font_size = models.CharField(max_length=20, default="normal")

    class Meta:
        db_table = "user_settings"


class Category(models.Model):
    category_id = models.BigAutoField(primary_key=True)
    category_name = models.CharField(max_length=100)
    display_order = models.IntegerField()

    class Meta:
        db_table = "categories"


class Post(models.Model):
    post_id = models.BigAutoField(primary_key=True)
    author = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="posts")
    category = models.ForeignKey(Category, on_delete=models.PROTECT)
    title = models.CharField(max_length=200)
    description = models.TextField()
    status = models.CharField(max_length=20, default="published")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "posts"


class PostStep(models.Model):
    step_id = models.BigAutoField(primary_key=True)
    post = models.ForeignKey(Post, on_delete=models.PROTECT)
    step_number = models.IntegerField()
    instruction = models.TextField()

    class Meta:
        db_table = "post_steps"
        constraints = [
            models.UniqueConstraint(fields=["post", "step_number"], name="post_steps_number_uniq"),
        ]


class PostMedia(models.Model):
    media_id = models.BigAutoField(primary_key=True)
    post = models.ForeignKey(Post, on_delete=models.PROTECT)
    step = models.ForeignKey(PostStep, on_delete=models.PROTECT, null=True, blank=True)
    media_type = models.CharField(max_length=20)
    file_path = models.CharField(max_length=500)
    display_order = models.IntegerField()

    class Meta:
        db_table = "post_media"


class Tag(models.Model):
    tag_id = models.BigAutoField(primary_key=True)
    tag_name = models.CharField(max_length=100, unique=True)

    class Meta:
        db_table = "tags"


class PostTag(models.Model):
    pk = models.CompositePrimaryKey("post_id", "tag_id")
    post = models.ForeignKey(Post, on_delete=models.PROTECT)
    tag = models.ForeignKey(Tag, on_delete=models.PROTECT)

    class Meta:
        db_table = "post_tags"


class Question(models.Model):
    question_id = models.BigAutoField(primary_key=True)
    asker = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="questions")
    post = models.ForeignKey(Post, on_delete=models.PROTECT, null=True, blank=True)
    question_text = models.TextField()
    status = models.CharField(max_length=20)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "questions"


class Answer(models.Model):
    answer_id = models.BigAutoField(primary_key=True)
    question = models.ForeignKey(Question, on_delete=models.PROTECT)
    responder = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="answers")
    answer_text = models.TextField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "answers"


class Notification(models.Model):
    notification_id = models.BigAutoField(primary_key=True)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    title = models.CharField(max_length=200)
    message = models.TextField()
    is_read = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    notice = models.ForeignKey("Notice", on_delete=models.PROTECT, null=True, blank=True)

    class Meta:
        db_table = "notifications"
        constraints = [
            models.UniqueConstraint(fields=["notice", "user"], name="notifications_notice_user_uniq"),
        ]


class Report(models.Model):
    report_id = models.BigAutoField(primary_key=True)
    reporter = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="sent_reports")
    target_post = models.ForeignKey(Post, on_delete=models.PROTECT, null=True, blank=True)
    target_user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, null=True, blank=True, related_name="received_reports")
    handled_by = models.ForeignKey(settings.AUTH_USER_MODEL, db_column="handled_by", on_delete=models.PROTECT, null=True, blank=True, related_name="handled_reports")
    reason = models.TextField()
    status = models.CharField(max_length=20)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "reports"
        constraints = [
            models.CheckConstraint(
                condition=(Q(target_post__isnull=False, target_user__isnull=True) | Q(target_post__isnull=True, target_user__isnull=False)),
                name="reports_exactly_one_target",
            ),
        ]


class Inquiry(models.Model):
    inquiry_id = models.BigAutoField(primary_key=True)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="inquiries")
    handled_by = models.ForeignKey(settings.AUTH_USER_MODEL, db_column="handled_by", on_delete=models.PROTECT, null=True, blank=True, related_name="handled_inquiries")
    subject = models.CharField(max_length=200)
    message = models.TextField()
    status = models.CharField(max_length=20)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "inquiries"


class AppVersion(models.Model):
    version_id = models.BigAutoField(primary_key=True)
    version_number = models.CharField(max_length=30, unique=True)
    release_notes = models.TextField(null=True, blank=True)
    released_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "app_versions"


class CoinWallet(models.Model):
    user = models.OneToOneField(settings.AUTH_USER_MODEL, primary_key=True, on_delete=models.PROTECT)
    coin_balance = models.IntegerField(default=0)

    class Meta:
        db_table = "coin_wallets"
        constraints = [
            models.CheckConstraint(condition=Q(coin_balance__gte=0), name="coin_wallets_nonnegative"),
        ]


class CoinTransaction(models.Model):
    transaction_id = models.BigAutoField(primary_key=True)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    item = models.ForeignKey("Item", on_delete=models.PROTECT, null=True, blank=True)
    delta = models.IntegerField()
    balance_after = models.IntegerField()
    reason = models.CharField(max_length=30)
    request_id = models.CharField(max_length=64)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "coin_transactions"
        constraints = [
            models.CheckConstraint(condition=Q(balance_after__gte=0), name="coin_transactions_balance_nonnegative"),
        ]


class Item(models.Model):
    item_id = models.BigAutoField(primary_key=True)
    item_type = models.CharField(max_length=20, choices=[("character", "キャラクター"), ("costume", "衣装")])
    name = models.CharField(max_length=100)
    price = models.IntegerField()
    image_path = models.CharField(max_length=500)
    character = models.ForeignKey("self", on_delete=models.PROTECT, null=True, blank=True, related_name="costumes")
    is_active = models.BooleanField(default=True)

    class Meta:
        db_table = "items"
        constraints = [
            models.CheckConstraint(condition=Q(price__gte=0), name="items_price_nonnegative"),
            models.CheckConstraint(condition=Q(item_type__in=["character", "costume"]), name="items_character_or_costume"),
        ]


class UserItem(models.Model):
    pk = models.CompositePrimaryKey("user_id", "item_id")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    item = models.ForeignKey(Item, on_delete=models.PROTECT)
    acquired_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "user_items"


class UserEquipment(models.Model):
    user = models.OneToOneField(settings.AUTH_USER_MODEL, primary_key=True, on_delete=models.PROTECT)
    character = models.ForeignKey(Item, on_delete=models.PROTECT, related_name="equipped_as_character")
    costume = models.ForeignKey(Item, on_delete=models.PROTECT, null=True, blank=True, related_name="equipped_as_costume")

    class Meta:
        db_table = "user_equipment"


class PostReaction(models.Model):
    pk = models.CompositePrimaryKey("post_id", "user_id")
    post = models.ForeignKey(Post, on_delete=models.PROTECT)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "post_reactions"


class ApiRequestReplay(models.Model):
    pk = models.CompositePrimaryKey("user_id", "operation", "request_id")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    operation = models.CharField(max_length=50)
    request_id = models.CharField(max_length=64)
    payload_hash = models.CharField(max_length=64)
    result = models.JSONField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "api_request_replays"


class UserActivityDaily(models.Model):
    pk = models.CompositePrimaryKey("user_id", "activity_date")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    activity_date = models.DateField()

    class Meta:
        db_table = "user_activity_daily"


class AuthSession(models.Model):
    session_id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    token_digest = models.CharField(max_length=255, unique=True)
    expires_at = models.DateTimeField()
    revoked_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "auth_sessions"


class UserAction(models.Model):
    action_id = models.BigAutoField(primary_key=True)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="actions_received")
    admin = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="user_actions_performed")
    action = models.CharField(max_length=30)
    reason = models.TextField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "user_actions"


class PostAiReview(models.Model):
    review_id = models.BigAutoField(primary_key=True)
    post = models.ForeignKey(Post, on_delete=models.PROTECT)
    post_updated_at = models.DateTimeField()
    ai_level = models.CharField(max_length=20, null=True, blank=True)
    ai_reason = models.TextField(null=True, blank=True)
    findings = models.JSONField(null=True, blank=True)
    keywords = models.JSONField(null=True, blank=True)
    review_status = models.CharField(max_length=20)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "post_ai_reviews"


class PostAction(models.Model):
    action_id = models.BigAutoField(primary_key=True)
    post = models.ForeignKey(Post, on_delete=models.PROTECT)
    admin = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    action = models.CharField(max_length=30)
    reason = models.TextField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "post_actions"


class ReportAction(models.Model):
    report_action_id = models.BigAutoField(primary_key=True)
    report = models.ForeignKey(Report, on_delete=models.PROTECT)
    user_action = models.ForeignKey(UserAction, on_delete=models.PROTECT, null=True, blank=True)
    post_action = models.ForeignKey(PostAction, on_delete=models.PROTECT, null=True, blank=True)
    admin = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    action = models.CharField(max_length=30)
    reason = models.TextField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "report_actions"
        constraints = [
            models.CheckConstraint(
                condition=(Q(user_action__isnull=False, post_action__isnull=True) | Q(user_action__isnull=True, post_action__isnull=False)),
                name="report_actions_exactly_one_action",
            ),
        ]


class Tieup(models.Model):
    tieup_id = models.BigAutoField(primary_key=True)
    company_name = models.CharField(max_length=200)
    content = models.TextField()
    link_url = models.CharField(max_length=500, null=True, blank=True)
    starts_at = models.DateTimeField()
    ends_at = models.DateTimeField()
    placement = models.CharField(max_length=20)
    post = models.ForeignKey(Post, on_delete=models.PROTECT, null=True, blank=True)
    certified = models.BooleanField(default=False)
    certified_user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, null=True, blank=True)
    is_deleted = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "tieups"


class Notice(models.Model):
    notice_id = models.BigAutoField(primary_key=True)
    notice_type = models.CharField(max_length=20)
    title = models.CharField(max_length=200)
    message = models.TextField()
    image_path = models.CharField(max_length=500, null=True, blank=True)
    starts_at = models.DateTimeField()
    ends_at = models.DateTimeField()
    audience = models.CharField(max_length=20)
    publish_status = models.CharField(max_length=20)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, db_column="created_by", on_delete=models.PROTECT)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "notices"


class NoticeView(models.Model):
    pk = models.CompositePrimaryKey("notice_id", "user_id")
    notice = models.ForeignKey(Notice, on_delete=models.PROTECT)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    viewed_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "notice_views"
