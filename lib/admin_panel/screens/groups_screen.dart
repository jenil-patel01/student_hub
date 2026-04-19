import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../admin_theme.dart';
import '../widgets/admin_content_card.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('groups')
          .orderBy('name')
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];

        return ListView(
          children: [
            AdminContentCard(
              title: 'Group Management (${docs.length})',
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : docs.isEmpty
                      ? const Text('No groups found in Firestore.')
                      : Column(
                          children: docs.map((doc) {
                            final data = doc.data();
                            final name = (data['name'] as String?) ?? 'Untitled Group';
                            final tags = List<String>.from((data['tags'] as List?) ?? const []);
                            final members =
                                List<String>.from((data['members'] as List?) ?? const []);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: AdminColors.background,
                                border: Border.all(color: AdminColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: tags.isEmpty
                                        ? const [Chip(label: Text('No tags'))]
                                        : tags.map((tag) => Chip(label: Text(tag))).toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${members.length} members',
                                    style: const TextStyle(
                                      color: AdminColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  OutlinedButton.icon(
                                    onPressed: () => _deleteGroup(context, doc.id),
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('Delete Group'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AdminColors.danger,
                                      side: const BorderSide(color: AdminColors.danger),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteGroup(BuildContext context, String groupId) async {
    final firestore = FirebaseFirestore.instance;

    final posts = await firestore
        .collection('posts')
        .where('groupId', isEqualTo: groupId)
        .get();
    for (final doc in posts.docs) {
      await doc.reference.delete();
    }

    final resources = await firestore
        .collection('resources')
        .where('groupId', isEqualTo: groupId)
        .get();
    for (final doc in resources.docs) {
      await doc.reference.delete();
    }

    await firestore.collection('groups').doc(groupId).delete();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Group and related data deleted.')),
    );
  }
}
