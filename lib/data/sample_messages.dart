import '../models/chat_message.dart';

List<ChatMessage> buildSampleMessages() {
  final now = DateTime.now();

  return [
    ChatMessage(
      id: 1,
      sender: 'Ravi',
      englishText: 'Good morning!',
      teluguText: 'శుభోదయం!',
      isMe: false,
      sentAt: now.subtract(const Duration(minutes: 12)),
      isRead: false,
    ),
    ChatMessage(
      id: 2,
      sender: 'Me',
      englishText: 'How are you?',
      teluguText: 'మీరు ఎలా ఉన్నారు?',
      isMe: true,
      sentAt: now.subtract(const Duration(minutes: 11)),
      isRead: true,
    ),
    ChatMessage(
      id: 3,
      sender: 'Ravi',
      englishText: 'I am fine, thank you.',
      teluguText: 'నేను బాగున్నాను, ధన్యవాదాలు.',
      isMe: false,
      sentAt: now.subtract(const Duration(minutes: 10)),
      isRead: false,
    ),
    ChatMessage(
      id: 4,
      sender: 'Ravi',
      englishText: 'Are you coming to the meeting?',
      teluguText: 'మీరు సమావేశానికి వస్తున్నారా?',
      isMe: false,
      sentAt: now.subtract(const Duration(minutes: 9)),
      isRead: false,
    ),
    ChatMessage(
      id: 5,
      sender: 'Me',
      englishText: 'Yes, I will be there at 10.',
      teluguText: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
      isMe: true,
      sentAt: now.subtract(const Duration(minutes: 8)),
      isRead: true,
    ),
  ];
}
