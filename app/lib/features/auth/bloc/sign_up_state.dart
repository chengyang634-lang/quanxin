import 'package:equatable/equatable.dart';

enum SignUpStatus {
  initial,
  loading,
  success,
  failure,
}

final class SignUpState extends Equatable {
  const SignUpState({
    this.status = SignUpStatus.initial,
    this.errorMessage,
  });

  final SignUpStatus status;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        errorMessage,
      ];
}