import 'package:material_ui/material_ui.dart';

/// でんサポ 共通カラー定義（青・黒・白ベース）
///
/// 基準:
/// - JIS X 8341-3:2016 レベルAAを目標
/// - 通常文字：コントラスト比 4.5:1以上
/// - 大きな文字・UI部品：コントラスト比 3:1以上
/// - 文字は基本的に黒（textPrimary）と青（primary）で構成する
/// - 色だけで情報や操作状態を伝えない
class AppColors {
  AppColors._();

  // ===========================================================================
  // 背景・サーフェス・境界線
  // ===========================================================================

  /// 基本背景色（ごく薄い水色寄りの白：白いカードが自然に浮かぶ）
  static const Color background = Color(0xFFF5F8FA);

  /// カード・入力欄の背景色（純白）★新規追加
  static const Color surface = Color(0xFFFFFFFF);

  /// 補助背景色（セクション区切り・控えめな枠内）
  static const Color surfaceSubtle = Color(0xFFEBF2F7);

  /// 境界線・枠線（入力欄や区切り線用・視認性確保）
  static const Color border = Color(0xFF767676);

  /// やわらかい境界線（カードの外枠など装飾用）★新規追加
  static const Color borderSubtle = Color(0xFFDCE6EE);

  

  // ===========================================================================
  // テキスト（黒・青ベース）
  // ===========================================================================

  /// 主要テキスト（はっきり見やすい黒）
  static const Color textPrimary = Color(0xFF1A1A1A);

  /// 補助テキスト・説明文（落ち着いた濃いグレー）
  static const Color textSecondary = Color(0xFF4D555E);

  /// 濃色背景上のテキスト（青ボタン・ヘッダー上の白文字）
  static const Color textOnDark = Color(0xFFFFFFFF);

  // ===========================================================================
  // ブランド・アクション（青）
  // ===========================================================================

  /// メインカラー（爽やかで見やすい青：白背景・白文字ともにコントラスト比 約5.7:1）
  static const Color primary = Color(0xFF1565C0);

  /// メインカラーのホバー・押下時（少し濃い青）
  static const Color primaryHover = Color(0xFF0D47A1);

  /// メインカラーの薄い背景（アイコン背景・ハイライト用の淡い水色）
  static const Color primarySurface = Color(0xFFE8F2FC);

  // ===========================================================================
  // 無効状態
  // ===========================================================================

  /// 無効状態の背景
  static const Color disabledBg = Color(0xFFE2E7EC);

  /// 無効状態の文字
  static const Color disabledText = Color(0xFF666E76);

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
  static const Color warningBg = Color(0xFFFFF8E1);

  /// 注意・警告テキスト
  static const Color warningText = Color(0xFF5D4000);

  // ===========================================================================
  // アクセシビリティ
  // ===========================================================================

  /// キーボード操作時のフォーカス枠
  static const Color focusRing = Color(0xFF005FCC);
}