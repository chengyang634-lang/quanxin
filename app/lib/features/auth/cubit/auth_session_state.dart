import 'package:equatable/equatable.dart';

import '../model/auth_session.dart';

enum AuthSessionStatus {
  checking,
  authenticated,
  unauthenticated,
  failure,
}

final class AuthSessionState
    extends Equatable {
  const AuthSessionState({
    required this.status,
    this.session,
    this.errorMessage,
  });

  const AuthSessionState.checking()
      : status =
            AuthSessionStatus.checking,
        session = null,
        errorMessage = null;

  const AuthSessionState.unauthenticated()
      : status =
            AuthSessionStatus
                .unauthenticated,
        session = null,
        errorMessage = null;

  final AuthSessionStatus status;
  final AuthSession? session;
  final String? errorMessage;

  AuthUser? get user {
    return session?.user;
  }

  String? get accessToken {
    return session?.accessToken;
  }

  @override
  List<Object?> get props => [
        status,
        session,
        errorMessage,
      ];
}