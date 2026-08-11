import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/widgets/state_views.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation_query.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_cubit.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_state.dart';
import 'package:hello_chat/features/chat/presentation/conversations/pages/conversations_page.dart';
import 'package:hello_chat/features/chat/presentation/conversations/widgets/conversation_tile.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/pump_app.dart';

class _MockConversationsCubit extends MockCubit<ConversationsState>
    implements ConversationsCubit {}

void main() {
  late _MockConversationsCubit cubit;

  setUp(() {
    cubit = _MockConversationsCubit();
  });

  Future<void> pumpPage(WidgetTester tester, ConversationsState state) {
    when(() => cubit.state).thenReturn(state);
    whenListen(cubit, const Stream<ConversationsState>.empty(),
        initialState: state);

    return tester.pumpApp(
      BlocProvider<ConversationsCubit>.value(
        value: cubit,
        child: const ConversationsPage(),
      ),
    );
  }

  testWidgets('shows placeholder rows on a cold start', (tester) async {
    await pumpPage(
      tester,
      const ConversationsState(status: ConversationsStatus.loading),
    );

    expect(find.byType(ListSkeleton), findsOneWidget);
  });

  testWidgets('keeps showing data while refreshing', (tester) async {
    final items = [conversation(id: 'a', title: 'Ahmed')];

    await pumpPage(
      tester,
      ConversationsState(
        // Busy, but with data already loaded.
        status: ConversationsStatus.loading,
        source: items,
        visible: items,
      ),
    );

    // Flashing back to skeletons on every pull-to-refresh would be a
    // regression, not a loading state.
    expect(find.byType(ListSkeleton), findsNothing);
    expect(find.text('Ahmed'), findsOneWidget);
  });

  testWidgets('shows an error view with a retry for a retryable failure',
      (tester) async {
    await pumpPage(
      tester,
      const ConversationsState(
        status: ConversationsStatus.failure,
        failure: NetworkFailure(),
      ),
    );

    expect(find.byType(ErrorStateView), findsOneWidget);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('retry asks the cubit to reload', (tester) async {
    when(cubit.load).thenAnswer((_) async {});
    await pumpPage(
      tester,
      const ConversationsState(
        status: ConversationsStatus.failure,
        failure: NetworkFailure(),
      ),
    );

    await tester.tap(find.text('Try again'));
    await tester.pump();

    verify(cubit.load).called(1);
  });

  testWidgets('offers no retry for a failure that retrying cannot fix',
      (tester) async {
    await pumpPage(
      tester,
      const ConversationsState(
        status: ConversationsStatus.failure,
        failure: UnauthorizedFailure(),
      ),
    );

    expect(find.text('Access denied'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('shows the blank-slate empty state when there is no data',
      (tester) async {
    await pumpPage(
      tester,
      const ConversationsState(status: ConversationsStatus.ready),
    );

    expect(find.text('No conversations yet'), findsOneWidget);
  });

  testWidgets('distinguishes an empty search from an empty inbox',
      (tester) async {
    await pumpPage(
      tester,
      const ConversationsState(
        status: ConversationsStatus.ready,
        query: ConversationQuery(searchTerm: 'zzz'),
      ),
    );

    expect(find.text('No matches'), findsOneWidget);
    expect(find.textContaining('zzz'), findsOneWidget);
    expect(find.text('No conversations yet'), findsNothing);
  });

  testWidgets('renders one tile per visible conversation', (tester) async {
    final items = [
      conversation(id: 'a', title: 'Ahmed'),
      conversation(id: 'b', title: 'Layla'),
    ];

    await pumpPage(
      tester,
      ConversationsState(
        status: ConversationsStatus.ready,
        source: items,
        visible: items,
      ),
    );

    expect(find.byType(ConversationTile), findsNWidgets(2));
  });

  testWidgets('typing in the search field forwards the term to the cubit',
      (tester) async {
    await pumpPage(
      tester,
      const ConversationsState(status: ConversationsStatus.ready),
    );

    await tester.enterText(find.byType(TextField), 'ahmed');
    await tester.pump();

    verify(() => cubit.search('ahmed')).called(1);
  });

  testWidgets('selecting a filter chip forwards it to the cubit',
      (tester) async {
    await pumpPage(
      tester,
      const ConversationsState(status: ConversationsStatus.ready),
    );

    await tester.tap(find.text('Unread'));
    await tester.pump();

    verify(() => cubit.filterBy(ConversationFilter.unread)).called(1);
  });
}
