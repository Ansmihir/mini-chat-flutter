# Mini Chat — Code Walkthrough

This guide walks through every Dart file, class, constructor, property, method, callback, and test in the current codebase.

## 1. `lib/main.dart`

- `main()` calls `runApp(const MiniChatApp())`.
- `MiniChatApp extends StatefulWidget`: owns `_isDarkMode` (starts `false`) and `_toggleTheme()`, which toggles `_isDarkMode` inside `setState`.
- Builds `MaterialApp` with `AppTheme.light`, `AppTheme.dark`, `themeMode`, and `home: ChatScreen(isDarkMode: _isDarkMode, onToggleTheme: _toggleTheme)`.

## 2. `lib/theme/app_theme.dart`

- `AppTheme` uses a private constructor (`const AppTheme._()`) because it only exposes static configuration.
- `seedColor = Color(0xFF0A84FF)` is shared by `AppTheme.light` (`#F7F7FA` scaffold) and `AppTheme.dark` (`#101014` scaffold), both using Material 3.

## 3. `lib/models/chat_message.dart`

- Immutable `ChatMessage` data model with fields: `id`, `sender`, `englishText`, `teluguText` (`String?`), `isMe`, `sentAt` (`DateTime`), `isTranslated` (default `false`), and `isRead` (default `true`).
- `displayedText`: returns `teluguText!` only when `isTranslated && teluguText != null`; otherwise returns `englishText`.
- `formattedTime`: 12-hour `h:mm AM/PM` formatter using `padLeft(2, '0')`.
- `copyWith({String? teluguText, bool? isTranslated, bool? isRead})`: creates an updated copy without mutating existing instances.
- `toJson()` and `factory ChatMessage.fromJson(Map<String, dynamic>)`: serialize/deserialize every field (including ISO-8601 `sentAt`) for `SharedPreferences` persistence.

## 4. `lib/data/sample_messages.dart`

- `buildSampleMessages()` builds the five fictional English–Telugu messages with relative timestamps from `DateTime.now()`.
- Incoming messages (`id`: `1`, `3`, `4`, `sender: 'Ravi'`, `isMe: false`) start with `isRead: false` so the header shows **`3 unread`** on first launch.
- Outgoing messages (`id`: `2`, `5`, `sender: 'Me'`, `isMe: true`) start with `isRead: true`.

## 5. `lib/services/message_storage_service.dart`

- `MessageStorageService({this.storageKey = defaultStorageKey})` uses `SharedPreferences` under `'mini_chat_messages_v1'`.
- `loadMessages()`: parses the saved JSON list into `List<ChatMessage>`, returning `null` if absent or corrupted.
- `saveMessages(List<ChatMessage>)`: encodes every message via `toJson()` and writes the JSON string.
- `clearMessages()`: removes the stored key.
- Errors are caught cleanly so the chat stays functional even if storage is unavailable.

## 6. `lib/services/translation_service.dart`

- `TranslationService({http.Client? client})` accepts an optional `http.Client` for unit testing.
- `translateToTelugu(String text)`:
  - Returns `null` for empty/whitespace-only input.
  - Checks in-memory `_cache` before making a network request.
  - Sends a GET request to `https://api.mymemory.translated.net/get?q=<text>&langpair=en|te` with an 8-second timeout (no API key required).
  - Verifies HTTP `200`, `quotaFinished != true`, `responseStatus == '200'`, and non-empty `responseData['translatedText']`.
  - Decodes basic HTML entities (`&amp;`, `&lt;`, `&gt;`, `&quot;`, `&#39;`, `&apos;`), stores in `_cache`, and returns the Telugu string.
  - Returns `null` on any exception or non-200 status.
- `dispose()` closes the underlying `http.Client`.

## 7. `lib/screens/chat_screen.dart`

- Constructor takes `isDarkMode`, `onToggleTheme`, and optional `storageService` / `translationService` for testability.
- State fields: `_textController`, `_scrollController`, `_storageService`, `_translationService`, `_ownsTranslationService`, `_messages` (defaults to `buildSampleMessages()`), `_nextMessageId` (`6`), and `_canSend` (`false`).
- `_unreadCount` getter counts messages where `!message.isMe && !message.isRead`.
- `initState()` attaches `_handleComposerChanged`, scrolls to bottom on first frame (`animate: false`), and calls `_loadSavedMessages()`.
- `dispose()` removes the listener, disposes both controllers, and closes `_translationService` only if `ChatScreen` created it.
- `_handleComposerChanged()` updates `_canSend = _textController.text.trim().isNotEmpty` inside `setState` only when the boolean actually changes.
- `_loadSavedMessages()` replaces `_messages` if saved messages exist, bumps `_nextMessageId` to `maxId + 1`, and jumps to the bottom.
- `_sendMessage()` validates trimmed text, appends a new outgoing message (`isRead: true`), resets `_canSend = false`, clears `_textController`, persists messages, schedules `_scrollToLatest()`, and triggers `_fetchTranslationForMessage(messageId, text)`.
- `_fetchTranslationForMessage()` saves the fetched Telugu text onto the message with `copyWith(teluguText: translated)` and persists again (guarded by `mounted` and `index != -1`).
- `_toggleTranslation()`, `_markMessageRead()`, and `_markAllRead()` update state immutably and persist immediately.
- `build()` centers content inside `ConstrainedBox(maxWidth: 760)` with `ChatHeader`, `Divider`, `Expanded` `ListView.builder`, and `MessageComposer`.

## 8. `lib/widgets/chat_header.dart`

- Stateless header taking `isDarkMode`, `unreadCount`, `onMarkAllRead`, and `onToggleTheme`.
- Renders the `CircleAvatar` (`R`), green online dot (`Stack`), `'Ravi'` / `'online'`, an interactive unread badge (`ValueKey('unread-badge')`) showing `'$unreadCount unread'` (blue & clickable to mark all read when `> 0`, subtle muted when `0`), and the light/dark toggle `IconButton`.

## 9. `lib/widgets/message_bubble.dart`

- Stateless bubble taking `message`, `onTranslate`, and optional `onTap`.
- `LayoutBuilder` constrains width to `78%` of the chat column; `Align` places incoming left and outgoing right.
- `GestureDetector` handles `onTap` on unread incoming bubbles to mark them read.
- Unread incoming bubbles render a 6px primary-colored dot (`ValueKey('unread-dot-${message.id}')`) next to `message.formattedTime`.
- Translation button (`ValueKey('translate-${message.id}')`) toggles `'తెలుగు'` ↔ `'English'` when `teluguText != null`, or displays disabled `'No translation'` otherwise.

## 10. `lib/widgets/message_composer.dart`

- Stateless composer taking `controller`, `canSend`, and `onSend`.
- `TextField` supports 1–4 lines and calls `onSend` in `onSubmitted` only when `canSend` is `true`.
- Circular Send `IconButton` sets `onPressed: canSend ? onSend : null` and switches between primary blue/white (enabled) and muted surface/icon colors (disabled).

## 11. Tests

- `test/widget_test.dart` (9 tests): initial 5 messages + timestamps + `3 unread`, left/right alignment, disabled Send on empty/spaces input, sending/clearing/re-disabling Send, tapping individual unread bubble & unread badge, independent Telugu↔English toggling, auto-scrolling to `maxScrollExtent`, full unmount/remount restart persistence, and light/dark/light theme toggling.
- `test/message_storage_service_test.dart` (2 tests): JSON round-trip persistence and corrupted JSON / `clearMessages()`.
- `test/translation_service_test.dart` (2 tests): MyMemory parsing + caching and error/quota/empty handling.
