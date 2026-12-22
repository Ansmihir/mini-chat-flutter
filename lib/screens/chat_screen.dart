import 'package:flutter/material.dart';

import '../data/sample_messages.dart';
import '../models/chat_message.dart';
import '../widgets/chat_header.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_composer.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    required this.isDarkMode,
    required this.onToggleTheme,
    super.key,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = buildSampleMessages();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _nextMessageId = 6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLatest(animate: false);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _messages.add(
        ChatMessage(
          id: _nextMessageId,
          sender: 'Me',
          englishText: text,
          teluguText: null,
          isMe: true,
          sentAt: DateTime.now(),
        ),
      );
      _nextMessageId++;
      _textController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLatest();
    });
  }

  void _toggleTranslation(int messageId) {
    final messageIndex = _messages.indexWhere(
      (message) => message.id == messageId,
    );

    if (messageIndex == -1 || _messages[messageIndex].teluguText == null) {
      return;
    }

    setState(() {
      final currentMessage = _messages[messageIndex];
      _messages[messageIndex] = currentMessage.copyWith(
        isTranslated: !currentMessage.isTranslated,
      );
    });
  }

  void _scrollToLatest({bool animate = true}) {
    if (!_scrollController.hasClients) {
      return;
    }

    final latestPosition = _scrollController.position.maxScrollExtent;
    if (animate) {
      _scrollController.animateTo(
        latestPosition,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(latestPosition);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // Keeps the conversation readable on wide Chrome/desktop viewports
            // while remaining full-width on Android phones.
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                ChatHeader(
                  isDarkMode: widget.isDarkMode,
                  onToggleTheme: widget.onToggleTheme,
                ),
                Divider(
                  height: 1,
                  color: theme.dividerColor.withValues(alpha: 0.35),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return MessageBubble(
                        key: ValueKey('message-${message.id}'),
                        message: message,
                        onTranslate: () => _toggleTranslation(message.id),
                      );
                    },
                  ),
                ),
                MessageComposer(
                  controller: _textController,
                  onSend: _sendMessage,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
