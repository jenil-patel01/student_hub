import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'services/firestore_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.debug,
  );
  runApp(const _LiveVerifyApp());
}

class _LiveVerifyApp extends StatefulWidget {
  const _LiveVerifyApp();

  @override
  State<_LiveVerifyApp> createState() => _LiveVerifyAppState();
}

class _LiveVerifyAppState extends State<_LiveVerifyApp> {
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _runVerification();
  }

  void _log(String message) {
    debugPrint(message);
    if (!mounted) return;
    setState(() => _logs.add(message));
  }

  Future<void> _runVerification() async {
    final auth = FirebaseAuth.instance;
    final firestore = FirestoreService();
    final storage = StorageService();

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final email = 'e2e_$stamp@studyhub.dev';
    const password = 'Test@12345';
    final groupName = 'E2E Group $stamp';

    String? uid;
    String? groupId;

    try {
      _log('START live verification');

      final signup = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 25));
      uid = signup.user?.uid;
      _log('PASS signup: $email');

      await auth.signOut();
      _log('PASS logout after signup');

      final login = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 25));
      uid = login.user?.uid;
      _log('PASS login');

      if (uid == null) {
        throw StateError('UID is null after login');
      }

      groupId = await firestore.createGroup(
        name: groupName,
        description: 'Live verification group',
        tags: const ['e2e', 'flutter'],
        creatorId: uid,
      ).timeout(const Duration(seconds: 25));
      _log('PASS group create: $groupId');

      await firestore
          .leaveGroup(groupId: groupId, userId: uid)
          .timeout(const Duration(seconds: 25));
      _log('PASS group leave');

      await firestore
          .joinGroup(groupId: groupId, userId: uid)
          .timeout(const Duration(seconds: 25));
      _log('PASS group join');

      await firestore
          .addPost(
        groupId: groupId,
        userId: uid,
        userName: 'E2E User',
        content: 'Live post check at $stamp',
      )
          .timeout(const Duration(seconds: 25));
      _log('PASS post add');

      final fileUrl = await storage.uploadResourceBytes(
        bytes: Uint8List.fromList('E2E resource file'.codeUnits),
        filename: 'e2e_$stamp.txt',
        userId: uid,
      ).timeout(const Duration(seconds: 25));
      _log('PASS storage upload');

      await firestore
          .addResource(
        groupId: groupId,
        title: 'E2E Resource $stamp',
        description: 'Resource upload verification',
        fileUrl: fileUrl,
        uploadedBy: 'E2E User',
        uploadedById: uid,
      )
          .timeout(const Duration(seconds: 25));
      _log('PASS resource add metadata');

      _log('SUCCESS all checks passed');
    } catch (e, st) {
      _log('FAIL: $e');
      _log(st.toString());
    } finally {
      await auth.signOut();
      _log('END live verification');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Live Verify Runner')),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: _logs.length,
          itemBuilder: (context, index) => Text(_logs[index]),
        ),
      ),
    );
  }
}
