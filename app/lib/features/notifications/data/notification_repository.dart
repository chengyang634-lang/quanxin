import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/access_token_store.dart';
import '../model/app_notification.dart';

class NotificationRepository {
  NotificationRepository({
    required ApiClient apiClient,
    required AccessTokenStore accessTokenStore,
  })  : _apiClient = apiClient,
        _accessTokenStore =
            accessTokenStore;

  final ApiClient _apiClient;

  final AccessTokenStore
      _accessTokenStore;

  Future<List<AppNotification>>
      getNotifications() async {
    final accessToken =
        _requireAccessToken();

    final response =
        await _apiClient.getJson(
      '/api/notifications',
      accessToken: accessToken,
    );

    final notificationsData =
        response['notifications'];

    if (notificationsData is! List) {
      throw const FormatException(
        '通知列表格式无效',
      );
    }

    return notificationsData
        .map(
          (item) =>
              AppNotification.fromJson(
            Map<String, dynamic>.from(
              item as Map,
            ),
          ),
        )
        .toList(growable: false);
  }

  Future<int> getUnreadCount() async {
    final accessToken =
        _requireAccessToken();

    final response =
        await _apiClient.getJson(
      '/api/notifications/unread-count',
      accessToken: accessToken,
    );

    final unreadCount =
        response['unreadCount'];

    if (unreadCount is! int) {
      throw const FormatException(
        '未读通知数量格式无效',
      );
    }

    return unreadCount;
  }

  Future<void> markRead(
    String notificationId,
  ) async {
    final accessToken =
        _requireAccessToken();

    await _apiClient.patchJson(
      '/api/notifications/$notificationId/read',
      accessToken: accessToken,
      body: const {},
    );
  }

  Future<void> markAllRead() async {
    final accessToken =
        _requireAccessToken();

    await _apiClient.patchJson(
      '/api/notifications/read-all',
      accessToken: accessToken,
      body: const {},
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