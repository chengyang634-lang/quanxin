import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../auth/cubit/auth_session_cubit.dart';

import '../../notifications/bloc/notification_bloc.dart';
import '../../notifications/bloc/notification_event.dart';
import '../../notifications/bloc/notification_state.dart';

import '../bloc/post_list_bloc.dart';
import '../bloc/post_list_event.dart';
import '../bloc/post_list_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final username = context
        .watch<AuthSessionCubit>()
        .state
        .user
        ?.username;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          username == null
              ? '帖子'
              : '帖子 · $username',
        ),
        actions: [
          BlocBuilder<
              NotificationBloc,
              NotificationState>(
            buildWhen:
                (previous, current) {
              return previous
                      .unreadCount !=
                  current.unreadCount;
            },
            builder: (context, state) {
              final unreadCount =
                  state.unreadCount;

              return IconButton(
                onPressed: () async {
                  await context.push(
                    '/notifications',
                  );

                  if (!context.mounted) {
                    return;
                  }

                  context
                      .read<
                          NotificationBloc>()
                      .add(
                        const NotificationUnreadCountRequested(),
                      );
                },
                icon: Badge(
                  isLabelVisible:
                      unreadCount > 0,
                  label: Text(
                    unreadCount > 99
                        ? '99+'
                        : '$unreadCount',
                  ),
                  child: const Icon(
                    Icons
                        .notifications_outlined,
                  ),
                ),
              );
            },
          ),

          IconButton(
            onPressed: () {
              context
                  .read<PostListBloc>()
                  .add(
                    const PostListRequested(),
                  );
            },
            icon: const Icon(
              Icons.refresh,
            ),
          ),

          IconButton(
            onPressed: () async {
              await context
                  .read<AuthSessionCubit>()
                  .logout();

              if (!context.mounted) {
                return;
              }

              context.go('/sign-in');
            },
            icon: const Icon(
              Icons.logout,
            ),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton(
        onPressed: () async {
          final created =
              await context.push<bool>(
            '/posts/new',
          );

          if (created == true &&
              context.mounted) {
            context
                .read<PostListBloc>()
                .add(
                  const PostListRequested(),
                );
          }
        },
        child: const Icon(
          Icons.add,
        ),
      ),

      body: BlocBuilder<
          PostListBloc,
          PostListState>(
        builder: (context, state) {
          if (state.status ==
              PostListStatus.loading) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (state.status ==
              PostListStatus.failure) {
            return Center(
              child: Text(
                state.errorMessage ??
                    '加载帖子失败',
              ),
            );
          }

          if (state.posts.isEmpty) {
            return const Center(
              child: Text(
                '还没有帖子',
              ),
            );
          }

          return ListView.separated(
            itemCount:
                state.posts.length,
            separatorBuilder:
                (context, index) {
              return const Divider(
                height: 1,
              );
            },
            itemBuilder:
                (context, index) {
              final post =
                  state.posts[index];

              return ListTile(
                onTap: () async {
                  final changed =
                      await context
                          .push<bool>(
                    '/posts/${post.id}',
                  );

                  if (changed == true &&
                      context.mounted) {
                    context
                        .read<
                            PostListBloc>()
                        .add(
                          const PostListRequested(),
                        );
                  }
                },
                title: Text(
                  post.title,
                ),
                subtitle: Text(
                  '${post.author.username}\n'
                  '${post.content}',
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}