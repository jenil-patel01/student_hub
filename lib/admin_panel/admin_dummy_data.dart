import 'admin_models.dart';

class AdminDummyData {
  static const metrics = [
    AdminMetric(title: 'Total Users', value: '12,480', trend: '+8.4%'),
    AdminMetric(title: 'Total Groups', value: '1,245', trend: '+4.2%'),
    AdminMetric(title: 'Total Resources', value: '8,732', trend: '+6.0%'),
    AdminMetric(title: 'Total Posts', value: '21,390', trend: '+9.1%'),
  ];

  static const recentActivity = [
    RecentActivity(
      actor: 'Ava Thompson',
      action: 'approved a Machine Learning resource upload',
      timestamp: '2 min ago',
    ),
    RecentActivity(
      actor: 'Noah Patel',
      action: 'removed a spam post from Flutter Beginners group',
      timestamp: '15 min ago',
    ),
    RecentActivity(
      actor: 'Emily Rivera',
      action: 'updated role for user: Liam Carter',
      timestamp: '28 min ago',
    ),
    RecentActivity(
      actor: 'System',
      action: 'generated weekly moderation report',
      timestamp: '1 hr ago',
    ),
  ];

  static const users = [
    ManagedUser(
      name: 'Sophia Turner',
      email: 'sophia.turner@studyhub.dev',
      role: 'Moderator',
      status: 'Active',
    ),
    ManagedUser(
      name: 'Ethan Johnson',
      email: 'ethan.johnson@studyhub.dev',
      role: 'Member',
      status: 'Suspended',
    ),
    ManagedUser(
      name: 'Mia Jackson',
      email: 'mia.jackson@studyhub.dev',
      role: 'Admin',
      status: 'Active',
    ),
    ManagedUser(
      name: 'James Kim',
      email: 'james.kim@studyhub.dev',
      role: 'Member',
      status: 'Active',
    ),
  ];

  static const groups = [
    ManagedGroup(
      name: 'Data Science Circle',
      tags: ['Python', 'Pandas', 'ML'],
      memberCount: 324,
    ),
    ManagedGroup(
      name: 'Frontend Masters Lab',
      tags: ['React', 'UI/UX', 'Web'],
      memberCount: 271,
    ),
    ManagedGroup(
      name: 'Mobile Dev Guild',
      tags: ['Flutter', 'Dart', 'Firebase'],
      memberCount: 198,
    ),
  ];

  static const resources = [
    ManagedResource(
      title: 'Advanced DSA Notes',
      type: 'PDF',
      uploadedBy: 'Noah Patel',
    ),
    ManagedResource(
      title: 'System Design Starter Kit',
      type: 'Link',
      uploadedBy: 'Sophia Turner',
    ),
    ManagedResource(
      title: 'Flutter Performance Checklist',
      type: 'PDF',
      uploadedBy: 'Mia Jackson',
    ),
  ];

  static const posts = [
    ManagedPost(
      username: 'john_doe12',
      preview: 'Can anyone share a concise roadmap for learning GraphQL?',
      date: 'Mar 26, 2026',
    ),
    ManagedPost(
      username: 'ava_builds',
      preview: 'Uploaded a reusable clean architecture folder template.',
      date: 'Mar 25, 2026',
    ),
    ManagedPost(
      username: 'liam_ux',
      preview: 'Let us review this API contract before sprint planning.',
      date: 'Mar 24, 2026',
    ),
  ];

  static const reports = [
    ManagedReport(
      kind: 'User',
      target: 'ethan.johnson@studyhub.dev',
      reason: 'Repeated abusive comments in group chats',
    ),
    ManagedReport(
      kind: 'Post',
      target: 'Post #P-4832',
      reason: 'Contains unrelated promotional content',
    ),
    ManagedReport(
      kind: 'Resource',
      target: 'Resource #R-9921',
      reason: 'Broken external link and misleading title',
    ),
  ];
}
