"""仮のカテゴリをDBに登録する。

使い方: docker compose exec backend python manage.py seed_categories
"""
from django.core.management.base import BaseCommand
from django.db import transaction

from densapo_db.models import Category

# TODO: 仮のカテゴリ。チームで決まったら、ここを書き換えてもう一度実行する。
# 上から順に表示順1, 2, 3...となり、同じ表示順のカテゴリは名前が書き換わる。
CATEGORY_NAMES = [
    "基本操作",
    "電話・メッセージ",
    "インターネット",
    "カメラ・写真",
    "設定・安全",
    "その他",
]


class Command(BaseCommand):
    help = "仮のカテゴリを登録する（何度実行しても増えない）"

    # Start: カテゴリの登録（大峯 小春）
    @transaction.atomic
    def handle(self, *args, **options):
        for display_order, name in enumerate(CATEGORY_NAMES, start=1):
            Category.objects.update_or_create(
                display_order=display_order, defaults={"category_name": name}
            )
        self.stdout.write(f"カテゴリを{len(CATEGORY_NAMES)}件登録しました")
        # 投稿で使われている可能性があるため、余ったカテゴリは自動では消さない
        for extra in Category.objects.filter(display_order__gt=len(CATEGORY_NAMES)):
            self.stdout.write(f"リストにないカテゴリが残っています: {extra.category_name}")
    # End
