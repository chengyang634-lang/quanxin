import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubit/auth_session_cubit.dart';
import '../cubit/auth_session_state.dart';

class AuthSessionPage
    extends StatefulWidget {
  const AuthSessionPage({
    super.key,
  });

  @override
  State<AuthSessionPage> createState() {
    return _AuthSessionPageState();
  }
}

class _AuthSessionPageState
    extends State<AuthSessionPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback(
      (_) {
        if (!mounted) {
          return;
        }

        context
            .read<AuthSessionCubit>()
            .checkSession();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
        AuthSessionCubit,
        AuthSessionState>(
      listener: (context, state) {
        if (state.status ==
            AuthSessionStatus
                .authenticated) {
          context.go('/home');
          return;
        }

        if (state.status ==
            AuthSessionStatus
                .unauthenticated) {
          context.go('/sign-in');
        }
      },
      child: Scaffold(
        body: BlocBuilder<
            AuthSessionCubit,
            AuthSessionState>(
          builder: (context, state) {
            if (state.status ==
                AuthSessionStatus
                    .failure) {
              return Center(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage ??
                          '检查登录状态失败',
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    FilledButton(
                      onPressed: () {
                        context
                            .read<
                                AuthSessionCubit>()
                            .checkSession();
                      },
                      child: const Text(
                        '重试',
                      ),
                    ),
                  ],
                ),
              );
            }

            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          },
        ),
      ),
    );
  }
}