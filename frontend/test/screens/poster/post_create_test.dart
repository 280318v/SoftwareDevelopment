import 'dart:async';

import 'package:densapo/models/ai_draft.dart';
import 'package:densapo/models/post_category.dart';
import 'package:densapo/models/post_draft.dart';
import 'package:densapo/screens/poster/post_create.dart';
import 'package:densapo/services/post_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// 通信をしない、テスト用のPostService
class FakePostService extends PostService {
  Future<List<PostCategory>> Function() onCategories = () async => const [
    PostCategory(id: 42, name: 'カメラ'),
  ];
  Future<AiDraft> Function(String memo) onGenerate = (_) async => const AiDraft(
    title: 'AIタイトル',
    description: 'AI説明',
    steps: ['AI手順1', 'AI手順2'],
  );
  Future<int> Function() onCreate = () async => 1;
  final List<String> memos = [];
  final List<PostDraft> posts = [];
  final List<String> requestIds = [];

  @override
  Future<List<PostCategory>> fetchCategories() => onCategories();

  @override
  Future<AiDraft> generateDraft(String memo) {
    memos.add(memo);
    return onGenerate(memo);
  }

  @override
  Future<int> createPost(PostDraft draft, {required String requestId}) {
    posts.add(draft);
    requestIds.add(requestId);
    return onCreate();
  }
}

