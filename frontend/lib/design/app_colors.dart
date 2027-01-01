import 'package:material_ui/material_ui.dart';

/// でんサポ 共通カラー定義
///
/// 基準:
/// - JIS X 8341-3:2016 レベルAAを目標
/// - 通常文字：コントラスト比 4.5:1以上
/// - 大きな文字・UI部品：コントラスト比 3:1以上
/// - 高齢者の視認性に配慮し、明度差を確保する
/// - 色だけで情報や操作状態を伝えない
class AppColors {
  AppColors._();

  // ===========================================================================
  // 背景・サーフェス・境界線
  // ===========================================================================

  /// 基本背景色
  static const Color background = Color(0xFFFFFFFF);

  /// 補助背景色（カード・セクション区切り）
  static const Color surfaceSubtle = Color(0xFFF4F6F8);

  /// 境界線・枠線
  static const Color border = Color(0xFF767676);

  // ===========================================================================
  // テキスト
  // ===========================================================================

  /// 主要テキスト
  static const Color textPrimary = Color(0xFF1F1F1F);

  /// 補助テキスト・説明文
  static const Color textSecondary = Color(0xFF555555);

  /// 濃色背景上のテキスト
  static const Color textOnDark = Color(0xFFFFFFFF);

  // ===========================================================================
  // ブランド・アクション
  // ===========================================================================

  /// メインカラー（ボタン・重要な操作）
  static const Color primary = Color(0xFF1D4F66);

  /// メインカラーのホバー・押下時
  static const Color primaryHover = Color(0xFF143A4B);

  /// メインカラーの薄い背景（アイコン背景・装飾）
  static const Color primarySurface = Color(0xFFEAF1F4);

  // ===========================================================================
  // 無効状態
  // ===========================================================================

  /// 無効状態の背景
  static const Color disabledBg = Color(0xFFE0E4E8);

  /// 無効状態の文字
  static const Color disabledText = Color(0xFF666666);

  // ===========================================================================
  // ステータス
  // ===========================================================================

  /// 成功・完了
  static const Color success = Color(0xFF1E6B3A);

  /// 成功バナー背景
  static const Color successBg = Color(0xFFEBF5EE);

  /// エラー・危険操作
  static const Color error = Color(0xFFB3261E);

  /// エラー・危険操作の押下時
  static const Color errorHover = Color(0xFF8C1D18);

  /// エラーバナー背景
  static const Color errorBg = Color(0xFFFCEEEE);

  /// 注意・警告バナー背景
  static const Color warningBg = Color(0xFFFFF4E5);

  /// 注意・警告テキスト
  static const Color warningText = Color(0xFF663C00);

  // ===========================================================================
  // アクセシビリティ
  // ===========================================================================

  /// キーボード操作時のフォーカス枠
  static const Color focusRing = Color(0xFF005FCC);
}
