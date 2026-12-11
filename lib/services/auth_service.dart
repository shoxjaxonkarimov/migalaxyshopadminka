import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/store_settings.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> get _setupRef =>
      _firestore.collection('meta').doc('setup');

  Future<bool> isAdmin(String uid) async {
    final snap = await _firestore.collection('admins').doc(uid).get();
    return snap.exists;
  }

  Stream<bool> watchIsAdmin(String uid) {
    return _firestore.collection('admins').doc(uid).snapshots().map(
          (snap) => snap.exists,
        );
  }

  /// `true` if first admin has not been created yet.
  Future<bool> needsFirstAdmin() async {
    final setup = await _setupRef.get();
    return !(setup.exists && setup.data()?['firstAdminCreated'] == true);
  }

  Stream<bool> watchNeedsFirstAdmin() {
    return _setupRef.snapshots().map((setup) {
      return !(setup.exists && setup.data()?['firstAdminCreated'] == true);
    });
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user?.uid;
    if (uid == null || !await isAdmin(uid)) {
      await _auth.signOut();
      throw StateError('Bu hisob admin emas.');
    }
    return credential;
  }

  /// Creates the first admin account from the app (no Console needed).
  Future<UserCredential> createFirstAdmin({
    required String email,
    required String password,
  }) async {
    if (!await needsFirstAdmin()) {
      throw StateError('Admin allaqachon mavjud. Oddiy kirishdan foydalaning.');
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Admin yaratilmadi.');
    }

    final batch = _firestore.batch();
    batch.set(_firestore.collection('admins').doc(user.uid), {
      'email': email.trim(),
      'role': 'admin',
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_setupRef, {
      'firstAdminCreated': true,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': user.uid,
    });
    batch.set(
      _firestore.collection('settings').doc('store'),
      {
        ...StoreSettings.defaults.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    try {
      await batch.commit();
    } catch (e) {
      await user.delete();
      rethrow;
    }

    return credential;
  }

  Future<void> signOut() => _auth.signOut();
}
