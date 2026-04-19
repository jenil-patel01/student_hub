import 'group_model.dart';
import 'post_model.dart';
import 'resource_model.dart';
import 'user_model.dart';

class DummyData {
  static const List<GroupModel> groups = [
    GroupModel(
      id: 'g1',
      name: 'Flutter Builders',
      description: 'Build modern apps and discuss architecture.',
      tags: ['Flutter', 'Mobile'],
      members: ['u1', 'u2', 'u3'],
      createdBy: 'u1',
    ),
    GroupModel(
      id: 'g2',
      name: 'DSA Sprint',
      description: 'Daily coding practice with peer reviews.',
      tags: ['DSA', 'Coding'],
      members: ['u1', 'u4'],
      createdBy: 'u4',
    ),
  ];

  static final List<ResourceModel> resources = [
    ResourceModel(
      id: 'r1',
      groupId: 'g1',
      title: 'Widget Lifecycle Notes',
      description: 'A concise lifecycle reference guide.',
      fileUrl: 'https://example.com/flutter-lifecycle.pdf',
      uploadedBy: 'Aarav',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  static final List<PostModel> posts = [
    PostModel(
      id: 'p1',
      groupId: 'g1',
      userId: 'u2',
      userName: 'Neha',
      content: 'Sharing state management notes tonight.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  static const UserModel currentUser = UserModel(
    id: 'u1',
    name: 'Jenil Patel',
    email: 'jenil.studyhub@example.com',
    joinedGroups: ['g1', 'g2'],
  );
}
