import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/post_repository.dart';
import 'post_list_event.dart';
import 'post_list_state.dart';

class PostListBloc
    extends Bloc<PostListEvent, PostListState> {
  PostListBloc({
    required PostRepository postRepository,
  })  : _postRepository = postRepository,
        super(const PostListState()) {
    on<PostListRequested>(_onRequested);
  }

  final PostRepository _postRepository;

  Future<void> _onRequested(
    PostListRequested event,
    Emitter<PostListState> emit,
  ) async {
    emit(
      const PostListState(
        status: PostListStatus.loading,
      ),
    );

    try {
      final posts =
          await _postRepository.getPosts();

      emit(
        PostListState(
          status: PostListStatus.success,
          posts: posts,
        ),
      );
    } catch (error) {
      emit(
        PostListState(
          status: PostListStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}