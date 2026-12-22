import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_chat/main.dart';
import 'package:mini_chat/widgets/message_bubble.dart';

void main() {
  void configureViewport(
    WidgetTester tester, {
    Size size = const Size(900, 1200),
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('renders five initial sample messages with timestamps', (
    tester,
  ) async {
    configureViewport(tester);
    await tester.pumpWidget(const MiniChatApp());
    await tester.pumpAndSettle();

    expect(find.text('Good morning!'), findsOneWidget);
    expect(find.text('How are you?'), findsOneWidget);
    expect(find.text('I am fine, thank you.'), findsOneWidget);
    expect(find.text('Are you coming to the meeting?'), findsOneWidget);
    expect(find.text('Yes, I will be there at 10.'), findsOneWidget);
    expect(find.byType(MessageBubble), findsNWidgets(5));

    // Each sample message displays a 12-hour formatted timestamp (e.g. "9:42 AM").
    final timePattern = RegExp(r'\b\d{1,2}:\d{2} (AM|PM)\b');
    final timestamps = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data != null &&
          timePattern.hasMatch(widget.data!),
    );
    expect(timestamps, findsNWidgets(5));
  });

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

  testWidgets(
    'sending a message adds it, disables translation, and clears input',
    (tester) async {
      configureViewport(tester);
      await tester.pumpWidget(const MiniChatApp());
      await tester.enterText(find.byType(TextField), '  Hello from me  ');
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();

      expect(find.text('Hello from me'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );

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

  testWidgets('empty and spaces-only text are rejected', (tester) async {
    configureViewport(tester);
    await tester.pumpWidget(const MiniChatApp());

    // Empty submission
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('message-6')), findsNothing);

    // Whitespace-only submission
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('message-6')), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '   ',
    );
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
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();
    }

    final listView = tester.widget<ListView>(find.byType(ListView));
    final controller = listView.controller!;
    expect(controller.hasClients, isTrue);
    expect(controller.position.maxScrollExtent, greaterThan(0));
    expect(controller.position.pixels, controller.position.maxScrollExtent);
    expect(find.text('Scroll test message 6'), findsOneWidget);
  });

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
