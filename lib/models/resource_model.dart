import 'package:cloud_firestore/cloud_firestore.dart';

class ResourceModel {
  final String id;
  final String groupId;
  final String title;
  final String description;
  final String fileUrl;
  final String uploadedBy;
  final String? uploadedById;
  final DateTime? createdAt;

  const ResourceModel({
    required this.id,
    required this.groupId,
    required this.title,
    required this.description,
    required this.fileUrl,
    required this.uploadedBy,
    this.uploadedById,
    this.createdAt,
  });

  String get type {
    final lower = fileUrl.toLowerCase();
    if (lower.endsWith('.pdf')) return 'PDF';
    if (lower.endsWith('.png') || lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return 'Image';
    }
    return 'Link';
  }

  factory ResourceModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawCreatedAt = data['createdAt'];
    return ResourceModel(
      id: doc.id,
      groupId: (data['groupId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      fileUrl: (data['fileUrl'] as String?) ?? '',
      uploadedBy: (data['uploadedBy'] as String?) ?? '',
      uploadedById: data['uploadedById'] as String?,
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'groupId': groupId,
      'title': title,
      'description': description,
      'fileUrl': fileUrl,
      'uploadedBy': uploadedBy,
        if (uploadedById != null) 'uploadedById': uploadedById,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }
}
