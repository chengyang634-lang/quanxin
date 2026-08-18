import 'package:equatable/equatable.dart';

class PostAuthor extends Equatable {
  const PostAuthor({
    required this.id,
    required this.username,
  });

  final String id;
  final String username;

  factory PostAuthor.fromJson(
    Map<String, dynamic> json,
  ) {
    return PostAuthor(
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

class Post extends Equatable {
  const Post({
    required this.id,
    required this.title,
    required this.content,
    required this.likeCount,
    required this.createdAt,
    required this.updatedAt,
    required this.author,
  });

  final String id;
  final String title;
  final String content;
  final int likeCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PostAuthor author;

  factory Post.fromJson(
    Map<String, dynamic> json,
  ) {
    return Post(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      likeCount: json['likeCount'] as int,
      createdAt: DateTime.parse(
        json['createdAt'] as String,
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] as String,
      ),
      author: PostAuthor.fromJson(
        Map<String, dynamic>.from(
          json['author'] as Map,
        ),
      ),
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        likeCount,
        createdAt,
        updatedAt,
        author,
      ];
}