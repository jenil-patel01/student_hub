import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../models/group_model.dart';
import '../models/post_model.dart';
import '../providers/app_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/post_card.dart';

class PostListScreen extends StatelessWidget {
  final GroupModel? group;

  const PostListScreen({super.key, this.group});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(group == null ? 'Posts' : '${group!.name} Posts'),
      ),
      body: group == null
          ? StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                final posts = snapshot.data?.docs
                        .map(PostModel.fromFirestore)
                        .toList() ??
                    const [];
                if (posts.isEmpty) {
                  return const Center(child: Text('No posts yet.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: posts.length,
                  itemBuilder: (context, index) => PostCard(post: posts[index]),
                );
              },
            )
          : StreamBuilder(
              stream: provider.watchPosts(group!.id),
              builder: (context, snapshot) {
                final posts = snapshot.data ?? const [];
                if (posts.isEmpty) {
                  return const Center(child: Text('No posts yet.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: posts.length,
                  itemBuilder: (context, index) => PostCard(post: posts[index]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(
          context,
          AppRoutes.addPost,
          arguments: group,
        ),
        child: const Icon(Icons.add_comment_outlined),
      ),
    );
  }
}
