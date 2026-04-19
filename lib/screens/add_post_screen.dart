import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/group_model.dart';
import '../providers/app_provider.dart';
import '../widgets/custom_button.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key, this.group});

  final GroupModel? group;

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _postController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.group == null) return;

    setState(() => _isSubmitting = true);
    await context.read<AppProvider>().addPost(
          groupId: widget.group!.id,
          content: _postController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Post')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (widget.group != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Group: ${widget.group!.name}'),
                ),
              TextFormField(
                controller: _postController,
                minLines: 4,
                maxLines: 6,
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Write a post' : null,
                decoration: const InputDecoration(
                  labelText: 'Post Message',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: 'Submit',
                icon: Icons.send_rounded,
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
