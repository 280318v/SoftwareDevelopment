// Start: 重要な操作の前に出す確認ダイアログ（大峯 小春）
import 'package:material_ui/material_ui.dart';

class ConfirmDialog extends StatelessWidget {
  final String title; // ダイアログのタイトル
  final String message; // 確認メッセージ
  final VoidCallback onConfirm; // 「実行」を押したときの処理

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        // 何もせずに閉じる
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        // 渡された処理を実行してから閉じる
        ElevatedButton(
          onPressed: () {
            onConfirm();
            Navigator.pop(context);
          },
          child: const Text('実行'),
        ),
      ],
    );
  }
}

//使う人用
/*
showDialog<void>(
  context: context,
  builder: (_) => ConfirmDialog(
    title: '投稿の削除',
    message: 'この投稿を削除しますか？',
    onConfirm: () {
      // ここに削除の処理を書く
    },
  ),
);
*/

// End（大峯 小春）