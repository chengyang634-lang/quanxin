import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/notification_bloc.dart';
import '../bloc/notification_event.dart';
import '../bloc/notification_state.dart';
import '../model/app_notification.dart';

class NotificationPage
    extends StatelessWidget {
  const NotificationPage({
    super.key,
  });

  String _titleOf(
    AppNotification notification,
  ) {
    switch (notification.type) {
      case AppNotificationType.postLike:
        return '${notification.actor.username} 赞了你的帖子';

      case AppNotificationType.postComment:
        return '${notification.actor.username} 评论了你的帖子';
    }
  }

  String _subtitleOf(
    AppNotification notification,
  ) {
    if (notification.type ==
            AppNotificationType
                .postComment &&
        notification.comment != null) {
      return notification
          .comment!
          .content;
    }

    return notification.post.title;
  }

  IconData _iconOf(
    AppNotification notification,
  ) {
    switch (notification.type) {
      case AppNotificationType.postLike:
        return Icons.favorite;

      case AppNotificationType.postComment:
        return Icons.comment;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
        NotificationBloc,
        NotificationState>(
      listenWhen:
          (previous, current) {
        return current.errorMessage !=
                null &&
            previous.errorMessage !=
                current.errorMessage;
      },
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              state.errorMessage ??
                  '通知操作失败',
            ),
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('通知'),
          actions: [
            BlocBuilder<
                NotificationBloc,
                NotificationState>(
              buildWhen:
                  (previous, current) {
                return previous
                            .unreadCount !=
                        current
                            .unreadCount ||
                    previous
                            .isMarkingAllRead !=
                        current
                            .isMarkingAllRead;
              },
              builder:
                  (context, state) {
                return TextButton(
                  onPressed:
                      state.unreadCount ==
                                  0 ||
                              state
                                  .isMarkingAllRead
                          ? null
                          : () {
                              context
                                  .read<
                                      NotificationBloc>()
                                  .add(
                                    const NotificationReadAllRequested(),
                                  );
                            },
                  child: state
                          .isMarkingAllRead
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          '全部已读',
                        ),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<
            NotificationBloc,
            NotificationState>(
          builder: (context, state) {
            if (state.status ==
                    NotificationStatus
                        .loading &&
                state.notifications
                    .isEmpty) {
              return const Center(
                child:
                    CircularProgressIndicator(),
              );
            }

            if (state.status ==
                    NotificationStatus
                        .failure &&
                state.notifications
                    .isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage ??
                          '加载通知失败',
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    FilledButton(
                      onPressed: () {
                        context
                            .read<
                                NotificationBloc>()
                            .add(
                              const NotificationListRequested(),
                            );
                      },
                      child:
                          const Text('重试'),
                    ),
                  ],
                ),
              );
            }

            if (state.notifications
                .isEmpty) {
              return const Center(
                child: Text(
                  '还没有通知',
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context
                    .read<
                        NotificationBloc>()
                    .add(
                      const NotificationListRequested(),
                    );
              },
              child: ListView.separated(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                itemCount:
                    state.notifications
                        .length,
                separatorBuilder:
                    (context, index) {
                  return const Divider(
                    height: 1,
                  );
                },
                itemBuilder:
                    (context, index) {
                  final notification =
                      state.notifications[
                          index];

                  return ListTile(
                    leading: Icon(
                      _iconOf(
                        notification,
                      ),
                    ),
                    title: Text(
                      _titleOf(
                        notification,
                      ),
                    ),
                    subtitle: Text(
                      _subtitleOf(
                        notification,
                      ),
                      maxLines: 2,
                      overflow:
                          TextOverflow
                              .ellipsis,
                    ),
                    trailing:
                        notification.isRead
                            ? null
                            : const Icon(
                                Icons.circle,
                                size: 10,
                              ),
                    onTap: () async {
                      if (!notification
                          .isRead) {
                        context
                            .read<
                                NotificationBloc>()
                            .add(
                              NotificationReadRequested(
                                notificationId:
                                    notification
                                        .id,
                              ),
                            );
                      }

                      await context.push(
                        '/posts/${notification.post.id}',
                      );
                    },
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