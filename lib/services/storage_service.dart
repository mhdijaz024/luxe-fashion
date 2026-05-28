import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> resolveImageUrl(String source) async {
    final trimmed = source.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    if (trimmed.startsWith('gs://') ||
        trimmed.startsWith('/') ||
        !trimmed.contains(':')) {
      try {
        final ref = trimmed.startsWith('gs://')
            ? _storage.refFromURL(trimmed)
            : _storage.ref(trimmed);
        return await ref.getDownloadURL();
      } catch (_) {
        return trimmed;
      }
    }

    return trimmed;
  }

  Future<String> uploadProfileImage({
    required String userId,
    required File file,
  }) async {
    final ref = _storage
        .ref()
        .child('users')
        .child(userId)
        .child('profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
    final snapshot = await ref.putFile(file);
    return await snapshot.ref.getDownloadURL();
  }

  Future<String> uploadProductImage({
    required String productId,
    required File file,
  }) async {
    final ref = _storage
        .ref()
        .child('products')
        .child(productId)
        .child('image_${DateTime.now().millisecondsSinceEpoch}.jpg');
    final snapshot = await ref.putFile(file);
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> deleteByUrl(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
    } catch (_) {
      // ignore deletion failures for missing/unknown files
    }
  }
}
