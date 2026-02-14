import 'dart:async';

import 'package:flutter/material.dart';

import '../repositories/chat_repository.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_banner.dart';
import '../widgets/message_list.dart';
import '../widgets/message_composer.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _auth = AuthService();
  final _users = UserRepository();
  final _chat = ChatRepository();

  String? _uid;
  Object? _bootError;
  bool _booting = true;

  @override
  void initState() {
    super.initState();
    unawaited(_boot());
  }

  Future<void> _boot() async {
    try {
      final user = await _auth.ensureSignedIn();
      await _users.ensureExists(user.uid);
      if (!mounted) return;
      setState(() {
        _uid = user.uid;
        _booting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _bootError = e;
        _booting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_booting) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_bootError != null || _uid == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Failed to start',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  'Make sure Firebase is configured (see README) and Anonymous Auth + Firestore are enabled.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  _bootError.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final uid = _uid!;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Everyone's Talking"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: MessageList(
              uid: uid,
              chat: _chat,
              users: _users,
            ),
          ),
          MessageComposer(
            uid: uid,
            chat: _chat,
            users: _users,
          ),
          BottomBanner(
            uid: uid,
            users: _users,
          ),
        ],
      ),
    );
  }
}

