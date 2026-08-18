import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/access_token_store.dart';
import '../model/comment.dart';

class CommentRepository {
  CommentRepository({
    required ApiClient apiClient,
    required AccessTokenStore accessTokenStore,
  })  : _apiClient = apiClient,
        _accessTokenStore = accessTokenStore;

  final ApiClient _apiClient;
  final AccessTokenStore _accessTokenStore;

  Future<List<Comment>> getComments(
    String postId,
  ) async {
    final response = await _apiClient.getJson(
      '/api/comments/post/$postId',
    );

    final commentsData =
        response['comments'];

    if (commentsData is! List) {
      throw const FormatException(
        '评论列表格式无效',
      );
    }

    return commentsData
        .map(
          (item) => Comment.fromJson(
            Map<String, dynamic>.from(
              item as Map,
            ),
          ),
        )
        .toList(growable: false);
  }

  Future<Comment> createComment({
    required String postId,
    required String content,
  }) async {
    final accessToken =
        _requireAccessToken();

    final response =
        await _apiClient.postJson(
      '/api/comments/post/$postId',
      accessToken: accessToken,
      body: {
        'content': content,
      },
    );

    final commentData =
        response['comment'];

    if (commentData is! Map) {
      throw const FormatException(
        '评论资料格式无效',
      );
    }

    return Comment.fromJson(
      Map<String, dynamic>.from(
        commentData,
      ),
    );
  }

  Future<void> deleteComment(
    String commentId,
  ) async {
    final accessToken =
        _requireAccessToken();

    await _apiClient.deleteJson(
      '/api/comments/$commentId',
      accessToken: accessToken,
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