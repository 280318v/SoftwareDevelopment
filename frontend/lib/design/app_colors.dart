import 'package:flutter/material.dart';

/// でんサポ 共通カラー定義
///
/// 基準:
/// - JIS X 8341-3:2016 レベルAA（通常文字 4.5:1以上 / 大きい文字・UI部品 3:1以上）
/// - 高齢者の視認性配慮（白内障等によるコントラスト低下・青黄色の判別低下を考慮し、
///   十分な明度差と色だけに頼らない設計を前提とする）
class AppColors {
  AppColors._();

  // ===========================================================================
  // 背景・サーフェス・境界線
  // ===========================================================================

  /// 基本背景色（白）
  static const Color background = Color(0xFFFFFFFF);

  /// 補助背景色（カード背景やセクション区切り用）
  static const Color surfaceSubtle = Color(0xFFF4F6F8);

  /// 境界線・枠線（白背景に対して約4.54:1）
  static const Color border = Color(0xFF767676);

  // ===========================================================================
  // テキスト
  // ===========================================================================

  /// 主要テキスト（白背景に対して約16.6:1）
  static const Color textPrimary = Color(0xFF1F1F1F);

  /// 補助テキスト・補足説明（白背景に対して約7.4:1）
  static const Color textSecondary = Color(0xFF555555);

  /// 濃色背景上のテキスト（白）
  static const Color textOnDark = Color(0xFFFFFFFF);

  // ===========================================================================
  // ブランド・アクション
  // ===========================================================================

  /// メインアクション色（白文字に対して約8.6:1）
  static const Color primary = Color(0xFF1D4F66);

  /// メインアクション ホバー・押下時
  static const Color primaryHover = Color(0xFF143A4B);

  /// 無効状態（Disabled）の背景色
  static const Color disabledBg = Color(0xFFE0E4E8);

  /// 無効状態（Disabled）のテキスト色（背景との識別性を確保）
  static const Color disabledText = Color(0xFF666666);

  // ===========================================================================
  // ステータス（色だけでなく必ずアイコンやテキストと併用すること）
  // ===========================================================================

  /// 成功・完了（白文字に対して約6.5:1）
  static const Color success = Color(0xFF1E6B3A);

  /// 成功バナー背景
  static const Color successBg = Color(0xFFEBF5EE);

  /// エラー・危険操作（白文字に対して約5.9:1）
  static const Color error = Color(0xFFB3261E);

  /// エラー・危険操作 ホバー・押下時
  static const Color errorHover = Color(0xFF8C1D18);

  /// エラーバナー背景
  static const Color errorBg = Color(0xFFFCEEEE);

  /// 注意・警告バナー背景
  static const Color warningBg = Color(0xFFFFF4E5);

  /// 注意・警告テキスト（warningBgに対して約8.9:1）
  static const Color warningText = Color(0xFF663C00);

  // ===========================================================================
  // アクセシビリティ（フォーカス可視化）
  // ===========================================================================

  /// キーボード操作時のフォーカス枠色（視認性の高い青）
  static const Color focusRing = Color(0xFF005FCC);
}