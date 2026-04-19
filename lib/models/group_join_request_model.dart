import 'package:cloud_firestore/cloud_firestore.dart';

class GroupJoinRequestModel {
  final String id;
  final String groupId;
  final String groupName;
  final String requesterId;
  final String requesterName;
  final String ownerId;
  final String status;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  const GroupJoinRequestModel({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.requesterId,
    required this.requesterName,
    required this.ownerId,
    required this.status,
    required this.createdAt,
    required this.reviewedAt,
  });

  bool get isPending => status == 'pending';

  factory GroupJoinRequestModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return GroupJoinRequestModel(
      id: doc.id,
      groupId: (data['groupId'] as String?) ?? '',
      groupName: (data['groupName'] as String?) ?? '',
      requesterId: (data['requesterId'] as String?) ?? '',
      requesterName: (data['requesterName'] as String?) ?? 'Student',
      ownerId: (data['ownerId'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      reviewedAt: (data['reviewedAt'] as Timestamp?)?.toDate(),
    );
  }
}
