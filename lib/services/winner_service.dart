import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/winner.dart';

class WinnerService {
  WinnerService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('winners');

  Stream<List<Winner>> watchWinners() {
    return _col.orderBy('wonAt', descending: true).snapshots().map(
          (snap) => snap.docs.map(Winner.fromDoc).toList(),
        );
  }

  /// Marks a prize as claimed exactly once using a transaction.
  Future<void> markClaimed(String winnerId) async {
    final claimedBy = _auth.currentUser?.uid ?? 'admin-panel';

    final ref = _col.doc(winnerId);
    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw StateError('G‘olib topilmadi.');
      }
      final data = snap.data() ?? {};
      if (data['claimed'] == true) {
        throw StateError('Bu sovrin allaqachon topshirilgan.');
      }
      tx.update(ref, {
        'claimed': true,
        'claimedAt': FieldValue.serverTimestamp(),
        'claimedBy': claimedBy,
      });
    });
  }
}
