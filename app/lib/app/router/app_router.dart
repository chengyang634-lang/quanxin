import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/bloc/sign_in_bloc.dart';
import '../../features/auth/bloc/sign_up_bloc.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/view/auth_session_page.dart';
import '../../features/auth/view/sign_in_page.dart';
import '../../features/auth/view/sign_up_page.dart';

import '../../features/comments/bloc/comment_bloc.dart';
import '../../features/comments/bloc/comment_event.dart';
import '../../features/comments/data/comment_repository.dart';

import '../../features/likes/bloc/like_bloc.dart';
import '../../features/likes/bloc/like_event.dart';
import '../../features/likes/data/like_repository.dart';

import '../../features/notifications/bloc/notification_bloc.dart';
import '../../features/notifications/bloc/notification_event.dart';
import '../../features/notifications/data/notification_repository.dart';
import '../../features/notifications/view/notification_page.dart';

import '../../features/posts/bloc/create_post_bloc.dart';
import '../../features/posts/bloc/edit_post_bloc.dart';
import '../../features/posts/bloc/post_detail_bloc.dart';
import '../../features/posts/bloc/post_detail_event.dart';
import '../../features/posts/bloc/post_list_bloc.dart';
import '../../features/posts/bloc/post_list_event.dart';
import '../../features/posts/data/post_repository.dart';
import '../../features/posts/model/post.dart';
import '../../features/posts/view/create_post_page.dart';
import '../../features/posts/view/edit_post_page.dart';
import '../../features/posts/view/home_page.dart';
import '../../features/posts/view/post_detail_page.dart';

GoRouter createAppRouter({
  required AuthRepository authRepository,
  required PostRepository postRepository,
  required CommentRepository commentRepository,
  required LikeRepository likeRepository,
  required NotificationRepository notificationRepository,
}) {
  return GoRouter(
    initialLocation: '/session',
    routes: [
      GoRoute(
        path: '/session',
        builder: (context, state) {
          return const AuthSessionPage();
        },
      ),

      GoRoute(
        path: '/sign-in',
        builder: (context, state) {
          return BlocProvider(
            create: (context) {
              return SignInBloc(
                authRepository:
                    authRepository,
              );
            },
            child:
                const SignInPage(),
          );
        },
      ),

      GoRoute(
        path: '/sign-up',
        builder: (context, state) {
          return BlocProvider(
            create: (context) {
              return SignUpBloc(
                authRepository:
                    authRepository,
              );
            },
            child:
                const SignUpPage(),
          );
        },
      ),

      GoRoute(
        path: '/home',
        builder: (context, state) {
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) {
                  return PostListBloc(
                    postRepository:
                        postRepository,
                  )..add(
                      const PostListRequested(),
                    );
                },
              ),

              BlocProvider(
                create: (context) {
                  return NotificationBloc(
                    notificationRepository:
                        notificationRepository,
                  )..add(
                      const NotificationUnreadCountRequested(),
                    );
                },
              ),
            ],
            child:
                const HomePage(),
          );
        },
      ),

      GoRoute(
        path: '/notifications',
        builder: (context, state) {
          return BlocProvider(
            create: (context) {
              return NotificationBloc(
                notificationRepository:
                    notificationRepository,
              )..add(
                  const NotificationListRequested(),
                );
            },
            child:
                const NotificationPage(),
          );
        },
      ),

      GoRoute(
        path: '/posts/new',
        builder: (context, state) {
          return BlocProvider(
            create: (context) {
              return CreatePostBloc(
                postRepository:
                    postRepository,
              );
            },
            child:
                const CreatePostPage(),
          );
        },
      ),

      GoRoute(
        path: '/posts/:id/edit',
        builder: (context, state) {
          final post =
              state.extra as Post;

          return BlocProvider(
            create: (context) {
              return EditPostBloc(
                postRepository:
                    postRepository,
              );
            },
            child: EditPostPage(
              post: post,
            ),
          );
        },
      ),

      GoRoute(
        path: '/posts/:id',
        builder: (context, state) {
          final postId =
              state.pathParameters['id']!;

          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) {
                  return PostDetailBloc(
                    postRepository:
                        postRepository,
                  )..add(
                      PostDetailRequested(
                        postId: postId,
                      ),
                    );
                },
              ),

              BlocProvider(
                create: (context) {
                  return CommentBloc(
                    commentRepository:
                        commentRepository,
                  )..add(
                      CommentListRequested(
                        postId: postId,
                      ),
                    );
                },
              ),

              BlocProvider(
                create: (context) {
                  return LikeBloc(
                    likeRepository:
                        likeRepository,
                  )..add(
                      LikeStatusRequested(
                        postId: postId,
                      ),
                    );
                },
              ),
            ],
            child: PostDetailPage(
              postId: postId,
            ),
          );
        },
      ),
    ],
  );
}