// Start: 投稿のカテゴリ（大峯 小春）

// PostCategory: 投稿のカテゴリ1件分。DBの categories テーブルに対応する。
class PostCategory {
  final int id; // category_id
  final String name; // category_name

  const PostCategory({required this.id, required this.name});
}

// TODO: 仮のカテゴリ。チームで決まったら、このリストだけを差し替える。
// idは、DBの categories に登録する category_id と必ずそろえること。
const List<PostCategory> temporaryPostCategories = [
  PostCategory(id: 1, name: '基本操作'),
  PostCategory(id: 2, name: '電話・メッセージ'),
  PostCategory(id: 3, name: 'インターネット'),
  PostCategory(id: 4, name: 'カメラ・写真'),
  PostCategory(id: 5, name: '設定・安全'),
  PostCategory(id: 6, name: 'その他'),
];
// End（大峯 小春）
