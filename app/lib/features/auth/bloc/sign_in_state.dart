import 'package:equatable/equatable.dart';

import '../model/auth_session.dart';

enum SignInStatus {
  initial,
  loading,
  success,
  failure,
}

final class SignInState extends Equatable {
  const SignInState({
    this.status = SignInStatus.initial,
    this.session,
    this.errorMessage,
  });

  final SignInStatus status;
  final AuthSession? session;
  final String? errorMessage;

  SignInState copyWith({
    SignInStatus? status,
    AuthSession? session,
    String? errorMessage,
  }) {
    return SignInState(
      status: status ?? this.status,
      session: session ?? this.session,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        session,
        errorMessage,
      ];
}