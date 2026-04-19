import 'package:cloud_firestore/cloud_firestore.dart';

class GroupModel {
  final String id;
  final String name;
  final String description;
  final List<String> tags;
  final List<String> members;
  final String createdBy;

  const GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.tags,
    required this.members,
    required this.createdBy,
  });

  int get memberCount => members.length;

  bool isMember(String userId) => members.contains(userId);

  factory GroupModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return GroupModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      tags: List<String>.from((data['tags'] as List?) ?? const []),
      members: List<String>.from((data['members'] as List?) ?? const []),
      createdBy: (data['createdBy'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'tags': tags,
      'members': members,
      'createdBy': createdBy,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
