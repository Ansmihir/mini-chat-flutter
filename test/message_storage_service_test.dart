import 'package:flutter_test/flutter_test.dart';
import 'package:mini_chat/models/chat_message.dart';
import 'package:mini_chat/services/message_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const storage = MessageStorageService();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves and loads chat messages with all fields intact', () async {
    final timestamp = DateTime(2026, 12, 22, 9, 30);
    final original = [
      ChatMessage(
        id: 1,
        sender: 'Ravi',
        englishText: 'Good morning!',
        teluguText: 'శుభోదయం!',
        isMe: false,
        sentAt: timestamp,
        isTranslated: true,
        isRead: false,
      ),
      ChatMessage(
        id: 2,
        sender: 'Me',
        englishText: 'Hello!',
        teluguText: null,
        isMe: true,
        sentAt: timestamp.add(const Duration(minutes: 1)),
        isRead: true,
      ),
    ];

    await storage.saveMessages(original);
    final loaded = await storage.loadMessages();

    expect(loaded, isNotNull);
    expect(loaded!.length, 2);
    expect(loaded[0].id, 1);
    expect(loaded[0].teluguText, 'శుభోదయం!');
    expect(loaded[0].isTranslated, isTrue);
    expect(loaded[0].isRead, isFalse);
    expect(loaded[0].sentAt, timestamp);
    expect(loaded[1].teluguText, isNull);
    expect(loaded[1].isRead, isTrue);
  });

  test('returns null on corrupted data and clears saved messages', () async {
    SharedPreferences.setMockInitialValues({
      MessageStorageService.defaultStorageKey: '{not valid json',
    });

    expect(await storage.loadMessages(), isNull);

    await storage.saveMessages([
      ChatMessage(
        id: 1,
        sender: 'Me',
        englishText: 'Test',
        teluguText: null,
        isMe: true,
        sentAt: DateTime(2026, 12, 22, 10, 0),
      ),
    ]);
    await storage.clearMessages();
    expect(await storage.loadMessages(), isNull);
  });
}
