import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/chat_message.dart';

/// Persists chat messages locally as JSON using [SharedPreferences]
/// (`localStorage` on web/Chrome, native SharedPreferences on Android).
class MessageStorageService {
  const MessageStorageService({this.storageKey = defaultStorageKey});

  static const String defaultStorageKey = 'mini_chat_messages_v1';

  final String storageKey;

  /// Loads saved messages from local storage, or returns `null` when nothing
  /// has been saved yet or if stored JSON cannot be parsed.
  Future<List<ChatMessage>?> loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) {
        return null;
      }

      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return null;
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Serializes and saves [messages] locally so they survive app restarts.
  Future<void> saveMessages(List<ChatMessage> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode(
        messages.map((message) => message.toJson()).toList(),
      );
      await prefs.setString(storageKey, payload);
    } catch (_) {
      // Ignore storage errors so chat remains usable in restricted contexts.
    }
  }

  /// Removes all persisted chat messages.
  Future<void> clearMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(storageKey);
    } catch (_) {
      // Ignore storage errors.
    }
  }
}
