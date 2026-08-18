import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/edit_post_bloc.dart';
import '../bloc/edit_post_event.dart';
import '../bloc/edit_post_state.dart';
import '../model/post.dart';

class EditPostPage extends StatefulWidget {
  const EditPostPage({
    super.key,
    required this.post,
  });

  final Post post;

  @override
  State<EditPostPage> createState() {
    return _EditPostPageState();
  }
}

class _EditPostPageState
    extends State<EditPostPage> {
  late final TextEditingController
      _titleController;

  late final TextEditingController
      _contentController;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.post.title,
    );

    _contentController = TextEditingController(
      text: widget.post.content,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();

    super.dispose();
  }

  void _submit() {
    context.read<EditPostBloc>().add(
          EditPostSubmitted(
            postId: widget.post.id,
            title: _titleController.text,
            content: _contentController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
        EditPostBloc,
        EditPostState>(
      listener: (context, state) {
        if (state.status ==
            EditPostStatus.success) {
          context.pop(true);
          return;
        }

        if (state.status ==
            EditPostStatus.failure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ??
                    '编辑帖子失败',
              ),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('编辑帖子'),
        ),
        body: BlocBuilder<
            EditPostBloc,
            EditPostState>(
          builder: (context, state) {
            final isLoading =
                state.status ==
                    EditPostStatus.loading;

            return Padding(
              padding:
                  const EdgeInsets.all(16),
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
                          TextAlignVertical.top,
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
                              '保存修改',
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