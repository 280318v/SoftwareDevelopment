// Start: 投稿作成で使うAPIとの通信（大峯 小春）
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../main.dart' show apiBaseUrl;
import '../models/ai_draft.dart';
import '../models/post_category.dart';
import '../models/post_draft.dart';
import 'auth_service.dart';

// PostServiceException: 通信の失敗。messageはそのまま画面に表示できる。
class PostServiceException implements Exception {
  final String message;

  const PostServiceException(this.message);

  @override
  String toString() => message;
}

// PostService: カテゴリ取得・AI投稿文生成・投稿登録のAPIを呼ぶ。
class PostService {
  PostService({http.Client? client}) : _client = client ?? http.Client();

  static const Duration _defaultTimeout = Duration(seconds: 10);
  // AIは文章を作るのに時間がかかるため、長めに待つ
  static const Duration _aiTimeout = Duration(seconds: 60);

  final http.Client _client;

  // 再送識別IDを作る。同じ内容を送り直すときは、同じIDを使う。
  static String createRequestId() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  // GET /api/categories
  Future<List<PostCategory>> fetchCategories() {
    return _send(
      (headers) => _client.get(_uri('/api/categories'), headers: headers),
      (json) => [
        for (final category in json['categories'] as List<dynamic>)
          PostCategory.fromJson(category as Map<String, dynamic>),
      ],
    );
  }

  // POST /api/posts/ai-draft
  Future<AiDraft> generateDraft(String memo) {
    return _post(
      '/api/posts/ai-draft',
      {'request_id': createRequestId(), 'memo': memo},
      AiDraft.fromJson,
      timeout: _aiTimeout,
    );
  }

  // POST /api/posts。登録された投稿IDを返す。
  Future<int> createPost(PostDraft draft, {required String requestId}) {
    return _post('/api/posts', {
      'request_id': requestId,
      ...draft.toJson(),
    }, (json) => json['post_id'] as int);
  }

  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  Future<T> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) parse, {
    Duration timeout = _defaultTimeout,
  }) {
    return _send(
      (headers) => _client.post(
        _uri(path),
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
      parse,
      timeout: timeout,
    );
  }

  // 共通の送信処理。失敗はすべてPostServiceExceptionにそろえる。
  Future<T> _send<T>(
    Future<http.Response> Function(Map<String, String> headers) request,
    T Function(Map<String, dynamic> json) parse, {
    Duration timeout = _defaultTimeout,
  }) async {
    try {
      final headers = await AuthService.authHeader();
      final response = await request(headers).timeout(timeout);
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return parse(json);
      }
      throw PostServiceException(
        json['message'] as String? ?? 'サーバーでエラーが発生しました',
      );
    } on PostServiceException {
      rethrow;
    } on TimeoutException {
      throw const PostServiceException('時間がかかりすぎています。もう一度お試しください。');
    } on http.ClientException {
      throw const PostServiceException('サーバーにつながりませんでした。');
    } catch (_) {
      // 返事の形が想定と違うとき
      throw const PostServiceException('サーバーの返事を読み取れませんでした。');
    }
  }
}
// End（大峯 小春）
