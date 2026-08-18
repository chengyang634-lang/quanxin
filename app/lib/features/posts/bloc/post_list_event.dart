import 'package:equatable/equatable.dart';

sealed class PostListEvent
    extends Equatable {
  const PostListEvent();

  @override
  List<Object?> get props => [];
}

final class PostListRequested
    extends PostListEvent {
  const PostListRequested();
}

final class PostLoadMoreRequested
    extends PostListEvent {
  const PostLoadMoreRequested();
}