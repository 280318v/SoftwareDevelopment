// Start: 認証トークンの保存・読み出し・削除・ヘッダー生成（小笠原 柚季）
import 'package:shared_preferences/shared_preferences.dart';

// AuthService: 認証トークンに関する処理を1か所にまとめた共通サービス。
// ログイン（保存）・各画面（読み出し・ヘッダー付け）・ログアウト（削除）が共通で使う。
// 設計書 7.1 共通仕様／7.3 認証 に準拠。
class AuthService {
  // 保存するときのキー名。設計書のレスポンス名に合わせて統一する。
  static const String _keyToken = 'session_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUserType = 'user_type';
  static const String _keyExpiresAt = 'expires_at';

  // ログイン成功時に、受け取った情報を保存する。
  // login.dart から呼び出す想定。
  static Future<void> saveSession({
    required String sessionToken,
    required int userId,
    required int userType,
    required String expiresAt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, sessionToken);
    await prefs.setInt(_keyUserId, userId);
    await prefs.setInt(_keyUserType, userType);
    await prefs.setString(_keyExpiresAt, expiresAt);
  }

  // 保存されているトークンを読み出す。未ログインなら null を返す。
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  // 保存されている利用者区分（0ゲスト/1学習者/2投稿者/3管理者）を読み出す。
  static Future<int?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserType);
  }

  // ログインしているかどうかを判定する（トークンがあれば true）。
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // 認証が必要なAPIに付ける共通認証ヘッダーを作る。
  // 設計書 7.1：Authorization: Bearer <session_token>
  // トークンが無ければ空のヘッダーを返す。
  static Future<Map<String, String>> authHeader() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return {};
    }
    return {'Authorization': 'Bearer $token'};
  }

  // 保存しているセッション情報をすべて削除する。
  // logout.dart から、ログアウトAPI成功後に呼び出す想定。
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserType);
    await prefs.remove(_keyExpiresAt);
  }
}
// End
