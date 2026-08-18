import 'package:equatable/equatable.dart';

sealed class NotificationEvent
    extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

final class NotificationListRequested
    extends NotificationEvent {
  const NotificationListRequested();
}

final class NotificationUnreadCountRequested
    extends NotificationEvent {
  const NotificationUnreadCountRequested();
}

final class NotificationReadRequested
    extends NotificationEvent {
  const NotificationReadRequested({
    required this.notificationId,
  });

  final String notificationId;

  @override
  List<Object?> get props => [
        notificationId,
      ];
}

final class NotificationReadAllRequested
    extends NotificationEvent {
  const NotificationReadAllRequested();
}