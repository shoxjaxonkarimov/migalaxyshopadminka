import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;
  final _uuid = const Uuid();

  static const maxBytes = 5 * 1024 * 1024;
  static const allowedExtensions = {'jpg', 'jpeg', 'png', 'webp', 'gif'};

  Future<String> uploadImage({
    required String folder,
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (bytes.lengthInBytes > maxBytes) {
      throw StateError('Rasm 5 MB dan katta bo‘lmasligi kerak.');
    }

    final ext = fileName.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      throw StateError('Faqat jpg, jpeg, png, webp, gif ruxsat etiladi.');
    }

    final objectName = '${_uuid.v4()}.$ext';
    final ref = _storage.ref().child('$folder/$objectName');
    final contentType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      _ => 'image/jpeg',
    };

    await ref.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    return ref.getDownloadURL();
  }
}
