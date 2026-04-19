import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String groupId;
  final String userId;
  final String userName;
  final String content;
  final DateTime? createdAt;

  const PostModel({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.userName,
    required this.content,
    this.createdAt,
  });

  String get username => userName;

  String get message => content;

  String get timestamp {
    if (createdAt == null) return 'just now';
    final difference = DateTime.now().difference(createdAt!);
    if (difference.inMinutes < 1) return 'just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }

  factory PostModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawCreatedAt = data['createdAt'];
    return PostModel(
      id: doc.id,
      groupId: (data['groupId'] as String?) ?? '',
      userId: (data['userId'] as String?) ?? '',
      userName: (data['userName'] as String?) ?? 'Student',
      content: (data['content'] as String?) ?? '',
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'groupId': groupId,
      'userId': userId,
      'userName': userName,
      'content': content,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }
}
