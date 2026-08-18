import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/post_repository.dart';
import '../model/post.dart';
import 'post_list_event.dart';
import 'post_list_state.dart';

class PostListBloc
    extends Bloc<
        PostListEvent,
        PostListState> {
  PostListBloc({
    required PostRepository
        postRepository,
  })  : _postRepository =
            postRepository,
        super(
          const PostListState(),
        ) {
    on<PostListRequested>(
      _onListRequested,
    );

    on<PostLoadMoreRequested>(
      _onLoadMoreRequested,
    );
  }

  final PostRepository
      _postRepository;

  Future<void> _onListRequested(
    PostListRequested event,
    Emitter<PostListState> emit,
  ) async {
    emit(
      state.copyWith(
        status:
            PostListStatus.loading,
        isLoadingMore: false,
        clearError: true,
      ),
    );

    try {
      final result =
          await _postRepository
              .getPosts(
        limit: 20,
      );

      emit(
        PostListState(
          status:
              PostListStatus.success,
          posts:
              result.posts,
          hasMore:
              result.hasMore,
          nextCursor:
              result.nextCursor,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status:
              PostListStatus.failure,
          isLoadingMore: false,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMoreRequested(
    PostLoadMoreRequested event,
    Emitter<PostListState> emit,
  ) async {
    if (state.status !=
        PostListStatus.success) {
      return;
    }

    if (state.isLoadingMore) {
      return;
    }

    if (!state.hasMore) {
      return;
    }

    final cursor =
        state.nextCursor;

    if (cursor == null ||
        cursor.isEmpty) {
      return;
    }

    emit(
      state.copyWith(
        isLoadingMore: true,
        clearError: true,
      ),
    );

    try {
      final result =
          await _postRepository
              .getPosts(
        limit: 20,
        cursor: cursor,
      );

      final mergedPosts =
          _mergePosts(
        state.posts,
        result.posts,
      );

      emit(
        state.copyWith(
          posts:
              mergedPosts,
          hasMore:
              result.hasMore,
          nextCursor:
              result.nextCursor,
          clearNextCursor:
              result.nextCursor ==
                  null,
          isLoadingMore:
              false,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingMore:
              false,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  List<Post> _mergePosts(
    List<Post> current,
    List<Post> incoming,
  ) {
    final postsById =
        <String, Post>{
      for (final post in current)
        post.id: post,
    };

    for (final post in incoming) {
      postsById[post.id] =
          post;
    }

    return postsById.values
        .toList(
          growable: false,
        );
  }
}