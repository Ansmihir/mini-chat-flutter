import 'package:flutter/material.dart';

import '../models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.message,
    required this.onTranslate,
    this.onTap,
    super.key,
  });

  final ChatMessage message;
  final VoidCallback onTranslate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMe = message.isMe;
    final isUnread = !isMe && !message.isRead;
    final bubbleColor = isMe
        ? theme.colorScheme.primary
        : theme.brightness == Brightness.dark
        ? const Color(0xFF2C2C32)
        : const Color(0xFFE9EAF0);
    final textColor = isMe ? Colors.white : theme.colorScheme.onSurface;
    final translationAvailable = message.teluguText != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.78,
              ),
              child: GestureDetector(
                onTap: onTap,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isMe ? 20 : 5),
                      bottomRight: Radius.circular(isMe ? 5 : 20),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message.displayedText,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: textColor,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isUnread) ...[
                              Container(
                                key: ValueKey('unread-dot-${message.id}'),
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                            ],
                            Text(
                              message.formattedTime,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: textColor.withValues(alpha: 0.68),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              key: ValueKey('translate-${message.id}'),
                              onPressed: translationAvailable
                                  ? onTranslate
                                  : null,
                              style: TextButton.styleFrom(
                                foregroundColor: isMe
                                    ? Colors.white
                                    : theme.colorScheme.primary,
                                disabledForegroundColor: textColor.withValues(
                                  alpha: 0.45,
                                ),
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 24),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              ),
                              child: Text(
                                translationAvailable
                                    ? message.isTranslated
                                          ? 'English'
                                          : 'తెలుగు'
                                    : 'No translation',
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
