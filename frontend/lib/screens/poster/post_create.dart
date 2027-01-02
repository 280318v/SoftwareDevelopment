// Start: 投稿作成の入力画面（大峯 小春）
import 'package:material_ui/material_ui.dart';

import '../../components/app_button.dart';
import '../../components/title_header.dart';
import '../../design/app_colors.dart';
import '../../design/app_textStyles.dart';
import '../../models/post_category.dart';
import '../../models/post_draft.dart';

// この画面だけを動かして確認するためのmain。実装時に削除する。
void main() {
  runApp(
    const MaterialApp(
      title: 'でんサポ',
      debugShowCheckedModeBanner: false,
      home: PostCreatePage(),
    ),
  );
}

// PostCreatePage: タイトル・カテゴリ・説明・手順を入力する画面。
class PostCreatePage extends StatefulWidget {
  const PostCreatePage({
    super.key,
    this.categories = temporaryPostCategories,
    this.onSubmit,
  });

  // 選べるカテゴリ。今は仮のカテゴリを使う。
  final List<PostCategory> categories;

  // 「投稿する」を押したときの保存処理。失敗したら例外を投げる。
  final Future<void> Function(PostDraft draft)? onSubmit;

  @override
  State<PostCreatePage> createState() => _PostCreatePageState();
}

class _PostCreatePageState extends State<PostCreatePage> {
  // DBの posts.title の上限に合わせる
  static const int _maxTitleLength = 200;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<TextEditingController> _stepControllers = [
    TextEditingController(),
  ];

  int? _categoryId;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (final controller in _stepControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addStep() {
    setState(() => _stepControllers.add(TextEditingController()));
  }

  void _removeStep(TextEditingController controller) {
    setState(() => _stepControllers.remove(controller));
    // 入力欄が画面から消えた後に破棄する
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  }

  Future<void> _submit() async {
    // 入力ミスがあれば、その入力欄まで画面を動かす
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      await Scrollable.ensureVisible(
        errors.first.context,
        alignment: 0.2,
        duration: const Duration(milliseconds: 300),
      );
      return;
    }

    final onSubmit = widget.onSubmit;
    if (onSubmit == null) {
      // TODO: 保存APIができたらつなぐ
      _showMessage('入力内容を確認しました。保存機能は準備中です。');
      return;
    }

    final draft = PostDraft(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      categoryId: _categoryId!,
      steps: [
        for (final controller in _stepControllers) controller.text.trim(),
      ],
    );

    // 保存中はボタンを押せなくして、二重投稿を防ぐ
    setState(() => _isSubmitting = true);
    try {
      await onSubmit(draft);
      if (mounted) _showMessage('投稿しました。');
    } catch (_) {
      if (mounted) {
        _showMessage('投稿できませんでした。もう一度お試しください。', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTextStyles.body.copyWith(color: AppColors.textOnDark),
        ),
        backgroundColor: isError ? AppColors.error : AppColors.primary,
      ),
    );
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$labelを入力してください';
    return null;
  }

  String? _validateTitle(String? value) {
    final error = _validateRequired(value, 'タイトル');
    if (error != null) return error;
    // 絵文字もDBと同じ数え方にするため、runesで数える
    if (value!.trim().runes.length > _maxTitleLength) {
      return 'タイトルは$_maxTitleLength文字以内で入力してください';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppHeader(title: '投稿を作る', showBackButton: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // タイトル
                    _buildTextField(
                      key: const Key('post_title'),
                      label: 'タイトル',
                      hint: '例：写真の撮り方',
                      controller: _titleController,
                      validator: _validateTitle,
                      maxLength: _maxTitleLength,
                    ),
                    const SizedBox(height: 24),

                    // カテゴリ
                    _buildCategoryField(),
                    const SizedBox(height: 24),

                    // 説明
                    _buildTextField(
                      key: const Key('post_description'),
                      label: '説明',
                      hint: '例：スマホのカメラで写真を撮る方法です。',
                      controller: _descriptionController,
                      validator: (value) => _validateRequired(value, '説明'),
                      minLines: 3,
                    ),
                    const SizedBox(height: 32),

                    // 手順
                    const Text('手順', style: AppTextStyles.headingSmall),
                    const SizedBox(height: 12),
                    for (var i = 0; i < _stepControllers.length; i++)
                      _buildStep(i),
                    AppButton(
                      label: '手順を追加',
                      icon: Icons.add,
                      variant: AppButtonVariant.secondary,
                      onPressed: _isSubmitting ? null : _addStep,
                    ),
                    const SizedBox(height: 32),

                    // 投稿
                    AppButton(
                      label: _isSubmitting ? '投稿中...' : '投稿する',
                      isLarge: true,
                      onPressed: _isSubmitting ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 手順1つ分の入力欄。手順が2つ以上あるときだけ削除できる。
  Widget _buildStep(int index) {
    final controller = _stepControllers[index];
    final label = '手順${index + 1}';
    return Padding(
      key: ObjectKey(controller),
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTextField(
            key: Key('post_step_${index + 1}'),
            label: label,
            hint: 'やることを1つずつ書いてください',
            controller: controller,
            validator: (value) => _validateRequired(value, label),
            minLines: 2,
          ),
          if (_stepControllers.length > 1) ...[
            const SizedBox(height: 8),
            AppButton(
              label: '$labelを削除',
              icon: Icons.delete_outline,
              variant: AppButtonVariant.neutral,
              onPressed: _isSubmitting ? null : () => _removeStep(controller),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('カテゴリ', style: AppTextStyles.inputLabel),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          key: const Key('post_category'),
          isExpanded: true,
          style: AppTextStyles.input,
          decoration: _inputDecoration(),
          hint: const Text('選んでください', style: AppTextStyles.hint),
          items: [
            for (final category in widget.categories)
              DropdownMenuItem(value: category.id, child: Text(category.name)),
          ],
          onChanged: _isSubmitting
              ? null
              : (value) => setState(() => _categoryId = value),
          validator: (value) => value == null ? 'カテゴリを選んでください' : null,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required Key key,
    required String label,
    required String hint,
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
    int minLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppTextStyles.inputLabel),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextFormField(
            key: key,
            controller: controller,
            enabled: !_isSubmitting,
            style: AppTextStyles.input,
            decoration: _inputDecoration(hint: hint),
            validator: validator,
            minLines: minLines,
            // 1行の欄以外は、入力に合わせて高さを広げる
            maxLines: minLines == 1 ? 1 : null,
            maxLength: maxLength,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.hint,
      counterStyle: AppTextStyles.inputHelper,
      errorStyle: AppTextStyles.error,
      errorMaxLines: 2,
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.all(16),
      enabledBorder: border(AppColors.border, 1.5),
      disabledBorder: border(AppColors.borderSubtle, 1.5),
      focusedBorder: border(AppColors.focusRing, 3),
      errorBorder: border(AppColors.error, 2),
      focusedErrorBorder: border(AppColors.error, 3),
    );
  }
}
// End（大峯 小春）
