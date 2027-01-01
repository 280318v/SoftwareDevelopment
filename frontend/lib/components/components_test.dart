import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../components/app_button.dart';
import '../components/title_header.dart';

void main() {
  runApp(
    const MaterialApp(
      title: 'でんサポ 共通部品テスト',
      debugShowCheckedModeBanner: false,
      home: CommonComponentsTestPage(),
    ),
  );
}

/// 共通部品を確認するためのテスト画面
class CommonComponentsTestPage extends StatelessWidget {
  const CommonComponentsTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(), // 共通ヘッダーの表示
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 今後作成した共通部品をここに追加していく
              AppButton(
                label: 'ログイン（Primary）',
                variant: AppButtonVariant.primary,
                isLarge: true,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              AppButton(
                label: '新規登録（Secondary）',
                variant: AppButtonVariant.secondary,
                isLarge: true,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'ログインせずに使う（Neutral）',
                variant: AppButtonVariant.neutral,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              AppButton(
                label: '削除する（Danger）',
                variant: AppButtonVariant.danger,
                icon: Icons.delete_outline,
                onPressed: () {},
              ),
              const SizedBox(height: 16),
              const AppButton(
                label: '押せないボタン（Disabled）',
                onPressed: null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}