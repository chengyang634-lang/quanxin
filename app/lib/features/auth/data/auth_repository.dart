import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/access_token_store.dart';
import '../model/auth_session.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required AccessTokenStore accessTokenStore,
  })  : _apiClient = apiClient,
        _accessTokenStore = accessTokenStore;

  final ApiClient _apiClient;
  final AccessTokenStore _accessTokenStore;

  Future<AuthUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.postJson(
      '/api/auth/register',
      body: {
        'username': username,
        'email': email,
        'password': password,
      },
    );

    final userData = response['user'];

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

  Future<AuthSession?> restoreSession() async {
    await _accessTokenStore.load();

    final refreshToken =
        _accessTokenStore.readRefreshToken();

    if (refreshToken == null ||
        refreshToken.isEmpty) {
      return null;
    }

    try {
      return await _requestSession(
        path: '/api/auth/refresh',
        body: {
          'refreshToken': refreshToken,
        },
      );
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _accessTokenStore.clear();
        return null;
      }

      rethrow;
    }
  }

  Future<void> logout() async {
    final refreshToken =
        _accessTokenStore.readRefreshToken();

    try {
      if (refreshToken != null &&
          refreshToken.isNotEmpty) {
        await _apiClient.postJson(
          '/api/auth/logout',
          body: {
            'refreshToken': refreshToken,
          },
        );
      }
    } finally {
      await _accessTokenStore.clear();
    }
  }

  Future<AuthSession> _requestSession({
    required String path,
    required Map<String, dynamic> body,
  }) async {
    final response =
        await _apiClient.postJson(
      path,
      body: body,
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