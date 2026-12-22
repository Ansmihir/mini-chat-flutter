import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_chat/main.dart';
import 'package:mini_chat/widgets/message_bubble.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void configureViewport(
    WidgetTester tester, {
    Size size = const Size(900, 1200),
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Finder sendIconButton() =>
      find.widgetWithIcon(IconButton, Icons.arrow_upward_rounded);

  testWidgets(
    'renders five initial messages with timestamps and unread count',
    (tester) async {
      configureViewport(tester);
      await tester.pumpWidget(const MiniChatApp());
      await tester.pumpAndSettle();

      expect(find.text('Good morning!'), findsOneWidget);
      expect(find.text('How are you?'), findsOneWidget);
      expect(find.text('I am fine, thank you.'), findsOneWidget);
      expect(find.text('Are you coming to the meeting?'), findsOneWidget);
      expect(find.text('Yes, I will be there at 10.'), findsOneWidget);
      expect(find.byType(MessageBubble), findsNWidgets(5));
      expect(find.text('3 unread'), findsOneWidget);

      // Each sample message displays a 12-hour formatted timestamp (e.g. "9:42 AM").
      final timePattern = RegExp(r'\b\d{1,2}:\d{2} (AM|PM)\b');
      final timestamps = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            timePattern.hasMatch(widget.data!),
      );
      expect(timestamps, findsNWidgets(5));
    },
  );

  testWidgets('aligns incoming messages left and outgoing messages right', (
    tester,
  ) async {
    configureViewport(tester);
    await tester.pumpWidget(const MiniChatApp());
    await tester.pumpAndSettle();

    for (final id in [1, 3, 4]) {
      final align = tester.widget<Align>(
        find
            .descendant(
              of: find.byKey(ValueKey('message-$id')),
              matching: find.byType(Align),
            )
            .first,
      );
      expect(align.alignment, Alignment.centerLeft);
    }

    for (final id in [2, 5]) {
      final align = tester.widget<Align>(
        find
            .descendant(
              of: find.byKey(ValueKey('message-$id')),
              matching: find.byType(Align),
            )
            .first,
      );
      expect(align.alignment, Alignment.centerRight);
    }
  });

  testWidgets('disables Send button while input is empty or whitespace-only', (
    tester,
  ) async {
    configureViewport(tester);
    await tester.pumpWidget(const MiniChatApp());
    await tester.pumpAndSettle();

    // Empty input: button is disabled.
    expect(tester.widget<IconButton>(sendIconButton()).onPressed, isNull);

    // Spaces-only input: button stays disabled.
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(sendIconButton()).onPressed, isNull);
    expect(find.byKey(const ValueKey('message-6')), findsNothing);

    // Valid text: button becomes enabled.
    await tester.enterText(find.byType(TextField), 'Hi');
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(sendIconButton()).onPressed, isNotNull);

    // Clearing back to empty: button disables again.
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(sendIconButton()).onPressed, isNull);
  });

  testWidgets(
    'sending a message adds it, clears input, and disables Send again',
    (tester) async {
      configureViewport(tester);
      await tester.pumpWidget(const MiniChatApp());
      await tester.enterText(find.byType(TextField), '  Hello from me  ');
      await tester.pump();
      await tester.tap(sendIconButton());
      await tester.pumpAndSettle();

      expect(find.text('Hello from me'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      expect(tester.widget<IconButton>(sendIconButton()).onPressed, isNull);

      final newAlign = tester.widget<Align>(
        find
            .descendant(
              of: find.byKey(const ValueKey('message-6')),
              matching: find.byType(Align),
            )
            .first,
      );
      expect(newAlign.alignment, Alignment.centerRight);

      final translateButton = tester.widget<TextButton>(
        find.byKey(const ValueKey('translate-6')),
      );
      expect(translateButton.onPressed, isNull);
      expect(find.text('No translation'), findsOneWidget);
    },
  );

  testWidgets('unread count updates when reading individual or all messages', (
    tester,
  ) async {
    configureViewport(tester);
    await tester.pumpWidget(const MiniChatApp());
    await tester.pumpAndSettle();

    expect(find.text('3 unread'), findsOneWidget);
    expect(find.byKey(const ValueKey('unread-dot-1')), findsOneWidget);

    // Tapping an unread incoming bubble marks it read.
    await tester.tap(find.text('Good morning!'));
    await tester.pumpAndSettle();

    expect(find.text('2 unread'), findsOneWidget);
    expect(find.byKey(const ValueKey('unread-dot-1')), findsNothing);

    // Tapping the unread badge marks all remaining incoming messages read.
    await tester.tap(find.byKey(const ValueKey('unread-badge')));
    await tester.pumpAndSettle();

    expect(find.text('0 unread'), findsOneWidget);
    expect(find.byKey(const ValueKey('unread-dot-3')), findsNothing);
    expect(find.byKey(const ValueKey('unread-dot-4')), findsNothing);
  });

  testWidgets(
    'sample message toggles independently between English and Telugu',
    (tester) async {
      configureViewport(tester);
      await tester.pumpWidget(const MiniChatApp());

      // Switch message 5 to Telugu; message 1 remains English.
      await tester.tap(find.byKey(const ValueKey('translate-5')));
      await tester.pumpAndSettle();

      expect(find.text('అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.'), findsOneWidget);
      expect(find.text('Good morning!'), findsOneWidget);
      expect(find.text('శుభోదయం!'), findsNothing);

      // Switch message 5 back to English.
      await tester.tap(find.byKey(const ValueKey('translate-5')));
      await tester.pumpAndSettle();

      expect(find.text('Yes, I will be there at 10.'), findsOneWidget);
      expect(find.text('అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.'), findsNothing);
    },
  );

  testWidgets('automatically scrolls to the latest message after sending', (
    tester,
  ) async {
    // Use a shorter viewport so adding messages exceeds visible height.
    configureViewport(tester, size: const Size(400, 500));
    await tester.pumpWidget(const MiniChatApp());
    await tester.pumpAndSettle();

    for (var i = 1; i <= 6; i++) {
      await tester.enterText(find.byType(TextField), 'Scroll test message $i');
      await tester.pump();
      await tester.tap(sendIconButton());
      await tester.pumpAndSettle();
    }

    final listView = tester.widget<ListView>(find.byType(ListView));
    final controller = listView.controller!;
    expect(controller.hasClients, isTrue);
    expect(controller.position.maxScrollExtent, greaterThan(0));
    expect(controller.position.pixels, controller.position.maxScrollExtent);
    expect(find.text('Scroll test message 6'), findsOneWidget);
  });

  testWidgets(
    'persists messages, translation state, and read state on restart',
    (tester) async {
      configureViewport(tester);
      await tester.pumpWidget(const MiniChatApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Saved across restart');
      await tester.pump();
      await tester.tap(sendIconButton());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('translate-5')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('unread-badge')));
      await tester.pumpAndSettle();

      // Unmount and pump a brand-new MiniChatApp to simulate an app restart.
      await tester.pumpWidget(const SizedBox(key: ValueKey('unmounted')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const MiniChatApp(key: ValueKey('restarted')));
      await tester.pumpAndSettle();

      expect(find.text('Saved across restart'), findsOneWidget);
      expect(find.text('అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.'), findsOneWidget);
      expect(find.text('0 unread'), findsOneWidget);
    },
  );

  testWidgets('theme button toggles between light and dark modes', (
    tester,
  ) async {
    configureViewport(tester);
    await tester.pumpWidget(const MiniChatApp());

    final lightContext = tester.element(find.byType(MessageBubble).first);
    expect(Theme.of(lightContext).brightness, Brightness.light);

    await tester.tap(find.byTooltip('Switch theme'));
    await tester.pumpAndSettle();

    final darkContext = tester.element(find.byType(MessageBubble).first);
    expect(Theme.of(darkContext).brightness, Brightness.dark);

    await tester.tap(find.byTooltip('Switch theme'));
    await tester.pumpAndSettle();

    final backToLightContext = tester.element(find.byType(MessageBubble).first);
    expect(Theme.of(backToLightContext).brightness, Brightness.light);
  });
}
