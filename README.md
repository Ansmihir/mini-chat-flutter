# Mini Chat

An iOS-inspired English–Telugu messaging interface built with Flutter and Dart using `setState`.

## Live Preview

- **Web App (GitHub Pages):** https://ansmihir.github.io/mini-chat-flutter/  
  *(Automatically built and deployed via [`.github/workflows/deploy_pages.yml`](.github/workflows/deploy_pages.yml) — no local Flutter install required to view.)*

## Features

- **Five preloaded English–Telugu messages** rendered as incoming (left) and outgoing (right) chat bubbles using supplied local data.
- **Individual translation toggles** (`తెలుగు` / `English`) on every bubble. Sample messages translate completely offline; newly sent messages fetch a free Telugu translation via [`lib/services/translation_service.dart`](lib/services/translation_service.dart) using the key-less [MyMemory API](https://mymemory.translated.net/doc/spec.php) (cached in memory; gracefully falls back to `No translation` if offline or rate-limited).
- **Message composer with validation** that trims input, rejects empty and spaces-only messages, appends valid outgoing messages on the right, and clears the input field.
- **Automatic scrolling** to the newest message after initial load and after every sent message.
- **Timestamps** displayed in 12-hour format (`h:mm AM/PM`) inside each bubble.
- **Light and dark themes** using Material 3 (`#0A84FF` seed color) toggled from the chat header.
- **Responsive layout** capped at `760px` width on Chrome/desktop and full-width on Android.

## Sample Messages

| From | English | Telugu | Alignment |
| --- | --- | --- | --- |
| Ravi | Good morning! | శుభోదయం! | Left |
| Me | How are you? | మీరు ఎలా ఉన్నారు? | Right |
| Ravi | I am fine, thank you. | నేను బాగున్నాను, ధన్యవాదాలు. | Left |
| Ravi | Are you coming to the meeting? | మీరు సమావేశానికి వస్తున్నారా? | Left |
| Me | Yes, I will be there at 10. | అవును, నేను 10 గంటలకు అక్కడ ఉంటాను. | Right |

## Project Structure

```text
mini-chat-flutter/
├── android/                        # Android platform scaffolding (com.example.mini_chat)
├── web/                            # Web platform scaffolding for Chrome
├── docs/
│   ├── architecture.md             # Widget tree, data flow, and requirement mapping
│   └── code_walkthrough.md         # File-by-file breakdown of classes and methods
├── lib/
│   ├── main.dart                   # Entry point and MiniChatApp (theme state)
│   ├── data/
│   │   └── sample_messages.dart    # Five supplied English–Telugu messages
│   ├── models/
│   │   └── chat_message.dart       # Immutable ChatMessage model
│   ├── screens/
│   │   └── chat_screen.dart        # Chat state, validation, translation, scrolling
│   ├── theme/
│   │   └── app_theme.dart          # Material 3 light and dark themes
│   └── widgets/
│       ├── chat_header.dart        # Contact avatar, online indicator, theme toggle
│       ├── message_bubble.dart     # Bubble styling, timestamp, translation button
│       └── message_composer.dart   # Text input field and Send button
├── test/
│   └── widget_test.dart            # 7 widget tests covering core requirements
└── pubspec.yaml                    # Flutter SDK dependencies (no external packages)
```

## Getting Started

Prerequisites: Flutter SDK (Dart `>=3.6.0 <4.0.0`) and Chrome or an Android device/emulator.

```bash
flutter pub get
flutter run -d chrome
```

To run on a connected Android device or emulator:

```bash
flutter run
```

## Verification

```bash
dart format lib test
flutter analyze
flutter test
```

## Documentation

- [Architecture](docs/architecture.md) — widget hierarchy, state ownership, data flow, and requirement mapping.
- [Code Walkthrough](docs/code_walkthrough.md) — detailed explanation of every Dart file, class, property, method, and widget test.
