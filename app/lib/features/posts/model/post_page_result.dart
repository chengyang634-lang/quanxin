import 'package:equatable/equatable.dart';

import 'post.dart';

class PostPageResult extends Equatable {
  const PostPageResult({
    required this.posts,
    required this.hasMore,
    required this.nextCursor,
  });

  final List<Post> posts;
  final bool hasMore;
  final String? nextCursor;

  @override
  List<Object?> get props => [
        posts,
        hasMore,
        nextCursor,
      ];
}