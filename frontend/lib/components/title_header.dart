import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/app_textStyles.dart';

/// でんサポ共通ヘッダー
/// 基本は中央に「でんサポ」を表示。
/// 下層画面では [title] の変更や [showBackButton] の表示が可能。
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    this.title = 'でんサポ',
    this.showBackButton = false,
    this.onBackPressed,
    this.actions,
  });

  /// ヘッダー中央に表示するタイトル
  final String title;

  /// 左上に戻るボタンを表示するかどうか
  final bool showBackButton;

  /// 戻るボタン押下時のカスタム処理（未指定時は Navigator.maybePop）
  final VoidCallback? onBackPressed;

  /// 右上に配置するアクションボタン（必要な画面のみ指定）
  final List<Widget>? actions;

  /// ヘッダーの高さ（高齢者でも見やすく押しやすい 64px）
  static const double headerHeight = 64.0;

  @override
  Size get preferredSize => const Size.fromHeight(headerHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: headerHeight,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textOnDark,
      centerTitle: true,
      elevation: 2,
      shadowColor: Colors.black26,
      automaticallyImplyLeading: false,
      leadingWidth: showBackButton ? 112 : null,
      leading: showBackButton
          ? Semantics(
              button: true,
              label: '前の画面にもどる',
              child: TextButton.icon(
                onPressed:
                    onBackPressed ?? () => Navigator.of(context).maybePop(),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textOnDark,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                icon: const Icon(Icons.arrow_back, size: 24),
                label: Text(
                  'もどる',
                  style: AppTextStyles.button.copyWith(fontSize: 16),
                ),
              ),
            )
          : null,
      title: Semantics(
        header: true,
        child: Text(
          title,
          style: AppTextStyles.headingLarge.copyWith(
            color: AppColors.textOnDark,
            letterSpacing: 1.2,
          ),
        ),
      ),
      actions: actions,
    );
  }
}