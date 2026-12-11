import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/store_settings.dart';

class SettingsService {
  SettingsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _firestore.collection('settings').doc('store');

  Stream<StoreSettings> watchSettings() {
    return _doc.snapshots().map((snap) {
      if (!snap.exists) return StoreSettings.defaults;
      return StoreSettings.fromDoc(snap);
    });
  }

  Future<void> saveSettings(StoreSettings settings) async {
    if (settings.storeName.trim().isEmpty) {
      throw StateError('Do‘kon nomi majburiy.');
    }
    if (settings.maxSpins < 0) {
      throw StateError('maxSpins manfiy bo‘lishi mumkin emas.');
    }
    await _doc.set(settings.toMap(), SetOptions(merge: true));
  }
}
