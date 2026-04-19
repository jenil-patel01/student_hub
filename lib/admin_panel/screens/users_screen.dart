import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../admin_theme.dart';
import '../widgets/admin_content_card.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];

        return LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 760;

            return ListView(
              children: [
                AdminContentCard(
                  title: 'User Management (${docs.length})',
                  child: snapshot.connectionState == ConnectionState.waiting
                      ? const Center(child: CircularProgressIndicator())
                      : docs.isEmpty
                          ? const Text('No users found in Firestore.')
                          : (isMobile
                              ? _buildMobileList(context, docs)
                              : _buildDesktopTable(context, docs)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDesktopTable(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AdminColors.background),
        dataRowMinHeight: 70,
        columns: const [
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Role')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Actions')),
        ],
        rows: docs.map((doc) {
          final data = doc.data();
          final name = (data['name'] as String?)?.trim();
          final email = (data['email'] as String?)?.trim();
          final role = (data['role'] as String?)?.trim() ?? 'Member';
          final status = (data['status'] as String?)?.trim() ?? 'Active';

          return DataRow(
            cells: [
              DataCell(Text((name == null || name.isEmpty) ? 'Student' : name)),
              DataCell(Text((email == null || email.isEmpty) ? '-' : email)),
              DataCell(Text(role)),
              DataCell(_StatusPill(status: status)),
              DataCell(
                OutlinedButton.icon(
                  onPressed: () => _deleteUser(context, doc.id),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.danger,
                    side: const BorderSide(color: AdminColors.danger),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMobileList(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return Column(
      children: docs.map((doc) {
        final data = doc.data();
        final name = (data['name'] as String?)?.trim();
        final email = (data['email'] as String?)?.trim();
        final role = (data['role'] as String?)?.trim() ?? 'Member';
        final status = (data['status'] as String?)?.trim() ?? 'Active';

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AdminColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (name == null || name.isEmpty) ? 'Student' : name,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text((email == null || email.isEmpty) ? '-' : email),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [Chip(label: Text(role)), _StatusPill(status: status)],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _deleteUser(context, doc.id),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Delete'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminColors.danger,
                  side: const BorderSide(color: AdminColors.danger),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _deleteUser(BuildContext context, String userId) async {
    await FirebaseFirestore.instance.collection('users').doc(userId).delete();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('User deleted from Firestore.')),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isActive = status.toLowerCase() == 'active';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive
            ? AdminColors.accent.withValues(alpha: 0.12)
            : AdminColors.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: isActive ? AdminColors.accent : AdminColors.danger,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
