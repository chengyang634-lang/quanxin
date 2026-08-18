import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/sign_up_bloc.dart';
import '../bloc/sign_up_event.dart';
import '../bloc/sign_up_state.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({
    super.key,
  });

  @override
  State<SignUpPage> createState() {
    return _SignUpPageState();
  }
}

class _SignUpPageState
    extends State<SignUpPage> {
  final _usernameController =
      TextEditingController();

  final _emailController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  void _submit() {
    context.read<SignUpBloc>().add(
          SignUpSubmitted(
            username:
                _usernameController.text,
            email:
                _emailController.text,
            password:
                _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
        SignUpBloc,
        SignUpState>(
      listener: (context, state) {
        if (state.status ==
            SignUpStatus.success) {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            const SnackBar(
              content: Text(
                '注册成功，请登录',
              ),
            ),
          );

          context.go('/sign-in');
          return;
        }

        if (state.status ==
            SignUpStatus.failure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ??
                    '注册失败',
              ),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('注册'),
        ),
        body: BlocBuilder<
            SignUpBloc,
            SignUpState>(
          builder: (context, state) {
            final isLoading =
                state.status ==
                    SignUpStatus.loading;

            return Padding(
              padding:
                  const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller:
                        _usernameController,
                    decoration:
                        const InputDecoration(
                      labelText: '用户名',
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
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
                    decoration:
                        const InputDecoration(
                      labelText: '密码',
                    ),
                    onSubmitted: (_) {
                      if (!isLoading) {
                        _submit();
                      }
                    },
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
                              '注册',
                            ),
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