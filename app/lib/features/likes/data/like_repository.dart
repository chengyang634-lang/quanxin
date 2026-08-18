import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/access_token_store.dart';
import '../model/like_result.dart';

class LikeRepository {
  LikeRepository({
    required ApiClient apiClient,
    required AccessTokenStore accessTokenStore,
  })  : _apiClient = apiClient,
        _accessTokenStore = accessTokenStore;

  final ApiClient _apiClient;
  final AccessTokenStore _accessTokenStore;

  Future<LikeResult> getLikeStatus(
    String postId,
  ) async {
    final accessToken =
        _requireAccessToken();

    final response =
        await _apiClient.getJson(
      '/api/likes/post/$postId',
      accessToken: accessToken,
    );

    return LikeResult.fromJson(
      response,
    );
  }

  Future<LikeResult> likePost(
    String postId,
  ) async {
    final accessToken =
        _requireAccessToken();

    final response =
        await _apiClient.postJson(
      '/api/likes/post/$postId',
      accessToken: accessToken,
      body: const {},
    );

    return LikeResult.fromJson(
      response,
    );
  }

  Future<LikeResult> unlikePost(
    String postId,
  ) async {
    final accessToken =
        _requireAccessToken();

    final response =
        await _apiClient.deleteJson(
      '/api/likes/post/$postId',
      accessToken: accessToken,
    );

    return LikeResult.fromJson(
      response,
    );
  }

  String _requireAccessToken() {
    final accessToken =
        _accessTokenStore.read();

    if (accessToken == null ||
        accessToken.isEmpty) {
      throw const ApiException(
        '当前未登录',
      );
    }

    return accessToken;
  }
}