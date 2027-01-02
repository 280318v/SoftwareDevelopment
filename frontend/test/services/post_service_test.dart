import 'dart:convert';

import 'package:densapo/models/post_draft.dart';
import 'package:densapo/services/post_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({'session_token': 'token'}),
  );

  PostService serviceOf(Object? body, int status, [List<http.Request>? sent]) {
    return PostService(
      client: MockClient((request) async {
        sent?.add(request);
        return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
      }),
    );
  }

  test('投稿を設計書の形で、認証ヘッダーを付けて送る', () async {
    final sent = <http.Request>[];
    final postId = await serviceOf({'post_id': 7}, 201, sent).createPost(
      const PostDraft(
        title: '題',
        description: '説明',
        categoryId: 2,
        steps: ['一', '二'],
      ),
      requestId: 'id-1',
    );
    expect(postId, 7);
    expect(sent.single.url.path, '/api/posts');
    expect(sent.single.headers['Authorization'], 'Bearer token');
    expect(jsonDecode(sent.single.body), {
      'request_id': 'id-1',
      'category_id': 2,
      'title': '題',
      'description': '説明',
      'steps': [
        {'step_number': 1, 'instruction': '一'},
        {'step_number': 2, 'instruction': '二'},
      ],
      'media': <Object>[],
      'tag_ids': <Object>[],
    });
  });

  test('AIの返事とカテゴリを読み取る', () async {
    final draft = await serviceOf({
      'title': '題',
      'description': '説明',
      'steps': [
        {'step_number': 1, 'instruction': '一'},
      ],
    }, 200).generateDraft('メモ');
    expect(draft.steps, ['一']);

    final categories = await serviceOf({
      'categories': [
        {'category_id': 3, 'category_name': 'カメラ', 'display_order': 1},
      ],
    }, 200).fetchCategories();
    expect(categories.single.name, 'カメラ');
  });

  test('エラーは画面に出せる文に変える', () async {
    Matcher fails(String message) => throwsA(
      isA<PostServiceException>().having((e) => e.message, 'message', message),
    );
    await expectLater(
      serviceOf({'message': 'AI失敗'}, 502).generateDraft('a'),
      fails('AI失敗'),
    );
    await expectLater(
      serviceOf(['想定外'], 200).fetchCategories(),
      fails('サーバーの返事を読み取れませんでした。'),
    );
    await expectLater(
      PostService(
        client: MockClient((_) async => throw http.ClientException('x')),
      ).fetchCategories(),
      fails('サーバーにつながりませんでした。'),
    );
  });

  test('再送識別IDは毎回違い、64文字以内', () {
    final first = PostService.createRequestId();
    expect(first, isNot(PostService.createRequestId()));
    expect(first.length, lessThanOrEqualTo(64));
  });
}
