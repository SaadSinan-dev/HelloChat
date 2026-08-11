import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hello_chat/app/widgets/app_shell.dart';
import 'package:hello_chat/core/di/injector.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/routing/app_routes.dart';
import 'package:hello_chat/core/widgets/state_views.dart';
import 'package:hello_chat/features/calls/presentation/cubit/calls_cubit.dart';
import 'package:hello_chat/features/calls/presentation/pages/calls_page.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_cubit.dart';
import 'package:hello_chat/features/chat/presentation/conversations/pages/conversations_page.dart';
import 'package:hello_chat/features/chat/presentation/thread/cubit/thread_cubit.dart';
import 'package:hello_chat/features/chat/presentation/thread/pages/thread_page.dart';
import 'package:hello_chat/features/contacts/presentation/cubit/contacts_cubit.dart';
import 'package:hello_chat/features/contacts/presentation/pages/contacts_page.dart';
import 'package:hello_chat/features/settings/presentation/pages/profile_page.dart';

/// Builds the app's router.
///
/// This is the only place besides the composition root that touches `getIt`.
/// Cubits are provided per route, so their lifetime matches the screen's and
/// pages never reach into the container themselves.
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.chats,
    routes: [
      // An indexed stack, so switching tabs preserves each branch's scroll
      // position and state instead of rebuilding it.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.chats,
                builder: (context, state) => BlocProvider(
                  create: (_) => getIt<ConversationsCubit>()..load(),
                  child: const ConversationsPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.contacts,
                builder: (context, state) => BlocProvider(
                  create: (_) => getIt<ContactsCubit>()..load(),
                  child: const ContactsPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calls,
                builder: (context, state) => BlocProvider(
                  create: (_) => getIt<CallsCubit>()..load(),
                  child: const CallsPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // Outside the shell: a thread covers the navigation bar, and is the
      // target of `/chat/<id>` deep links.
      GoRoute(
        path: AppRoutes.threadPattern,
        builder: (context, state) {
          final conversationId =
              state.pathParameters[AppRoutes.conversationIdParam]!;
          return BlocProvider(
            create: (_) => getIt<ThreadCubit>(param1: conversationId)..load(),
            child: const ThreadPage(),
          );
        },
      ),
    ],
    // A mistyped or stale link lands on a real screen with a way out, rather
    // than go_router's raw exception text.
    errorBuilder: (context, state) => const _UnknownRoutePage(),
  );
}

class _UnknownRoutePage extends StatelessWidget {
  const _UnknownRoutePage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // Built from EmptyStateView rather than ErrorStateView: a missing route is
    // not retryable, so `ErrorStateView` would correctly suppress its retry
    // button and leave the user stranded. This screen needs a way out, not a
    // repeat of the same failed navigation.
    return Scaffold(
      appBar: AppBar(),
      body: EmptyStateView(
        icon: Icons.explore_off_rounded,
        title: l10n.errorNotFoundTitle,
        message: l10n.errorNotFoundBody,
        action: FilledButton.tonal(
          onPressed: () => context.go(AppRoutes.chats),
          child: Text(l10n.navChats),
        ),
      ),
    );
  }
}
