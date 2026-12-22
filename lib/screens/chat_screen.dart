import 'dart:math';

import 'package:flutter/material.dart';

import '../data/sample_messages.dart';
import '../models/chat_message.dart';
import '../services/message_storage_service.dart';
import '../services/translation_service.dart';
import '../widgets/chat_header.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_composer.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    required this.isDarkMode,
    required this.onToggleTheme,
    this.storageService,
    this.translationService,
    super.key,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final MessageStorageService? storageService;
  final TranslationService? translationService;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final MessageStorageService _storageService;
  late final TranslationService _translationService;
  late final bool _ownsTranslationService;

  List<ChatMessage> _messages = buildSampleMessages();
  int _nextMessageId = 6;
  bool _canSend = false;

  int get _unreadCount =>
      _messages.where((message) => !message.isMe && !message.isRead).length;

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? const MessageStorageService();
    _ownsTranslationService = widget.translationService == null;
    _translationService = widget.translationService ?? TranslationService();
    _textController.addListener(_handleComposerChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLatest(animate: false);
    });
    _loadSavedMessages();
  }

  @override
  void dispose() {
    _textController.removeListener(_handleComposerChanged);
    _textController.dispose();
    _scrollController.dispose();
    if (_ownsTranslationService) {
      _translationService.dispose();
    }
    super.dispose();
  }

  void _handleComposerChanged() {
    final canSendNow = _textController.text.trim().isNotEmpty;
    if (canSendNow != _canSend) {
      setState(() {
        _canSend = canSendNow;
      });
    }
  }

  Future<void> _loadSavedMessages() async {
    final saved = await _storageService.loadMessages();
    if (!mounted || saved == null || saved.isEmpty) {
      return;
    }

    final maxId = saved.map((message) => message.id).reduce(max);
    setState(() {
      _messages = saved;
      _nextMessageId = maxId + 1;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLatest(animate: false);
    });
  }

  void _persistMessages() {
    _storageService.saveMessages(_messages);
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      return;
    }

    final messageId = _nextMessageId;
    setState(() {
      _messages.add(
        ChatMessage(
          id: messageId,
          sender: 'Me',
          englishText: text,
          teluguText: null,
          isMe: true,
          sentAt: DateTime.now(),
          isRead: true,
        ),
      );
      _nextMessageId++;
      _canSend = false;
      _textController.clear();
    });

    _persistMessages();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLatest();
    });

    _fetchTranslationForMessage(messageId, text);
  }

  Future<void> _fetchTranslationForMessage(int messageId, String text) async {
    final translated = await _translationService.translateToTelugu(text);
    if (!mounted || translated == null) {
      return;
    }

    final index = _messages.indexWhere((message) => message.id == messageId);
    if (index == -1) {
      return;
    }

    setState(() {
      _messages[index] = _messages[index].copyWith(teluguText: translated);
    });
    _persistMessages();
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
    _persistMessages();
  }

  void _markMessageRead(int messageId) {
    final index = _messages.indexWhere((message) => message.id == messageId);
    if (index == -1 || _messages[index].isRead) {
      return;
    }

    setState(() {
      _messages[index] = _messages[index].copyWith(isRead: true);
    });
    _persistMessages();
  }

  void _markAllRead() {
    if (_unreadCount == 0) {
      return;
    }

    setState(() {
      _messages = _messages
          .map(
            (message) =>
                message.isRead ? message : message.copyWith(isRead: true),
          )
          .toList();
    });
    _persistMessages();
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
                  unreadCount: _unreadCount,
                  onMarkAllRead: _markAllRead,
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
                        onTap: !message.isMe && !message.isRead
                            ? () => _markMessageRead(message.id)
                            : null,
                      );
                    },
                  ),
                ),
                MessageComposer(
                  controller: _textController,
                  canSend: _canSend,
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
