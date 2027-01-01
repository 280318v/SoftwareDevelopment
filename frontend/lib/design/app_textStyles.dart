import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// でんサポ 共通テキストスタイル
/// 基本方針:
/// ・フォント：M PLUS Rounded 1c
/// ・本文：18px
/// ・補足：16px
/// ・見出し：18〜24px
/// ・行間：150〜180%
/// ・高齢者にも読みやすい文字サイズと行間を確保する
/// ・用途ごとにスタイルを使い分ける
///
/// 使用例:
/// Text('ホーム', style: AppTextStyles.pageTitle)
class AppTextStyles {
  AppTextStyles._();

  // ===========================================================================
  // フォント・基本サイズ
  // ===========================================================================

  /// 共通フォント
  static const String fontFamily = 'MPLUSRounded1c';

  /// 画面タイトル
  static const double sizePageTitle = 20;

  /// 見出し
  static const double sizeHeadingLarge = 24;
  static const double sizeHeadingMedium = 22;
  static const double sizeHeadingSmall = 20;
  static const double sizeHeadingSub = 18;

  /// 本文
  static const double sizeBody = 18;
  static const double sizeBodySmall = 16;

  /// ボタン
  static const double sizeButtonLarge = 20;
  static const double sizeButton = 18;

  // ===========================================================================
  // 画面タイトル・見出し
  // ===========================================================================

  /// 画面タイトル（ホーム・検索・マイページなど）
  static const TextStyle pageTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizePageTitle,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  /// 大見出し（ページ内の主要な見出し）
  static const TextStyle headingLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeHeadingLarge,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  /// 中見出し（セクションの見出し）
  static const TextStyle headingMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeHeadingMedium,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  /// 小見出し（カード・項目の見出し）
  static const TextStyle headingSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeHeadingSmall,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  /// 補助見出し（説明内の小見出しなど）
  static const TextStyle headingSub = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeHeadingSub,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  // ===========================================================================
  // 本文・説明
  // ===========================================================================

  /// 通常の本文（基本的にこのスタイルを使用）
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.normal,
    height: 1.7,
    color: AppColors.textPrimary,
  );

  /// 強調する本文
  static const TextStyle bodyBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.bold,
    height: 1.7,
    color: AppColors.textPrimary,
  );

  /// 補足説明（本文より少し控えめな情報）
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBodySmall,
    fontWeight: FontWeight.normal,
    height: 1.7,
    color: AppColors.textSecondary,
  );

  /// 補足説明の強調
  static const TextStyle bodySmallBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBodySmall,
    fontWeight: FontWeight.bold,
    height: 1.7,
    color: AppColors.textPrimary,
  );

  // ===========================================================================
  // ボタン・操作
  // ===========================================================================

  /// 重要な操作・大きなボタン
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeButtonLarge,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textOnDark,
  );

  /// 通常のボタン
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeButton,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textOnDark,
  );

  /// 明るい背景のボタン（白・黄色など）
  static const TextStyle buttonOnLight = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeButton,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  // ===========================================================================
  // 入力欄
  // ===========================================================================

  /// 入力欄に入力する文字
  static const TextStyle input = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.normal,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  /// 入力前に表示するヒント
  static const TextStyle hint = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBodySmall,
    fontWeight: FontWeight.normal,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  /// 入力欄のラベル（名前・メールアドレスなど）
  static const TextStyle inputLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  /// 入力欄の下に表示する説明・入力ルール
  static const TextStyle inputHelper = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBodySmall,
    fontWeight: FontWeight.normal,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // ===========================================================================
  // リンク・補足情報
  // ===========================================================================

  /// リンク（詳しく見る・関連ページなど）
  static const TextStyle link = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
  );

  /// 日付・更新日時など
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBodySmall,
    fontWeight: FontWeight.normal,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // ===========================================================================
  // 状態表示
  // ===========================================================================

  /// 成功・完了メッセージ
  static const TextStyle success = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.success,
  );

  /// エラーメッセージ
  static const TextStyle error = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.error,
  );

  /// 注意・警告メッセージ
  static const TextStyle warning = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.bold,
    height: 1.5,
    color: AppColors.warningText,
  );

  /// 無効状態の文字
  static const TextStyle disabled = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.normal,
    height: 1.5,
    color: AppColors.disabledText,
  );
}