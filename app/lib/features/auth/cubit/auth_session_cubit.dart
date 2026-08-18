import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../model/auth_session.dart';
import 'auth_session_state.dart';

class AuthSessionCubit
    extends Cubit<AuthSessionState> {
  AuthSessionCubit({
    required AuthRepository authRepository,
  })  : _authRepository =
            authRepository,
        super(
          const AuthSessionState
              .checking(),
        );

  final AuthRepository _authRepository;

  Future<void> checkSession() async {
    emit(
      const AuthSessionState.checking(),
    );

    try {
      final session =
          await _authRepository
              .restoreSession();

      if (session == null) {
        emit(
          const AuthSessionState
              .unauthenticated(),
        );

        return;
      }

      setSession(session);
    } catch (error) {
      emit(
        AuthSessionState(
          status:
              AuthSessionStatus.failure,
          errorMessage:
              error.toString(),
        ),
      );
    }
  }

  void setSession(
    AuthSession session,
  ) {
    emit(
      AuthSessionState(
        status:
            AuthSessionStatus
                .authenticated,
        session: session,
      ),
    );
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } finally {
      emit(
        const AuthSessionState
            .unauthenticated(),
      );
    }
  }
}