import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/cubit/auth_session_cubit.dart';
import '../features/auth/cubit/auth_session_state.dart';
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
    required NotificationRepository
        notificationRepository,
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
    return BlocListener<
        AuthSessionCubit,
        AuthSessionState>(
      listenWhen:
          (previous, current) {
        return previous.status !=
                AuthSessionStatus
                    .unauthenticated &&
            current.status ==
                AuthSessionStatus
                    .unauthenticated;
      },
      listener: (context, state) {
        _router.go('/sign-in');
      },
      child: MaterialApp.router(
        debugShowCheckedModeBanner:
            false,
        routerConfig: _router,
      ),
    );
  }
}