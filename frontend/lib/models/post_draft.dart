// Start: 投稿作成画面で入力された内容（大峯 小春）

// PostDraft: 保存する前の投稿1件分（文字だけ）。
class PostDraft {
  final String title; // タイトル
  final String description; // 説明
  final int categoryId; // カテゴリのID
  final List<String> steps; // 手順（先頭が手順1）

  const PostDraft({
    required this.title,
    required this.description,
    required this.categoryId,
    required this.steps,
  });
}
// End（大峯 小春）
