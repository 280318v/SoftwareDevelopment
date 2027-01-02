// Start: 投稿作成画面のAI部分（大峯 小春）
import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/app_textStyles.dart';
import '../models/ai_draft.dart';
import 'app_button.dart';

// AiDraftSection: AIへ送るメモ、生成ボタン、AIが作った文章を表示する部品。
// 通信はせず、ボタンが押されたことを親の画面に伝える。
class AiDraftSection extends StatelessWidget {
  const AiDraftSection({
    super.key,
    required this.memoController,
    required this.memoDecoration,
    required this.draft,
    required this.errorMessage,
    required this.isGenerating,
    required this.isEnabled,
    required this.onGenerate,
    required this.onApply,
  });

  // バックエンドのメモの上限に合わせる
  static const int maxMemoLength = 1000;

  final TextEditingController memoController; // AIへ送るメモ
  final InputDecoration memoDecoration; // メモ欄の見た目
  final AiDraft? draft; // AIが作った文章（まだなければnull）
  final String? errorMessage; // 失敗したときの説明
  final bool isGenerating; // AIの返事を待っているか
  final bool isEnabled; // 操作できるか
  final VoidCallback onGenerate; // 生成ボタンを押したとき
  final VoidCallback onApply; // 文章を入力欄に入れるとき

  @override
  Widget build(BuildContext context) {
    final canOperate = isEnabled && !isGenerating;
    final draft = this.draft;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('AIに手伝ってもらう', style: AppTextStyles.headingSmall),
          const SizedBox(height: 4),
          const Text(
            '伝えたいことをメモに書くと、AIが文章にします。'
            '名前や電話番号などの個人情報は書かないでください。',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 16),
          const Text('AIへのメモ', style: AppTextStyles.inputLabel),
          const SizedBox(height: 8),
          Semantics(
            label: 'AIへのメモ',
            child: TextField(
              key: const Key('ai_memo'),
              controller: memoController,
              enabled: canOperate,
              style: AppTextStyles.input,
              decoration: memoDecoration,
              minLines: 3,
              maxLines: null,
              maxLength: maxMemoLength,
            ),
          ),
          const SizedBox(height: 8),
          AppButton(
            label: isGenerating
                ? 'AIが文章を作っています...'
                : draft == null
                ? 'AIで文章を作る'
                : 'AIでもう一度作る',
            icon: Icons.auto_awesome,
            onPressed: canOperate ? onGenerate : null,
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(errorMessage!, style: AppTextStyles.error),
            ),
          ],
          if (draft != null) ...[
            const SizedBox(height: 20),
            _buildResult(draft, canOperate),
          ],
        ],
      ),
    );
  }

  // AIが作った文章の表示
  Widget _buildResult(AiDraft draft, bool canOperate) {
    return Container(
      key: const Key('ai_result'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('AIが作った文章', style: AppTextStyles.headingSub),
          const SizedBox(height: 12),
          const Text('タイトル', style: AppTextStyles.bodySmallBold),
          Text(draft.title, style: AppTextStyles.body),
          const SizedBox(height: 12),
          const Text('説明', style: AppTextStyles.bodySmallBold),
          Text(draft.description, style: AppTextStyles.body),
          const SizedBox(height: 12),
          const Text('手順', style: AppTextStyles.bodySmallBold),
          for (final (index, step) in draft.steps.indexed)
            Text('${index + 1}. $step', style: AppTextStyles.body),
          const SizedBox(height: 16),
          AppButton(
            label: 'この文章を使う',
            icon: Icons.arrow_downward,
            variant: AppButtonVariant.secondary,
            onPressed: canOperate ? onApply : null,
          ),
          const SizedBox(height: 8),
          const Text(
            '下の入力欄に入ります。まちがいがないか確かめて、自由に直せます。',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}
// End（大峯 小春）
