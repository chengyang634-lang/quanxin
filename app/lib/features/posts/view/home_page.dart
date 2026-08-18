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

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
  });

  @override
  State<HomePage> createState() {
    return _HomePageState();
  }
}

class _HomePageState
    extends State<HomePage> {
  final ScrollController
      _scrollController =
      ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(
      _onScroll,
    );
  }

  @override
  void dispose() {
    _scrollController
        .removeListener(
      _onScroll,
    );

    _scrollController.dispose();

    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController
        .hasClients) {
      return;
    }

    final position =
        _scrollController.position;

    const threshold = 400.0;

    if (position.pixels >=
        position.maxScrollExtent -
            threshold) {
      context
          .read<PostListBloc>()
          .add(
            const PostLoadMoreRequested(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final username = context
        .watch<AuthSessionCubit>()
        .state
        .user
        ?.username;

    return BlocListener<
        PostListBloc,
        PostListState>(
      listenWhen:
          (previous, current) {
        return current.errorMessage !=
                null &&
            previous.errorMessage !=
                current.errorMessage &&
            current.posts.isNotEmpty;
      },
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              state.errorMessage ??
                  '加载帖子失败',
            ),
          ),
        );
      },
      child: Scaffold(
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
                  (
                    previous,
                    current,
                  ) {
                return previous
                        .unreadCount !=
                    current.unreadCount;
              },
              builder:
                  (context, state) {
                final unreadCount =
                    state.unreadCount;

                return IconButton(
                  onPressed: () async {
                    await context.push(
                      '/notifications',
                    );

                    if (!context
                        .mounted) {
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
                    .read<
                        PostListBloc>()
                    .add(
                      const PostListRequested(),
                    );
              },
              icon: const Icon(
                Icons.refresh,
              ),
            ),

            IconButton(
              onPressed: () {
                context
                    .read<
                        AuthSessionCubit>()
                    .logout();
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
                await context
                    .push<bool>(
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
                    PostListStatus
                        .loading &&
                state.posts.isEmpty) {
              return const Center(
                child:
                    CircularProgressIndicator(),
              );
            }

            if (state.status ==
                    PostListStatus
                        .failure &&
                state.posts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage ??
                          '加载帖子失败',
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    FilledButton(
                      onPressed: () {
                        context
                            .read<
                                PostListBloc>()
                            .add(
                              const PostListRequested(),
                            );
                      },
                      child:
                          const Text('重试'),
                    ),
                  ],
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

            final showFooter =
                state.hasMore ||
                    state.isLoadingMore;

            final itemCount =
                state.posts.length +
                    (showFooter
                        ? 1
                        : 0);

            return RefreshIndicator(
              onRefresh: () async {
                context
                    .read<
                        PostListBloc>()
                    .add(
                      const PostListRequested(),
                    );
              },
              child: ListView.separated(
                controller:
                    _scrollController,
                physics:
                    const AlwaysScrollableScrollPhysics(),
                itemCount:
                    itemCount,
                separatorBuilder:
                    (context, index) {
                  if (index >=
                      state.posts.length -
                          1) {
                    return const SizedBox
                        .shrink();
                  }

                  return const Divider(
                    height: 1,
                  );
                },
                itemBuilder:
                    (context, index) {
                  if (index ==
                      state.posts.length) {
                    return const Padding(
                      padding:
                          EdgeInsets.all(
                        24,
                      ),
                      child: Center(
                        child:
                            CircularProgressIndicator(),
                      ),
                    );
                  }

                  final post =
                      state.posts[index];

                  return ListTile(
                    onTap: () async {
                      final changed =
                          await context
                              .push<bool>(
                        '/posts/${post.id}',
                      );

                      if (changed ==
                              true &&
                          context
                              .mounted) {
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
                    isThreeLine:
                        true,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}