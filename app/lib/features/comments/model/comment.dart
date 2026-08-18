import 'package:equatable/equatable.dart';

class CommentAuthor extends Equatable {
  const CommentAuthor({
    required this.id,
    required this.username,
  });

  final String id;
  final String username;

  factory CommentAuthor.fromJson(
    Map<String, dynamic> json,
  ) {
    return CommentAuthor(
      id: json['id'] as String,
      username: json['username'] as String,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
      ];
}

class Comment extends Equatable {
  const Comment({
    required this.id,
    required this.content,
    required this.postId,
    required this.createdAt,
    required this.updatedAt,
    required this.author,
  });

  final String id;
  final String content;
  final String postId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CommentAuthor author;

  factory Comment.fromJson(
    Map<String, dynamic> json,
  ) {
    return Comment(
      id: json['id'] as String,
      content: json['content'] as String,
      postId: json['postId'] as String,
      createdAt: DateTime.parse(
        json['createdAt'] as String,
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] as String,
      ),
      author: CommentAuthor.fromJson(
        Map<String, dynamic>.from(
          json['author'] as Map,
        ),
      ),
    );
  }

  @override
  List<Object?> get props => [
        id,
        content,
        postId,
        createdAt,
        updatedAt,
        author,
      ];
}