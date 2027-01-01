// Start: ログアウト画面の表示と処理（小笠原 柚季）
import 'package:material_ui/material_ui.dart';

// LogoutPage: ログアウト確認画面を表示するウィジェット（設計書 クラス名 LogoutPage / Pageコンポーネント）
class LogoutPage extends StatelessWidget {
  // 入力: userId（利用者ID）。設計書の「入力 userId (int)」に対応
  final int userId;

  // コンストラクタ。呼び出し元から userId を受け取る
  const LogoutPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    // 画面全体の枠組み（アプリバー付きの画面）
    return Scaffold(
      appBar: AppBar(title: const Text('ログアウト')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 「ログアウト確認を表示」（フローチャート 2番目の処理）
              const Text('ログアウトしますか？', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 16),

              // 「ログアウトするアカウント情報を表示」（フローチャート 3番目の処理）
              // ※ 本来はログイン中のアカウント名・メールを表示する。
              //   セッションの仕組みが未定のため、今は仮の文言を置いている。
              const Text('アカウント名：（ここにアカウント名）'),
              const Text('メールアドレス：（ここにメールアドレス）'),
              const SizedBox(height: 32),

              // 「ログアウトする」ボタン（フローチャート 判断 → ログアウトする）
              ElevatedButton(
                onPressed: () {
                  _onLogout(context);
                },
                child: const Text('ログアウトする'),
              ),
              const SizedBox(height: 12),

              // 「キャンセル」ボタン（フローチャート 判断 → キャンセル）
              TextButton(
                onPressed: () {
                  // 「呼び出し元の画面へ戻る」（設計書どおり）
                  Navigator.pop(context);
                },
                child: const Text('キャンセル'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ログアウト実行の処理
  void _onLogout(BuildContext context) {
    // TODO: ここで「セッション情報を破棄」する。
    //   本来は POST /api/user/logout（入力 sessionToken）を呼び、
    //   成功（isSuccess = true）を確認してから遷移する。
    //   セッション保存方法がチームで決まり次第、ここに通信処理を追加する。

    // 「初期画面へ遷移（begin.dart）」
    //   今は begin.dart が未実装のため、仮のメッセージを出すだけにしている。
    //   begin.dart が出来たら、下のコメントの行に差し替える。
    // Navigator.pushAndRemoveUntil(
    //   context,
    //   MaterialPageRoute(builder: (context) => const BeginPage()),
    //   (route) => false,
    // );

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('ログアウトしました（仮）')));
  }
}
// End
