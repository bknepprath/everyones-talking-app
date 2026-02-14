import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/chat_message.dart';
import '../repositories/chat_repository.dart';
import '../repositories/user_repository.dart';
import 'like_burst.dart';

class MessageList extends StatelessWidget {
  const MessageList({
    super.key,
    required this.uid,
    required this.chat,
    required this.users,
  });

  final String uid;
  final ChatRepository chat;
  final UserRepository users;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _PinnedBanner(chat: chat),
        Expanded(
          child: StreamBuilder<List<ChatMessage>>(
            stream: chat.watchLatest(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Chat unavailable.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = snapshot.data!;
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    'Be the first to say something.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.white70),
                  ),
                );
              }

              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final msg = items[index];
                  return _MessageTile(
                    uid: uid,
                    msg: msg,
                    isMe: msg.uid == uid,
                    chat: chat,
                    users: users,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MessageTile extends StatefulWidget {
  const _MessageTile({
    required this.uid,
    required this.msg,
    required this.isMe,
    required this.chat,
    required this.users,
  });

  final String uid;
  final ChatMessage msg;
  final bool isMe;
  final ChatRepository chat;
  final UserRepository users;

  @override
  State<_MessageTile> createState() => _MessageTileState();
}

class _MessageTileState extends State<_MessageTile> {
  int _likeBurstKey = 0;

  @override
  Widget build(BuildContext context) {
    final msg = widget.msg;
    final isMe = widget.isMe;
    final cs = Theme.of(context).colorScheme;
    final baseBg =
        isMe ? cs.primary.withOpacity(0.22) : Colors.white.withOpacity(0.06);
    final border = isMe ? cs.primary.withOpacity(0.35) : Colors.white10;
    final time =
        msg.createdAt != null ? DateFormat('HH:mm').format(msg.createdAt!) : '…';

    final decoration = _evolvedDecoration(
      baseBg: baseBg,
      border: border,
      weight: msg.weight,
    );

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: _AnimatedEvolvedBackground(
        weight: msg.weight,
        border: border,
        baseBg: baseBg,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          constraints: const BoxConstraints(maxWidth: 520),
          decoration: decoration,
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      msg.displayName.isEmpty ? 'Someone' : msg.displayName,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Colors.white.withOpacity(0.9),
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    time,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white54,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                msg.text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.92),
                      height: 1.25,
                    ),
              ),
              const SizedBox(height: 8),
              StreamBuilder(
                stream: widget.users.watch(widget.uid),
                builder: (context, snapshot) {
                  final profile = snapshot.data;
                  final isSubscriber = profile?.isSubscriber ?? false;
                  final coins = profile?.coins ?? 0;

                  return Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _CountPill(
                        icon: Icons.favorite_rounded,
                        text: '${msg.likes} Likes',
                      ),
                      _CountPill(
                        icon: Icons.monetization_on_rounded,
                        text: '${msg.coinBoosts} Coin boosts',
                      ),
                      _CountPill(
                        icon: Icons.bar_chart_rounded,
                        text: 'Weight ${msg.weight}',
                      ),
                      LikeBurst(
                        burstKey: _likeBurstKey,
                        child: IconButton.filledTonal(
                          onPressed: isSubscriber
                              ? () async {
                                  setState(() => _likeBurstKey++);
                                  await widget.chat.addLike(messageId: msg.id);
                                }
                              : null,
                          icon: const Icon(Icons.favorite_rounded),
                          tooltip:
                              isSubscriber ? 'Like (free)' : 'Subscribe to Like',
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: coins >= 1
                            ? () async {
                                await widget.chat.boostWithCoin(
                                  messageId: msg.id,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.add_circle_rounded),
                        tooltip: 'Spend 1 Coin (+3 weight)',
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _evolvedDecoration({
  required Color baseBg,
  required Color border,
  required int weight,
}) {
  if (weight >= 50) {
    return BoxDecoration(
      color: baseBg,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.white.withOpacity(0.10),
          blurRadius: 22,
          spreadRadius: 1,
        ),
      ],
    );
  }
  if (weight >= 25) {
    return BoxDecoration(
      color: baseBg,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF6D5EF8).withOpacity(0.35),
          blurRadius: 18,
          spreadRadius: 1,
        ),
      ],
    );
  }
  if (weight >= 10) {
    return BoxDecoration(
      color: baseBg,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFFF3B6B).withOpacity(0.25),
          blurRadius: 14,
          spreadRadius: 1,
        ),
      ],
    );
  }
  return BoxDecoration(
    color: baseBg,
    border: Border.all(color: border),
    borderRadius: BorderRadius.circular(14),
  );
}

class _AnimatedEvolvedBackground extends StatefulWidget {
  const _AnimatedEvolvedBackground({
    required this.weight,
    required this.border,
    required this.baseBg,
    required this.child,
  });

  final int weight;
  final Color border;
  final Color baseBg;
  final Widget child;

  @override
  State<_AnimatedEvolvedBackground> createState() =>
      _AnimatedEvolvedBackgroundState();
}

class _AnimatedEvolvedBackgroundState extends State<_AnimatedEvolvedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.weight < 25) return widget.child;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        final isRainbow = widget.weight >= 50;
        final colors = isRainbow
            ? const [
                Color(0xFFFF3B6B),
                Color(0xFFFFC107),
                Color(0xFF00E5FF),
                Color(0xFF6D5EF8),
                Color(0xFF2EFFA1),
                Color(0xFFFF3B6B),
              ]
            : const [
                Color(0xFF6D5EF8),
                Color(0xFFFF3B6B),
                Color(0xFF00E5FF),
                Color(0xFF6D5EF8),
              ];

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, -1),
              end: Alignment(1 - 2 * t, 1),
              colors: colors.map((c) => c.withOpacity(isRainbow ? 0.22 : 0.14)).toList(),
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _PinnedBanner extends StatefulWidget {
  const _PinnedBanner({required this.chat});

  final ChatRepository chat;

  @override
  State<_PinnedBanner> createState() => _PinnedBannerState();
}

class _PinnedBannerState extends State<_PinnedBanner> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ChatMessage>>(
      stream: widget.chat.watchPinnedActive(),
      builder: (context, snapshot) {
        final pinned = snapshot.data?.isNotEmpty == true
            ? snapshot.data!.first
            : null;
        final until = pinned?.pinnedUntil;
        if (pinned == null || until == null) return const SizedBox.shrink();

        final total = ChatRepository.pinBaseDuration.inSeconds.toDouble();
        final remaining = until.difference(_now).inSeconds;
        if (remaining <= 0) return const SizedBox.shrink();
        final progress = (remaining / total).clamp(0.0, 1.0);

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            border: Border.all(color: Colors.white10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.push_pin_rounded, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pinned hype',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    '${remaining}s',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                pinned.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.white.withOpacity(0.92)),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.06),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white70),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

