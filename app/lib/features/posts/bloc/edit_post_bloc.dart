import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/post_repository.dart';
import 'edit_post_event.dart';
import 'edit_post_state.dart';

class EditPostBloc
    extends Bloc<EditPostEvent, EditPostState> {
  EditPostBloc({
    required PostRepository postRepository,
  })  : _postRepository = postRepository,
        super(
          const EditPostState(),
        ) {
    on<EditPostSubmitted>(
      _onSubmitted,
    );
  }

  final PostRepository _postRepository;

  Future<void> _onSubmitted(
    EditPostSubmitted event,
    Emitter<EditPostState> emit,
  ) async {
    emit(
      const EditPostState(
        status: EditPostStatus.loading,
      ),
    );

    try {
      await _postRepository.updatePost(
        postId: event.postId,
        title: event.title,
        content: event.content,
      );

      emit(
        const EditPostState(
          status: EditPostStatus.success,
        ),
      );
    } catch (error) {
      emit(
        EditPostState(
          status: EditPostStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}