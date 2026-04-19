import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';

class _CreateGroupColors {
  static const scaffold = Color(0xFFEFF2F6);
  static const appBar = Color(0xFF2D73D9);
  static const heroStart = Color(0xFF3486EE);
  static const heroEnd = Color(0xFF205FC4);
  static const card = Colors.white;
  static const border = Color(0xFFD8E1EC);
  static const primaryText = Color(0xFF183153);
  static const secondaryText = Color(0xFF5A7193);
  static const ctaStart = Color(0xFF33AFC9);
  static const ctaEnd = Color(0xFF127FBA);
}

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final tags = _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();

    await context.read<AppProvider>().createGroup(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          tags: tags,
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _CreateGroupColors.scaffold,
      appBar: AppBar(
        backgroundColor: _CreateGroupColors.appBar,
        foregroundColor: Colors.white,
        title: const Text(
          'Add Study Group',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroBanner(
                onPreviewTap: () {},
              ),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Expanded(
                    child: _TopInfoTile(
                      icon: Icons.group_rounded,
                      title: 'Members',
                      subtitle: 'Add later',
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _TopInfoTile(
                      icon: Icons.folder_copy_rounded,
                      title: 'Resources',
                      subtitle: 'Share files',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Create Group Details',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _CreateGroupColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              _FormCard(
                child: _StyledTextField(
                  controller: _nameController,
                  label: 'Group Name',
                  hintText: 'e.g. Science Hub',
                  icon: Icons.groups_2_rounded,
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Enter group name' : null,
                ),
              ),
              const SizedBox(height: 12),
              _FormCard(
                child: _StyledTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hintText: 'What will students learn in this group?',
                  icon: Icons.chat_bubble_outline_rounded,
                  maxLines: 3,
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Enter description' : null,
                ),
              ),
              const SizedBox(height: 12),
              _FormCard(
                child: _StyledTextField(
                  controller: _tagsController,
                  label: 'Tags',
                  hintText: 'physics, chemistry, math',
                  icon: Icons.sell_rounded,
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Enter tags' : null,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      colors: [_CreateGroupColors.ctaStart, _CreateGroupColors.ctaEnd],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0A7AB7).withValues(alpha: 0.32),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.add_circle_outline_rounded),
                    label: Text(
                      _isSubmitting ? 'Creating...' : 'Create New Group',
                      style: const TextStyle(
                        fontSize: 21 / 1.4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onPreviewTap});

  final VoidCallback onPreviewTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [_CreateGroupColors.heroStart, _CreateGroupColors.heroEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Design Your Study Community',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: onPreviewTap,
                icon: const Icon(Icons.visibility_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Create a hub for discussions, notes and collaboration.',
            style: TextStyle(color: Color(0xFFE3F0FF), fontSize: 13),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Icon(Icons.science_rounded, color: Colors.white, size: 36),
              Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 36),
              Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 36),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopInfoTile extends StatelessWidget {
  const _TopInfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _CreateGroupColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _CreateGroupColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: _CreateGroupColors.appBar, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _CreateGroupColors.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _CreateGroupColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _CreateGroupColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _CreateGroupColors.border),
      ),
      child: child,
    );
  }
}

class _StyledTextField extends StatelessWidget {
  const _StyledTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.icon,
    required this.validator,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData icon;
  final int maxLines;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        color: _CreateGroupColors.primaryText,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: _CreateGroupColors.appBar),
        labelStyle: const TextStyle(color: _CreateGroupColors.secondaryText),
        hintStyle: const TextStyle(color: _CreateGroupColors.secondaryText),
        filled: true,
        fillColor: const Color(0xFFF6FAFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _CreateGroupColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _CreateGroupColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _CreateGroupColors.appBar, width: 1.4),
        ),
      ),
    );
  }
}
