
import 'package:material_ui/material_ui.dart';
import '../../design/app_colors.dart';
import '../../design/app_textStyles.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppTextStylesTestPage(),
    ),
  );
}

/// AppTextStyles のテスト画面
class AppTextStylesTestPage extends StatelessWidget {
  const AppTextStylesTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            // ==================================================
            // 1. 画面タイトル・見出し
            // ==================================================

            Text(
              '1. 画面タイトル・見出し',
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 16),

            Text(
              'ホーム',
              style: AppTextStyles.pageTitle,
            ),

            const SizedBox(height: 8),

            Text(
              'スマホの使い方を学ぼう',
              style: AppTextStyles.headingLarge,
            ),

            const SizedBox(height: 8),

            Text(
              '人気の使い方',
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 8),

            Text(
              '写真を送る方法',
              style: AppTextStyles.headingSmall,
            ),

            const SizedBox(height: 8),

            Text(
              '操作するときのポイント',
              style: AppTextStyles.headingSub,
            ),

            const SizedBox(height: 24),

            // ==================================================
            // 2. 本文・説明
            // ==================================================

            Text(
              '2. 本文・説明',
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 16),

            Text(
              '写真を送りたいときは、次の手順で操作します。',
              style: AppTextStyles.body,
            ),

            const SizedBox(height: 12),

            Text(
              '① 写真アプリを開きます。',
              style: AppTextStyles.bodyBold,
            ),

            const SizedBox(height: 12),

            Text(
              '大切なポイント：送信する写真を選んでから、送信ボタンを押します。',
              style: AppTextStyles.bodySmallBold,
            ),

            const SizedBox(height: 12),

            Text(
              '※スマートフォンによって画面が異なる場合があります。',
              style: AppTextStyles.bodySmall,
            ),

            const SizedBox(height: 24),

            // ==================================================
            // 3. ボタン
            // ==================================================

            Text(
              '3. ボタン',
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 16),

            // メインカラーのボタン
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(
                  '学習を始める',
                  style: AppTextStyles.buttonLarge,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 通常サイズのボタン
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(
                  '次へ進む',
                  style: AppTextStyles.button,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 黄色など明るい背景のボタン
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD966),
                ),
                child: Text(
                  '詳しく見る',
                  style: AppTextStyles.buttonOnLight,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 無効状態の文字
            Text(
              '現在この操作は利用できません',
              style: AppTextStyles.disabled,
            ),

            const SizedBox(height: 24),

            // ==================================================
            // 4. 入力欄
            // ==================================================

            Text(
              '4. 入力欄',
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 16),

            Text(
              '質問したいこと',
              style: AppTextStyles.inputLabel,
            ),

            const SizedBox(height: 8),

            TextField(
              style: AppTextStyles.input,
              decoration: InputDecoration(
                hintText: 'わからないことを入力してください',
                hintStyle: AppTextStyles.hint,
                border: const OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              '例：写真を家族に送りたいです。',
              style: AppTextStyles.inputHelper,
            ),

            const SizedBox(height: 24),

            // ==================================================
            // 5. リンク・補足情報
            // ==================================================

            Text(
              '5. リンク・補足情報',
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 16),

            Text(
              '詳しい操作方法はこちら',
              style: AppTextStyles.link,
            ),

            const SizedBox(height: 12),

            Text(
              '2027年1月1日 更新',
              style: AppTextStyles.caption,
            ),

            const SizedBox(height: 24),

            // ==================================================
            // 6. 状態表示
            // ==================================================

            Text(
              '6. 状態表示',
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 16),

            // 成功
            Text(
              '投稿が完了しました！',
              style: AppTextStyles.success,
            ),

            const SizedBox(height: 12),

            // エラー
            Text(
              'メールアドレスを入力してください。',
              style: AppTextStyles.error,
            ),

            const SizedBox(height: 12),

            // 警告
            Text(
              '入力内容を確認してください。',
              style: AppTextStyles.warning,
            ),

            const SizedBox(height: 24),

            // ==================================================
            // 7. 実際の画面イメージ
            // ==================================================

            Text(
              '7. 画面イメージ',
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 16),

            Text(
              'スマホの使い方を学ぼう',
              style: AppTextStyles.headingLarge,
            ),

            const SizedBox(height: 8),

            Text(
              '知りたいことを選んで、操作方法を確認しましょう。',
              style: AppTextStyles.body,
            ),

            const SizedBox(height: 16),

            Text(
              '写真を送る方法',
              style: AppTextStyles.headingSmall,
            ),

            const SizedBox(height: 8),

            Text(
              '写真を選んで、家族や友人に送る方法を紹介します。',
              style: AppTextStyles.body,
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(
                  '操作方法を見る',
                  style: AppTextStyles.buttonLarge,
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
