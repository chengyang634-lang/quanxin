import 'package:equatable/equatable.dart';

enum AppNotificationType {
  postLike,
  postComment,
}

class NotificationActor extends Equatable {
  const NotificationActor({
    required this.id,
    required this.username,
  });

  final String id;
  final String username;

  factory NotificationActor.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationActor(
      id: json['id'] as String,
      username: json['username'] as String,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
      ];
}

class NotificationPost extends Equatable {
  const NotificationPost({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  factory NotificationPost.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationPost(
      id: json['id'] as String,
      title: json['title'] as String,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
      ];
}

class NotificationComment extends Equatable {
  const NotificationComment({
    required this.id,
    required this.content,
  });

  final String id;
  final String content;

  factory NotificationComment.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationComment(
      id: json['id'] as String,
      content: json['content'] as String,
    );
  }

  @override
  List<Object?> get props => [
        id,
        content,
      ];
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.actor,
    required this.post,
    required this.createdAt,
    this.comment,
    this.readAt,
  });

  final String id;
  final AppNotificationType type;
  final NotificationActor actor;
  final NotificationPost post;
  final NotificationComment? comment;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  factory AppNotification.fromJson(
    Map<String, dynamic> json,
  ) {
    final commentData = json['comment'];

    return AppNotification(
      id: json['id'] as String,
      type: _parseType(
        json['type'] as String,
      ),
      actor: NotificationActor.fromJson(
        Map<String, dynamic>.from(
          json['actor'] as Map,
        ),
      ),
      post: NotificationPost.fromJson(
        Map<String, dynamic>.from(
          json['post'] as Map,
        ),
      ),
      comment: commentData is Map
          ? NotificationComment.fromJson(
              Map<String, dynamic>.from(
                commentData,
              ),
            )
          : null,
      createdAt: DateTime.parse(
        json['createdAt'] as String,
      ),
      readAt: json['readAt'] is String
          ? DateTime.parse(
              json['readAt'] as String,
            )
          : null,
    );
  }

  AppNotification copyWith({
    DateTime? readAt,
  }) {
    return AppNotification(
      id: id,
      type: type,
      actor: actor,
      post: post,
      comment: comment,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  static AppNotificationType _parseType(
    String value,
  ) {
    switch (value) {
      case 'POST_LIKE':
        return AppNotificationType.postLike;

      case 'POST_COMMENT':
        return AppNotificationType.postComment;

      default:
        throw FormatException(
          '未知通知类型：$value',
        );
    }
  }

  @override
  List<Object?> get props => [
        id,
        type,
        actor,
        post,
        comment,
        createdAt,
        readAt,
      ];
}