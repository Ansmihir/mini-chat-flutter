# Mini Chat — Code and Workflow Walkthrough

This walkthrough describes every Dart file, class, constructor, property, method, callback, and key statement in the actual implementation under `lib/` and `test/`.

## 1. Application Flow

```text
lib/main.dart
  └── MiniChatApp (owns _isDarkMode)
       └── ChatScreen (owns _messages, _textController, _scrollController, _nextMessageId)
            └── Center -> ConstrainedBox(maxWidth: 760)
                 ├── ChatHeader (contact info and theme toggle button)
                 ├── Divider
                 ├── Expanded -> ListView.builder
                 │    └── MessageBubble (one bubble per ChatMessage)
                 └── MessageComposer (text field and Send button)

lib/data/sample_messages.dart creates the initial five ChatMessage objects.
lib/models/chat_message.dart defines the immutable data model for each bubble.
lib/theme/app_theme.dart defines AppTheme.light and AppTheme.dark.
```

`ChatScreen` owns all chat state, and child widgets receive data and callbacks through their constructors. `MiniChatApp` owns the app-wide theme mode because `MaterialApp` sits above `ChatScreen`.

## 2. `lib/main.dart`

- `void main()` calls `runApp(const MiniChatApp())` to mount the root widget.
- `MiniChatApp extends StatefulWidget` with `const MiniChatApp({super.key})`. It is stateful because the active theme can change at runtime.
- `createState()` returns `_MiniChatAppState`.
- `_MiniChatAppState`:
  - `bool _isDarkMode = false;` starts the app in light mode.
  - `void _toggleTheme()` flips `_isDarkMode` inside `setState`, triggering a rebuild of `MaterialApp`.
  - `Widget build(BuildContext context)` returns a `MaterialApp` with `title: 'Mini Chat'`, `debugShowCheckedModeBanner: false`, `theme: AppTheme.light`, `darkTheme: AppTheme.dark`, and `themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light`.
  - `home` passes `isDarkMode: _isDarkMode` and `onToggleTheme: _toggleTheme` to `ChatScreen` so the child can request theme changes without mutating parent state directly.

## 3. `lib/theme/app_theme.dart`

- `class AppTheme` groups two static `ThemeData` instances:
  - `AppTheme.light`: `useMaterial3: true`, `brightness: Brightness.light`, `ColorScheme.fromSeed(seedColor: const Color(0xFF0A84FF), brightness: Brightness.light)`, and `scaffoldBackgroundColor: const Color(0xFFF7F7FA)`.
  - `AppTheme.dark`: `useMaterial3: true`, `brightness: Brightness.dark`, `ColorScheme.fromSeed(seedColor: const Color(0xFF0A84FF), brightness: Brightness.dark)`, and `scaffoldBackgroundColor: const Color(0xFF101014)`.
- Sharing the blue seed keeps accents consistent across both modes while `brightness` adjusts foreground, surface, and divider defaults.

## 4. `lib/models/chat_message.dart`

- `class ChatMessage` is an immutable data model representing one message.
- Constructor `const ChatMessage({required this.id, required this.sender, required this.englishText, required this.teluguText, required this.isMe, required this.sentAt, this.isTranslated = false})`:
  - `final int id`: unique identifier used for lookup and stable `ValueKey`s.
  - `final String sender`: display sender label (`'Ravi'` or `'Me'`).
  - `final String englishText`: original English message body.
  - `final String? teluguText`: nullable Telugu translation (present for the five supplied messages, `null` for user-typed messages).
  - `final bool isMe`: direction flag controlling alignment and bubble styling.
  - `final DateTime sentAt`: timestamp stored for display.
  - `final bool isTranslated`: whether Telugu is currently displayed; defaults to `false`.
- `String get displayedText`: returns `teluguText!` only when `isTranslated && teluguText != null`; otherwise returns `englishText`.
- `String get formattedTime`: converts `sentAt` into 12-hour format (`h:mm AM/PM`), mapping hour `0` and `12` to `12` and padding minutes with `padLeft(2, '0')`.
- `ChatMessage copyWith({bool? isTranslated})`: returns a new `ChatMessage` preserving all fields while updating `isTranslated` if provided.

## 5. `lib/data/sample_messages.dart`

