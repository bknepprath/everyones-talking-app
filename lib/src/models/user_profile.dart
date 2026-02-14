import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.coins,
    required this.isSubscriber,
  });

  final String uid;
  final String displayName;
  final int coins;
  final bool isSubscriber;

  static UserProfile fromDoc(
    String uid,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return UserProfile(
      uid: uid,
      displayName: (data['displayName'] as String?)?.trim().isNotEmpty == true
          ? (data['displayName'] as String).trim()
          : 'Anonymous',
      coins: (data['coins'] as num?)?.toInt() ?? 0,
      isSubscriber: (data['isSubscriber'] as bool?) ?? false,
    );
  }
}

