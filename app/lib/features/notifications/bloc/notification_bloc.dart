import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/notification_repository.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<
    NotificationEvent,
    NotificationState> {
  NotificationBloc({
    required NotificationRepository
        notificationRepository,
  })  : _notificationRepository =
            notificationRepository,
        super(
          const NotificationState(),
        ) {
    on<NotificationListRequested>(
      _onListRequested,
    );

    on<NotificationUnreadCountRequested>(
      _onUnreadCountRequested,
    );

    on<NotificationReadRequested>(
      _onReadRequested,
    );

    on<NotificationReadAllRequested>(
      _onReadAllRequested,
    );
  }

  final NotificationRepository
      _notificationRepository;

  Future<void> _onListRequested(
    NotificationListRequested event,
    Emitter<NotificationState> emit,
  ) async {
    emit(
      state.copyWith(
        status:
            NotificationStatus.loading,
        clearError: true,
      ),
    );

    try {
      final notifications =
          await _notificationRepository
              .getNotifications();

      final unreadCount =
          notifications
              .where(
                (notification) =>
                    !notification.isRead,
              )
              .length;

      emit(
        NotificationState(
          status:
              NotificationStatus.success,
          notifications:
              notifications,
          unreadCount:
              unreadCount,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status:
              NotificationStatus.failure,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  Future<void> _onUnreadCountRequested(
    NotificationUnreadCountRequested event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final unreadCount =
          await _notificationRepository
              .getUnreadCount();

      emit(
        state.copyWith(
          unreadCount:
              unreadCount,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  Future<void> _onReadRequested(
    NotificationReadRequested event,
    Emitter<NotificationState> emit,
  ) async {
    final originalNotifications =
        state.notifications;

    final originalUnreadCount =
        state.unreadCount;

    final index =
        originalNotifications.indexWhere(
      (notification) =>
          notification.id ==
          event.notificationId,
    );

    if (index == -1) {
      return;
    }

    final target =
        originalNotifications[index];

    if (target.isRead) {
      return;
    }

    final updatedNotifications = [
      ...originalNotifications,
    ];

    updatedNotifications[index] =
        target.copyWith(
      readAt: DateTime.now(),
    );

    emit(
      state.copyWith(
        notifications:
            updatedNotifications,
        unreadCount:
            originalUnreadCount > 0
                ? originalUnreadCount - 1
                : 0,
        clearError: true,
      ),
    );

    try {
      await _notificationRepository
          .markRead(
        event.notificationId,
      );
    } catch (error) {
      emit(
        state.copyWith(
          notifications:
              originalNotifications,
          unreadCount:
              originalUnreadCount,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  Future<void> _onReadAllRequested(
    NotificationReadAllRequested event,
    Emitter<NotificationState> emit,
  ) async {
    if (state.unreadCount == 0 ||
        state.isMarkingAllRead) {
      return;
    }

    final originalNotifications =
        state.notifications;

    final originalUnreadCount =
        state.unreadCount;

    final now = DateTime.now();

    final updatedNotifications =
        originalNotifications
            .map(
              (notification) =>
                  notification.isRead
                      ? notification
                      : notification
                          .copyWith(
                          readAt: now,
                        ),
            )
            .toList(
              growable: false,
            );

    emit(
      state.copyWith(
        notifications:
            updatedNotifications,
        unreadCount: 0,
        isMarkingAllRead: true,
        clearError: true,
      ),
    );

    try {
      await _notificationRepository
          .markAllRead();

      emit(
        state.copyWith(
          isMarkingAllRead:
              false,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          notifications:
              originalNotifications,
          unreadCount:
              originalUnreadCount,
          isMarkingAllRead:
              false,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }
}