import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/post_repository.dart';
import 'post_detail_event.dart';
import 'post_detail_state.dart';

class PostDetailBloc
    extends Bloc<PostDetailEvent, PostDetailState> {
  PostDetailBloc({
    required PostRepository postRepository,
  })  : _postRepository = postRepository,
        super(
          const PostDetailState(),
        ) {
    on<PostDetailRequested>(
      _onRequested,
    );

    on<PostDeleteRequested>(
      _onDeleteRequested,
    );
  }

  final PostRepository _postRepository;

  Future<void> _onRequested(
    PostDetailRequested event,
    Emitter<PostDetailState> emit,
  ) async {
    emit(
      const PostDetailState(
        status: PostDetailStatus.loading,
      ),
    );

    try {
      final post = await _postRepository.getPostById(
        event.postId,
      );

      emit(
        PostDetailState(
          status: PostDetailStatus.success,
          post: post,
        ),
      );
    } catch (error) {
      emit(
        PostDetailState(
          status: PostDetailStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteRequested(
    PostDeleteRequested event,
    Emitter<PostDetailState> emit,
  ) async {
    final currentPost = state.post;

    emit(
      PostDetailState(
        status: PostDetailStatus.deleting,
        post: currentPost,
      ),
    );

    try {
      await _postRepository.deletePost(
        event.postId,
      );

      emit(
        PostDetailState(
          status: PostDetailStatus.deleted,
          post: currentPost,
        ),
      );
    } catch (error) {
      emit(
        PostDetailState(
          status: PostDetailStatus.failure,
          post: currentPost,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}