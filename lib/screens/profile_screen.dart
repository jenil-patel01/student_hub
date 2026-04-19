import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../routes/app_routes.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;
    final joinedGroups = provider.groups
        .where((group) => group.members.contains(provider.currentUserId))
        .length;
    final totalGroups = provider.groups.length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFF1B1D29),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1B1D29),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _showEditProfileDialog(context),
                      icon: const Icon(
                        Icons.edit,
                        color: Color(0xFF2A2D3A),
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    width: 290,
                    padding: const EdgeInsets.symmetric(
                      vertical: 26,
                      horizontal: 18,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(34),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF59A7D9), Color(0xFF75B5DE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 124,
                          width: 124,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF7F7F7),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person, size: 54),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          user?.name ?? 'Student Name',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 38 / 2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'student@email.com',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.74),
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatTile(number: '$joinedGroups', label: 'Groups'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StreamBuilder<int>(
                    stream: provider.watchMyResourceCount(),
                    builder: (context, snapshot) {
                      final notesCount = snapshot.data ?? 0;
                      return _StatTile(number: '$notesCount', label: 'Notes');
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(number: '$totalGroups', label: 'All Groups'),
                ),
              ],
            ),
                const SizedBox(height: 24),
                const Text(
                  'Account',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1D2A),
                  ),
                ),
                const SizedBox(height: 12),
                _ProfileMenuTile(
                  icon: Icons.person,
                  title: 'Edit Profile',
                  onTap: () => _showEditProfileDialog(context),
                ),
                _ProfileMenuTile(
                  icon: Icons.lock,
                  title: 'Change Password',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Password flow coming soon')),
                    );
                  },
                ),
                _ProfileMenuTile(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification settings soon')),
                    );
                  },
                ),
                const SizedBox(height: 22),
                const Text(
                  'More',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1D2A),
                  ),
                ),
                const SizedBox(height: 12),
                _ProfileMenuTile(
                  icon: Icons.info,
                  title: 'About App',
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Study Hub',
                      applicationVersion: '1.0.0',
                      applicationLegalese: 'Made for collaborative learning',
                    );
                  },
                ),
                _ProfileMenuTile(
                  icon: Icons.help,
                  title: 'Help & Support',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Support channel coming soon')),
                    );
                  },
                ),
                const SizedBox(height: 8),
                _ProfileMenuTile(
                  icon: Icons.logout,
                  title: 'Logout',
                  onTap: () async {
                    await context.read<AppProvider>().signOut();
                    if (!context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.login,
                      (route) => false,
                    );
                  },
                ),
            _ProfileMenuTile(
              icon: Icons.delete_outline,
              title: 'Delete Account',
              iconColor: const Color(0xFFE53935),
              textColor: const Color(0xFFE53935),
              onTap: () => _confirmDeleteAccount(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final controller = TextEditingController(
      text: provider.currentUser?.name ?? '',
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Full name',
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isEmpty) return;

                provider.clearError();
                final ok = await provider.updateProfileName(name);
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'Profile updated'
                          : (provider.errorMessage ?? 'Failed to update profile'),
                    ),
                  ),
                );

                if (!ok) {
                  provider.clearError();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete account?'),
          content: const Text(
            'This will remove your profile and your posts from Firebase. This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) return;

    final ok = await context.read<AppProvider>().deleteCurrentAccount();
    if (!context.mounted) return;

    if (ok) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to delete account. Please login again and retry.'),
        ),
      );
    }
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B1D29),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 17,
              color: Color(0xFF8A8D99),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor = const Color(0xFF454A57),
    this.textColor = const Color(0xFF1B1D29),
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color iconColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    color: textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: iconColor, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
