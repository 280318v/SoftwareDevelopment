// Start: 投稿作成の入力画面（大峯 小春）
import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../components/ai_draft_section.dart';
import '../../components/app_button.dart';
import '../../components/title_header.dart';
import '../../design/app_colors.dart';
import '../../design/app_textStyles.dart';
import '../../models/ai_draft.dart';
import '../../models/post_category.dart';
import '../../models/post_draft.dart';
import '../../overlays/common/confirm.dart';
import '../../services/post_service.dart';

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

// PostCreatePage: 投稿の内容を入力し、投稿する画面。AIに文章を作ってもらうこともできる。
class PostCreatePage extends StatefulWidget {
  const PostCreatePage({super.key, this.service});

  // APIとの通信。テストのときだけ差し替える。
  final PostService? service;

  @override
  State<PostCreatePage> createState() => _PostCreatePageState();
}

class _PostCreatePageState extends State<PostCreatePage> {
  // DBの posts.title の上限に合わせる
  static const int _maxTitleLength = 200;
  static const double _maxContentWidth = 600;
  static const double _minSidePadding = 24;
  // 画面外の入力欄も残しておく範囲。入力チェックの対象から外れないように広くとる。
  static const double _keepAliveExtent = 100000;

  late final PostService _service = widget.service ?? PostService();

  final _formKey = GlobalKey<FormState>();
  final _memoController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<TextEditingController> _stepControllers = [
    TextEditingController(),
  ];

  List<PostCategory>? _categories; // 読み込み中と失敗したときはnull
  String? _categoryError;
  int? _categoryId;
  bool _isSubmitting = false;

  AiDraft? _aiDraft;
  String? _aiError;
  bool _isGenerating = false;

