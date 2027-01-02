import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/app_textStyles.dart';

/// 共通ボタンの種類
enum AppButtonVariant {
  /// 最重要アクション（青背景・白文字）
  primary,

  /// 補助アクション（白背景・青枠・青文字）
  secondary,

  /// 控えめなアクション（白背景・グレー枠・黒文字）
  neutral,

  /// 削除・解除などの危険なアクション（赤背景・白文字）
  danger,
}

/// でんサポ 共通ボタン
///
/// 特徴:
/// - 高齢者でも押しやすい高さ（通常56px / 大64px）を確保
/// - アイコンのみのボタンを防ぐため [label] を必須化
/// - キーボード操作時にフォーカス枠（AppColors.focusRing）を明確に表示
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLarge = false,
    this.isFullWidth = true,
  });

  /// ボタンに表示するテキスト（必須）
  final String label;

  /// 押下時の処理（null の場合は無効状態）
  final VoidCallback? onPressed;

  /// ボタンの種類（デフォルト: primary）
  final AppButtonVariant variant;

  /// テキストの左側に表示するアイコン（任意）
  final IconData? icon;

  /// 大きめサイズにするかどうか（true: 高さ64px / false: 高さ56px）
  final bool isLarge;

  /// 横幅いっぱいに広げるかどうか（デフォルト: true）
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null;
    final double height = isLarge ? 64.0 : 56.0;
    final TextStyle baseTextStyle =
        isLarge ? AppTextStyles.buttonLarge : AppTextStyles.button;

    final Color foregroundColor = _resolveForegroundColor(isDisabled);
    final WidgetStateProperty<Color?> backgroundColor =
        _resolveBackgroundColor();
    final WidgetStateProperty<BorderSide?> side = _resolveBorderSide();

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: isLarge ? 24 : 22, color: foregroundColor),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: baseTextStyle.copyWith(color: foregroundColor),
          ),
        ),
      ],
    );

    final ButtonStyle style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(isFullWidth ? double.infinity : 48.0, height),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      backgroundColor: backgroundColor,
      foregroundColor: WidgetStatePropertyAll(foregroundColor),
      elevation: const WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      side: side,
    );

    return Semantics(
      button: true,
      enabled: !isDisabled,
      label: label,
      child: ElevatedButton(
        onPressed: onPressed,
        style: style,
        child: content,
      ),
    );
  }

  /// 文字・アイコンの色
  Color _resolveForegroundColor(bool isDisabled) {
    if (isDisabled) return AppColors.disabledText;

    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.danger:
        return AppColors.textOnDark;
      case AppButtonVariant.secondary:
        return AppColors.primary;
      case AppButtonVariant.neutral:
        return AppColors.textPrimary;
    }
  }

  /// 背景色（通常・ホバー/押下・無効）
  WidgetStateProperty<Color?> _resolveBackgroundColor() {
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return AppColors.disabledBg;
      }

      final bool isPressedOrHovered = states.contains(WidgetState.pressed) ||
          states.contains(WidgetState.hovered);

      switch (variant) {
        case AppButtonVariant.primary:
          return isPressedOrHovered
              ? AppColors.primaryHover
              : AppColors.primary;
        case AppButtonVariant.secondary:
          return isPressedOrHovered
              ? AppColors.primarySurface
              : AppColors.surface;
        case AppButtonVariant.neutral:
          return isPressedOrHovered
              ? AppColors.surfaceSubtle
              : AppColors.surface;
        case AppButtonVariant.danger:
          return isPressedOrHovered ? AppColors.errorHover : AppColors.error;
      }
    });
  }

  /// 枠線（フォーカス時は AppColors.focusRing で3px強調）
  WidgetStateProperty<BorderSide?> _resolveBorderSide() {
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return const BorderSide(color: AppColors.focusRing, width: 3.0);
      }
      if (states.contains(WidgetState.disabled)) {
        return const BorderSide(color: AppColors.borderSubtle, width: 1.5);
      }

      switch (variant) {
        case AppButtonVariant.primary:
        case AppButtonVariant.danger:
          return BorderSide.none;
        case AppButtonVariant.secondary:
          return const BorderSide(color: AppColors.primary, width: 2.0);
        case AppButtonVariant.neutral:
          return const BorderSide(color: AppColors.border, width: 1.5);
      }
    });
  }

  
}