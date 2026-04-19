import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../admin_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const _metricIcons = [
    Icons.person_outline_rounded,
    Icons.groups_2_outlined,
    Icons.folder_open_outlined,
    Icons.article_outlined,
  ];

  static const _metricColors = [
    [Color(0xFF9CD85A), Color(0xFF7BC043)],
    [Color(0xFFF45B69), Color(0xFFD83A56)],
    [Color(0xFFF9D65B), Color(0xFFF6B73C)],
    [Color(0xFF6FAEF4), Color(0xFF3A7FE0)],
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        const _DashboardHeader(),
        const SizedBox(height: 14),
        StreamBuilder<List<int>>(
          stream: _watchCounts(),
          builder: (context, snapshot) {
            final counts = snapshot.data ?? const [0, 0, 0, 0];
            final labels = const [
              'Total Users',
              'Total Groups',
              'Total Resources',
              'Total Posts',
            ];

            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final count = width >= 1100 ? 4 : 2;
                final ratio = width >= 1100 ? 1.75 : 1.15;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: labels.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: count,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: ratio,
                  ),
                  itemBuilder: (context, index) {
                    return _MetricTile(
                      title: labels[index],
                      value: counts[index].toString(),
                      trend: 'Live',
                      icon: _metricIcons[index],
                      colors: _metricColors[index],
                    );
                  },
                );
              },
            );
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AdminColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('posts')
                .orderBy('createdAt', descending: true)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              final docs = snapshot.data?.docs ?? const [];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent User Activity',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (docs.isEmpty)
                    const Text('No recent activity found.')
                  else
                    ...docs.map((doc) {
                      final data = doc.data();
                      final userName = (data['userName'] as String?) ?? 'Student';
                      final content = (data['content'] as String?) ?? '';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              color: AdminColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '$userName: $content',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Stream<List<int>> _watchCounts() {
    final users = FirebaseFirestore.instance.collection('users').snapshots();
    final groups = FirebaseFirestore.instance.collection('groups').snapshots();
    final resources =
        FirebaseFirestore.instance.collection('resources').snapshots();
    final posts = FirebaseFirestore.instance.collection('posts').snapshots();

    return users.asyncMap((userSnap) async {
      final groupSnap = await groups.first;
      final resourceSnap = await resources.first;
      final postSnap = await posts.first;
      return [
        userSnap.docs.length,
        groupSnap.docs.length,
        resourceSnap.docs.length,
        postSnap.docs.length,
      ];
    });
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WELCOME BACK',
                style: TextStyle(
                  color: AdminColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Admin Team',
                style: TextStyle(
                  color: AdminColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: AdminColors.border),
            image: const DecorationImage(
              image: NetworkImage('https://i.pravatar.cc/100?img=68'),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.trend,
    required this.icon,
    required this.colors,
  });

  final String title;
  final String value;
  final String trend;
  final IconData icon;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.95)),
          const Spacer(),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            trend,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.95),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
