import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../models/group_model.dart';
import '../providers/app_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class AddResourceScreen extends StatefulWidget {
  const AddResourceScreen({super.key, this.group});

  final GroupModel? group;

  @override
  State<AddResourceScreen> createState() => _AddResourceScreenState();
}

class _AddResourceScreenState extends State<AddResourceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _fileName;
  List<int>? _fileBytes;
  String? _selectedGroupId;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picked = await FilePicker.platform.pickFiles(withData: true);
    if (picked == null || picked.files.isEmpty) return;

    final file = picked.files.single;
    List<int>? bytes = file.bytes;

    if (bytes == null && !kIsWeb && file.path != null) {
      bytes = await File(file.path!).readAsBytes();
    }

    setState(() {
      _fileName = file.name;
      _fileBytes = bytes;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final targetGroupId = widget.group?.id ?? _selectedGroupId;
    if (targetGroupId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a group.')),
      );
      return;
    }

    if (_fileName == null || _fileBytes == null || _fileBytes!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a file first.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final provider = context.read<AppProvider>();
    final ok = await provider.addResource(
          groupId: targetGroupId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          fileName: _fileName!,
          fileBytes: _fileBytes!,
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ok) {
      Navigator.pop(context);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.errorMessage ?? 'Resource upload failed.'),
      ),
    );
    provider.clearError();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Resource')),
      body: SingleChildScrollView(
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
              if (widget.group == null)
                DropdownButtonFormField<String>(
                  initialValue: _selectedGroupId,
                  decoration: const InputDecoration(
                    labelText: 'Select Group',
                    prefixIcon: Icon(Icons.groups_rounded),
                  ),
                  items: context
                      .watch<AppProvider>()
                      .groups
                      .map(
                        (group) => DropdownMenuItem<String>(
                          value: group.id,
                          child: Text(group.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _selectedGroupId = value),
                ),
              if (widget.group == null) const SizedBox(height: 12),
              CustomTextField(
                controller: _titleController,
                label: 'Title',
                icon: Icons.title_rounded,
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Enter title' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _descriptionController,
                label: 'Description',
                icon: Icons.description_outlined,
                maxLines: 3,
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Enter description' : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file_rounded),
                label: Text(_fileName ?? 'Choose File'),
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: 'Upload Resource',
                icon: Icons.upload_file_outlined,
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
