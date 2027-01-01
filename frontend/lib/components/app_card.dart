import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/app_textStyles.dart';

/// イベント・記事・投稿一覧などで使う横長カード部品
class AppInfoCard extends StatelessWidget {
  const AppInfoCard({
    super.key,
    required this.title,
    this.subtitle,
    this.image,
    this.placeholderIcon = Icons.article_outlined,
    this.onTap,
  });

  /// カードの見出し（イベント名・記事タイトルなど）
  final String title;

  /// 補足テキスト（日時・場所・要約など）
  final String? subtitle;

  /// 左側に表示する画像（未指定の場合はアイコン枠を表示）
  final ImageProvider? image;

  /// 画像がないときに表示するアイコン
  final IconData placeholderIcon;

  /// タップ時の処理
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(
        color: AppColors.borderSubtle,
        width: 1.5,
      ),
    );

    return Semantics(
      button: onTap != null,
      label: subtitle != null ? '$title、$subtitle' : title,
      child: Material(
        color: AppColors.surface,
        shape: shape,
        elevation: 1,
        shadowColor: Colors.black12,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: AppColors.primarySurface,
          splashColor: AppColors.primarySurface,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // 左側：サムネイル画像 または アイコン枠
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 68,
                    height: 68,
                    color: AppColors.primarySurface,
                    child: image != null
                        ? Image(image: image!, fit: BoxFit.cover)
                        : Icon(
                            placeholderIcon,
                            size: 32,
                            color: AppColors.primary,
                          ),
                  ),
                ),
                const SizedBox(width: 16),

                // 中央：タイトルと説明文
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.headingSub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: AppTextStyles.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),

                // 右側：遷移を示す矢印アイコン
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right,
                    size: 28,
                    color: AppColors.primary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}