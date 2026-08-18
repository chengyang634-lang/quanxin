import 'package:equatable/equatable.dart';

enum EditPostStatus {
  initial,
  loading,
  success,
  failure,
}

final class EditPostState extends Equatable {
  const EditPostState({
    this.status = EditPostStatus.initial,
    this.errorMessage,
  });

  final EditPostStatus status;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        errorMessage,
      ];
}