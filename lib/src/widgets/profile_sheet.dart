import 'package:flutter/material.dart';

import '../repositories/chat_repository.dart';
import '../repositories/user_repository.dart';

class ProfileSheet extends StatefulWidget {
  const ProfileSheet({
    super.key,
    required this.uid,
    required this.users,
  });

  final String uid;
  final UserRepository users;

  @override
  State<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<ProfileSheet> {
  final _controller = TextEditingController();
  final _chat = ChatRepository();
  bool _saving = false;
  bool _loadingStats = false;
  Object? _statsError;
  int? _likesReceived;
  int? _coinBoostsReceived;
  int? _weightReceived;
  int? _messagesAuthored;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.users.updateDisplayName(widget.uid, _controller.text);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: StreamBuilder(
        stream: widget.users.watch(widget.uid),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final name = profile?.displayName ?? 'Anonymous';
          final coins = profile?.coins ?? 0;
          final isSubscriber = profile?.isSubscriber ?? false;

          if (_controller.text.isEmpty) {
            _controller.text = name;
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'UID: ${widget.uid}',
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.monetization_on_rounded),
                  const SizedBox(width: 8),
                  Text(
                    '$coins Coins',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    isSubscriber ? Icons.verified_rounded : Icons.lock_rounded,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isSubscriber ? 'Subscriber' : 'Read-only',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Display name',
                  hintText: 'e.g. Bri, Alex, etc.',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Stats',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (_statsError != null)
                Text(
                  'Failed to load stats: $_statsError',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.redAccent),
                ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _StatChip(
                    label: 'Messages',
                    value: _messagesAuthored?.toString() ?? '—',
                  ),
                  _StatChip(
                    label: 'Likes received',
                    value: _likesReceived?.toString() ?? '—',
                  ),
                  _StatChip(
                    label: 'Coin boosts received',
                    value: _coinBoostsReceived?.toString() ?? '—',
                  ),
                  _StatChip(
                    label: 'Total weight received',
                    value: _weightReceived?.toString() ?? '—',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _loadingStats
                      ? null
                      : () async {
                          setState(() {
                            _loadingStats = true;
                            _statsError = null;
                          });
                          try {
                            final stats = await _chat
                                .computeLifetimeReceivedStats(uid: widget.uid);
                            if (!mounted) return;
                            setState(() {
                              _messagesAuthored = stats.messagesAuthored;
                              _likesReceived = stats.likesReceived;
                              _coinBoostsReceived = stats.coinBoostsReceived;
                              _weightReceived = stats.weightReceived;
                            });
                          } catch (e) {
                            if (!mounted) return;
                            setState(() => _statsError = e);
                          } finally {
                            if (mounted) setState(() => _loadingStats = false);
                          }
                        },
                  icon: _loadingStats
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.bar_chart_rounded),
                  label: const Text('Refresh stats'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

