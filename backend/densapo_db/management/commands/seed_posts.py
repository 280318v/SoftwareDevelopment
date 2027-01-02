"""見本の投稿をDBに登録する（開発用）。

使い方: docker compose exec backend python manage.py seed_posts
"""
from datetime import timedelta

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction
from django.utils import timezone

from densapo_db.management.commands.seed_categories import CATEGORY_NAMES
from densapo_db.models import Category, Post, PostStep, User
from lib.services.current_user import TEMPORARY_POSTER_EMAIL

# 見本の投稿者（メールアドレス: 表示名）。届かないアドレスなので、ログインには使えない。
TEMPORARY = TEMPORARY_POSTER_EMAIL
HANAKO = "sample-hanako@example.invalid"
TARO = "sample-taro@example.invalid"
SAMPLE_POSTERS = {
    TEMPORARY: "仮の投稿者",
    HANAKO: "見本 花子",
    TARO: "見本 太郎",
}

# 見本の投稿。categoryは CATEGORY_NAMES の何番目か（1から数える）。
# 上にあるものほど新しい投稿になる。
SAMPLE_POSTS = [
    {
        "author": TEMPORARY,
        "category": 1,
        "title": "文字を大きくして読みやすくする方法",
        "description": "画面の文字が小さくて読みにくいときに、文字の大きさを変える方法です。",
        "steps": [
            "「設定」を開きます",
            "「画面表示」を押します",
            "「文字サイズ」を押します",
            "ちょうどよい大きさになるまで、丸い印を右へ動かします",
        ],
    },
    {
        "author": HANAKO,
        "category": 2,
        "title": "家族に電話をかける方法",
        "description": "電話帳に登録した家族へ、電話をかける方法です。",
        "steps": [
            "緑色の電話のマークを押します",
            "「連絡先」を押します",
            "電話をかけたい人の名前を押します",
            "電話のマークを押して、相手が出るのを待ちます",
            "話し終わったら、赤いマークを押して切ります",
        ],
    },
    {
        "author": TARO,
        "category": 3,
        "title": "Wi-Fiにつなぐ方法",
        "description": "家のWi-Fiにスマートフォンをつなぐ方法です。先にパスワードを用意してください。",
        "steps": [
            "「設定」を開きます",
            "「Wi-Fi」を押します",
            "家のWi-Fiの名前を押します",
            "パスワードを入力して「接続」を押します",
        ],
    },
    {
        "author": TEMPORARY,
        "category": 4,
        "title": "きれいに写真を撮るコツ",
        "description": "写真がぼやけてしまうときに、試してほしいことです。",
        "steps": [
            "カメラのレンズを、やわらかい布でふきます",
            "スマートフォンを両手で持ちます",
            "撮りたいものを画面の上で押して、ピントを合わせます",
        ],
    },
    {
        "author": HANAKO,
        "category": 5,
        "title": "あやしいメールが届いたときの対処",
        "description": "知らない相手からのメールで、だまされないための方法です。",
        "steps": [
            "メールの中の青い文字やボタンは押しません",
            "電話番号やパスワードは入力しません",
            "迷ったときは、家族や近くの人に相談します",
            "必要のないメールは削除します",
        ],
    },
    {
        "author": TARO,
        "category": 6,
        "title": "充電を長持ちさせる方法",
        "description": "電池がすぐに減ってしまうときに、減り方をゆるやかにする方法です。",
        "steps": [
            "画面の明るさを少し暗くします",
            "使っていないアプリを閉じます",
        ],
    },
    {
        "author": HANAKO,
        "category": 2,
        "title": "メッセージで写真を送る方法",
        "description": "スマートフォンに入っている写真を、家族や友人に送る方法です。",
        "steps": [
            "メッセージのアプリを開きます",
            "送りたい相手を選びます",
            "写真のマークを押します",
            "送りたい写真を選び、送信のマークを押します",
        ],
    },
    {
        "author": TARO,
        "category": 3,
        "title": "知りたいことを声で調べる方法",
        "description": "文字を入力しなくても、話しかけるだけで調べものができます。",
        "steps": [
            "インターネットのアプリを開きます",
            "入力欄にあるマイクのマークを押します",
            "「明日の天気」のように、調べたいことを話します",
        ],
    },
    {
        # 検索や一覧に出ないことを確認するための、削除済みの投稿
        "author": TEMPORARY,
        "category": 1,
        "title": "【削除済みの見本】音量を変える方法",
        "description": "この投稿は削除済みです。画面に出ていたら、statusの条件を確認してください。",
        "steps": [
            "本体の横にある音量ボタンの上側を押すと、音が大きくなります",
            "下側を押すと、音が小さくなります",
        ],
        "status": "deleted",
    },
    {
        "author": TEMPORARY,
        "category": 5,
        "title": "画面ロックの暗証番号を決める方法",
        "description": "スマートフォンをなくしたときに、ほかの人に使われないようにする方法です。",
        "steps": [
            "「設定」を開きます",
            "「セキュリティ」を押します",
            "「画面ロック」を押します",
            "ほかの人にわかりにくい番号を入力します",
            "同じ番号をもう一度入力して、決定します",
        ],
    },
]


