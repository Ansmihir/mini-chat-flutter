class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.englishText,
    required this.teluguText,
    required this.isMe,
    required this.sentAt,
    this.isTranslated = false,
    this.isRead = true,
  });

  final int id;
  final String sender;
  final String englishText;
  final String? teluguText;
  final bool isMe;
  final DateTime sentAt;
  final bool isTranslated;
  final bool isRead;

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

  ChatMessage copyWith({String? teluguText, bool? isTranslated, bool? isRead}) {
    return ChatMessage(
      id: id,
      sender: sender,
      englishText: englishText,
      teluguText: teluguText ?? this.teluguText,
      isMe: isMe,
      sentAt: sentAt,
      isTranslated: isTranslated ?? this.isTranslated,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender,
      'englishText': englishText,
      'teluguText': teluguText,
      'isMe': isMe,
      'sentAt': sentAt.toIso8601String(),
      'isTranslated': isTranslated,
      'isRead': isRead,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int,
      sender: json['sender'] as String,
      englishText: json['englishText'] as String,
      teluguText: json['teluguText'] as String?,
      isMe: json['isMe'] as bool,
      sentAt: DateTime.parse(json['sentAt'] as String),
      isTranslated: json['isTranslated'] as bool? ?? false,
      isRead: json['isRead'] as bool? ?? true,
    );
  }
}
