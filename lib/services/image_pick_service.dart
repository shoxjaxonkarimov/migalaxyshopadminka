import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';

class PickedImage {
  const PickedImage({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}

/// Telefon galereyasidan (yoki webda fayl tanlash) rasm oladi.
class ImagePickService {
  ImagePickService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PickedImage?> pickFromGallery() async {
    if (kIsWeb) {
      final files = await FilePicker.pickFiles(type: FileType.image);
      if (files.isEmpty) return null;
      final file = files.first;
      final bytes = await file.readAsBytes();
      return PickedImage(bytes: bytes, fileName: file.name);
    }

    final xFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 2048,
      maxHeight: 2048,
    );
    if (xFile == null) return null;

    final bytes = await xFile.readAsBytes();
    final name = xFile.name.trim().isEmpty
        ? 'image_${DateTime.now().millisecondsSinceEpoch}.jpg'
        : xFile.name;
    return PickedImage(bytes: bytes, fileName: name);
  }
}
