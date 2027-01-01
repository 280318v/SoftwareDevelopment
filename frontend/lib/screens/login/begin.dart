
import 'package:material_ui/material_ui.dart';

import '../../design/app_colors.dart';

class BeginPage extends StatelessWidget {
  const BeginPage({
    super.key,
    this.onLogin,
    this.onRegister,
    this.onGuest,
  });

  /// ログイン画面への遷移処理
  final VoidCallback? onLogin;

  /// 新規登録画面への遷移処理
  final VoidCallback? onRegister;

  /// ゲスト画面への遷移処理
  final VoidCallback? onGuest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 32,
            ),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // ==========================================
                  // アプリアイコン
                  // ==========================================

                  Center(
                    child: Container(
                      width: 104,
                      height: 104,

                      decoration: const BoxDecoration(
                        color: AppColors.primarySurface,
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.smartphone,
                        size: 56,
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ==========================================
                  // アプリ名
                  // ==========================================

                  const Text(
                    'でんサポ',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==========================================
                  // キャッチコピー
                  // ==========================================

                  const Text(
                    'スマホの「困った！」を\nみんなで解決。',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 25,
                      height: 1.6,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ==========================================
                  // 説明文
                  // ==========================================

                  const Text(
                    'スマートフォンの使い方を\nひとつずつ学んでみましょう。',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 17,
                      height: 1.7,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ==========================================
                  // ログインボタン
                  // ==========================================

                  SizedBox(
                    height: 64,

                    child: ElevatedButton(
                      onPressed: onLogin ?? () {
                        _showMessage(context, 'ログイン画面');
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textOnDark,

                        elevation: 0,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      child: const Text(
                        'ログイン',

                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ==========================================
                  // 新規登録ボタン
                  // ==========================================

                  SizedBox(
                    height: 64,

                    child: OutlinedButton(
                      onPressed: onRegister ?? () {
                        _showMessage(context, '新規登録画面');
                      },

                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.background,
                        foregroundColor: AppColors.primary,

                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      child: const Text(
                        '新規登録',

                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ==========================================
                  // ゲスト利用ボタン
                  // ==========================================

                  SizedBox(
                    height: 64,

                    child: OutlinedButton(
                      onPressed: onGuest ?? () {
                        _showMessage(context, 'ゲスト画面');
                      },

                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.background,
                        foregroundColor: AppColors.textPrimary,

                        side: const BorderSide(
                          color: AppColors.border,
                          width: 1.5,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      child: const Text(
                        'ログインせずに使う',

                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 遷移処理がまだ設定されていない場合の仮メッセージ
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$messageはまだ設定されていません。'),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}
