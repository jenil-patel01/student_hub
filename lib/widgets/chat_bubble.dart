import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.senderName,
    required this.timestamp,
    required this.isCurrentUser,
  });

  final String message;
  final String senderName;
  final DateTime? timestamp;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    final bubbleRadius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(isCurrentUser ? 16 : 6),
      bottomRight: Radius.circular(isCurrentUser ? 6 : 16),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isCurrentUser) ...[
            _AvatarSeed(seed: senderName),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 250),
              child: Column(
                crossAxisAlignment: isCurrentUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      senderName,
                      style: TextStyle(
                        color: const Color(0xFF7E57C2).withValues(alpha: 0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                    decoration: BoxDecoration(
                      borderRadius: bubbleRadius,
                      color: isCurrentUser
                          ? const Color(0xFFA57ADE)
                          : const Color(0xFFCFB8EC),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6D3FB2).withValues(alpha: 0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      message,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatTime(context, timestamp),
                    style: const TextStyle(
                      color: Color(0xFF8D8D8D),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isCurrentUser) ...[
            const SizedBox(width: 8),
            _AvatarSeed(seed: senderName),
          ],
        ],
      ),
    );
  }

  String _formatTime(BuildContext context, DateTime? value) {
    if (value == null) {
      return 'Sending...';
    }

    final time = TimeOfDay.fromDateTime(value);
    return time.format(context);
  }
}

class _AvatarSeed extends StatelessWidget {
  const _AvatarSeed({required this.seed});

  final String seed;

  @override
  Widget build(BuildContext context) {
    final tones = <List<Color>>[
      [const Color(0xFF5BC0EB), const Color(0xFF5472D3)],
      [const Color(0xFFFF8A80), const Color(0xFFF06292)],
      [const Color(0xFF80CBC4), const Color(0xFF26A69A)],
      [const Color(0xFFFFCC80), const Color(0xFFFFA726)],
    ];
    final colors = tones[seed.hashCode.abs() % tones.length];

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: colors),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(
        Icons.person,
        color: Colors.white,
        size: 18,
      ),
    );
  }
}
