import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AccessTokenStore {
  AccessTokenStore({
    FlutterSecureStorage? storage,
  }) : _storage =
            storage ??
            const FlutterSecureStorage();

  static const _accessTokenKey =
      'access_token';

  static const _refreshTokenKey =
      'refresh_token';

  final FlutterSecureStorage _storage;

  String? _accessToken;
  String? _refreshToken;

  String? read() {
    return _accessToken;
  }

  String? readRefreshToken() {
    return _refreshToken;
  }

  Future<void> load() async {
    final values =
        await Future.wait<String?>([
      _storage.read(
        key: _accessTokenKey,
      ),
      _storage.read(
        key: _refreshTokenKey,
      ),
    ]);

    _accessToken = values[0];
    _refreshToken = values[1];
  }

  Future<void> write({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait<void>([
      _storage.write(
        key: _accessTokenKey,
        value: accessToken,
      ),
      _storage.write(
        key: _refreshTokenKey,
        value: refreshToken,
      ),
    ]);

    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  Future<void> clear() async {
    await Future.wait<void>([
      _storage.delete(
        key: _accessTokenKey,
      ),
      _storage.delete(
        key: _refreshTokenKey,
      ),
    ]);

    _accessToken = null;
    _refreshToken = null;
  }
}