import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app/app.dart';
import 'core/api/api_client.dart';
import 'core/auth/access_token_store.dart';
import 'features/auth/cubit/auth_session_cubit.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/comments/data/comment_repository.dart';
import 'features/likes/data/like_repository.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/posts/data/post_repository.dart';

void main() {
  final apiClient = ApiClient(
    baseUrl:
        'http://10.0.2.2:3000',
  );

  final accessTokenStore =
      AccessTokenStore();

  final authRepository =
      AuthRepository(
    apiClient: apiClient,
    accessTokenStore:
        accessTokenStore,
  );

  final postRepository =
      PostRepository(
    apiClient: apiClient,
    accessTokenStore:
        accessTokenStore,
  );

  final commentRepository =
      CommentRepository(
    apiClient: apiClient,
    accessTokenStore:
        accessTokenStore,
  );

  final likeRepository =
      LikeRepository(
    apiClient: apiClient,
    accessTokenStore:
        accessTokenStore,
  );

  final notificationRepository =
      NotificationRepository(
    apiClient: apiClient,
    accessTokenStore:
        accessTokenStore,
  );

  runApp(
    BlocProvider(
      create: (context) {
        return AuthSessionCubit(
          authRepository:
              authRepository,
        );
      },
      child: App(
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
      ),
    ),
  );
}