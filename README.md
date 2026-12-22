# Mini Chat

An iOS-inspired English–Telugu messaging interface built with Flutter and Dart using `setState`, live translation for new messages, unread message tracking, and local persistence across restarts.

## Live Preview

- **Web App (GitHub Pages):** https://ansmihir.github.io/mini-chat-flutter/  
  *(Automatically built, tested, and deployed via [`.github/workflows/deploy_pages.yml`](.github/workflows/deploy_pages.yml) — no local Flutter install required.)*

## Features

- **Five preloaded English–Telugu messages** rendered as incoming (left) and outgoing (right) chat bubbles.
- **Disabled Send button while empty:** Listens to the text field and disables both the Send button and keyboard submit action whenever the input is empty or whitespace-only.
- **Unread message count in the app bar:** Starts at `3 unread` for the three incoming messages from Ravi, with a subtle unread dot on each unread bubble. Tap an unread bubble to mark it read, or tap the badge to mark all read (`0 unread`).
- **Persistence across app restarts:** Messages (including newly sent messages, fetched translations, translation toggle state, and read/unread state) are serialized to JSON and saved locally via [`shared_preferences`](https://pub.dev/packages/shared_preferences) (`localStorage` on web, native `SharedPreferences` on Android).
- **Individual translation toggles** (`తెలుగు` / `English`): sample messages toggle offline; newly sent messages fetch a free Telugu translation via the key-less [MyMemory API](https://mymemory.translated.net/doc/spec.php) (cached in memory; gracefully falls back to `No translation` if offline or rate-limited).
- **Automatic scrolling** to the newest message on load and after every sent message.
- **Timestamps** in 12-hour format (`h:mm AM/PM`) inside every bubble.
- **Light and dark themes** (Material 3, `#0A84FF` seed color) toggled from the header.
- **Responsive layout** capped at `760px` width on Chrome/desktop and full-width on Android.

## How Messages Persist Across Restarts

1. `ChatMessage` exposes `toJson()` and `fromJson()` to serialize `id`, `sender`, `englishText`, `teluguText`, `isMe`, `sentAt` (ISO-8601), `isTranslated`, and `isRead`.
2. [`lib/services/message_storage_service.dart`](lib/services/message_storage_service.dart) reads and writes that JSON list under key `mini_chat_messages_v1` in `SharedPreferences`.
3. `ChatScreen` initializes with the 5 sample messages immediately (no blank loading flash), loads saved messages asynchronously, computes `_nextMessageId = maxId + 1` to avoid ID collisions, and saves after every send, translation fetch, translation toggle, or mark-read action.
4. For larger multi-conversation apps, this same service boundary can be swapped for SQLite (`sqflite` / `drift`), Hive/Isar, or a remote backend (Firestore / REST API) without changing the UI widgets.

## Sample Messages

| From | English | Telugu | Alignment | Initial Read State |
| --- | --- | --- | --- | --- |
| Ravi | Good morning! | శుభోదయం! | Left | Unread |
| Me | How are you? | మీరు ఎలా ఉన్నారు? | Right | Read |
| Ravi | I am fine, thank you. | నేను బాగున్నాను, ధన్యవాదాలు. | Left | Unread |
| Ravi | Are you coming to the meeting? | మీరు సమావేశానికి వస్తున్నారా? | Left | Unread |
| Me | Yes, I will be there at 10. | అవును, నేను 10 గంటలకు అక్కడ ఉంటాను. | Right | Read |

## Project Structure

```text
mini-chat-flutter/
├── .github/workflows/deploy_pages.yml  # CI test, analyze, build, and Pages deploy
├── android/                            # Android scaffolding (INTERNET permission enabled)
├── web/                                # Web scaffolding for Chrome / GitHub Pages
├── docs/
│   ├── architecture.md                 # Widget tree, state, persistence, requirement map
│   └── code_walkthrough.md             # File-by-file breakdown of every Dart file
├── lib/
│   ├── main.dart                       # Entry point and MiniChatApp (theme state)
│   ├── data/sample_messages.dart       # Five supplied English–Telugu messages
│   ├── models/chat_message.dart        # Immutable ChatMessage model + JSON helpers
│   ├── screens/chat_screen.dart        # Chat state, unread tracking, persistence, API hook
│   ├── services/
│   │   ├── message_storage_service.dart # SharedPreferences JSON persistence
│   │   └── translation_service.dart    # Key-less MyMemory API client with caching
│   ├── theme/app_theme.dart            # Material 3 light and dark themes
│   └── widgets/
│       ├── chat_header.dart            # Avatar, status, unread pill, theme toggle
│       ├── message_bubble.dart         # Bubble UI, unread dot, timestamp, translate toggle
│       └── message_composer.dart       # Input field and disabled-when-empty Send button
├── test/
│   ├── widget_test.dart                # 9 widget tests (including restart persistence)
│   ├── message_storage_service_test.dart # 2 storage unit tests
│   └── translation_service_test.dart   # 2 mocked API unit tests
└── pubspec.yaml                        # Dependencies: flutter, http, shared_preferences
```

## Getting Started

```bash
flutter pub get
flutter run -d chrome   # or `flutter run` on Android
```

## Verification

```bash
dart format lib test
flutter analyze --no-fatal-infos
flutter test
```

## Documentation

- [Architecture](docs/architecture.md)
- [Code Walkthrough](docs/code_walkthrough.md)
