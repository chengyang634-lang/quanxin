import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/post_repository.dart';
import 'create_post_event.dart';
import 'create_post_state.dart';

class CreatePostBloc extends Bloc<
    CreatePostEvent,
    CreatePostState> {
  CreatePostBloc({
    required PostRepository postRepository,
  })  : _postRepository =
            postRepository,
        super(
          const CreatePostState(),
        ) {
    on<CreatePostSubmitted>(
      _onSubmitted,
    );
  }

  final PostRepository _postRepository;

  Future<void> _onSubmitted(
    CreatePostSubmitted event,
    Emitter<CreatePostState> emit,
  ) async {
    emit(
      const CreatePostState(
        status:
            CreatePostStatus.loading,
      ),
    );

    try {
      await _postRepository.createPost(
        title: event.title,
        content: event.content,
      );

      emit(
        const CreatePostState(
          status:
              CreatePostStatus.success,
        ),
      );
    } catch (error) {
      emit(
        CreatePostState(
          status:
              CreatePostStatus.failure,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }
}