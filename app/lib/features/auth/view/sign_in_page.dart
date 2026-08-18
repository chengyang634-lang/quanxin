import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/sign_in_bloc.dart';
import '../bloc/sign_in_event.dart';
import '../bloc/sign_in_state.dart';
import '../cubit/auth_session_cubit.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
  });

  @override
  State<SignInPage> createState() {
    return _SignInPageState();
  }
}

class _SignInPageState
    extends State<SignInPage> {
  final _emailController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  void _submit() {
    context.read<SignInBloc>().add(
          SignInSubmitted(
            email: _emailController.text,
            password:
                _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
        SignInBloc,
        SignInState>(
      listener: (context, state) {
        if (state.status ==
            SignInStatus.success) {
          final session = state.session;

          if (session == null) {
            return;
          }

          context
              .read<AuthSessionCubit>()
              .setSession(session);

          context.go('/home');
          return;
        }

        if (state.status ==
            SignInStatus.failure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ??
                    '登录失败',
              ),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('登录'),
        ),
        body: BlocBuilder<
            SignInBloc,
            SignInState>(
          builder: (context, state) {
            final isLoading =
                state.status ==
                    SignInStatus.loading;

            return Padding(
              padding:
                  const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller:
                        _emailController,
                    keyboardType:
                        TextInputType
                            .emailAddress,
                    decoration:
                        const InputDecoration(
                      labelText: '邮箱',
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextField(
                    controller:
                        _passwordController,
                    obscureText: true,
                    onSubmitted: (_) {
                      if (!isLoading) {
                        _submit();
                      }
                    },
                    decoration:
                        const InputDecoration(
                      labelText: '密码',
                    ),
                  ),
                  const SizedBox(
                    height: 24,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed:
                          isLoading
                              ? null
                              : _submit,
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              '登录',
                            ),
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            context.push(
                              '/sign-up',
                            );
                          },
                    child: const Text(
                      '还没有账号？注册',
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}