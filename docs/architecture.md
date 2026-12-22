# Mini Chat Architecture

Mini Chat is a single-screen, offline-only Flutter application with an iOS-inspired messaging interface. All state is kept in memory using `setState`; there is no backend, database, external state-management package, or network translation API.

## 1. Widget Tree and Ownership

```text
main()
└── MiniChatApp (StatefulWidget — owns _isDarkMode)
    └── MaterialApp (light/dark AppTheme, active ThemeMode)
        └── ChatScreen (StatefulWidget — owns _messages, _textController, _scrollController, _nextMessageId)
            └── Scaffold -> SafeArea -> Center -> ConstrainedBox(maxWidth: 760)
                ├── ChatHeader (StatelessWidget — contact avatar, status, theme toggle button)
                ├── Divider
                ├── Expanded -> ListView.builder
                │   └── MessageBubble (StatelessWidget — one per ChatMessage, container-relative width)
                └── MessageComposer (StatelessWidget — text field and Send button)
```

## 2. Folder Structure

| Path | Responsibility |
| --- | --- |
| `lib/main.dart` | Entry point (`main()`) and root `MiniChatApp` widget managing light/dark `ThemeMode`. |
| `lib/theme/app_theme.dart` | Material 3 light and dark `ThemeData` definitions with shared seed color `#0A84FF`. |
| `lib/models/chat_message.dart` | Immutable `ChatMessage` data model, `displayedText`, `formattedTime`, and `copyWith`. |
| `lib/data/sample_messages.dart` | `buildSampleMessages()` factory supplying the five English–Telugu conversation records. |
| `lib/screens/chat_screen.dart` | Stateful conversation screen owning messages, controllers, validation, translation toggling, auto-scrolling, and responsive max-width layout. |
| `lib/widgets/chat_header.dart` | Reusable header showing the contact avatar, online indicator, name, status, and theme button. |
| `lib/widgets/message_bubble.dart` | Reusable message bubble handling alignment, colors, corner shaping, timestamp, and per-message translation toggle. |
| `lib/widgets/message_composer.dart` | Reusable bottom input bar with multi-line `TextField` and circular Send `IconButton`. |
| `test/widget_test.dart` | Widget tests covering initial messages, timestamps, alignment, validation, sending, translation toggling, auto-scrolling, and theme switching. |
| `android/` | Flutter Android platform scaffolding (`com.example.mini_chat`). |
| `web/` | Flutter Web platform scaffolding for Chrome (`index.html`, `manifest.json`, icons). |

## 3. Data Flow

Data flows strictly downward through constructor arguments, and user actions flow upward through callbacks:

1. **Theme switching**: `ChatHeader` invokes `onToggleTheme` → `MiniChatApp._toggleTheme()` flips `_isDarkMode` inside `setState` → `MaterialApp` rebuilds with the new `ThemeMode`.
2. **Sending messages**: `MessageComposer` invokes `onSend` (from the Send button or keyboard submit) → `ChatScreen._sendMessage()` trims `_textController.text`, ignores empty/whitespace-only input, appends a new outgoing `ChatMessage` with `teluguText: null`, increments `_nextMessageId`, clears `_textController`, and schedules `_scrollToLatest()` in a post-frame callback.
3. **Offline translation**: `MessageBubble` invokes `onTranslate` → `ChatScreen._toggleTranslation(messageId)` locates the message by ID, verifies `teluguText != null`, and replaces only that entry using `copyWith(isTranslated: !currentMessage.isTranslated)` inside `setState`.
4. **Auto-scrolling**: `ChatScreen.initState()` jumps to `maxScrollExtent` after the first frame (`animate: false`). Each sent message schedules `_scrollToLatest(animate: true)` after layout so the newest bubble animates smoothly into view.

## 4. Assessment Requirement Mapping

| Requirement | Responsible File / Symbol |
| --- | --- |
| iOS-inspired messaging screen | `lib/theme/app_theme.dart`, `lib/screens/chat_screen.dart`, `lib/widgets/*` |
| Five supplied English–Telugu messages | `lib/data/sample_messages.dart` (`buildSampleMessages`) |
| Incoming left / outgoing right alignment | `lib/widgets/message_bubble.dart` (`Align` driven by `message.isMe`) |
| Individual offline translation toggles | `ChatMessage.displayedText`, `ChatMessage.copyWith`, `ChatScreen._toggleTranslation`, `MessageBubble` `TextButton` |
| Text input and Send button | `lib/widgets/message_composer.dart` (`TextField`, `IconButton`) |
| Send adds message and clears input | `lib/screens/chat_screen.dart` (`_sendMessage`, `_textController.clear()`) |
| Empty and spaces-only validation | `lib/screens/chat_screen.dart` (`_textController.text.trim()` + `if (text.isEmpty) return;`) |
| Automatic scroll to newest message | `lib/screens/chat_screen.dart` (`_scrollToLatest`, `WidgetsBinding.instance.addPostFrameCallback`) |
| Message timestamps | `lib/models/chat_message.dart` (`formattedTime`), `lib/widgets/message_bubble.dart` |
| Light and dark themes | `lib/theme/app_theme.dart`, `lib/main.dart` (`_isDarkMode`, `_toggleTheme`), `lib/widgets/chat_header.dart` |
| Responsive Chrome and Android layout | `lib/screens/chat_screen.dart` (`Center` + `ConstrainedBox(maxWidth: 760)`), `lib/widgets/message_bubble.dart` (`LayoutBuilder` 78% cap) |
| Offline-only, no backend/API | No network packages in `pubspec.yaml`; all translation data is local |

## 5. Missing or Out-of-Scope Items

- **Persistence**: Messages reset to the five sample records when the app restarts (no database or local storage by brief constraint).
- **Translation for user-typed messages**: Only the five supplied messages contain `teluguText`; newly sent messages set `teluguText: null` and display a disabled `No translation` label.
- **No external services**: No backend, authentication, Firebase, push notifications, or live translation APIs are included.
- **iOS platform folder**: Only `android/` and `web/` platform scaffolding are included as requested; `flutter create --platforms=ios .` can add iOS scaffolding later on macOS.
