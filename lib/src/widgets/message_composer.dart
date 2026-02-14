import 'package:flutter/material.dart';

import '../repositories/chat_repository.dart';
import '../repositories/user_repository.dart';
import 'subscribe_sheet.dart';

class MessageComposer extends StatefulWidget {
  const MessageComposer({
    super.key,
    required this.uid,
    required this.chat,
    required this.users,
  });

  final String uid;
  final ChatRepository chat;
  final UserRepository users;

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final text = _controller.text;
    if (text.trim().isEmpty) return;

    setState(() => _sending = true);
    try {
      final profile = await widget.users.get(widget.uid);
      await widget.chat.send(
        uid: widget.uid,
        displayName: profile.displayName,
        text: text,
      );
      _controller.clear();
      FocusScope.of(context).unfocus();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: StreamBuilder(
        stream: widget.users.watch(widget.uid),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final isSubscriber = profile?.isSubscriber ?? false;

          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      border: Border.all(color: Colors.white10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        enabled: isSubscriber && !_sending,
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => isSubscriber ? _send() : null,
                        maxLines: 4,
                        minLines: 1,
                        decoration: InputDecoration(
                          hintText: isSubscriber
                              ? 'Say something…'
                              : r'Read-only. Subscribe ($2/mo) to chat.',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (!isSubscriber)
                  IconButton.filled(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      isScrollControlled: true,
                      backgroundColor: const Color(0xFF0F121A),
                      builder: (context) =>
                          SubscribeSheet(uid: widget.uid, users: widget.users),
                    ),
                    icon: const Icon(Icons.lock_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.08),
                      foregroundColor: Colors.white,
                    ),
                    tooltip: 'Subscribe',
                  )
                else
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: Colors.white,
                    ),
                    tooltip: 'Send',
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

