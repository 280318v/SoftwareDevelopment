// Start: 投稿のカテゴリ（大峯 小春）

// PostCategory: 投稿のカテゴリ1件分。中身はカテゴリ一覧APIから受け取る。
class PostCategory {
  final int id; // category_id
  final String name; // category_name

  const PostCategory({required this.id, required this.name});

  factory PostCategory.fromJson(Map<String, dynamic> json) {
    return PostCategory(
      id: json['category_id'] as int,
      name: json['category_name'] as String,
    );
  }
}
// End（大峯 小春）
