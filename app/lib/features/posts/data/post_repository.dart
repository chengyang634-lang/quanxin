import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/access_token_store.dart';
import '../model/post.dart';

class PostRepository {
  PostRepository({
    required ApiClient apiClient,
    required AccessTokenStore accessTokenStore,
  })  : _apiClient = apiClient,
        _accessTokenStore = accessTokenStore;

  final ApiClient _apiClient;
  final AccessTokenStore _accessTokenStore;

  Future<List<Post>> getPosts() async {
    final response = await _apiClient.getJson(
      '/api/posts',
    );

    final postsData = response['posts'];

    if (postsData is! List) {
      throw const FormatException(
        '帖子列表格式无效',
      );
    }

    return postsData
        .map(
          (item) => Post.fromJson(
            Map<String, dynamic>.from(
              item as Map,
            ),
          ),
        )
        .toList(growable: false);
  }

  Future<Post> getPostById(
    String postId,
  ) async {
    final response = await _apiClient.getJson(
      '/api/posts/$postId',
    );

    final postData = response['post'];

    if (postData is! Map) {
      throw const FormatException(
        '帖子资料格式无效',
      );
    }

    return Post.fromJson(
      Map<String, dynamic>.from(postData),
    );
  }

  Future<Post> createPost({
    required String title,
    required String content,
  }) async {
    final accessToken = _requireAccessToken();

    final response = await _apiClient.postJson(
      '/api/posts',
      accessToken: accessToken,
      body: {
        'title': title,
        'content': content,
      },
    );

    final postData = response['post'];

    if (postData is! Map) {
      throw const FormatException(
        '帖子资料格式无效',
      );
    }

    return Post.fromJson(
      Map<String, dynamic>.from(postData),
    );
  }

  Future<Post> updatePost({
    required String postId,
    required String title,
    required String content,
  }) async {
    final accessToken = _requireAccessToken();

    final response = await _apiClient.patchJson(
      '/api/posts/$postId',
      accessToken: accessToken,
      body: {
        'title': title,
        'content': content,
      },
    );

    final postData = response['post'];

    if (postData is! Map) {
      throw const FormatException(
        '帖子资料格式无效',
      );
    }

    return Post.fromJson(
      Map<String, dynamic>.from(postData),
    );
  }

  Future<void> deletePost(
    String postId,
  ) async {
    final accessToken = _requireAccessToken();

    await _apiClient.deleteJson(
      '/api/posts/$postId',
      accessToken: accessToken,
    );
  }

  String _requireAccessToken() {
    final accessToken = _accessTokenStore.read();

    if (accessToken == null) {
      throw const ApiException(
        '当前未登录',
      );
    }

    return accessToken;
  }
}