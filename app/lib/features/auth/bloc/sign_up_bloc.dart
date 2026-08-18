import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import 'sign_up_event.dart';
import 'sign_up_state.dart';

class SignUpBloc
    extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository,
        super(
          const SignUpState(),
        ) {
    on<SignUpSubmitted>(
      _onSubmitted,
    );
  }

  final AuthRepository _authRepository;

  Future<void> _onSubmitted(
    SignUpSubmitted event,
    Emitter<SignUpState> emit,
  ) async {
    emit(
      const SignUpState(
        status: SignUpStatus.loading,
      ),
    );

    try {
      await _authRepository.register(
        username: event.username,
        email: event.email,
        password: event.password,
      );

      emit(
        const SignUpState(
          status: SignUpStatus.success,
        ),
      );
    } catch (error) {
      emit(
        SignUpState(
          status: SignUpStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}