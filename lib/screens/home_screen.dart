import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/group_model.dart';
import '../models/post_model.dart';
import '../providers/app_provider.dart';
import '../routes/app_routes.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final groups = provider.groups;
    final myGroupCount = groups
        .where((group) => group.members.contains(provider.currentUserId))
        .length;
    final userName = provider.currentUser?.name ?? 'Student';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Study Hub',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1B1D29),
                  ),
                ),
                const Spacer(),
                _NotificationButton(
                  unreadCount: provider.unreadNotificationCount,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NotificationScreen()),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  child: Container(
                    height: 42,
                    width: 42,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5F6FA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: Colors.black),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [Color(0xFF59A7D9), Color(0xFF75B5DE)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    height: 82,
                    width: 82,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.school_outlined,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $userName 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38 / 2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Ready to learn something new?',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.search),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, size: 34, color: Color(0xFF454A57)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Search groups, notes...',
                        style: TextStyle(
                          color: Color(0xFF9A9CA6),
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1D2A),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 152,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _QuickActionCard(
                    label: 'Groups',
                    icon: Icons.groups_rounded,
                    iconColor: const Color(0xFF2D9CDB),
                    iconBg: const Color(0xFFDDEEFF),
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.groupList),
                  ),
                  _QuickActionCard(
                    label: 'Notes',
                    icon: Icons.menu_book_rounded,
                    iconColor: const Color(0xFF4CAF50),
                    iconBg: const Color(0xFFDFF3E1),
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.resourceList),
                  ),
                  _QuickActionCard(
                    label: 'Chat',
                    icon: Icons.chat_bubble_rounded,
                    iconColor: const Color(0xFFEF9B00),
                    iconBg: const Color(0xFFFCEBCB),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.postList),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Featured Groups',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1D2A),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: groups.isEmpty
                  ? _EmptyStateCard(
                      text: 'No groups yet. Tap + to create your first group.',
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: groups.length.clamp(0, 8),
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        return _FeaturedGroupCard(group: group);
                      },
                    ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1D2A),
                  ),
                ),
                const Spacer(),
                Text(
                  '$myGroupCount groups',
                  style: const TextStyle(
                    color: Color(0xFF8A8D99),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            StreamBuilder<List<PostModel>>(
              stream: provider.watchMyRecentPosts(limit: 6),
              builder: (context, snapshot) {
                final posts = snapshot.data ?? const [];
                if (posts.isEmpty) {
                  return _EmptyStateCard(
                    text: 'No recent activity yet. Start posting in a group.',
                  );
                }

                return Column(
                  children: posts
                      .map(
                        (post) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 42,
                                width: 42,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDDF0FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications,
                                  color: Color(0xFF3C9BE2),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      post.content,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF1B1D29),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      post.timestamp,
                                      style: const TextStyle(
                                        color: Color(0xFF8A8D99),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF6B6E78),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({
    required this.onTap,
    required this.unreadCount,
  });

  final VoidCallback onTap;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 42,
        width: 42,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Align(
              alignment: Alignment.center,
              child: Icon(
                Icons.notifications_none_rounded,
                color: Color(0xFF2A2D3A),
                size: 28,
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3B30),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 132,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 30),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF1D202D),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedGroupCard extends StatelessWidget {
  const _FeaturedGroupCard({required this.group});

  final GroupModel group;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.groupDetail,
        arguments: group,
      ),
      child: Container(
        width: 220,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 32,
              width: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFDDEEFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.groups_rounded,
                size: 18,
                color: Color(0xFF2D9CDB),
              ),
            ),
            const Spacer(),
            Text(
              group.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF11131F),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${group.memberCount} Students',
              style: const TextStyle(
                color: Color(0xFF8A8D99),
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF747785),
          fontSize: 15,
        ),
      ),
    );
  }
}
