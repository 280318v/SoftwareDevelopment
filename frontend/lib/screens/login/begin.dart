
import 'package:material_ui/material_ui.dart';

class BeginPage extends StatelessWidget {
  const BeginPage({super.key});

  static const Color mainColor = Color(0xFF78AEE8);
  static const Color backgroundColor = Color(0xFFF4F8FF);

  // 各画面に移動するための処理
  void _openPage(BuildContext context, String pageName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlaceholderPage(title: pageName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),

                  const Text(
                    'でんサポ',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF456C9B),
                    ),
                  ),

                  const SizedBox(height: 32),

                  const Icon(
                    Icons.smartphone_rounded,
                    size: 110,
                    color: mainColor,
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'スマホの「困った！」を\nみんなで解決。',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      height: 1.6,
                      color: Color(0xFF456C9B),
                    ),
                  ),

                  const SizedBox(height: 14),

                  const SizedBox(height: 48),

                  // ゲスト利用
                  _buildButton(
                    text: 'ゲストとして利用する',
                    onPressed: () {
                      _openPage(context, 'ホーム画面');
                    },
                    filled: true,
                  ),

                  const SizedBox(height: 16),

                  // ログイン
                  _buildButton(
                    text: 'ログイン',
                    onPressed: () {
                      _openPage(context, 'ログイン画面');
                    },
                    filled: false,
                  ),

                  const SizedBox(height: 16),

                  // 新規登録
                  _buildButton(
                    text: '新規登録',
                    onPressed: () {
                      _openPage(context, '新規登録画面');
                    },
                    filled: false,
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required VoidCallback onPressed,
    required bool filled,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: filled
          ? ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: mainColor,
                side: const BorderSide(color: mainColor, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
    );
  }
}

// 仮の遷移先画面
class PlaceholderPage extends StatelessWidget {
  final String title;

  const PlaceholderPage({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BeginPage.backgroundColor,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: BeginPage.backgroundColor,
        foregroundColor: const Color(0xFF456C9B),
      ),
      body: Center(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF456C9B),
          ),
        ),
      ),
    );
  }
}
