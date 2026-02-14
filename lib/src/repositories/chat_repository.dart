import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../models/chat_message.dart';
import '../models/user_stats.dart';

class ChatRepository {
  ChatRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('global_chat');

  Stream<List<ChatMessage>> watchLatest({int limit = 200}) {
    return _col
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(ChatMessage.fromDoc).toList());
  }

  Stream<List<ChatMessage>> watchPinnedActive({int limit = 1}) {
    final now = Timestamp.fromDate(DateTime.now());
    return _col
        .where('pinnedUntil', isGreaterThan: now)
        .orderBy('pinnedUntil', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(ChatMessage.fromDoc).toList());
  }

  DocumentReference<Map<String, dynamic>> messageRef(String messageId) =>
      _col.doc(messageId);

  Future<void> send({
    required String uid,
    required String displayName,
    required String text,
  }) async {
    // Server-authoritative send (subscription gating + moderation).
    await _functions.httpsCallable('sendMessage').call({'text': text});
  }

  static const int pinThresholdWeight = 25;
  static const Duration pinBaseDuration = Duration(minutes: 20);
  static const Duration likeAdds = Duration(seconds: 20);
  static const Duration coinAdds = Duration(seconds: 60);

  Future<void> addLike({required String messageId}) async {
    await _functions
        .httpsCallable('likeMessage')
        .call({'messageId': messageId});
  }

  /// Spends 1 coin to add weight equivalent to 3 likes.
  ///
  /// This is enforced best-effort client-side; in production, do this in a
  /// server-authoritative way (e.g. Cloud Functions) to prevent tampering.
  Future<void> boostWithCoin({required String messageId}) async {
    await _functions
        .httpsCallable('boostWithCoin')
        .call({'messageId': messageId});
  }

  /// Computes lifetime engagement received on messages authored by [uid].
  /// This is a client-side aggregation (MVP).
  Future<UserStats> computeLifetimeReceivedStats({required String uid}) async {
    // Replaced by server-maintained stats (see Cloud Functions).
    // Keeping signature for UI compatibility; this now reads user.stats.
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final data = userDoc.data() ?? const <String, dynamic>{};
    final stats = (data['stats'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    return UserStats(
      messagesAuthored: (stats['messagesAuthored'] as num?)?.toInt() ?? 0,
      likesReceived: (stats['likesReceived'] as num?)?.toInt() ?? 0,
      coinBoostsReceived: (stats['coinBoostsReceived'] as num?)?.toInt() ?? 0,
      weightReceived: (stats['weightReceived'] as num?)?.toInt() ?? 0,
    );
  }
}

