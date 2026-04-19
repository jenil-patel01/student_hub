import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;
  static const List<String> _fallbackBuckets = [
    'gs://studu-e848a.firebasestorage.app',
    'gs://studu-e848a.appspot.com',
  ];

  Future<String> uploadResourceBytes({
    required Uint8List bytes,
    required String filename,
    required String userId,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final safeFilename = _sanitizeFilename(filename);
    final objectPath = 'resources/$userId/$timestamp-$safeFilename';

    final candidates = <FirebaseStorage>{
      _storage,
    };

    final appBucket = Firebase.app().options.storageBucket;
    if (appBucket != null && appBucket.isNotEmpty) {
      candidates.add(FirebaseStorage.instanceFor(bucket: 'gs://$appBucket'));
      candidates.add(FirebaseStorage.instanceFor(bucket: appBucket));
    }

    for (final bucket in _fallbackBuckets) {
      candidates.add(FirebaseStorage.instanceFor(bucket: bucket));
    }

    FirebaseException? lastError;

    for (final storage in candidates) {
      try {
        final ref = storage.ref(objectPath);
        await ref.putData(
          bytes,
          SettableMetadata(contentType: _guessContentType(safeFilename)),
        );
        return 'storage://${ref.bucket}/$objectPath';
      } on FirebaseException catch (e) {
        lastError = e;
      }
    }

    throw lastError ??
        FirebaseException(
          plugin: 'firebase_storage',
          code: 'unknown',
          message: 'Resource upload failed for all configured buckets.',
        );
  }

  String _sanitizeFilename(String filename) {
    final cleaned = filename.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    return cleaned.isEmpty ? 'resource.bin' : cleaned;
  }

  String _guessContentType(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.doc')) return 'application/msword';
    if (lower.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    }
    if (lower.endsWith('.ppt')) return 'application/vnd.ms-powerpoint';
    if (lower.endsWith('.pptx')) {
      return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
    }
    if (lower.endsWith('.xls')) return 'application/vnd.ms-excel';
    if (lower.endsWith('.xlsx')) {
      return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    }
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.txt')) return 'text/plain';
    return 'application/octet-stream';
  }
}
