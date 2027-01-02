// Start: AIが作った投稿文（大峯 小春）

// AiDraft: AI投稿文生成APIの結果1件分。
class AiDraft {
  final String title; // 生成タイトル
  final String description; // 生成本文
  final List<String> steps; // 生成手順（先頭が手順1）

  const AiDraft({
    required this.title,
    required this.description,
    required this.steps,
  });

  factory AiDraft.fromJson(Map<String, dynamic> json) {
    return AiDraft(
      title: json['title'] as String,
      description: json['description'] as String,
      steps: [
        for (final step in json['steps'] as List<dynamic>)
          (step as Map<String, dynamic>)['instruction'] as String,
      ],
    );
  }
}
// End（大峯 小春）
