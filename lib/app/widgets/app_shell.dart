import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';

/// Frame around the four primary destinations.
///
/// Owns the app bar, the navigation affordance and the compose action;
/// the branch pages render only their own content.
///
/// The previous version also had a drawer listing Chats, Contacts,
/// Notifications, Saved Messages, Settings and Logout — every one of them
/// wired to an empty callback, and the first two duplicating the bottom bar.
/// It is gone rather than reimplemented: there is no second tier of navigation
/// in this app for a drawer to hold.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final destinations = _destinations(context);
    final index = navigationShell.currentIndex;

    return LayoutBuilder(
      builder: (context, constraints) {
        // A rail rather than a bottom bar on wider viewports: in landscape on a
        // phone, a bottom bar plus the keyboard leaves almost no room for the
        // list itself.
        final usesRail = AppBreakpoints.prefersNavigationRail(
          constraints.maxWidth,
        );

        return Scaffold(
          appBar: AppBar(
            title: index == 0
                ? Text(
                    context.l10n.appName,
                    // The one place the bundled display face is used.
                    style: context.textTheme.titleLarge?.copyWith(
                      fontFamily: 'FacultyGlyphic',
                      fontWeight: FontWeight.w400,
                    ),
                  )
                : Text(destinations[index].label),
          ),
          body: usesRail
              ? Row(
                  children: [
                    _Rail(
                      destinations: destinations,
                      selectedIndex: index,
                      onSelected: _goToBranch,
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: navigationShell),
                  ],
                )
              : navigationShell,
          bottomNavigationBar: usesRail
              ? null
              : NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: _goToBranch,
                  destinations: [
                    for (final destination in destinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.selectedIcon),
                        label: destination.label,
                      ),
                  ],
                ),
          // Composing a message starts by choosing who to send it to, so the
          // action opens contacts rather than a blank thread.
          floatingActionButton: index == 0
              ? FloatingActionButton(
                  onPressed: () => _goToBranch(1),
                  tooltip: context.l10n.newChat,
                  child: const Icon(Icons.edit_square),
                )
              : null,
        );
      },
    );
  }

  /// Tapping the active destination pops that branch back to its root, which is
  /// the behaviour users expect from a tab bar.
  void _goToBranch(int index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );

  List<_Destination> _destinations(BuildContext context) {
    final l10n = context.l10n;
    return [
      _Destination(
        label: l10n.navChats,
        icon: Icons.chat_bubble_outline_rounded,
        selectedIcon: Icons.chat_bubble_rounded,
      ),
      _Destination(
        label: l10n.navContacts,
        icon: Icons.people_outline_rounded,
        selectedIcon: Icons.people_rounded,
      ),
      _Destination(
        label: l10n.navCalls,
        icon: Icons.call_outlined,
        selectedIcon: Icons.call_rounded,
      ),
      _Destination(
        label: l10n.navProfile,
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
      ),
    ];
  }
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    // The rail can be taller than a short landscape viewport once labels are
    // shown. This is the documented way to make one scroll: give it at least
    // the viewport height, then let it grow beyond that inside a scroll view.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelected,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: Text(destination.label),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
