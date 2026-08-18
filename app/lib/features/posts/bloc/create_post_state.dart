import 'package:equatable/equatable.dart';

enum CreatePostStatus {
  initial,
  loading,
  success,
  failure,
}

final class CreatePostState
    extends Equatable {
  const CreatePostState({
    this.status =
        CreatePostStatus.initial,
    this.errorMessage,
  });

  final CreatePostStatus status;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        errorMessage,
      ];
}