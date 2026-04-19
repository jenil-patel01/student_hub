import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/group_model.dart';
import '../models/resource_model.dart';
import '../providers/app_provider.dart';
import '../routes/app_routes.dart';

class _ResourceColors {
  static const page = Color(0xFFEFF2F7);
  static const topBarStart = Color(0xFF2B78DF);
  static const topBarEnd = Color(0xFF2A67D1);
  static const card = Colors.white;
  static const border = Color(0xFFD7E1ED);
  static const primaryText = Color(0xFF1D3557);
  static const secondaryText = Color(0xFF607A9B);
  static const ctaStart = Color(0xFF31B1C8);
  static const ctaEnd = Color(0xFF1088B8);
}

class ResourceListScreen extends StatelessWidget {
  final GroupModel? group;

  const ResourceListScreen({super.key, this.group});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final resourcesStream = group == null
        ? FirebaseFirestore.instance
            .collection('resources')
            .orderBy('createdAt', descending: true)
            .snapshots()
            .map(
              (snapshot) =>
                  snapshot.docs.map(ResourceModel.fromFirestore).toList(),
            )
        : provider.watchResources(group!.id);

    return Scaffold(
      backgroundColor: _ResourceColors.page,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_ResourceColors.topBarStart, _ResourceColors.topBarEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Text(
                      group == null ? 'Resources' : '${group!.name} Resources',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 19,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.search_rounded, color: Colors.white),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<ResourceModel>>(
                stream: resourcesStream,
                builder: (context, snapshot) {
                  final resources = snapshot.data ?? const <ResourceModel>[];
                  final resourceCount = resources.length;
                  final groupCount = resources
                      .map((resource) => resource.groupId)
                      .where((id) => id.isNotEmpty)
                      .toSet()
                      .length;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _TopInfoCard(
                              icon: Icons.description_rounded,
                              title: 'Resources',
                              value: '$resourceCount Files',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _TopInfoCard(
                              icon: Icons.groups_rounded,
                              title: 'Groups',
                              value: '$groupCount Groups',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Shared Notes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _ResourceColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (resources.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _ResourceColors.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _ResourceColors.border),
                          ),
                          child: const Text(
                            'No resources yet.',
                            style: TextStyle(color: _ResourceColors.secondaryText),
                          ),
                        )
                      else
                        ...resources.map(
                          (resource) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ResourceTile(
                              resource: resource,
                              onTap: () => _openResource(context, resource.fileUrl),
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: const LinearGradient(
                              colors: [_ResourceColors.ctaStart, _ResourceColors.ctaEnd],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1088B8).withValues(alpha: 0.28),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.addResource,
                              arguments: group,
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(
                              'Add New Resource',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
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
  if (uri == null || (!uri.hasScheme)) {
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

class _TopInfoCard extends StatelessWidget {
  const _TopInfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 74),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: _ResourceColors.card,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _ResourceColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: _ResourceColors.primaryText, size: 23),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ResourceColors.primaryText,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: _ResourceColors.secondaryText,
                    fontSize: 13,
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

class _ResourceTile extends StatelessWidget {
  const _ResourceTile({required this.resource, required this.onTap});

  final ResourceModel resource;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPdf = resource.type == 'PDF';
    final iconBackground = isPdf ? const Color(0xFFEF4444) : const Color(0xFF336DDE);
    final iconData = isPdf ? Icons.picture_as_pdf_rounded : Icons.link_rounded;
    final meta = '${resource.type} · by ${resource.uploadedBy.isEmpty ? 'user' : resource.uploadedBy}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: _ResourceColors.card,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: _ResourceColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(iconData, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resource.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ResourceColors.primaryText,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ResourceColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                    if (resource.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        resource.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _ResourceColors.secondaryText,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: _ResourceColors.secondaryText),
            ],
          ),
        ),
      ),
    );
  }
}
