import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotificationModel {
  final String id;
  final String recipientId;
  final String senderId;
  final String title;
  final String body;
  final String type;
  final String? groupId;
  final String? groupName;
  final String? requestId;
  final bool isRead;
  final DateTime? createdAt;

  const AppNotificationModel({
    required this.id,
    required this.recipientId,
    required this.senderId,
    required this.title,
    required this.body,
    required this.type,
    required this.groupId,
    required this.groupName,
    required this.requestId,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotificationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return AppNotificationModel(
      id: doc.id,
      recipientId: (data['recipientId'] as String?) ?? '',
      senderId: (data['senderId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      body: (data['body'] as String?) ?? '',
      type: (data['type'] as String?) ?? '',
      groupId: data['groupId'] as String?,
      groupName: data['groupName'] as String?,
      requestId: data['requestId'] as String?,
      isRead: (data['isRead'] as bool?) ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
