import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/chat_message_model.dart';
import '../providers/app_provider.dart';
import '../widgets/chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  final String groupId;
  final String groupName;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int _lastMessageCount = 0;
  bool _isSending = false;
  bool _isPressingSend = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final provider = context.read<AppProvider>();
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _isSending = true;
    });

    await provider.sendGroupMessage(
      groupId: widget.groupId,
      text: text,
    );

    if (!mounted) return;

    _messageController.clear();

    setState(() {
      _isSending = false;
    });

    _scheduleScrollToLatest(animated: true);
  }

  void _scheduleScrollToLatest({required bool animated}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (animated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final currentUserId = provider.currentUserId;
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;

    return Scaffold(
      backgroundColor: const Color(0xFF8A4CD8),
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: const Color(0xFF7B46CF),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.groupName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 30 / 1.6,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              '+ Live Group Discussion',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF2F2F2),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: StreamBuilder<List<ChatMessageModel>>(
                  stream: provider.watchGroupMessages(widget.groupId),
                  builder: (context, snapshot) {
                    final messages = snapshot.data ?? const [];

                    if (messages.length != _lastMessageCount) {
                      _lastMessageCount = messages.length;
                      _scheduleScrollToLatest(animated: true);
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Color(0xFF7B46CF)),
                      );
                    }

                    if (messages.isEmpty) {
                      return const _EmptyChatState();
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isCurrentUser = message.senderId == currentUserId;

                        return TweenAnimationBuilder<double>(
                          key: ValueKey(message.id),
                          duration: const Duration(milliseconds: 220),
                          tween: Tween(begin: 0, end: 1),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, 6 * (1 - value)),
                                child: child,
                              ),
                            );
                          },
                          child: ChatBubble(
                            message: message.text,
                            senderName: message.senderName,
                            timestamp: message.timestamp,
                            isCurrentUser: isCurrentUser,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              _ComposerBar(
                controller: _messageController,
                enabled: isLoggedIn,
                isSending: _isSending,
                isPressingSend: _isPressingSend,
                onTapDown: () => setState(() => _isPressingSend = true),
                onTapCancel: () => setState(() => _isPressingSend = false),
                onTapUp: () {
                  setState(() => _isPressingSend = false);
                  _sendMessage();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComposerBar extends StatelessWidget {
  const _ComposerBar({
    required this.controller,
    required this.enabled,
    required this.isSending,
    required this.isPressingSend,
    required this.onTapDown,
    required this.onTapCancel,
    required this.onTapUp,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool isSending;
  final bool isPressingSend;
  final VoidCallback onTapDown;
  final VoidCallback onTapCancel;
  final VoidCallback onTapUp;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.sentiment_satisfied_alt_rounded,
                      color: Color(0xFF7A7A7A),
                      size: 24,
                    ),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        enabled: enabled,
                        minLines: 1,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                          color: Color(0xFF424242),
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: enabled
                              ? 'Type message here...'
                              : 'Login required to send',
                          hintStyle: const TextStyle(color: Color(0xFF9B9B9B)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTapDown: enabled ? (_) => onTapDown() : null,
              onTapUp: enabled ? (_) => onTapUp() : null,
              onTapCancel: enabled ? onTapCancel : null,
              child: AnimatedScale(
                scale: isPressingSend ? 0.9 : 1,
                duration: const Duration(milliseconds: 110),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF6F2CC8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6F2CC8).withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            Icons.send_outlined,
                            color: enabled
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.4),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.chat_bubble_outline_rounded, size: 52, color: Color(0xFF9B9B9B)),
          SizedBox(height: 10),
          Text(
            'No messages yet',
            style: TextStyle(
              color: Color(0xFF5F5F5F),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Start the discussion with your study group.',
            style: TextStyle(color: Color(0xFF8C8C8C), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class GroupChatScreen extends StatelessWidget {
  const GroupChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  final String groupId;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    return ChatScreen(groupId: groupId, groupName: groupName);
  }
}
