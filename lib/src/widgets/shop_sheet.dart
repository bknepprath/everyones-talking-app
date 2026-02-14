import 'package:flutter/material.dart';

import '../repositories/user_repository.dart';

class ShopSheet extends StatefulWidget {
  const ShopSheet({
    super.key,
    required this.uid,
    required this.users,
  });

  final String uid;
  final UserRepository users;

  @override
  State<ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends State<ShopSheet> {
  bool _buying = false;

  Future<void> _buy(int coins) async {
    if (_buying) return;
    setState(() => _buying = true);
    try {
      // MVP: no payments yet—just increments coins (use this as a stub for IAP).
      await widget.users.addCoins(widget.uid, coins);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: StreamBuilder(
        stream: widget.users.watch(widget.uid),
        builder: (context, snapshot) {
          final coins = snapshot.data?.coins ?? 0;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Shop',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Balance: $coins Coins',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              _CoinPackTile(
                title: '+100 Coins',
                subtitle: 'Starter pack',
                onBuy: _buying ? null : () => _buy(100),
              ),
              const SizedBox(height: 10),
              _CoinPackTile(
                title: '+500 Coins',
                subtitle: 'Best value (for now)',
                onBuy: _buying ? null : () => _buy(500),
              ),
              const SizedBox(height: 10),
              _CoinPackTile(
                title: '+1200 Coins',
                subtitle: 'Whale mode',
                onBuy: _buying ? null : () => _buy(1200),
              ),
              const SizedBox(height: 14),
              Text(
                'MVP note: this is a stub for in-app purchases. Next step is to replace these buttons with App Store / Play Billing flows and verify purchases server-side.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.white60),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CoinPackTile extends StatelessWidget {
  const _CoinPackTile({
    required this.title,
    required this.subtitle,
    required this.onBuy,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBuy;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: const Icon(Icons.monetization_on_rounded),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: FilledButton(
          onPressed: onBuy,
          child: const Text('Buy'),
        ),
      ),
    );
  }
}