- `List<ChatMessage> buildSampleMessages()` builds and returns the five fictional English–Telugu messages:
  1. `id: 1`, `sender: 'Ravi'`, `'Good morning!'` / `'శుభోదయం!'`, `isMe: false`, 12 minutes ago.
  2. `id: 2`, `sender: 'Me'`, `'How are you?'` / `'మీరు ఎలా ఉన్నారు?'`, `isMe: true`, 11 minutes ago.
  3. `id: 3`, `sender: 'Ravi'`, `'I am fine, thank you.'` / `'నేను బాగున్నాను, ధన్యవాదాలు.'`, `isMe: false`, 10 minutes ago.
  4. `id: 4`, `sender: 'Ravi'`, `'Are you coming to the meeting?'` / `'మీరు సమావేశానికి వస్తున్నారా?'`, `isMe: false`, 9 minutes ago.
  5. `id: 5`, `sender: 'Me'`, `'Yes, I will be there at 10.'` / `'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.'`, `isMe: true`, 8 minutes ago.
- Captures `DateTime.now()` once so all relative timestamps are consistent. It is a function rather than a `const` list because timestamps depend on the current time.

## 6. `lib/screens/chat_screen.dart`

### Widget and State

- `ChatScreen extends StatefulWidget`:
  - Constructor accepts `required this.isDarkMode`, `required this.onToggleTheme`, and `super.key`.
  - Both properties are `final` inputs passed down from `MiniChatApp`.
- `_ChatScreenState`:
  - `final List<ChatMessage> _messages = buildSampleMessages();` initializes the conversation with the five supplied messages.
  - `final TextEditingController _textController = TextEditingController();` reads and clears the input field.
  - `final ScrollController _scrollController = ScrollController();` controls list scroll position.
  - `int _nextMessageId = 6;` assigns sequential IDs after sample IDs 1–5.

### Lifecycle

- `initState()`: calls `super.initState()` and registers `WidgetsBinding.instance.addPostFrameCallback` to call `_scrollToLatest(animate: false)` after the initial frame layout.
- `dispose()`: disposes `_textController` and `_scrollController` before calling `super.dispose()`.

### Methods and Callbacks

- `void _sendMessage()`:
  - Trims `_textController.text` with `.trim()`.
  - Returns immediately if `text.isEmpty`, rejecting both empty and spaces-only input without modifying `_messages` or clearing the field.
  - Inside `setState`, appends a new `ChatMessage` (`id: _nextMessageId`, `sender: 'Me'`, `englishText: text`, `teluguText: null`, `isMe: true`, `sentAt: DateTime.now()`), increments `_nextMessageId`, and calls `_textController.clear()`.
  - Schedules `_scrollToLatest()` in `addPostFrameCallback` so `maxScrollExtent` reflects the newly laid-out bubble.
- `void _toggleTranslation(int messageId)`:
  - Searches `_messages` using `indexWhere((message) => message.id == messageId)`.
  - Returns early if not found (`-1`) or if `teluguText == null`.
  - Inside `setState`, replaces only `_messages[messageIndex]` with `currentMessage.copyWith(isTranslated: !currentMessage.isTranslated)`.
- `void _scrollToLatest({bool animate = true})`:
  - Guards on `_scrollController.hasClients`.
  - Reads `_scrollController.position.maxScrollExtent`.
  - Calls `animateTo` (280 ms, `Curves.easeOut`) when `animate` is `true`, or `jumpTo` on initial mount.

### Responsive Build Layout

- `build(BuildContext context)` caches `final theme = Theme.of(context)`.
- Returns `Scaffold` → `SafeArea` → `Center` → `ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760))` so wide Chrome/desktop windows display a centered, readable chat column while Android phones remain full-width.
- Inside the `Column`:
  - `ChatHeader` receives `widget.isDarkMode` and `widget.onToggleTheme`.
  - `Divider` uses `theme.dividerColor.withValues(alpha: 0.35)`.
  - `Expanded` constrains `ListView.builder` (`controller: _scrollController`, `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag`).
  - Each item builds a `MessageBubble` with `ValueKey('message-${message.id}')`, `message`, and `onTranslate: () => _toggleTranslation(message.id)`.
  - `MessageComposer` receives `controller: _textController` and `onSend: _sendMessage`.

## 7. `lib/widgets/chat_header.dart`

