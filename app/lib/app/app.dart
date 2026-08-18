import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/comments/data/comment_repository.dart';
import '../features/likes/data/like_repository.dart';
import '../features/notifications/data/notification_repository.dart';
import '../features/posts/data/post_repository.dart';
import 'router/app_router.dart';

class App extends StatelessWidget {
  App({
    super.key,
    required AuthRepository authRepository,
    required PostRepository postRepository,
    required CommentRepository commentRepository,
    required LikeRepository likeRepository,
    required NotificationRepository notificationRepository,
  }) : _router = createAppRouter(
          authRepository:
              authRepository,
          postRepository:
              postRepository,
          commentRepository:
              commentRepository,
          likeRepository:
              likeRepository,
          notificationRepository:
              notificationRepository,
        );

  final GoRouter _router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner:
          false,
      routerConfig: _router,
    );
  }
}