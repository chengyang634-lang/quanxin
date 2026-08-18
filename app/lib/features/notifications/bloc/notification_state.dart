import 'package:equatable/equatable.dart';

import '../model/app_notification.dart';

enum NotificationStatus {
  initial,
  loading,
  success,
  failure,
}

final class NotificationState
    extends Equatable {
  const NotificationState({
    this.status =
        NotificationStatus.initial,
    this.notifications = const [],
    this.unreadCount = 0,
    this.isMarkingAllRead = false,
    this.errorMessage,
  });

  final NotificationStatus status;

  final List<AppNotification>
      notifications;

  final int unreadCount;

  final bool isMarkingAllRead;

  final String? errorMessage;

  NotificationState copyWith({
    NotificationStatus? status,
    List<AppNotification>?
        notifications,
    int? unreadCount,
    bool? isMarkingAllRead,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationState(
      status: status ?? this.status,
      notifications:
          notifications ??
              this.notifications,
      unreadCount:
          unreadCount ??
              this.unreadCount,
      isMarkingAllRead:
          isMarkingAllRead ??
              this.isMarkingAllRead,
      errorMessage: clearError
          ? null
          : errorMessage ??
              this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        notifications,
        unreadCount,
        isMarkingAllRead,
        errorMessage,
      ];
}