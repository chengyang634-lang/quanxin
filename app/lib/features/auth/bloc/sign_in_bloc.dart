import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import 'sign_in_event.dart';
import 'sign_in_state.dart';

class SignInBloc
    extends Bloc<SignInEvent, SignInState> {
  SignInBloc({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository,
        super(const SignInState()) {
    on<SignInSubmitted>(_onSubmitted);
  }

  final AuthRepository _authRepository;

  Future<void> _onSubmitted(
    SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    emit(
      const SignInState(
        status: SignInStatus.loading,
      ),
    );

    try {
      final session =
          await _authRepository.login(
        email: event.email,
        password: event.password,
      );

      emit(
        SignInState(
          status: SignInStatus.success,
          session: session,
        ),
      );
    } catch (error) {
      emit(
        SignInState(
          status: SignInStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}