void main() {
  late FakePostService service;
  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  setUp(() => service = FakePostService());

  void setScreenSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // 上からnumber番目の手順の入力欄
  Finder stepField(int number) => find
      .descendant(
        of: find.byType(SliverReorderableList, skipOffstage: false),
        matching: find.byType(TextFormField, skipOffstage: false),
        skipOffstage: false,
      )
      .at(number - 1);

  Finder dragHandle(int number) =>
      find.byIcon(Icons.drag_indicator, skipOffstage: false).at(number - 1);

  // 標準では、画面全体が1度に見える縦長の大きさで開く
  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(800, 3000),
  }) async {
    setScreenSize(tester, size);
    await tester.pumpWidget(
      MaterialApp(home: PostCreatePage(service: service)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    // 文字入力の直後に起きる自動スクロールが終わるのを待つ
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> selectCategory(WidgetTester tester) async {
    await tapVisible(tester, find.byKey(const Key('post_category')));
    await tester.tap(find.text('カメラ').last);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('post_title')), ' 写真の撮り方 ');
    await tester.enterText(find.byKey(const Key('post_description')), '説明文');
    await tester.enterText(stepField(1), 'カメラを開く');
    await selectCategory(tester);
  }

  Future<void> generate(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('ai_memo')), ' 写真のメモ ');
    await tapVisible(tester, find.text('AIで文章を作る', skipOffstage: false));
  }

  String textIn(WidgetTester tester, Finder field) => tester
      .widget<EditableText>(
        find.descendant(
          of: field,
          matching: find.byType(EditableText, skipOffstage: false),
          skipOffstage: false,
        ),
      )
      .controller
      .text;

  String textOf(WidgetTester tester, String key) =>
      textIn(tester, find.byKey(Key(key)));

  List<String> stepTexts(WidgetTester tester, int count) => [
    for (var number = 1; number <= count; number++)
      textIn(tester, stepField(number)),
  ];

  testWidgets('未入力ならエラーを出し、保存しない', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('投稿する'));
    expect(find.text('タイトルを入力してください'), findsOneWidget);
    expect(find.text('カテゴリを選んでください'), findsOneWidget);
    expect(find.text('説明を入力してください'), findsOneWidget);
    expect(find.text('手順の内容を入力してください'), findsOneWidget);
    expect(service.posts, isEmpty);
  });

  testWidgets('手順を追加・削除して投稿でき、終わると空に戻る', (tester) async {
    await open(tester);
    await fill(tester);
    expect(find.text('削除'), findsNothing);
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
    await tapVisible(tester, find.text('手順を追加'));
    await tester.enterText(stepField(2), 'ボタンを押す');
    await tapVisible(tester, find.text('削除').first);
    await tapVisible(tester, find.text('投稿する'));

    final post = service.posts.single;
    expect(post.title, '写真の撮り方');
    expect(post.description, '説明文');
    expect(post.categoryId, 42);
    expect(post.steps, ['ボタンを押す']);
    expect(find.text('投稿しました。'), findsOneWidget);
    expect(textOf(tester, 'post_title'), '');
    expect(textIn(tester, stepField(1)), '');

    await tapVisible(tester, find.text('投稿する'));
    expect(find.text('カテゴリを選んでください'), findsOneWidget);
    expect(service.posts, hasLength(1));
  });

  testWidgets('保存中は押せず、失敗後の送り直しは同じIDを使う', (tester) async {
    final completer = Completer<int>();
    service.onCreate = () => completer.future;
    await open(tester);
    await fill(tester);
    await tapVisible(tester, find.text('投稿する'));
    await tester.tap(find.text('投稿中...'));
    await tester.pump();
    expect(service.posts, hasLength(1));

    completer.completeError(const PostServiceException('通信失敗'));
    await tester.pumpAndSettle();
    expect(find.text('投稿できませんでした。通信失敗'), findsOneWidget);
    expect(textOf(tester, 'post_title'), ' 写真の撮り方 ');

    service.onCreate = () async => throw const PostServiceException('通信失敗');
    await tapVisible(tester, find.text('投稿する'));
    await tester.enterText(find.byKey(const Key('post_title')), '別のタイトル');
    await tapVisible(tester, find.text('投稿する'));
    expect(service.requestIds[1], service.requestIds[0]);
    expect(service.requestIds[2], isNot(service.requestIds[0]));
  });

  testWidgets('AIの文章を表示し、使うと入力欄に入って投稿できる', (tester) async {
    await open(tester);
    await generate(tester);
    expect(service.memos, ['写真のメモ']);
    expect(find.byKey(const Key('ai_result')), findsOneWidget);
    expect(find.text('AIタイトル'), findsOneWidget);
    expect(find.text('2. AI手順2'), findsOneWidget);
    expect(textOf(tester, 'post_title'), '');

    await tapVisible(tester, find.text('この文章を使う'));
    expect(textOf(tester, 'post_title'), 'AIタイトル');
    expect(textOf(tester, 'post_description'), 'AI説明');
    expect(textIn(tester, stepField(2)), 'AI手順2');
    expect(service.posts, isEmpty);

    await selectCategory(tester);
    await tapVisible(tester, find.text('投稿する'));
    expect(service.posts.single.steps, ['AI手順1', 'AI手順2']);
    expect(find.byKey(const Key('ai_result')), findsNothing);
  });

  testWidgets('書きかけがあれば、置きかえる前に確認する', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const Key('post_title')), '自分の文');
    await generate(tester);
    await tapVisible(tester, find.text('この文章を使う'));
    await tester.tap(find.text('キャンセル'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'post_title'), '自分の文');

    await tapVisible(tester, find.text('この文章を使う'));
    await tester.tap(find.text('実行'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'post_title'), 'AIタイトル');
  });

  testWidgets('メモが空ならAIを呼ばず、AIが失敗したら理由を出す', (tester) async {
    await open(tester);
    await tapVisible(tester, find.text('AIで文章を作る'));
    expect(find.text('メモを入力してください'), findsOneWidget);
    expect(service.memos, isEmpty);

    service.onGenerate = (_) async => throw const PostServiceException('AI失敗');
    await generate(tester);
    expect(find.text('AI失敗'), findsOneWidget);
    expect(textOf(tester, 'ai_memo'), ' 写真のメモ ');
  });

  testWidgets('カテゴリの読み込みに失敗しても、やり直せる', (tester) async {
    final success = service.onCategories;
    service.onCategories = () async => throw const PostServiceException('通信失敗');
    await open(tester);
    expect(find.text('通信失敗'), findsOneWidget);
    service.onCategories = success;
    await tapVisible(tester, find.text('カテゴリをもう一度読み込む'));
    expect(find.text('通信失敗'), findsNothing);
    await selectCategory(tester);
  });

  // 手順を「一・二・三」にする
  Future<void> fillThreeSteps(WidgetTester tester) async {
    await fill(tester);
    await tester.enterText(stepField(1), '一');
    for (final (index, text) in ['二', '三'].indexed) {
      await tapVisible(tester, find.text('手順を追加', skipOffstage: false));
      await tester.enterText(stepField(index + 2), text);
    }
    await tester.pumpAndSettle();
  }

  Future<void> dragStep(WidgetTester tester, int from, double distance) async {
    final gesture = await tester.startGesture(
      tester.getCenter(dragHandle(from)),
    );
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, distance / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('つかんで動かすと手順が並び替わり、その順で投稿される', (tester) async {
    await open(tester);
    await fillThreeSteps(tester);
    final height =
        tester.getTopLeft(dragHandle(2)).dy -
        tester.getTopLeft(dragHandle(1)).dy;

    await dragStep(tester, 1, height * 2.2);
    expect(stepTexts(tester, 3), ['二', '三', '一']);
    await dragStep(tester, 3, -height);
    expect(stepTexts(tester, 3), ['二', '一', '三']);

    // 番号は上から順に付け直される
    final labels = [
      for (final number in [1, 2, 3])
        tester.getTopLeft(find.text('手順$number')).dy,
    ];
    expect(labels, [...labels]..sort());

    await tapVisible(tester, find.text('投稿する'));
    expect(service.posts.single.steps, ['二', '一', '三']);
  });

  testWidgets('画面の端まで動かすと、自動でスクロールする', (tester) async {
    await open(tester, size: const Size(400, 600));
    service.onGenerate = (_) async => AiDraft(
      title: 'a',
      description: 'b',
      steps: [for (var i = 1; i <= 8; i++) '$i'],
    );
    await generate(tester);
    await tapVisible(tester, find.text('この文章を使う', skipOffstage: false));
    await Scrollable.ensureVisible(
      tester.element(dragHandle(1)),
      alignment: 0.3,
    );
    await tester.pumpAndSettle(const Duration(seconds: 5));

    final gesture = await tester.startGesture(tester.getCenter(dragHandle(1)));
    await gesture.moveBy(const Offset(0, 20));
    await tester.pump();
    await gesture.moveTo(const Offset(50, 590));
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(stepTexts(tester, 8), ['2', '3', '4', '5', '6', '7', '8', '1']);
  });

  testWidgets('画面の外にある手順も、入力チェックされる', (tester) async {
    await open(tester, size: const Size(400, 600));
    await tapVisible(tester, find.text('投稿する', skipOffstage: false));
    expect(find.text('手順の内容を入力してください', skipOffstage: false), findsOneWidget);
    // 一番上の入力ミスまで画面が動く
    expect(find.text('タイトルを入力してください'), findsOneWidget);
  });

  testWidgets('幅の狭いスマホでもはみ出さない', (tester) async {
    await open(tester, size: const Size(320, 568));
    await generate(tester);
    await tapVisible(tester, find.text('この文章を使う', skipOffstage: false));
    await tapVisible(tester, find.text('投稿する', skipOffstage: false));
    expect(tester.takeException(), isNull);
  });
}
