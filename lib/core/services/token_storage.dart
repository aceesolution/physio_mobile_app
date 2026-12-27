import 'package:flutter_secure_storage/flutter_secure_storage.dart';

typedef StoredSession = ({
  String accessToken,
  String? refreshToken,
  DateTime? expiresAt,
});

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static final TokenStorage instance = TokenStorage();

  static const _accessTokenKey = 'auth_access_token';
  static const _refreshTokenKey = 'auth_refresh_token';
  static const _expiresAtKey = 'auth_access_expires_at';

  final FlutterSecureStorage _storage;

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    int? accessExpiresInSeconds,
  }) async {
    try {
      await _storage.write(key: _accessTokenKey, value: accessToken.trim());
      if (refreshToken != null && refreshToken.trim().isNotEmpty) {
        await _storage.write(key: _refreshTokenKey, value: refreshToken.trim());
      } else {
        await _storage.delete(key: _refreshTokenKey);
      }
      if (accessExpiresInSeconds != null && accessExpiresInSeconds > 0) {
        final expiresAt = DateTime.now()
            .add(Duration(seconds: accessExpiresInSeconds))
            .toIso8601String();
        await _storage.write(key: _expiresAtKey, value: expiresAt);
      } else {
        await _storage.delete(key: _expiresAtKey);
      }
    } catch (_) {}
  }

  Future<StoredSession?> readSession() async {
    try {
      final accessToken = (await _storage.read(key: _accessTokenKey))?.trim();
      if (accessToken == null || accessToken.isEmpty) return null;

      final refreshToken = (await _storage.read(key: _refreshTokenKey))?.trim();
      final expiresRaw = await _storage.read(key: _expiresAtKey);
      final expiresAt = expiresRaw != null
          ? DateTime.tryParse(expiresRaw)
          : null;

      return (
        accessToken: accessToken,
        refreshToken: refreshToken != null && refreshToken.isNotEmpty
            ? refreshToken
            : null,
        expiresAt: expiresAt,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clearTokens() async {
    try {
      await _storage.delete(key: _accessTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _expiresAtKey);
    } catch (_) {}
  }
}
