import 'dart:async';

import 'package:densapo/models/post_category.dart';
import 'package:densapo/models/post_draft.dart';
import 'package:densapo/screens/poster/post_create.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, {String category = '基本操作'}) async {
    await tester.enterText(find.byKey(const Key('post_title')), ' 写真の撮り方 ');
    await tester.enterText(find.byKey(const Key('post_description')), '説明文');
    await tester.enterText(find.byKey(const Key('post_step_1')), 'カメラを開く');
    await tapVisible(tester, find.byKey(const Key('post_category')));
    await tester.tap(find.text(category).last);
    await tester.pumpAndSettle();
  }

  testWidgets('未入力ならエラーを出し、保存しない', (tester) async {
    var called = false;
    await tester.pumpWidget(
      MaterialApp(home: PostCreatePage(onSubmit: (_) async => called = true)),
    );
    await tapVisible(tester, find.text('投稿する'));

    expect(find.text('タイトルを入力してください'), findsOneWidget);
    expect(find.text('カテゴリを選んでください'), findsOneWidget);
    expect(find.text('説明を入力してください'), findsOneWidget);
    expect(find.text('手順1を入力してください'), findsOneWidget);
    expect(called, isFalse);
  });

  testWidgets('手順を追加・削除しても、残した手順の文字が保たれる', (tester) async {
    PostDraft? result;
    await tester.pumpWidget(
      MaterialApp(home: PostCreatePage(onSubmit: (d) async => result = d)),
    );
    await fill(tester);
    expect(find.text('手順1を削除'), findsNothing);

    await tapVisible(tester, find.text('手順を追加'));
    await tester.enterText(find.byKey(const Key('post_step_2')), 'ボタンを押す');
    await tapVisible(tester, find.text('手順1を削除'));
    await tapVisible(tester, find.text('投稿する'));

    expect(result!.title, '写真の撮り方');
    expect(result!.description, '説明文');
    expect(result!.categoryId, 1);
    expect(result!.steps, ['ボタンを押す']);
    expect(find.text('投稿しました。'), findsOneWidget);
  });

  testWidgets('カテゴリを差し替えられる', (tester) async {
    PostDraft? result;
    await tester.pumpWidget(
      MaterialApp(
        home: PostCreatePage(
          categories: const [PostCategory(id: 42, name: '新しいカテゴリ')],
          onSubmit: (d) async => result = d,
        ),
      ),
    );
    await fill(tester, category: '新しいカテゴリ');
    await tapVisible(tester, find.text('投稿する'));
    expect(result!.categoryId, 42);
  });

  testWidgets('保存中は押せず、失敗しても入力が残る', (tester) async {
    final completer = Completer<void>();
    var count = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: PostCreatePage(
          onSubmit: (_) {
            count++;
            return completer.future;
          },
        ),
      ),
    );
    await fill(tester);
    await tapVisible(tester, find.text('投稿する'));
    await tester.tap(find.text('投稿中...'));
    await tester.pump();
    expect(count, 1);

    completer.completeError(Exception('通信失敗'));
    await tester.pumpAndSettle();
    expect(find.text('投稿できませんでした。もう一度お試しください。'), findsOneWidget);
    expect(find.text('投稿する'), findsOneWidget);
    expect(find.text('説明文'), findsOneWidget);
  });

  testWidgets('保存処理がない間は、準備中と表示する', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PostCreatePage()));
    await fill(tester);
    await tapVisible(tester, find.text('投稿する'));
    expect(find.text('入力内容を確認しました。保存機能は準備中です。'), findsOneWidget);
  });

  testWidgets('幅の狭いスマホでもはみ出さない', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: PostCreatePage()));
    await tapVisible(tester, find.text('手順を追加'));
    await tapVisible(tester, find.text('投稿する'));
    expect(tester.takeException(), isNull);
  });
}