class Command(BaseCommand):
    help = "見本の投稿を登録する（開発用。何度実行しても増えない）"

    # Start: 見本の投稿の登録（大峯 小春）
    @transaction.atomic
    def handle(self, *args, **options):
        if not settings.USE_TEMPORARY_USER:
            raise CommandError("開発用の設定（DJANGO_DEBUG=1）のときだけ使えます")

        posters = {
            email: _get_or_create_poster(email, name)
            for email, name in SAMPLE_POSTERS.items()
        }
        categories = {
            display_order: _get_or_create_category(display_order, name)
            for display_order, name in enumerate(CATEGORY_NAMES, start=1)
        }

        now = timezone.now()
        created_count = 0
        for days_ago, sample in enumerate(SAMPLE_POSTS, start=1):
            is_created = _create_post_if_missing(
                sample,
                author=posters[sample["author"]],
                category=categories[sample["category"]],
                posted_at=now - timedelta(days=days_ago),
            )
            created_count += is_created

        skipped_count = len(SAMPLE_POSTS) - created_count
        self.stdout.write(
            f"見本の投稿を{created_count}件登録しました（登録済み: {skipped_count}件）"
        )
    # End


# Start: 見本の投稿者の用意（大峯 小春）
def _get_or_create_poster(email, display_name):
    user, is_created = User.objects.get_or_create(
        email=email,
        defaults={"display_name": display_name, "member_type": "poster"},
    )
    if is_created:
        # 見本の投稿者ではログインできないようにする
        user.set_unusable_password()
        user.save(update_fields=["password"])
    return user
# End


# Start: カテゴリの用意。すでにあるカテゴリの名前は変えない（大峯 小春）
def _get_or_create_category(display_order, name):
    category = (
        Category.objects.filter(display_order=display_order).order_by("category_id").first()
    )
    if category is None:
        category = Category.objects.create(display_order=display_order, category_name=name)
    return category
# End


# Start: 投稿と手順の登録。同じ投稿者の同じタイトルがあれば何もしない（大峯 小春）
def _create_post_if_missing(sample, author, category, posted_at):
    if Post.objects.filter(author=author, title=sample["title"]).exists():
        return False
    post = Post.objects.create(
        author=author,
        category=category,
        title=sample["title"],
        description=sample["description"],
        status=sample.get("status", "published"),
    )
    PostStep.objects.bulk_create([
        PostStep(post=post, step_number=number, instruction=instruction)
        for number, instruction in enumerate(sample["steps"], start=1)
    ])
    # 日時は登録時に自動で入るため、あとから見本用の日時に書き換える
    Post.objects.filter(pk=post.pk).update(created_at=posted_at, updated_at=posted_at)
    return True
# End
