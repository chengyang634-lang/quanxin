import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/comment_repository.dart';
import 'comment_event.dart';
import 'comment_state.dart';

class CommentBloc
    extends Bloc<CommentEvent, CommentState> {
  CommentBloc({
    required CommentRepository commentRepository,
  })  : _commentRepository =
            commentRepository,
        super(
          const CommentState(),
        ) {
    on<CommentListRequested>(
      _onListRequested,
    );

    on<CommentSubmitted>(
      _onSubmitted,
    );

    on<CommentDeleteRequested>(
      _onDeleteRequested,
    );
  }

  final CommentRepository
      _commentRepository;

  Future<void> _onListRequested(
    CommentListRequested event,
    Emitter<CommentState> emit,
  ) async {
    emit(
      const CommentState(
        status: CommentStatus.loading,
      ),
    );

    try {
      final comments =
          await _commentRepository
              .getComments(
        event.postId,
      );

      emit(
        CommentState(
          status: CommentStatus.success,
          comments: comments,
        ),
      );
    } catch (error) {
      emit(
        CommentState(
          status: CommentStatus.failure,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  Future<void> _onSubmitted(
    CommentSubmitted event,
    Emitter<CommentState> emit,
  ) async {
    emit(
      CommentState(
        status: state.status,
        comments: state.comments,
        isSubmitting: true,
        deletingCommentIds:
            state.deletingCommentIds,
      ),
    );

    try {
      final comment =
          await _commentRepository
              .createComment(
        postId: event.postId,
        content: event.content,
      );

      emit(
        CommentState(
          status: CommentStatus.success,
          comments: [
            ...state.comments,
            comment,
          ],
          isSubmitting: false,
          deletingCommentIds:
              state.deletingCommentIds,
        ),
      );
    } catch (error) {
      emit(
        CommentState(
          status: state.comments.isEmpty
              ? CommentStatus.failure
              : CommentStatus.success,
          comments: state.comments,
          isSubmitting: false,
          deletingCommentIds:
              state.deletingCommentIds,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteRequested(
    CommentDeleteRequested event,
    Emitter<CommentState> emit,
  ) async {
    final deletingIds = [
      ...state.deletingCommentIds,
      event.commentId,
    ];

    emit(
      CommentState(
        status: state.status,
        comments: state.comments,
        isSubmitting:
            state.isSubmitting,
        deletingCommentIds:
            deletingIds,
      ),
    );

    try {
      await _commentRepository
          .deleteComment(
        event.commentId,
      );

      emit(
        CommentState(
          status: CommentStatus.success,
          comments: state.comments
              .where(
                (comment) =>
                    comment.id !=
                    event.commentId,
              )
              .toList(
                growable: false,
              ),
          isSubmitting:
              state.isSubmitting,
          deletingCommentIds:
              state.deletingCommentIds
                  .where(
                    (id) =>
                        id !=
                        event.commentId,
                  )
                  .toList(
                    growable: false,
                  ),
        ),
      );
    } catch (error) {
      emit(
        CommentState(
          status: state.status,
          comments: state.comments,
          isSubmitting:
              state.isSubmitting,
          deletingCommentIds:
              state.deletingCommentIds
                  .where(
                    (id) =>
                        id !=
                        event.commentId,
                  )
                  .toList(
                    growable: false,
                  ),
          errorMessage:
              error.toString(),
        ),
      );
    }
  }
}