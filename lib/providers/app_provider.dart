import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_notification_model.dart';
import '../models/chat_message_model.dart';
import '../models/group_model.dart';
import '../models/group_join_request_model.dart';
import '../models/post_model.dart';
import '../models/resource_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
	AppProvider({
		AuthService? authService,
		FirestoreService? firestoreService,
		StorageService? storageService,
	})  : _authService = authService ?? AuthService(),
				_firestoreService = firestoreService ?? FirestoreService(),
				_storageService = storageService ?? StorageService() {
		_authSub = _authService.authStateChanges().listen(_onAuthChanged);
	}

	final AuthService _authService;
	final FirestoreService _firestoreService;
	final StorageService _storageService;

	StreamSubscription? _authSub;
	StreamSubscription? _profileSub;
	StreamSubscription<List<GroupModel>>? _groupsSub;
	StreamSubscription<List<GroupModel>>? _searchSub;
	StreamSubscription<List<AppNotificationModel>>? _notificationsSub;

	UserModel? _currentUser;
	List<GroupModel> _groups = [];
	List<GroupModel> _searchGroups = [];
	List<AppNotificationModel> _notifications = [];
	bool _isAuthLoading = false;
	String? _errorMessage;
	String _searchQuery = '';

	UserModel? get currentUser => _currentUser;
	String? get currentUserId => _authService.currentUser?.uid;
	bool get isLoggedIn => currentUserId != null;
	bool get isAuthLoading => _isAuthLoading;
	String? get errorMessage => _errorMessage;
	List<GroupModel> get groups => _groups;
	List<GroupModel> get searchResults => _searchQuery.isEmpty ? _groups : _searchGroups;
	List<AppNotificationModel> get notifications => _notifications;
	int get unreadNotificationCount =>
			_notifications.where((item) => !item.isRead).length;

	Future<void> signIn({required String email, required String password}) async {
		_isAuthLoading = true;
		_errorMessage = null;
		notifyListeners();

		try {
			await _authService.signIn(email: email, password: password);
		} catch (e) {
			_errorMessage = _formatAuthError(e);
		} finally {
			_isAuthLoading = false;
			notifyListeners();
		}
	}

	Future<void> signUp({
		required String name,
		required String email,
		required String password,
	}) async {
		_isAuthLoading = true;
		_errorMessage = null;
		notifyListeners();

		try {
			await _authService.signUp(name: name, email: email, password: password);
		} catch (e) {
			_errorMessage = _formatAuthError(e);
		} finally {
			_isAuthLoading = false;
			notifyListeners();
		}
	}

	String _formatAuthError(Object error) {
		if (error is FirebaseAuthException) {
			switch (error.code) {
				case 'invalid-credential':
				case 'wrong-password':
				case 'user-not-found':
					return 'Invalid email or password';
				case 'invalid-email':
					return 'Please enter a valid email address';
				case 'user-disabled':
					return 'This account has been disabled';
				case 'email-already-in-use':
					return 'This email is already registered';
				case 'operation-not-allowed':
					return 'Email/password login is not enabled in Firebase';
				case 'network-request-failed':
					return 'Network error. Please check your internet connection';
				case 'too-many-requests':
					return 'Too many attempts. Please try again later';
				default:
					return error.message ?? 'Authentication failed. Please try again';
			}
		}
		return error.toString();
	}

	Future<void> signOut() async {
		await _authService.signOut();
	}

	Future<void> createGroup({
		required String name,
		required String description,
		required List<String> tags,
	}) async {
		final userId = currentUserId;
		if (userId == null) return;

		_errorMessage = null;
		notifyListeners();

		try {
			await _firestoreService.createGroup(
				name: name,
				description: description,
				tags: tags,
				creatorId: userId,
			);
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
		}
	}

	Future<void> toggleGroupMembership(GroupModel group) async {
		final userId = currentUserId;
		if (userId == null) return;
		final isMember = group.isMember(userId);
		try {
			if (isMember) {
				await _firestoreService.leaveGroup(groupId: group.id, userId: userId);
			} else {
				final userName = _currentUser?.name ?? 'Student';
				await _firestoreService.requestToJoinGroup(
					group: group,
					userId: userId,
					userName: userName,
				);
			}
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
		}
	}

	Future<bool> requestToJoinGroup(GroupModel group) async {
		final userId = currentUserId;
		if (userId == null) return false;

		try {
			final userName = _currentUser?.name ?? 'Student';
			await _firestoreService.requestToJoinGroup(
				group: group,
				userId: userId,
				userName: userName,
			);
			return true;
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
			return false;
		}
	}

	Future<bool> leaveGroup(GroupModel group) async {
		final userId = currentUserId;
		if (userId == null) return false;

		try {
			await _firestoreService.leaveGroup(groupId: group.id, userId: userId);
			return true;
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
			return false;
		}
	}

	Stream<String?> watchMyJoinRequestStatus(String groupId) {
		final userId = currentUserId;
		if (userId == null) return Stream.value(null);
		return _firestoreService.watchJoinRequestStatus(
			groupId: groupId,
			userId: userId,
		);
	}

	Stream<List<GroupJoinRequestModel>> watchPendingJoinRequests(String groupId) {
		return _firestoreService.watchPendingJoinRequests(groupId: groupId);
	}

	Future<bool> reviewJoinRequest({
		required GroupJoinRequestModel request,
		required bool approve,
	}) async {
		final userId = currentUserId;
		if (userId == null) return false;

		try {
			await _firestoreService.reviewJoinRequest(
				request: request,
				reviewerId: userId,
				approve: approve,
			);
			return true;
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
			return false;
		}
	}

	Future<void> markNotificationAsRead(String notificationId) async {
		try {
			await _firestoreService.markNotificationAsRead(
				notificationId: notificationId,
			);
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
		}
	}

	Stream<GroupModel> watchGroupById(String groupId) {
		return _firestoreService.watchGroupById(groupId);
	}

	Future<List<UserModel>> fetchUsersByIds(List<String> userIds) {
		return _firestoreService.fetchUsersByIds(userIds);
	}

	Future<bool> removeMemberFromGroup({
		required GroupModel group,
		required String memberId,
	}) async {
		final userId = currentUserId;
		if (userId == null) return false;
		if (group.createdBy != userId) {
			_errorMessage = 'Only the group creator can remove members.';
			notifyListeners();
			return false;
		}
		if (memberId == group.createdBy) {
			_errorMessage = 'Creator cannot be removed from the group.';
			notifyListeners();
			return false;
		}

		try {
			await _firestoreService.leaveGroup(groupId: group.id, userId: memberId);
			return true;
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
			return false;
		}
	}

	Future<bool> deleteGroupAsCreator(GroupModel group) async {
		final userId = currentUserId;
		if (userId == null) return false;
		if (group.createdBy != userId) {
			_errorMessage = 'Only the group creator can delete this group.';
			notifyListeners();
			return false;
		}

		try {
			await _firestoreService.deleteGroupWithCascade(groupId: group.id);
			return true;
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
			return false;
		}
	}

	Stream<List<ResourceModel>> watchResources(String groupId) {
		return _firestoreService.watchResources(groupId: groupId);
	}

	Stream<List<PostModel>> watchPosts(String groupId) {
		return _firestoreService.watchPosts(groupId: groupId);
	}

	Stream<List<PostModel>> watchMyRecentPosts({int limit = 6}) {
		final userId = currentUserId;
		if (userId == null) return Stream.value(const []);
		return _firestoreService.watchUserPosts(userId: userId, limit: limit);
	}

	Stream<int> watchMyResourceCount() {
		final userId = currentUserId;
		if (userId == null) return Stream.value(0);
		return _firestoreService.watchUserResourceCount(userId: userId);
	}

	Future<bool> addResource({
		required String groupId,
		required String title,
		required String description,
		required String fileName,
		required List<int> fileBytes,
	}) async {
		final userId = currentUserId;
		final userName = _currentUser?.name ?? 'Student';
		if (userId == null) return false;

		try {
			final url = await _storageService.uploadResourceBytes(
				bytes: Uint8List.fromList(fileBytes),
				filename: fileName,
				userId: userId,
			);

			await _firestoreService.addResource(
				groupId: groupId,
				title: title,
				description: description,
				fileUrl: url,
				uploadedBy: userName,
				uploadedById: userId,
			);
			return true;
		} catch (e) {
			_errorMessage = 'File upload failed. Please try again. $e';
			notifyListeners();
			return false;
		}
	}

	Future<void> addPost({required String groupId, required String content}) async {
		final userId = currentUserId;
		final userName = _currentUser?.name ?? 'Student';
		if (userId == null) return;

		try {
			await _firestoreService.addPost(
				groupId: groupId,
				userId: userId,
				userName: userName,
				content: content,
			);
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
		}
	}

	Stream<List<ChatMessageModel>> watchGroupMessages(String groupId) {
		return _firestoreService.watchGroupMessages(groupId: groupId);
	}

	Future<void> sendGroupMessage({
		required String groupId,
		required String text,
	}) async {
		final userId = currentUserId;
		final userName = _currentUser?.name ?? 'Student';
		if (userId == null) return;

		try {
			await _firestoreService.sendGroupMessage(
				groupId: groupId,
				senderId: userId,
				senderName: userName,
				text: text,
			);
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
		}
	}

	Future<bool> updateProfileName(String name) async {
		final userId = currentUserId;
		if (userId == null) return false;

		try {
			await _firestoreService.updateUserProfile(userId: userId, name: name);
			if (_currentUser != null) {
				_currentUser = UserModel(
					id: _currentUser!.id,
					name: name,
					email: _currentUser!.email,
					joinedGroups: _currentUser!.joinedGroups,
				);
				notifyListeners();
			}
			return true;
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
			return false;
		}
	}

	Future<bool> deleteCurrentAccount() async {
		final userId = currentUserId;
		if (userId == null) return false;

		try {
			await _firestoreService.deleteUserData(userId: userId);
			await _authService.deleteCurrentUser();
			return true;
		} catch (e) {
			_errorMessage = e.toString();
			notifyListeners();
			return false;
		}
	}

	void setSearchQuery(String query) {
		_searchQuery = query.trim();
		_searchSub?.cancel();
		_searchSub = _firestoreService.searchGroups(_searchQuery).listen((results) {
			_searchGroups = results;
			notifyListeners();
		});
	}

	void clearError() {
		_errorMessage = null;
		notifyListeners();
	}

	Future<void> _onAuthChanged(dynamic _) async {
		await _profileSub?.cancel();
		await _groupsSub?.cancel();
		await _notificationsSub?.cancel();

		if (currentUserId == null) {
			_currentUser = null;
			_groups = [];
			_searchGroups = [];
			_notifications = [];
			notifyListeners();
			return;
		}

		_profileSub = _authService.watchCurrentUserProfile().listen((profile) {
			_currentUser = profile;
			notifyListeners();
		});

		_groupsSub = _firestoreService.watchGroups().listen((groups) {
			_groups = groups;
			notifyListeners();
		});

		_notificationsSub =
				_firestoreService.watchNotifications(userId: currentUserId!).listen((items) {
			_notifications = items;
			notifyListeners();
		});
	}

	@override
	void dispose() {
		_authSub?.cancel();
		_profileSub?.cancel();
		_groupsSub?.cancel();
		_searchSub?.cancel();
		_notificationsSub?.cancel();
		super.dispose();
	}
}
