import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/prize.dart';

class PrizeService {
  PrizeService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Firebase Console’dagi kolleksiya nomi.
  static const collectionName = 'sovrunlar';

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(collectionName);

  Stream<List<Prize>> watchPrizes() {
    return _col.snapshots().map((snap) {
      final list = snap.docs.map(Prize.fromDoc).toList();
      list.sort((a, b) {
        final order = a.displayOrder.compareTo(b.displayOrder);
        if (order != 0) return order;
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });
      return list;
    });
  }

  Future<void> createPrize(Prize prize) async {
    _validate(prize);
    await _col.add(prize.toMap(includeCreatedAt: true));
  }

  Future<void> updatePrize(Prize prize) async {
    _validate(prize);
    await _col.doc(prize.id).update(prize.toMap());
  }

  Future<void> deletePrize(String id) async {
    await _col.doc(id).delete();
  }

  Future<void> setActive(String id, bool active) async {
    await _col.doc(id).update({
      'active': active,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _validate(Prize prize) {
    if (prize.name.trim().isEmpty && prize.emoji.trim().isEmpty) {
      throw StateError('Sovrin nomi majburiy.');
    }
    if (prize.quantity < 0 || prize.remainingQuantity < 0) {
      throw StateError('Miqdor manfiy bo‘lishi mumkin emas.');
    }
    if (prize.remainingQuantity > prize.quantity) {
      throw StateError('Qolgan miqdor umumiy miqdordan katta.');
    }
    if (prize.probability < 0) {
      throw StateError('Ehtimollik manfiy bo‘lishi mumkin emas.');
    }
  }
}
