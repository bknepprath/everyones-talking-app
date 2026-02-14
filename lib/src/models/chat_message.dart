import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.uid,
    required this.displayName,
    required this.createdAt,
    required this.likes,
    required this.coinBoosts,
    required this.weight,
    required this.pinnedUntil,
  });

  final String id;
  final String text;
  final String uid;
  final String displayName;
  final DateTime? createdAt;
  final int likes;
  final int coinBoosts;
  final int weight;
  final DateTime? pinnedUntil;

  static ChatMessage fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final ts = data['createdAt'];
    final createdAt =
        (ts is Timestamp) ? ts.toDate() : (ts is DateTime) ? ts : null;
    final pinnedTs = data['pinnedUntil'];
    final pinnedUntil =
        (pinnedTs is Timestamp) ? pinnedTs.toDate() : (pinnedTs is DateTime) ? pinnedTs : null;

    return ChatMessage(
      id: doc.id,
      text: (data['text'] as String?)?.trim() ?? '',
      uid: (data['uid'] as String?) ?? '',
      displayName: (data['displayName'] as String?) ?? 'Someone',
      createdAt: createdAt,
      likes: (data['likes'] as num?)?.toInt() ?? 0,
      coinBoosts: (data['coinBoosts'] as num?)?.toInt() ?? 0,
      weight: (data['weight'] as num?)?.toInt() ?? 0,
      pinnedUntil: pinnedUntil,
    );
  }
}

