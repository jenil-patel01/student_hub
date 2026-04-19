import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/group_model.dart';
import '../providers/app_provider.dart';
import '../routes/app_routes.dart';

class _StudyGroupColors {
  static const page = Color(0xFFEFF2F7);
  static const topBarStart = Color(0xFF2B78DF);
  static const topBarEnd = Color(0xFF2A67D1);
  static const card = Colors.white;
  static const border = Color(0xFFD7E1ED);
  static const primaryText = Color(0xFF1D3557);
  static const secondaryText = Color(0xFF607A9B);
  static const accent = Color(0xFF2A7DD3);
  static const ctaStart = Color(0xFF31B1C8);
  static const ctaEnd = Color(0xFF1088B8);
}

class GroupListScreen extends StatelessWidget {
  const GroupListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final groups = provider.groups;
    final totalMembers = groups.fold<int>(
      0,
      (sum, group) => sum + group.members.length,
    );

    return Scaffold(
      backgroundColor: _StudyGroupColors.page,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_StudyGroupColors.topBarStart, _StudyGroupColors.topBarEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        const Text(
                          'Study Groups',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 25 / 1.3,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () async {
                            final selectedGroup = await showSearch<GroupModel?>(
                              context: context,
                              delegate: _GroupSearchDelegate(groups),
                            );

                            if (selectedGroup == null || !context.mounted) return;
                            Navigator.pushNamed(
                              context,
                              AppRoutes.groupDetail,
                              arguments: selectedGroup,
                            );
                          },
                          icon: const Icon(Icons.search_rounded, color: Colors.white),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _TopInfoCard(
                          icon: Icons.groups_rounded,
                          title: 'Members',
                          value: '$totalMembers Members',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TopInfoCard(
                          icon: Icons.folder_copy_rounded,
                          title: 'Resources',
                          value: '${groups.length} Groups',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Group Discussions',
                          style: TextStyle(
                            fontSize: 22 / 1.35,
                            fontWeight: FontWeight.w800,
                            color: _StudyGroupColors.primaryText,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'See All',
                              style: TextStyle(
                                color: _StudyGroupColors.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: _StudyGroupColors.accent,
                              size: 19,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  if (groups.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _StudyGroupColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _StudyGroupColors.border),
                      ),
                      child: const Text(
                        'No groups yet. Create a new group to get started.',
                        style: TextStyle(color: _StudyGroupColors.secondaryText),
                      ),
                    )
                  else
                    ...groups.map((group) {
                      final joined = group.members.contains(provider.currentUserId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _DiscussionTile(
                          title: group.name,
                          subtitle: '${group.members.length} members',
                          details: joined ? 'Joined' : 'Tap to open',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.groupChat,
                            arguments: {
                              'groupId': group.id,
                              'groupName': group.name,
                            },
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          colors: [_StudyGroupColors.ctaStart, _StudyGroupColors.ctaEnd],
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
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.createGroup),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(
                          'Create New Group',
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
              ),
            ),
          ],
        ),
      ),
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
        color: _StudyGroupColors.card,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _StudyGroupColors.border),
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
          Icon(icon, color: _StudyGroupColors.primaryText, size: 23),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _StudyGroupColors.primaryText,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: _StudyGroupColors.secondaryText,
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

class _GroupSearchDelegate extends SearchDelegate<GroupModel?> {
  _GroupSearchDelegate(this.groups);

  final List<GroupModel> groups;

  @override
  String get searchFieldLabel => 'Search groups';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchList(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchList(context);
  }

  Widget _buildSearchList(BuildContext context) {
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = normalizedQuery.isEmpty
        ? groups
        : groups.where((group) {
            return group.name.toLowerCase().contains(normalizedQuery) ||
                group.description.toLowerCase().contains(normalizedQuery);
          }).toList();

    if (filtered.isEmpty) {
      return const Center(
        child: Text('No groups found'),
      );
    }

    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final group = filtered[index];
        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFF336DDE),
            child: Icon(Icons.menu_book_rounded, color: Colors.white),
          ),
          title: Text(group.name),
          subtitle: Text('${group.members.length} members'),
          onTap: () => close(context, group),
        );
      },
    );
  }
}

class _DiscussionTile extends StatelessWidget {
  const _DiscussionTile({
    required this.title,
    required this.subtitle,
    required this.details,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            color: _StudyGroupColors.card,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: _StudyGroupColors.border),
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
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF336DDE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _StudyGroupColors.primaryText,
                        fontWeight: FontWeight.w800,
                        fontSize: 18 / 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$subtitle • $details',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _StudyGroupColors.secondaryText,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _StudyGroupColors.secondaryText),
            ],
          ),
        ),
      ),
    );
  }
}