  // 前回送った内容とその再送識別ID。同じ内容の送り直しで二重登録を防ぐ。
  String? _lastPayload;
  String? _lastRequestId;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _memoController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    for (final controller in _stepControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCategories() async {
    if (_categoryError != null) setState(() => _categoryError = null);
    try {
      final categories = await _service.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        if (categories.isEmpty) _categoryError = 'カテゴリがまだ登録されていません。';
      });
    } on PostServiceException catch (error) {
      if (mounted) setState(() => _categoryError = error.message);
    }
  }

  // メモをAIに送り、作られた文章を表示する
  Future<void> _generateDraft() async {
    final memo = _memoController.text.trim();
    if (memo.isEmpty) {
      setState(() => _aiError = 'メモを入力してください');
      return;
    }
    setState(() {
      _isGenerating = true;
      _aiError = null;
    });
    try {
      final draft = await _service.generateDraft(memo);
      if (mounted) setState(() => _aiDraft = draft);
    } on PostServiceException catch (error) {
      if (mounted) setState(() => _aiError = error.message);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  // AIの文章を入力欄に入れる。書きかけの内容があれば、先に確認する。
  void _confirmApplyDraft() {
    final hasInput = [
      _titleController,
      _descriptionController,
      ..._stepControllers,
    ].any((controller) => controller.text.trim().isNotEmpty);
    if (!hasInput) {
      _applyDraft();
      return;
    }
    showDialog<void>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: '入力欄の書きかえ',
        message: '今入力しているタイトル・説明・手順が、AIの文章に変わります。よろしいですか？',
        onConfirm: _applyDraft,
      ),
    );
  }

  void _applyDraft() {
    final draft = _aiDraft;
    if (draft == null) return;
    setState(() {
      _titleController.text = draft.title;
      _descriptionController.text = draft.description;
      _replaceSteps(draft.steps);
    });
    _showMessage('入力欄に入れました。内容を確かめてください。');
  }

  // 手順の入力欄をすべて入れ替える。setStateの中で呼ぶ。
  void _replaceSteps(List<String> steps) {
    final oldControllers = [..._stepControllers];
    _stepControllers
      ..clear()
      ..addAll([for (final step in steps) TextEditingController(text: step)]);
    // 入力欄が画面から消えた後に破棄する
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final controller in oldControllers) {
        controller.dispose();
      }
    });
  }

  // 投稿が終わったら、次の投稿を書けるように空に戻す
  void _clearForm() {
    _formKey.currentState!.reset();
    setState(() {
      _memoController.clear();
      _titleController.clear();
      _descriptionController.clear();
      _replaceSteps(['']);
      _categoryId = null;
      _aiDraft = null;
      _aiError = null;
      _lastPayload = null;
      _lastRequestId = null;
    });
  }

  void _addStep() {
    setState(() => _stepControllers.add(TextEditingController()));
  }

  void _moveStep(int oldIndex, int newIndex) {
    setState(() {
      _stepControllers.insert(newIndex, _stepControllers.removeAt(oldIndex));
    });
  }

  void _removeStep(TextEditingController controller) {
    setState(() => _stepControllers.remove(controller));
    // 入力欄が画面から消えた後に破棄する
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  }

  double _topOf(BuildContext context) =>
      (context.findRenderObject()! as RenderBox).localToGlobal(Offset.zero).dy;

  Future<void> _submit() async {
    // 入力ミスがあれば、その入力欄まで画面を動かす
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      // 手順を並び替えると順番が変わるため、画面で一番上にあるものを選ぶ
      final topError = errors.reduce(
        (a, b) => _topOf(a.context) <= _topOf(b.context) ? a : b,
      );
      await Scrollable.ensureVisible(
        topError.context,
        alignment: 0.2,
        duration: const Duration(milliseconds: 300),
      );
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

    final payload = jsonEncode(draft.toJson());
    if (payload != _lastPayload || _lastRequestId == null) {
      _lastPayload = payload;
      _lastRequestId = PostService.createRequestId();
    }

    // 保存中はボタンを押せなくして、二重投稿を防ぐ
    setState(() => _isSubmitting = true);
    try {
      await _service.createPost(draft, requestId: _lastRequestId!);
      if (!mounted) return;
      _clearForm();
      // TODO: 自分の投稿一覧（my_posts.dart）ができたら、そこへ移動する
      _showMessage('投稿しました。');
    } on PostServiceException catch (error) {
      if (mounted) {
        _showMessage('投稿できませんでした。${error.message}', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    // 前のお知らせが残っていたら消し、新しいものをすぐ出す
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 広い画面では、左右の余白を増やして中央に寄せる
            final side = max(
              _minSidePadding,
              (constraints.maxWidth - _maxContentWidth) / 2,
            );
            return Form(
              key: _formKey,
              child: CustomScrollView(
                scrollCacheExtent: const ScrollCacheExtent.pixels(
                  _keepAliveExtent,
                ),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(side, 24, side, 0),
                    sliver: SliverToBoxAdapter(child: _buildMainFields()),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    sliver: _buildStepList(),
                  ),
                  SliverPadding(
                    // 下の余白は、お知らせが「投稿する」ボタンに重ならないようにするため
                    padding: EdgeInsets.fromLTRB(side, 0, side, 120),
                    sliver: SliverToBoxAdapter(child: _buildActions()),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // AIの部分から、手順の見出しまで
  Widget _buildMainFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // AI
        AiDraftSection(
          memoController: _memoController,
          memoDecoration: _inputDecoration(hint: '例：カメラで写真を撮る方法。ボタンを押すと撮れる。'),
          draft: _aiDraft,
          errorMessage: _aiError,
          isGenerating: _isGenerating,
          isEnabled: !_isSubmitting,
          onGenerate: _generateDraft,
          onApply: _confirmApplyDraft,
        ),
        const SizedBox(height: 32),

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

        // 手順の見出し
        const Text('手順', style: AppTextStyles.headingSmall),
        if (_stepControllers.length > 1)
          const Text(
            '左の点々を押したまま動かすと、順番を変えられます。',
            style: AppTextStyles.inputHelper,
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  // 手順の追加ボタンと投稿ボタン
  Widget _buildActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: '手順を追加',
          icon: Icons.add,
          variant: AppButtonVariant.secondary,
          onPressed: _isSubmitting ? null : _addStep,
        ),
        const SizedBox(height: 32),
        AppButton(
          label: _isSubmitting ? '投稿中...' : '投稿する',
          isLarge: true,
          onPressed: _isSubmitting ? null : _submit,
        ),
      ],
    );
  }

  // 並び替えできる手順の一覧
  Widget _buildStepList() {
    return SliverReorderableList(
      itemCount: _stepControllers.length,
      onReorderItem: _moveStep,
      itemBuilder: (context, index) => _buildStep(index),
      // 動かしている間は、浮き上がって見えるようにする
      proxyDecorator: (child, index, animation) => Material(
        color: AppColors.primarySurface,
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        child: child,
      ),
    );
  }

  // 手順1つ分の入力欄。手順が2つ以上あるときだけ、並び替えと削除ができる。
  Widget _buildStep(int index) {
    final controller = _stepControllers[index];
    final label = '手順${index + 1}';
    return Padding(
      key: ObjectKey(controller),
      padding: const EdgeInsets.only(bottom: 16),
      child: _buildTextField(
        label: label,
        header: _stepControllers.length > 1
            ? _buildStepHeader(index, label, controller)
            : null,
        hint: 'やることを1つずつ書いてください',
        controller: controller,
        validator: (value) => _validateRequired(value, '手順の内容'),
        minLines: 2,
      ),
    );
  }

  // つかむ部分・手順の番号・削除ボタン
  Widget _buildStepHeader(
    int index,
    String label,
    TextEditingController controller,
  ) {
    return Row(
      children: [
        ReorderableDragStartListener(
          index: index,
          enabled: !_isSubmitting,
          child: Semantics(
            label: '$labelを並び替える',
            child: const MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: SizedBox.square(
                dimension: 48,
                child: Icon(
                  Icons.drag_indicator,
                  size: 28,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
        Expanded(child: Text(label, style: AppTextStyles.inputLabel)),
        TextButton.icon(
          onPressed: _isSubmitting ? null : () => _removeStep(controller),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.error,
            minimumSize: const Size(48, 48),
          ),
          icon: const Icon(Icons.delete_outline, size: 22),
          label: Text(
            '削除',
            semanticsLabel: '$labelを削除',
            style: AppTextStyles.button.copyWith(
              color: _isSubmitting ? AppColors.disabledText : AppColors.error,
            ),
          ),
        ),
      ],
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
          hint: Text(
            _categories == null && _categoryError == null
                ? '読み込み中...'
                : '選んでください',
            style: AppTextStyles.hint,
          ),
          items: [
            for (final category in _categories ?? const <PostCategory>[])
              DropdownMenuItem(value: category.id, child: Text(category.name)),
          ],
          onChanged: _isSubmitting
              ? null
              : (value) => setState(() => _categoryId = value),
          validator: (value) => value == null ? 'カテゴリを選んでください' : null,
        ),
        if (_categoryError != null) ...[
          const SizedBox(height: 8),
          Text(_categoryError!, style: AppTextStyles.error),
          const SizedBox(height: 8),
          AppButton(
            label: 'カテゴリをもう一度読み込む',
            icon: Icons.refresh,
            variant: AppButtonVariant.neutral,
            onPressed: _loadCategories,
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    Key? key,
    required String label,
    Widget? header,
    required String hint,
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
    int minLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header ?? Text(label, style: AppTextStyles.inputLabel),
        SizedBox(height: header == null ? 8 : 0),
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