- `ChatHeader extends StatelessWidget` with `required this.isDarkMode`, `required this.onToggleTheme`, and `super.key`.
- Reads `Theme.of(context)` so colors adapt automatically in both modes.
- Uses a `Stack` (`clipBehavior: Clip.none`) to place a green online dot (`Color(0xFF34C759)`) over a `CircleAvatar` displaying `'R'`, tinted with `theme.colorScheme.primary.withValues(alpha: 0.14)`.
- `Expanded` holds the `'Ravi'` title and `'online'` subtitle (`theme.colorScheme.onSurface.withValues(alpha: 0.60)`).
- `IconButton` has `tooltip: 'Switch theme'`, calls `onToggleTheme`, and swaps between `Icons.light_mode_outlined` (dark mode) and `Icons.dark_mode_outlined` (light mode).

## 8. `lib/widgets/message_bubble.dart`

- `MessageBubble extends StatelessWidget` with `required this.message`, `required this.onTranslate`, and `super.key`.
- Computes `isMe`, `bubbleColor` (primary color for outgoing, `#2C2C32` dark / `#E9EAF0` light for incoming), `textColor` (white for outgoing, `colorScheme.onSurface` for incoming), and `translationAvailable` (`message.teluguText != null`).
- Wraps `Align` in a `LayoutBuilder` so `ConstrainedBox(maxWidth: constraints.maxWidth * 0.78)` caps bubble width relative to the chat column rather than the entire browser window.
- `Align` places outgoing bubbles at `Alignment.centerRight` and incoming bubbles at `Alignment.centerLeft`.
- `BoxDecoration` rounds corners to radius `20`, tightening the bottom sender-side corner to `5` for an iOS-style speech tail.
- Displays `message.displayedText`, `message.formattedTime` (with `withValues(alpha: 0.68)`), and a `TextButton` keyed with `ValueKey('translate-${message.id}')`.
- When `translationAvailable` is `true`, the button invokes `onTranslate` and displays `'English'` when translated or `'తెలుగు'` when showing English. When `false`, `onPressed` is `null`, the label reads `'No translation'`, and the disabled color uses `textColor.withValues(alpha: 0.45)`.

## 9. `lib/widgets/message_composer.dart`

- `MessageComposer extends StatelessWidget` with `required this.controller`, `required this.onSend`, and `super.key`.
- Sets `inputColor` to `#26262C` in dark mode and `Colors.white` in light mode.
- Uses a `Row` (`crossAxisAlignment: CrossAxisAlignment.end`) containing:
  - `Expanded` → `TextField` supporting `minLines: 1`, `maxLines: 4`, `textInputAction: TextInputAction.send`, `onSubmitted: (_) => onSend()`, `hintText: 'iMessage'`, rounded `OutlineInputBorder` (radius `26`), and a focused border using `theme.colorScheme.primary.withValues(alpha: 0.55)`.
  - `Material` (`CircleBorder`, `color: theme.colorScheme.primary`) wrapping an `IconButton` with `tooltip: 'Send message'`, `onPressed: onSend`, and `Icons.arrow_upward_rounded`.

## 10. `test/widget_test.dart`

Contains seven widget tests using a local `configureViewport` helper that sets viewport size and resets it via `addTearDown`:

1. `renders five initial sample messages with timestamps`: confirms all five English texts, five `MessageBubble` widgets, and five 12-hour timestamps render.
2. `aligns incoming messages left and outgoing messages right`: inspects the outermost `Align` inside each bubble (`message-1`, `3`, `4` left; `message-2`, `5` right).
3. `sending a message adds it, disables translation, and clears input`: sends `'  Hello from me  '`, checks trimmed text appears right-aligned as `message-6`, checks the input controller is cleared, and confirms `translate-6` is disabled with `'No translation'`.
4. `empty and spaces-only text are rejected`: taps Send on empty input and `'   '`, confirming `message-6` is never created and the rejected spaces remain in the field.
5. `sample message toggles independently between English and Telugu`: toggles `translate-5` to Telugu while verifying `message-1` stays English, then toggles `translate-5` back to English.
6. `automatically scrolls to the latest message after sending`: uses a `400x500` viewport, sends six messages, and asserts the `ListView`'s `ScrollController` has `maxScrollExtent > 0` and `pixels == maxScrollExtent`.
7. `theme button toggles between light and dark modes`: verifies brightness transitions light → dark → light when tapping `Switch theme`.

## 11. Color API Note

All translucent colors use `Color.withValues(alpha: ...)` instead of the deprecated `Color.withOpacity(...)` API so the code stays clean on Flutter 3.27+ (including Flutter 3.50.0).
