import 'package:flutter/material.dart';

import '../repositories/user_repository.dart';

class SubscribeSheet extends StatefulWidget {
  const SubscribeSheet({
    super.key,
    required this.uid,
    required this.users,
  });

  final String uid;
  final UserRepository users;

  @override
  State<SubscribeSheet> createState() => _SubscribeSheetState();
}

class _SubscribeSheetState extends State<SubscribeSheet> {
  bool _working = false;

  Future<void> _subscribe() async {
    if (_working) return;
    setState(() => _working = true);
    try {
      // MVP: This flips a Firestore flag to unlock Pay-to-Chat.
      // Replace with real store subscription purchase + receipt verification.
      await widget.users.setSubscriber(widget.uid, true);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subscribe',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            r'$2/month to send messages',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Text(
            '- View the global chat for free\n'
            '- Send messages when subscribed\n'
            '- Likes are free for subscribers\n'
            '- Non-subscribers can boost with Coins (1 Coin = 3 Likes weight)',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _working ? null : _subscribe,
              child: _working
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Subscribe $2/mo'),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'MVP note: this uses a Firestore flag. For production, wire this button to real App Store / Play subscription billing and set the flag only after verified receipts.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.white60),
          ),
        ],
      ),
    );
  }
}

