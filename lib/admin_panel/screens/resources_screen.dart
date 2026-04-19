import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/resource_model.dart';
import '../admin_theme.dart';
import '../widgets/admin_content_card.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('resources')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];

        return ListView(
          children: [
            AdminContentCard(
              title: 'Resource Management (${docs.length})',
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : docs.isEmpty
                      ? const Text('No resources found in Firestore.')
                      : Column(
                          children: docs.map((doc) {
                            final resource = ResourceModel.fromFirestore(doc);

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
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        backgroundColor:
                                            AdminColors.primary.withValues(alpha: 0.12),
                                        child: Icon(
                                          resource.type == 'PDF'
                                              ? Icons.picture_as_pdf
                                              : Icons.link,
                                          color: AdminColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              resource.title,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${resource.type} • Uploaded by ${resource.uploadedBy}',
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () => _openResource(
                                            context,
                                            resource.fileUrl,
                                          ),
                                          icon: const Icon(Icons.open_in_new_rounded),
                                          label: const Text('Open'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () => _deleteResource(context, doc.id),
                                          icon: const Icon(Icons.delete_outline),
                                          label: const Text('Delete'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: AdminColors.danger,
                                            side: const BorderSide(color: AdminColors.danger),
                                          ),
                                        ),
                                      ),
                                    ],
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

  Future<void> _deleteResource(BuildContext context, String resourceId) async {
    await FirebaseFirestore.instance.collection('resources').doc(resourceId).delete();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resource deleted.')),
    );
  }

  Future<void> _openResource(BuildContext context, String fileUrl) async {
    final trimmed = fileUrl.trim();
    if (trimmed.isEmpty || trimmed.startsWith('pending://')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File is not ready yet. Re-upload resource.')),
      );
      return;
    }

    if (trimmed.startsWith('storage://')) {
      try {
        final uri = Uri.parse(trimmed);
        final bucket = uri.host;
        final objectPath = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
        if (bucket.isEmpty || objectPath.isEmpty) {
          throw const FormatException('Invalid storage path');
        }

        final storage = FirebaseStorage.instanceFor(bucket: 'gs://$bucket');
        final resolvedUrl = await storage.ref(objectPath).getDownloadURL();
        final launched = await launchUrl(
          Uri.parse(resolvedUrl),
          mode: LaunchMode.externalApplication,
        );
        if (!launched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open file.')),
          );
        }
        return;
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not resolve storage file URL.')),
          );
        }
        return;
      }
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid file URL.')),
      );
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open file.')),
      );
    }
  }
}
