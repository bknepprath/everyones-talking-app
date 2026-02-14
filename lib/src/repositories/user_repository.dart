import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../models/user_profile.dart';

class UserRepository {
  UserRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  DocumentReference<Map<String, dynamic>> _ref(String uid) =>
      _firestore.collection('users').doc(uid);

  Stream<UserProfile> watch(String uid) {
    return _ref(uid).snapshots().map((doc) => UserProfile.fromDoc(uid, doc));
  }

  Future<UserProfile> get(String uid) async {
    final doc = await _ref(uid).get();
    return UserProfile.fromDoc(uid, doc);
  }

  Future<void> ensureExists(String uid) async {
    await _ref(uid).set(
      {
        'displayName': 'Anonymous',
        'coins': 0,
        'isSubscriber': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> updateDisplayName(String uid, String displayName) async {
    final name = displayName.trim();
    if (name.isEmpty) return;

    await _ref(uid).set(
      {
        'displayName': name,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> addCoins(String uid, int delta) async {
    // Coins are server-managed in production. In this app, the Shop uses a
    // dev helper to grant coins.
    if (delta <= 0) return;
    await _functions.httpsCallable('grantCoinsDev').call({'amount': delta});
  }

  /// MVP: This is a client-side flag used by the UI + rules gating.
  /// In production, set this from verified store receipts (server-side).
  Future<void> setSubscriber(String uid, bool value) async {
    await _functions.httpsCallable('setSubscriberDev').call({'value': value});
  }
}

