import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';
import 'package:hello_chat/features/chat/presentation/thread/widgets/message_composer.dart';

import '../../../helpers/pump_app.dart';

void main() {
  late TextEditingController controller;
  late FocusNode focusNode;
  var sendCount = 0;

  setUp(() {
    controller = TextEditingController();
    focusNode = FocusNode();
    sendCount = 0;
  });

  tearDown(() {
    controller.dispose();
    focusNode.dispose();
  });

  Future<void> pumpComposer(WidgetTester tester) => tester.pumpApp(
        MessageComposer(
          controller: controller,
          focusNode: focusNode,
          onSend: () => sendCount++,
        ),
      );

  IconButton sendButton(WidgetTester tester) =>
      tester.widget<IconButton>(find.byType(IconButton));

  testWidgets('send is disabled while the field is empty', (tester) async {
    await pumpComposer(tester);

    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('send is disabled for whitespace only', (tester) async {
    await pumpComposer(tester);

    await tester.enterText(find.byType(TextField), '    ');
    await tester.pump();

    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('send becomes enabled once real text is entered',
      (tester) async {
    await pumpComposer(tester);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();

    expect(sendButton(tester).onPressed, isNotNull);
  });

  testWidgets('tapping send invokes the callback once', (tester) async {
    await pumpComposer(tester);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    await tester.tap(find.byType(IconButton));
    await tester.pump();

    expect(sendCount, 1);
  });

  testWidgets('does not clear the field itself', (tester) async {
    // Clearing is the page's job, and only after the send succeeds — a
    // composer that cleared eagerly would lose a rejected draft.
    await pumpComposer(tester);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    await tester.tap(find.byType(IconButton));
    await tester.pump();

    expect(controller.text, 'hello');
  });

  testWidgets('enforces the domain length limit at the input', (tester) async {
    await pumpComposer(tester);

    await tester.enterText(
      find.byType(TextField),
      'a' * (MessageDraft.maxLength + 50),
    );
    await tester.pump();

    expect(controller.text.length, MessageDraft.maxLength);
  });

  testWidgets('shows no counter under the field', (tester) async {
    await pumpComposer(tester);

    await tester.enterText(find.byType(TextField), 'hi');
    await tester.pump();

    expect(find.textContaining('/${MessageDraft.maxLength}'), findsNothing);
  });
}
