import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/post_model.dart';
import '../admin_theme.dart';
import '../widgets/admin_content_card.dart';

class PostsScreen extends StatelessWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];

        return ListView(
          children: [
            AdminContentCard(
              title: 'Post Management (${docs.length})',
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : docs.isEmpty
                      ? const Text('No posts found in Firestore.')
                      : Column(
                          children: docs.map((doc) {
                            final post = PostModel.fromFirestore(doc);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AdminColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AdminColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '@${post.userName}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AdminColors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        post.timestamp,
                                        style: const TextStyle(
                                          color: AdminColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(post.content),
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    onPressed: () => _deletePost(context, doc.id),
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('Delete Post'),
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

  Future<void> _deletePost(BuildContext context, String postId) async {
    await FirebaseFirestore.instance.collection('posts').doc(postId).delete();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post deleted.')),
    );
  }
}
