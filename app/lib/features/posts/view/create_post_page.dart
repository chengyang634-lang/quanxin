import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/create_post_bloc.dart';
import '../bloc/create_post_event.dart';
import '../bloc/create_post_state.dart';

class CreatePostPage
    extends StatefulWidget {
  const CreatePostPage({
    super.key,
  });

  @override
  State<CreatePostPage> createState() {
    return _CreatePostPageState();
  }
}

class _CreatePostPageState
    extends State<CreatePostPage> {
  final _titleController =
      TextEditingController();

  final _contentController =
      TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();

    super.dispose();
  }

  void _submit() {
    context.read<CreatePostBloc>().add(
          CreatePostSubmitted(
            title:
                _titleController.text,
            content:
                _contentController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
        CreatePostBloc,
        CreatePostState>(
      listener: (context, state) {
        if (state.status ==
            CreatePostStatus.success) {
          context.pop(true);
          return;
        }

        if (state.status ==
            CreatePostStatus.failure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ??
                    '发帖失败',
              ),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            '发布帖子',
          ),
        ),
        body: BlocBuilder<
            CreatePostBloc,
            CreatePostState>(
          builder: (context, state) {
            final isLoading =
                state.status ==
                    CreatePostStatus
                        .loading;

            return Padding(
              padding:
                  const EdgeInsets.all(
                16,
              ),
              child: Column(
                children: [
                  TextField(
                    controller:
                        _titleController,
                    decoration:
                        const InputDecoration(
                      labelText: '标题',
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Expanded(
                    child: TextField(
                      controller:
                          _contentController,
                      expands: true,
                      maxLines: null,
                      minLines: null,
                      textAlignVertical:
                          TextAlignVertical
                              .top,
                      decoration:
                          const InputDecoration(
                        labelText: '正文',
                        alignLabelWithHint:
                            true,
                        border:
                            OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  SizedBox(
                    width:
                        double.infinity,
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
                                strokeWidth:
                                    2,
                              ),
                            )
                          : const Text(
                              '发布',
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