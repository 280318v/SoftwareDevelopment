from django.contrib import admin
from django.urls import path
from lib.screens.poster.post_create import (
    AIDraftView,
    CategoryListView,
    PostListCreateView,
)

from .views import health

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/health/", health),
    path("api/categories", CategoryListView.as_view()),
    path("api/posts", PostListCreateView.as_view()),
    path("api/posts/ai-draft", AIDraftView.as_view()),
]
