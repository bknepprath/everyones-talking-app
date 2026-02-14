import 'package:flutter/material.dart';

import '../repositories/user_repository.dart';
import 'profile_sheet.dart';
import 'shop_sheet.dart';
import 'subscribe_sheet.dart';

class BottomBanner extends StatelessWidget {
  const BottomBanner({
    super.key,
    required this.uid,
    required this.users,
  });

  final String uid;
  final UserRepository users;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: StreamBuilder(
        stream: users.watch(uid),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final name = profile?.displayName ?? '…';
          final coins = profile?.coins ?? 0;
          final isSubscriber = profile?.isSubscriber ?? false;

          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0B0D12),
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.08)),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '$coins Coins',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(color: Colors.white70),
                          ),
                          _Pill(
                            text: isSubscriber ? 'Subscriber' : 'Read-only',
                            color: isSubscriber
                                ? cs.primary.withOpacity(0.25)
                                : Colors.white.withOpacity(0.08),
                            borderColor: isSubscriber
                                ? cs.primary.withOpacity(0.35)
                                : Colors.white10,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!isSubscriber) ...[
                  FilledButton(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      isScrollControlled: true,
                      backgroundColor: const Color(0xFF0F121A),
                      builder: (context) =>
                          SubscribeSheet(uid: uid, users: users),
                    ),
                    child: const Text('Subscribe'),
                  ),
                  const SizedBox(width: 10),
                ],
                FilledButton.tonalIcon(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    backgroundColor: const Color(0xFF0F121A),
                    builder: (context) => ProfileSheet(uid: uid, users: users),
                  ),
                  icon: const Icon(Icons.person_rounded),
                  label: const Text('Profile'),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: cs.primary),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    backgroundColor: const Color(0xFF0F121A),
                    builder: (context) => ShopSheet(uid: uid, users: users),
                  ),
                  icon: const Icon(Icons.local_mall_rounded),
                  label: const Text('Shop'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.color,
    required this.borderColor,
  });

  final String text;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: Colors.white70),
      ),
    );
  }
}

