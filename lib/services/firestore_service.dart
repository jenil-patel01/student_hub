import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification_model.dart';
import '../models/chat_message_model.dart';
import '../models/group_model.dart';
import '../models/group_join_request_model.dart';
import '../models/post_model.dart';
import '../models/resource_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  static const String joinRequestPending = 'pending';
  static const String joinRequestApproved = 'approved';
  static const String joinRequestRejected = 'rejected';

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _groups =>
      _firestore.collection('groups');
  CollectionReference<Map<String, dynamic>> get _resources =>
      _firestore.collection('resources');
  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
    CollectionReference<Map<String, dynamic>> get _joinRequests =>
      _firestore.collection('groupJoinRequests');
    CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  CollectionReference<Map<String, dynamic>> _messages(String groupId) {
    return _groups.doc(groupId).collection('messages');
  }

  Stream<List<GroupModel>> watchGroups() {
    return _groups
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(GroupModel.fromFirestore).toList());
  }

  Stream<List<GroupModel>> watchUserGroups(String userId) {
    return _groups
        .where('members', arrayContains: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(GroupModel.fromFirestore).toList());
  }

  Stream<GroupModel> watchGroupById(String groupId) {
    return _groups.doc(groupId).snapshots().map((doc) {
      if (!doc.exists) {
        throw StateError('Group not found.');
      }
      return GroupModel.fromFirestore(doc);
    });
  }

  Future<String> createGroup({
    required String name,
    required String description,
    required List<String> tags,
    required String creatorId,
  }) async {
    final ref = _groups.doc();
    final payload = GroupModel(
      id: ref.id,
      name: name,
      description: description,
      tags: tags,
      members: [creatorId],
      createdBy: creatorId,
    ).toFirestore();

    await ref.set({
      ...payload,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _users.doc(creatorId).set({
      'joinedGroups': FieldValue.arrayUnion([ref.id]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return ref.id;
  }

  Future<void> joinGroup({required String groupId, required String userId}) async {
    await _groups.doc(groupId).set({
      'members': FieldValue.arrayUnion([userId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _users.doc(userId).set({
      'joinedGroups': FieldValue.arrayUnion([groupId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  String joinRequestDocId({required String groupId, required String userId}) {
    return '${groupId}_$userId';
  }

  Stream<String?> watchJoinRequestStatus({
    required String groupId,
    required String userId,
  }) {
    final docId = joinRequestDocId(groupId: groupId, userId: userId);
    return _joinRequests.doc(docId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return doc.data()?['status'] as String?;
    });
  }

  Stream<List<GroupJoinRequestModel>> watchPendingJoinRequests({
    required String groupId,
  }) {
    return _joinRequests
        .where('groupId', isEqualTo: groupId)
        .where('status', isEqualTo: joinRequestPending)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map(GroupJoinRequestModel.fromFirestore)
          .toList();
      items.sort((a, b) {
        final aAt = a.createdAt;
        final bAt = b.createdAt;
        if (aAt == null && bAt == null) return 0;
        if (aAt == null) return 1;
        if (bAt == null) return -1;
        return bAt.compareTo(aAt);
      });
      return items;
    });
  }

  Future<void> requestToJoinGroup({
    required GroupModel group,
    required String userId,
    required String userName,
  }) async {
    if (group.createdBy == userId) {
      throw StateError('Group creator cannot send join request.');
    }
    if (group.members.contains(userId)) {
      throw StateError('You are already a member of this group.');
    }

    final docId = joinRequestDocId(groupId: group.id, userId: userId);
    final requestRef = _joinRequests.doc(docId);
    final ownerNotificationRef = _notifications.doc();

    await _firestore.runTransaction((tx) async {
      final existingRequest = await tx.get(requestRef);
      if (existingRequest.exists) {
        final status = existingRequest.data()?['status'] as String?;
        if (status == joinRequestPending) {
          throw StateError('Join request already pending.');
        }
      }

      tx.set(requestRef, {
        'groupId': group.id,
        'groupName': group.name,
        'requesterId': userId,
        'requesterName': userName,
        'ownerId': group.createdBy,
        'status': joinRequestPending,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      tx.set(ownerNotificationRef, {
        'recipientId': group.createdBy,
        'senderId': userId,
        'title': 'New join request',
        'body': '$userName wants to join ${group.name}.',
        'type': 'group_join_request',
        'groupId': group.id,
        'groupName': group.name,
        'requestId': docId,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> reviewJoinRequest({
    required GroupJoinRequestModel request,
    required String reviewerId,
    required bool approve,
  }) async {
    if (request.ownerId != reviewerId) {
      throw StateError('Only group owner can review join requests.');
    }

    final requestRef = _joinRequests.doc(request.id);
    final requesterNotificationRef = _notifications.doc();

    await _firestore.runTransaction((tx) async {
      final reqSnapshot = await tx.get(requestRef);
      if (!reqSnapshot.exists) {
        throw StateError('Join request not found.');
      }

      final status = reqSnapshot.data()?['status'] as String?;
      if (status != joinRequestPending) {
        throw StateError('Join request has already been reviewed.');
      }

      final nextStatus = approve ? joinRequestApproved : joinRequestRejected;
      tx.set(requestRef, {
        'status': nextStatus,
        'reviewedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (approve) {
        tx.set(_groups.doc(request.groupId), {
          'members': FieldValue.arrayUnion([request.requesterId]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        tx.set(_users.doc(request.requesterId), {
          'joinedGroups': FieldValue.arrayUnion([request.groupId]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      tx.set(requesterNotificationRef, {
        'recipientId': request.requesterId,
        'senderId': reviewerId,
        'title': approve ? 'Join request approved' : 'Join request declined',
        'body': approve
            ? 'Your request to join ${request.groupName} was approved.'
            : 'Your request to join ${request.groupName} was declined.',
        'type': approve ? 'group_join_approved' : 'group_join_declined',
        'groupId': request.groupId,
        'groupName': request.groupName,
        'requestId': request.id,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Stream<List<AppNotificationModel>> watchNotifications({
    required String userId,
  }) {
    return _notifications
        .where('recipientId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map(AppNotificationModel.fromFirestore)
          .toList();
      items.sort((a, b) {
        final aAt = a.createdAt;
        final bAt = b.createdAt;
        if (aAt == null && bAt == null) return 0;
        if (aAt == null) return 1;
        if (bAt == null) return -1;
        return bAt.compareTo(aAt);
      });
      return items;
    });
  }

  Future<void> markNotificationAsRead({required String notificationId}) {
    return _notifications.doc(notificationId).set({
      'isRead': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> leaveGroup({required String groupId, required String userId}) async {
    await _groups.doc(groupId).set({
      'members': FieldValue.arrayRemove([userId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _users.doc(userId).set({
      'joinedGroups': FieldValue.arrayRemove([groupId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<ResourceModel>> watchResources({required String groupId}) {
    return _resources
        .where('groupId', isEqualTo: groupId)
        .snapshots()
        .map((snapshot) {
      final resources = snapshot.docs.map(ResourceModel.fromFirestore).toList();
      resources.sort((a, b) {
        final aAt = a.createdAt;
        final bAt = b.createdAt;
        if (aAt == null && bAt == null) return 0;
        if (aAt == null) return 1;
        if (bAt == null) return -1;
        return bAt.compareTo(aAt);
      });
      return resources;
    });
  }

  Future<void> addResource({
    required String groupId,
    required String title,
    required String description,
    required String fileUrl,
    required String uploadedBy,
    required String uploadedById,
  }) async {
    final payload = ResourceModel(
      id: '',
      groupId: groupId,
      title: title,
      description: description,
      fileUrl: fileUrl,
      uploadedBy: uploadedBy,
      uploadedById: uploadedById,
    ).toFirestore();

    await _resources.add(payload);
  }

  Stream<int> watchUserResourceCount({required String userId}) {
    return _resources
        .where('uploadedById', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<List<PostModel>> watchPosts({required String groupId}) {
    return _posts
        .where('groupId', isEqualTo: groupId)
        .snapshots()
        .map((snapshot) {
      final posts = snapshot.docs.map(PostModel.fromFirestore).toList();
      posts.sort((a, b) {
        final aAt = a.createdAt;
        final bAt = b.createdAt;
        if (aAt == null && bAt == null) return 0;
        if (aAt == null) return 1;
        if (bAt == null) return -1;
        return bAt.compareTo(aAt);
      });
      return posts;
    });
  }

  Stream<List<PostModel>> watchUserPosts({
    required String userId,
    int limit = 6,
  }) {
    return _posts
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final posts = snapshot.docs.map(PostModel.fromFirestore).toList();
      posts.sort((a, b) {
        final aAt = a.createdAt;
        final bAt = b.createdAt;
        if (aAt == null && bAt == null) return 0;
        if (aAt == null) return 1;
        if (bAt == null) return -1;
        return bAt.compareTo(aAt);
      });
      return posts.take(limit).toList();
    });
  }

  Future<void> addPost({
    required String groupId,
    required String userId,
    required String userName,
    required String content,
  }) async {
    await _posts.add(
      PostModel(
        id: '',
        groupId: groupId,
        userId: userId,
        userName: userName,
        content: content,
      ).toFirestore(),
    );
  }

  Stream<List<ChatMessageModel>> watchGroupMessages({required String groupId}) {
    return _messages(groupId)
        .orderBy('timestamp')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(ChatMessageModel.fromFirestore).toList());
  }

  Future<void> sendGroupMessage({
    required String groupId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;

    final payload = ChatMessageModel(
      id: '',
      text: trimmedText,
      senderId: senderId,
      senderName: senderName,
      timestamp: null,
    ).toFirestore();

    await _messages(groupId).add(payload);
  }

  Stream<List<GroupModel>> searchGroups(String query) {
    if (query.trim().isEmpty) {
      return watchGroups();
    }

    final normalized = query.trim().toLowerCase();
    return _groups.snapshots().map((snapshot) {
      final groups = snapshot.docs.map(GroupModel.fromFirestore).toList();
      return groups.where((group) {
        final nameMatch = group.name.toLowerCase().contains(normalized);
        final descMatch = group.description.toLowerCase().contains(normalized);
        final tagMatch =
            group.tags.any((tag) => tag.toLowerCase().contains(normalized));
        return nameMatch || descMatch || tagMatch;
      }).toList();
    });
  }

  Future<void> updateUserProfile({
    required String userId,
    required String name,
  }) {
    return _users.doc(userId).set({
      'name': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteUserData({required String userId}) async {
    final groupsSnapshot =
        await _groups.where('members', arrayContains: userId).get();

    for (final doc in groupsSnapshot.docs) {
      await doc.reference.set({
        'members': FieldValue.arrayRemove([userId]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    final postsSnapshot = await _posts.where('userId', isEqualTo: userId).get();
    for (final doc in postsSnapshot.docs) {
      await doc.reference.delete();
    }

    await _users.doc(userId).delete();
  }

  Future<void> deleteGroupWithCascade({required String groupId}) async {
    final postsSnapshot = await _posts.where('groupId', isEqualTo: groupId).get();
    for (final doc in postsSnapshot.docs) {
      await doc.reference.delete();
    }

    final resourcesSnapshot =
        await _resources.where('groupId', isEqualTo: groupId).get();
    for (final doc in resourcesSnapshot.docs) {
      await doc.reference.delete();
    }

    final usersSnapshot =
        await _users.where('joinedGroups', arrayContains: groupId).get();
    for (final doc in usersSnapshot.docs) {
      await doc.reference.set({
        'joinedGroups': FieldValue.arrayRemove([groupId]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    await _groups.doc(groupId).delete();
  }

  Future<List<UserModel>> fetchUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return const [];

    final uniqueIds = userIds.toSet().toList();
    final users = <UserModel>[];

    for (var i = 0; i < uniqueIds.length; i += 10) {
      final end = (i + 10) > uniqueIds.length ? uniqueIds.length : i + 10;
      final batch = uniqueIds.sublist(i, end);

      final snapshot = await _users
          .where(FieldPath.documentId, whereIn: batch)
          .get();

      users.addAll(snapshot.docs.map(UserModel.fromFirestore));
    }

    final byId = {for (final user in users) user.id: user};
    return uniqueIds
        .map((id) => byId[id] ?? UserModel(id: id, name: 'Student', email: '', joinedGroups: const []))
        .toList();
  }
}
