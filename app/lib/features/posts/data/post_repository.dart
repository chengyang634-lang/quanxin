import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/access_token_store.dart';
import '../model/post.dart';
import '../model/post_page_result.dart';

class PostRepository {
  PostRepository({
    required ApiClient apiClient,
    required AccessTokenStore accessTokenStore,
  })  : _apiClient = apiClient,
        _accessTokenStore =
            accessTokenStore;

  final ApiClient _apiClient;
  final AccessTokenStore
      _accessTokenStore;

  Future<PostPageResult> getPosts({
    int limit = 20,
    String? cursor,
  }) async {
    final queryParameters =
        <String, String>{
      'limit': '$limit',

      if (cursor != null)
        'cursor': cursor,
    };

    final query = Uri(
      queryParameters:
          queryParameters,
    ).query;

    final response =
        await _apiClient.getJson(
      '/api/posts?$query',
    );

    final postsData =
        response['posts'];

    final hasMore =
        response['hasMore'];

    final nextCursor =
        response['nextCursor'];

    if (postsData is! List ||
        hasMore is! bool ||
        (nextCursor != null &&
            nextCursor is! String)) {
      throw const ApiException(
        '服务器返回的帖子分页资料无效',
      );
    }

    final posts = postsData
        .map(
          (item) =>
              Post.fromJson(
            Map<String, dynamic>.from(
              item as Map,
            ),
          ),
        )
        .toList(
          growable: false,
        );

    return PostPageResult(
      posts: posts,
      hasMore: hasMore,
      nextCursor:
          nextCursor as String?,
    );
  }

  Future<Post> getPostById(
    String postId,
  ) async {
    final response =
        await _apiClient.getJson(
      '/api/posts/$postId',
    );

    final postData =
        response['post'];

    if (postData is! Map) {
      throw const ApiException(
        '服务器返回的帖子资料无效',
      );
    }

    return Post.fromJson(
      Map<String, dynamic>.from(
        postData,
      ),
    );
  }

  Future<Post> createPost({
    required String title,
    required String content,
  }) async {
    final accessToken =
        _requireAccessToken();

    final response =
        await _apiClient.postJson(
      '/api/posts',
      accessToken: accessToken,
      body: {
        'title': title,
        'content': content,
      },
    );

    final postData =
        response['post'];

    if (postData is! Map) {
      throw const ApiException(
        '服务器返回的帖子资料无效',
      );
    }

    return Post.fromJson(
      Map<String, dynamic>.from(
        postData,
      ),
    );
  }

  Future<Post> updatePost({
    required String postId,
    required String title,
    required String content,
  }) async {
    final accessToken =
        _requireAccessToken();

    final response =
        await _apiClient.patchJson(
      '/api/posts/$postId',
      accessToken: accessToken,
      body: {
        'title': title,
        'content': content,
      },
    );

    final postData =
        response['post'];

    if (postData is! Map) {
      throw const ApiException(
        '服务器返回的帖子资料无效',
      );
    }

    return Post.fromJson(
      Map<String, dynamic>.from(
        postData,
      ),
    );
  }

  Future<void> deletePost(
    String postId,
  ) async {
    final accessToken =
        _requireAccessToken();

    await _apiClient.deleteJson(
      '/api/posts/$postId',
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