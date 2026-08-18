import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/like_repository.dart';
import 'like_event.dart';
import 'like_state.dart';

class LikeBloc
    extends Bloc<LikeEvent, LikeState> {
  LikeBloc({
    required LikeRepository likeRepository,
  })  : _likeRepository = likeRepository,
        super(
          const LikeState(),
        ) {
    on<LikeStatusRequested>(
      _onStatusRequested,
    );

    on<LikeToggled>(
      _onToggled,
    );

    on<LikeSyncSucceeded>(
      _onSyncSucceeded,
    );

    on<LikeSyncFailed>(
      _onSyncFailed,
    );
  }

  final LikeRepository _likeRepository;

  bool _confirmedIsLiked = false;

  int _confirmedLikeCount = 0;

  bool _desiredIsLiked = false;

  bool _syncInFlight = false;

  Future<void> _onStatusRequested(
    LikeStatusRequested event,
    Emitter<LikeState> emit,
  ) async {
    emit(
      const LikeState(
        status: LikeStatus.loading,
      ),
    );

    try {
      final result =
          await _likeRepository
              .getLikeStatus(
        event.postId,
      );

      _confirmedIsLiked =
          result.isLiked;

      _confirmedLikeCount =
          result.likeCount;

      _desiredIsLiked =
          result.isLiked;

      _syncInFlight = false;

      emit(
        LikeState(
          status: LikeStatus.success,
          isLiked:
              _confirmedIsLiked,
          likeCount:
              _confirmedLikeCount,
        ),
      );
    } catch (error) {
      emit(
        LikeState(
          status: LikeStatus.failure,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  void _onToggled(
    LikeToggled event,
    Emitter<LikeState> emit,
  ) {
    if (state.status !=
        LikeStatus.success) {
      return;
    }

    _desiredIsLiked =
        !_desiredIsLiked;

    emit(
      LikeState(
        status: LikeStatus.success,
        isLiked:
            _desiredIsLiked,
        likeCount:
            _calculateOptimisticCount(),
        isUpdating: true,
      ),
    );

    _startSync(
      event.postId,
    );
  }

  void _startSync(
    String postId,
  ) {
    if (_syncInFlight) {
      return;
    }

    if (_desiredIsLiked ==
        _confirmedIsLiked) {
      return;
    }

    _syncInFlight = true;

    final targetIsLiked =
        _desiredIsLiked;

    unawaited(
      _performSync(
        postId: postId,
        targetIsLiked:
            targetIsLiked,
      ),
    );
  }

  Future<void> _performSync({
    required String postId,
    required bool targetIsLiked,
  }) async {
    try {
      final result =
          targetIsLiked
              ? await _likeRepository
                  .likePost(
                  postId,
                )
              : await _likeRepository
                  .unlikePost(
                  postId,
                );

      add(
        LikeSyncSucceeded(
          postId: postId,
          isLiked:
              result.isLiked,
          likeCount:
              result.likeCount,
        ),
      );
    } catch (error) {
      add(
        LikeSyncFailed(
          postId: postId,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  void _onSyncSucceeded(
    LikeSyncSucceeded event,
    Emitter<LikeState> emit,
  ) {
    _confirmedIsLiked =
        event.isLiked;

    _confirmedLikeCount =
        event.likeCount;

    _syncInFlight = false;

    if (_desiredIsLiked ==
        _confirmedIsLiked) {
      emit(
        LikeState(
          status: LikeStatus.success,
          isLiked:
              _confirmedIsLiked,
          likeCount:
              _confirmedLikeCount,
          isUpdating: false,
        ),
      );

      return;
    }

    emit(
      LikeState(
        status: LikeStatus.success,
        isLiked:
            _desiredIsLiked,
        likeCount:
            _calculateOptimisticCount(),
        isUpdating: true,
      ),
    );

    _startSync(
      event.postId,
    );
  }

  void _onSyncFailed(
    LikeSyncFailed event,
    Emitter<LikeState> emit,
  ) {
    _syncInFlight = false;

    _desiredIsLiked =
        _confirmedIsLiked;

    emit(
      LikeState(
        status: LikeStatus.success,
        isLiked:
            _confirmedIsLiked,
        likeCount:
            _confirmedLikeCount,
        isUpdating: false,
        errorMessage:
            event.errorMessage,
      ),
    );
  }

  int _calculateOptimisticCount() {
    final confirmedDelta =
        _confirmedIsLiked
            ? 1
            : 0;

    final desiredDelta =
        _desiredIsLiked
            ? 1
            : 0;

    return max(
      _confirmedLikeCount -
          confirmedDelta +
          desiredDelta,
      0,
    );
  }
}