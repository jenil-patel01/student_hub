import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../routes/app_routes.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final items = provider.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'No notifications yet.',
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  onTap: () async {
                    if (!item.isRead) {
                      await provider.markNotificationAsRead(item.id);
                    }
                    if (!context.mounted) return;
                    if (item.groupId != null && item.groupId!.isNotEmpty) {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.groupChat,
                        arguments: {
                          'groupId': item.groupId,
                          'groupName': item.groupName ?? 'Group Chat',
                        },
                      );
                    }
                  },
                  leading: CircleAvatar(
                    backgroundColor:
                        item.isRead ? const Color(0xFFE7EDF5) : const Color(0xFFD9EEFF),
                    child: Icon(
                      _iconForType(item.type),
                      color: item.isRead ? const Color(0xFF5D6E80) : const Color(0xFF1E78C4),
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  subtitle: Text('${item.body}\n${_timeAgo(item.createdAt)}'),
                  isThreeLine: true,
                  trailing: item.isRead
                      ? null
                      : const Icon(
                          Icons.brightness_1,
                          size: 10,
                          color: Color(0xFF1E78C4),
                        ),
                );
              },
            ),
    );
  }

  static IconData _iconForType(String type) {
    switch (type) {
      case 'group_join_request':
        return Icons.person_add_alt_1_rounded;
      case 'group_join_approved':
        return Icons.check_circle_rounded;
      case 'group_join_declined':
        return Icons.cancel_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }
  static String _timeAgo(DateTime? dateTime) {
    if (dateTime == null) return 'Just now';

    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
