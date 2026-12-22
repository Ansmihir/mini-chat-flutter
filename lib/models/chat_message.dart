class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.englishText,
    required this.teluguText,
    required this.isMe,
    required this.sentAt,
    this.isTranslated = false,
  });

  final int id;
  final String sender;
  final String englishText;
  final String? teluguText;
  final bool isMe;
  final DateTime sentAt;
  final bool isTranslated;

  String get displayedText {
    if (isTranslated && teluguText != null) {
      return teluguText!;
    }
    return englishText;
  }

  String get formattedTime {
    final hour = sentAt.hour % 12 == 0 ? 12 : sentAt.hour % 12;
    final minute = sentAt.minute.toString().padLeft(2, '0');
    final period = sentAt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  ChatMessage copyWith({bool? isTranslated}) {
    return ChatMessage(
      id: id,
      sender: sender,
      englishText: englishText,
      teluguText: teluguText,
      isMe: isMe,
      sentAt: sentAt,
      isTranslated: isTranslated ?? this.isTranslated,
    );
  }
}
