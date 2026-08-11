import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/l10n/generated/app_localizations.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/presentation/conversations/widgets/conversation_tile.dart';
import 'package:hello_chat/features/chat/presentation/widgets/delivery_status_icon.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late TimestampFormatter formatter;

  setUpAll(() async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    formatter = TimestampFormatter(
      l10n: l10n,
      localeName: 'en',
      // Pinned so timestamp assertions do not depend on when the suite runs.
      clock: () => DateTime(2026, 8, 10, 15),
    );
  });

  Future<void> pumpTile(WidgetTester tester, Conversation item) {
    return tester.pumpApp(
      ConversationTile(
        conversation: item,
        formatter: formatter,
        onTap: () {},
        onLongPress: () {},
      ),
    );
  }

  testWidgets('renders the title and last message preview', (tester) async {
    await pumpTile(
      tester,
      conversation(title: 'Ahmed Al-Hassan', lastMessage: message(body: 'On my way')),
    );

    expect(find.text('Ahmed Al-Hassan'), findsOneWidget);
    expect(find.text('On my way'), findsOneWidget);
  });

  testWidgets('prefixes the sender in a group conversation', (tester) async {
    await pumpTile(
      tester,
      conversation(
        title: 'Work Team',
        isGroup: true,
        lastMessage: message(body: 'Staging is up', senderName: 'Omar'),
      ),
    );

    expect(find.text('Omar: Staging is up'), findsOneWidget);
  });

  testWidgets('does not prefix the sender on an outgoing message',
      (tester) async {
    await pumpTile(
      tester,
      conversation(
        title: 'Work Team',
        isGroup: true,
        lastMessage: message(
          body: 'On it',
          senderName: 'Omar',
          isOutgoing: true,
        ),
      ),
    );

    expect(find.text('On it'), findsOneWidget);
  });

  testWidgets('shows a tombstone when the last message was deleted',
      (tester) async {
    await pumpTile(
      tester,
      conversation(lastMessage: message(body: '', isDeleted: true)),
    );

    expect(find.text('This message was deleted'), findsOneWidget);
  });

  testWidgets('shows the unread count', (tester) async {
    await pumpTile(tester, conversation(unreadCount: 7));

    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('caps the unread badge at 99+', (tester) async {
    await pumpTile(tester, conversation(unreadCount: 250));

    expect(find.text('99+'), findsOneWidget);
    expect(find.text('250'), findsNothing);
  });

  testWidgets('shows a pin instead of a badge when read and pinned',
      (tester) async {
    await pumpTile(tester, conversation(isPinned: true));

    expect(find.byIcon(Icons.push_pin_rounded), findsOneWidget);
  });

  testWidgets('prefers the unread badge over the pin icon', (tester) async {
    await pumpTile(tester, conversation(isPinned: true, unreadCount: 2));

    expect(find.byIcon(Icons.push_pin_rounded), findsNothing);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('shows delivery ticks only for outgoing messages',
      (tester) async {
    await pumpTile(
      tester,
      conversation(lastMessage: message(isOutgoing: true)),
    );
    expect(find.byType(DeliveryStatusIcon), findsOneWidget);

    await pumpTile(tester, conversation(lastMessage: message()));
    expect(find.byType(DeliveryStatusIcon), findsNothing);
  });

  testWidgets('hides ticks for a deleted outgoing message', (tester) async {
    await pumpTile(
      tester,
      conversation(
        lastMessage: message(isOutgoing: true, isDeleted: true),
      ),
    );

    expect(find.byType(DeliveryStatusIcon), findsNothing);
  });

  testWidgets('shows a mute icon for a muted conversation', (tester) async {
    await pumpTile(tester, conversation(isMuted: true));

    expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
  });

  testWidgets('exposes one merged semantics node with the unread count',
      (tester) async {
    await pumpTile(
      tester,
      conversation(
        title: 'Ahmed',
        unreadCount: 3,
        lastMessage: message(body: 'Hello'),
      ),
    );

    // Read as a single sentence rather than five disconnected fragments.
    expect(
      find.bySemanticsLabel('Ahmed. Hello. 3 unread messages'),
      findsOneWidget,
    );
  });

  testWidgets('remains activatable through the semantics tree',
      (tester) async {
    var tapped = false;
    await tester.pumpApp(
      ConversationTile(
        conversation: conversation(title: 'Ahmed'),
        formatter: formatter,
        onTap: () => tapped = true,
        onLongPress: () {},
      ),
    );

    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp('Ahmed')));
    await tester.pump();

    expect(tapped, isTrue);
    handle.dispose();
  });
}
