import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../auth/cubit/auth_session_cubit.dart';

import '../../comments/bloc/comment_bloc.dart';
import '../../comments/bloc/comment_event.dart';
import '../../comments/bloc/comment_state.dart';

import '../../likes/bloc/like_bloc.dart';
import '../../likes/bloc/like_event.dart';
import '../../likes/bloc/like_state.dart';

import '../bloc/post_detail_bloc.dart';
import '../bloc/post_detail_event.dart';
import '../bloc/post_detail_state.dart';

class PostDetailPage
    extends StatefulWidget {
  const PostDetailPage({
    super.key,
    required this.postId,
  });

  final String postId;

  @override
  State<PostDetailPage> createState() {
    return _PostDetailPageState();
  }
}

class _PostDetailPageState
    extends State<PostDetailPage> {
  final _commentController =
      TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();

    super.dispose();
  }

  void _submitComment() {
    final content =
        _commentController.text;

    if (content.trim().isEmpty) {
      return;
    }

    context.read<CommentBloc>().add(
          CommentSubmitted(
            postId: widget.postId,
            content: content,
          ),
        );
  }

  Future<void> _confirmDeletePost()
      async {
    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title:
              const Text('删除帖子'),
          content: const Text(
            '确定要删除这篇帖子吗？',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(false);
              },
              child:
                  const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(true);
              },
              child:
                  const Text('删除'),
            ),
          ],
        );
      },
    );

    if (confirmed != true ||
        !mounted) {
      return;
    }

    context.read<PostDetailBloc>().add(
          PostDeleteRequested(
            postId: widget.postId,
          ),
        );
  }

  Future<void> _confirmDeleteComment(
    String commentId,
  ) async {
    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title:
              const Text('删除评论'),
          content: const Text(
            '确定要删除这条评论吗？',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(false);
              },
              child:
                  const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(true);
              },
              child:
                  const Text('删除'),
            ),
          ],
        );
      },
    );

    if (confirmed != true ||
        !mounted) {
      return;
    }

    context.read<CommentBloc>().add(
          CommentDeleteRequested(
            commentId: commentId,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context
        .watch<AuthSessionCubit>()
        .state
        .user
        ?.id;

    return MultiBlocListener(
      listeners: [
        BlocListener<
            PostDetailBloc,
            PostDetailState>(
          listener: (context, state) {
            if (state.status ==
                PostDetailStatus.deleted) {
              context.pop(true);
              return;
            }

            if (state.status ==
                    PostDetailStatus
                        .failure &&
                state.post != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage ??
                        '操作失败',
                  ),
                ),
              );
            }
          },
        ),

        BlocListener<
            CommentBloc,
            CommentState>(
          listenWhen:
              (previous, current) {
            return previous.isSubmitting &&
                !current.isSubmitting;
          },
          listener: (context, state) {
            if (state.errorMessage ==
                null) {
              _commentController.clear();
            }
          },
        ),

        BlocListener<
            CommentBloc,
            CommentState>(
          listenWhen:
              (previous, current) {
            return current.errorMessage !=
                    null &&
                previous.errorMessage !=
                    current.errorMessage;
          },
          listener: (context, state) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(
              SnackBar(
                content: Text(
                  state.errorMessage ??
                      '评论操作失败',
                ),
              ),
            );
          },
        ),

        BlocListener<
            LikeBloc,
            LikeState>(
          listenWhen:
              (previous, current) {
            return current.errorMessage !=
                    null &&
                previous.errorMessage !=
                    current.errorMessage;
          },
          listener: (context, state) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(
              SnackBar(
                content: Text(
                  state.errorMessage ??
                      '点赞失败',
                ),
              ),
            );
          },
        ),
      ],

      child: Scaffold(
        appBar: AppBar(
          title:
              const Text('帖子详情'),
        ),

        body: BlocBuilder<
            PostDetailBloc,
            PostDetailState>(
          builder: (context, state) {
            if (state.status ==
                PostDetailStatus.loading) {
              return const Center(
                child:
                    CircularProgressIndicator(),
              );
            }

            if (state.status ==
                    PostDetailStatus
                        .failure &&
                state.post == null) {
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
                                PostDetailBloc>()
                            .add(
                              PostDetailRequested(
                                postId:
                                    widget.postId,
                              ),
                            );
                      },
                      child:
                          const Text('重试'),
                    ),
                  ],
                ),
              );
            }

            final post = state.post;

            if (post == null) {
              return const SizedBox();
            }

            final isOwner =
                currentUserId ==
                    post.author.id;

            final isDeletingPost =
                state.status ==
                    PostDetailStatus
                        .deleting;

            return Column(
              children: [
                Expanded(
                  child:
                      SingleChildScrollView(
                    padding:
                        const EdgeInsets
                            .all(16),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          post.title,
                          style:
                              Theme.of(
                            context,
                          )
                                  .textTheme
                                  .headlineSmall,
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        Text(
                          post.author
                              .username,
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        Text(
                          post.content,
                          style:
                              Theme.of(
                            context,
                          )
                                  .textTheme
                                  .bodyLarge,
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        BlocBuilder<
                            LikeBloc,
                            LikeState>(
                          builder:
                              (
                            context,
                            likeState,
                          ) {
                            if (likeState
                                    .status ==
                                LikeStatus
                                    .loading) {
                              return const SizedBox(
                                height: 48,
                                child: Center(
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth:
                                        2,
                                  ),
                                ),
                              );
                            }

                            if (likeState
                                    .status ==
                                LikeStatus
                                    .failure) {
                              return TextButton(
                                onPressed: () {
                                  context
                                      .read<
                                          LikeBloc>()
                                      .add(
                                        LikeStatusRequested(
                                          postId:
                                              widget.postId,
                                        ),
                                      );
                                },
                                child:
                                    const Text(
                                  '加载点赞失败，点击重试',
                                ),
                              );
                            }

                            return Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    context
                                        .read<
                                            LikeBloc>()
                                        .add(
                                          LikeToggled(
                                            postId:
                                                widget.postId,
                                          ),
                                        );
                                  },
                                  icon: Icon(
                                    likeState
                                            .isLiked
                                        ? Icons
                                            .favorite
                                        : Icons
                                            .favorite_border,
                                  ),
                                ),

                                Text(
                                  '${likeState.likeCount}',
                                ),

                                if (likeState
                                    .isUpdating) ...[
                                  const SizedBox(
                                    width: 8,
                                  ),
                                  const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth:
                                          2,
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),

                        if (isOwner) ...[
                          const SizedBox(
                            height: 24,
                          ),

                          SizedBox(
                            width:
                                double.infinity,
                            child:
                                FilledButton(
                              onPressed:
                                  isDeletingPost
                                      ? null
                                      : () async {
                                          final updated =
                                              await context.push<bool>(
                                            '/posts/${post.id}/edit',
                                            extra:
                                                post,
                                          );

                                          if (updated ==
                                                  true &&
                                              context
                                                  .mounted) {
                                            context
                                                .read<PostDetailBloc>()
                                                .add(
                                                  PostDetailRequested(
                                                    postId:
                                                        widget.postId,
                                                  ),
                                                );
                                          }
                                        },
                              child:
                                  const Text(
                                '编辑帖子',
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 12,
                          ),

                          SizedBox(
                            width:
                                double.infinity,
                            child:
                                FilledButton
                                    .tonal(
                              onPressed:
                                  isDeletingPost
                                      ? null
                                      : _confirmDeletePost,
                              child:
                                  isDeletingPost
                                      ? const SizedBox(
                                          width:
                                              20,
                                          height:
                                              20,
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth:
                                                2,
                                          ),
                                        )
                                      : const Text(
                                          '删除帖子',
                                        ),
                            ),
                          ),
                        ],

                        const SizedBox(
                          height: 32,
                        ),

                        const Divider(),

                        const SizedBox(
                          height: 16,
                        ),

                        Text(
                          '评论',
                          style:
                              Theme.of(
                            context,
                          )
                                  .textTheme
                                  .titleLarge,
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        BlocBuilder<
                            CommentBloc,
                            CommentState>(
                          builder:
                              (
                            context,
                            commentState,
                          ) {
                            if (commentState
                                    .status ==
                                CommentStatus
                                    .loading) {
                              return const Center(
                                child:
                                    Padding(
                                  padding:
                                      EdgeInsets
                                          .all(
                                    24,
                                  ),
                                  child:
                                      CircularProgressIndicator(),
                                ),
                              );
                            }

                            if (commentState
                                        .status ==
                                    CommentStatus
                                        .failure &&
                                commentState
                                    .comments
                                    .isEmpty) {
                              return Column(
                                children: [
                                  Text(
                                    commentState
                                            .errorMessage ??
                                        '加载评论失败',
                                  ),

                                  const SizedBox(
                                    height:
                                        12,
                                  ),

                                  FilledButton
                                      .tonal(
                                    onPressed:
                                        () {
                                      context
                                          .read<
                                              CommentBloc>()
                                          .add(
                                            CommentListRequested(
                                              postId:
                                                  widget.postId,
                                            ),
                                          );
                                    },
                                    child:
                                        const Text(
                                      '重新加载评论',
                                    ),
                                  ),
                                ],
                              );
                            }

                            if (commentState
                                .comments
                                .isEmpty) {
                              return const Padding(
                                padding:
                                    EdgeInsets
                                        .symmetric(
                                  vertical:
                                      16,
                                ),
                                child: Text(
                                  '还没有评论',
                                ),
                              );
                            }

                            return Column(
                              children:
                                  commentState
                                      .comments
                                      .map(
                                (comment) {
                                  final isCommentOwner =
                                      currentUserId ==
                                          comment
                                              .author
                                              .id;

                                  final isDeleting =
                                      commentState
                                          .deletingCommentIds
                                          .contains(
                                    comment.id,
                                  );

                                  return ListTile(
                                    contentPadding:
                                        EdgeInsets
                                            .zero,
                                    title: Text(
                                      comment
                                          .author
                                          .username,
                                    ),
                                    subtitle:
                                        Text(
                                      comment
                                          .content,
                                    ),
                                    trailing:
                                        isCommentOwner
                                            ? IconButton(
                                                onPressed:
                                                    isDeleting
                                                        ? null
                                                        : () {
                                                            _confirmDeleteComment(
                                                              comment.id,
                                                            );
                                                          },
                                                icon:
                                                    isDeleting
                                                        ? const SizedBox(
                                                            width:
                                                                18,
                                                            height:
                                                                18,
                                                            child:
                                                                CircularProgressIndicator(
                                                              strokeWidth:
                                                                  2,
                                                            ),
                                                          )
                                                        : const Icon(
                                                            Icons.delete_outline,
                                                          ),
                                              )
                                            : null,
                                  );
                                },
                              ).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                SafeArea(
                  top: false,
                  child: Padding(
                    padding:
                        const EdgeInsets
                            .fromLTRB(
                      16,
                      8,
                      16,
                      12,
                    ),
                    child: BlocBuilder<
                        CommentBloc,
                        CommentState>(
                      buildWhen:
                          (
                        previous,
                        current,
                      ) {
                        return previous
                                .isSubmitting !=
                            current
                                .isSubmitting;
                      },
                      builder:
                          (
                        context,
                        commentState,
                      ) {
                        return Row(
                          children: [
                            Expanded(
                              child:
                                  TextField(
                                controller:
                                    _commentController,
                                maxLines:
                                    4,
                                minLines:
                                    1,
                                decoration:
                                    const InputDecoration(
                                  hintText:
                                      '写评论...',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            IconButton.filled(
                              onPressed:
                                  commentState
                                          .isSubmitting
                                      ? null
                                      : _submitComment,
                              icon:
                                  commentState
                                          .isSubmitting
                                      ? const SizedBox(
                                          width:
                                              18,
                                          height:
                                              18,
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth:
                                                2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.send,
                                        ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}