import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/access_token_store.dart';
import '../model/auth_session.dart';

typedef SessionInvalidatedHandler =
    void Function();

class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required AccessTokenStore
        accessTokenStore,
  })  : _apiClient = apiClient,
        _accessTokenStore =
            accessTokenStore {
    _apiClient.setUnauthorizedHandler(
      _refreshAccessToken,
    );
  }

  final ApiClient _apiClient;

  final AccessTokenStore
      _accessTokenStore;

  Future<String?>? _refreshFuture;

  SessionInvalidatedHandler?
      _sessionInvalidatedHandler;

  void setSessionInvalidatedHandler(
    SessionInvalidatedHandler handler,
  ) {
    _sessionInvalidatedHandler =
        handler;
  }

  Future<AuthUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response =
        await _apiClient.postJson(
      '/api/auth/register',
      body: {
        'username': username,
        'email': email,
        'password': password,
      },
      retryOnUnauthorized: false,
    );

    final userData =
        response['user'];

    if (userData is! Map) {
      throw const FormatException(
        '服务器返回的注册资料无效',
      );
    }

    return AuthUser.fromJson(
      Map<String, dynamic>.from(
        userData,
      ),
    );
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) {
    return _requestSession(
      path: '/api/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );
  }

  Future<AuthSession?> restoreSession()
      async {
    await _accessTokenStore.load();

    final refreshToken =
        _accessTokenStore
            .readRefreshToken();

    if (refreshToken == null ||
        refreshToken.isEmpty) {
      return null;
    }

    try {
      return await _requestSession(
        path: '/api/auth/refresh',
        body: {
          'refreshToken':
              refreshToken,
        },
      );
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _invalidateSession();

        return null;
      }

      rethrow;
    }
  }

  Future<void> logout() async {
    final refreshToken =
        _accessTokenStore
            .readRefreshToken();

    try {
      if (refreshToken != null &&
          refreshToken.isNotEmpty) {
        await _apiClient.postJson(
          '/api/auth/logout',
          body: {
            'refreshToken':
                refreshToken,
          },
          retryOnUnauthorized:
              false,
        );
      }
    } finally {
      await _accessTokenStore.clear();
    }
  }

  Future<String?>
      _refreshAccessToken() {
    final runningRefresh =
        _refreshFuture;

    if (runningRefresh != null) {
      return runningRefresh;
    }

    final future =
        _performRefresh();

    _refreshFuture = future;

    return future.whenComplete(
      () {
        if (identical(
          _refreshFuture,
          future,
        )) {
          _refreshFuture = null;
        }
      },
    );
  }

  Future<String?>
      _performRefresh() async {
    final refreshToken =
        _accessTokenStore
            .readRefreshToken();

    if (refreshToken == null ||
        refreshToken.isEmpty) {
      await _invalidateSession();

      return null;
    }

    try {
      final response =
          await _apiClient.postJson(
        '/api/auth/refresh',
        body: {
          'refreshToken':
              refreshToken,
        },
        retryOnUnauthorized:
            false,
      );

      final accessToken =
          response['accessToken'];

      final newRefreshToken =
          response['refreshToken'];

      if (accessToken is! String ||
          accessToken.isEmpty ||
          newRefreshToken is! String ||
          newRefreshToken.isEmpty) {
        throw const FormatException(
          '服务器返回的 Token 格式无效',
        );
      }

      await _accessTokenStore.write(
        accessToken: accessToken,
        refreshToken:
            newRefreshToken,
      );

      return accessToken;
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _invalidateSession();

        return null;
      }

      rethrow;
    }
  }

  Future<void> _invalidateSession()
      async {
    await _accessTokenStore.clear();

    _sessionInvalidatedHandler
        ?.call();
  }

  Future<AuthSession> _requestSession({
    required String path,
    required Map<String, dynamic> body,
  }) async {
    final response =
        await _apiClient.postJson(
      path,
      body: body,
      retryOnUnauthorized:
          false,
    );

    final accessToken =
        response['accessToken'];

    final refreshToken =
        response['refreshToken'];

    final userData =
        response['user'];

    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty ||
        userData is! Map) {
      throw const FormatException(
        '服务器返回的登录资料无效',
      );
    }

    final session = AuthSession(
      accessToken: accessToken,
      user: AuthUser.fromJson(
        Map<String, dynamic>.from(
          userData,
        ),
      ),
    );

    await _accessTokenStore.write(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return session;
  }
}