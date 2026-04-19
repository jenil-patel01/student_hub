import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final List<String> joinedGroups;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.joinedGroups,
  });

  List<String> get joinedGroupIds => joinedGroups;

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserModel(
      id: doc.id,
      name: (data['name'] as String?) ?? 'Student',
      email: (data['email'] as String?) ?? '',
      joinedGroups: List<String>.from((data['joinedGroups'] as List?) ?? const []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'joinedGroups': joinedGroups,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
