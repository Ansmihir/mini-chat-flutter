# Mini Chat Architecture

Mini Chat is a single-screen Flutter messaging app with an iOS-inspired UI, `setState` state management, disabled-when-empty sending, unread message tracking, free key-less English→Telugu translation for new messages, and local persistence across restarts.

## 1. Widget Tree and Ownership

```text
main()
└── MiniChatApp (StatefulWidget — owns _isDarkMode)
    └── MaterialApp (AppTheme.light / AppTheme.dark, active ThemeMode)
        └── ChatScreen (StatefulWidget — owns _messages, _textController, _scrollController,
            │           _canSend, _nextMessageId, _storageService, _translationService)
            └── Scaffold -> SafeArea -> Center -> ConstrainedBox(maxWidth: 760)
                ├── ChatHeader (avatar, status, unread pill + mark-all-read, theme toggle)
                ├── Divider
                ├── Expanded -> ListView.builder
                │   └── MessageBubble (alignment, unread dot, tap-to-read, timestamp, translate)
                └── MessageComposer (multi-line TextField, disabled-when-empty Send button)
```

## 2. Folder Structure

| Path | Responsibility |
| --- | --- |
| `lib/main.dart` | Entry point (`main()`) and `MiniChatApp` managing light/dark `ThemeMode`. |
| `lib/theme/app_theme.dart` | Material 3 light and dark `ThemeData` with shared `AppTheme.seedColor` (`#0A84FF`). |
| `lib/models/chat_message.dart` | Immutable `ChatMessage` with `isRead`, `displayedText`, `formattedTime`, `copyWith`, `toJson`, and `fromJson`. |
| `lib/data/sample_messages.dart` | `buildSampleMessages()` supplying the five English–Telugu records (incoming messages `1`, `3`, `4` start unread). |
| `lib/services/message_storage_service.dart` | Persists and restores `List<ChatMessage>` as JSON via `SharedPreferences`. |
| `lib/services/translation_service.dart` | Calls the free, key-less MyMemory API (`en|te`) with timeout, entity decoding, and in-memory caching. |
| `lib/screens/chat_screen.dart` | Coordinates state, composer listener (`_canSend`), unread counts, persistence, auto-scroll, and translation requests. |
| `lib/widgets/chat_header.dart` | Header with avatar, green online dot, contact name, clickable unread badge (`N unread`), and theme button. |
| `lib/widgets/message_bubble.dart` | Bubble layout (`LayoutBuilder` 78% cap), left/right alignment, unread dot, tap-to-read, timestamp, and translation button. |
| `lib/widgets/message_composer.dart` | Rounded input field and circular Send button disabled when `canSend` is `false`. |
| `test/widget_test.dart` | 9 widget tests covering core UX, disabled Send, unread badge, auto-scroll, theme toggle, and restart persistence. |
| `test/message_storage_service_test.dart` | 2 unit tests for JSON save/load round-trip, corrupted JSON fallback, and clearing. |
| `test/translation_service_test.dart` | 2 mocked API unit tests for parsing, caching, empty input, quota exhaustion, and HTTP errors. |

## 3. Data Flow

Data flows downward via constructor parameters; user actions flow upward via callbacks:

1. **Theme switching**: `ChatHeader.onToggleTheme` → `MiniChatApp._toggleTheme()` flips `_isDarkMode` inside `setState`.
2. **Composer empty guard**: `_textController` notifies `_handleComposerChanged()`, updating `_canSend = _textController.text.trim().isNotEmpty` only when it flips. `MessageComposer` disables both `IconButton.onPressed` and `onSubmitted` while `canSend` is `false`.
3. **Sending + persistence + translation**: `_sendMessage()` appends the outgoing message (`isMe: true, isRead: true`), clears `_textController`, saves to `MessageStorageService`, schedules `_scrollToLatest()`, and invokes `_fetchTranslationForMessage()`. When MyMemory returns a Telugu translation, the bubble updates via `copyWith(teluguText: translated)` and persists again.
4. **Unread tracking**: `_unreadCount` counts `!isMe && !isRead`. Tapping an unread incoming bubble calls `_markMessageRead(id)`; tapping the header pill calls `_markAllRead()`. Both persist immediately.
5. **Translation toggle**: `_toggleTranslation(id)` flips `isTranslated` via `copyWith` and persists the chosen language.

## 4. Persistence Strategy (and Upgrade Path)

- **Current implementation**: `MessageStorageService` encodes `List<ChatMessage>` to JSON and stores it under `mini_chat_messages_v1` in `SharedPreferences` (`localStorage` on web, native XML prefs on Android). It is synchronous-feeling on startup because `ChatScreen` immediately paints the sample messages and swaps in persisted data as soon as `loadMessages()` finishes.
- **Fault tolerance**: Corrupted JSON or storage errors return `null` instead of crashing, letting the app fall back cleanly to the five sample messages.
- **Scaling path**: Because `ChatScreen` depends on `MessageStorageService` (injectable via constructor), migrating later to SQLite (`sqflite` / `drift`) for paginated history, Hive/Isar for faster binary reads, or a cloud backend (Firestore / REST API) only requires swapping that service implementation.

## 5. Requirement Mapping

| Requirement | Responsible Code |
| --- | --- |
| Five English–Telugu sample messages | `lib/data/sample_messages.dart` |
| Left/right alignment + timestamps | `lib/widgets/message_bubble.dart`, `ChatMessage.formattedTime` |
| Disable Send while input is empty/spaces | `ChatScreen._handleComposerChanged`, `MessageComposer.canSend` |
| Unread message count in app bar | `ChatScreen._unreadCount`, `ChatHeader` (`unread-badge`), `MessageBubble` (`unread-dot-*`) |
| Persist messages across restarts | `ChatMessage.toJson`/`fromJson`, `lib/services/message_storage_service.dart`, `ChatScreen._loadSavedMessages`/`_persistMessages` |
| Offline sample + live new message translation | `ChatMessage.displayedText`, `lib/services/translation_service.dart`, `ChatScreen._fetchTranslationForMessage` |
| Auto-scroll to newest message | `ChatScreen._scrollToLatest` + `addPostFrameCallback` |
| Light and dark themes | `lib/theme/app_theme.dart`, `lib/main.dart`, `lib/widgets/chat_header.dart` |
| Responsive Chrome and Android layout | `ConstrainedBox(maxWidth: 760)` in `ChatScreen`, `LayoutBuilder` in `MessageBubble` |
