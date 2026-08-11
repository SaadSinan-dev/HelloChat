import 'package:flutter/widgets.dart';

/// Vertical and horizontal rhythm, on a 4pt grid.
///
/// Every gap in the app resolves to one of these. Arbitrary `EdgeInsets.all(13)`
/// values are what make a UI look assembled rather than designed.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;

  /// Large enough to always render as a capsule at any realistic height.
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Named to avoid colliding with Flutter's own `Durations` class.
abstract final class AppDurations {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 400);

  /// How long a transient confirmation stays on screen.
  static const Duration snackBar = Duration(seconds: 3);
}

abstract final class AppSizes {
  /// Material's minimum accessible touch target. Anything tappable that is
  /// visually smaller than this is padded out to meet it.
  static const double minTouchTarget = 48;

  static const double avatarRadiusSmall = 20;
  static const double avatarRadiusMedium = 26;
  static const double avatarRadiusLarge = 56;

  static const double presenceDot = 13;
  static const double presenceDotBorder = 2.5;

  static const double iconSmall = 15;
  static const double iconMedium = 22;
  static const double iconLarge = 28;
  static const double iconEmptyState = 64;

  /// Keeps list rows from stretching to absurd line lengths on tablets and
  /// desktop windows.
  static const double maxContentWidth = 720;

  /// Ceiling on the composer so a long draft scrolls instead of eating the
  /// message list.
  static const double composerMaxHeight = 140;
}

/// Layout classes, following the Material 3 window size classes.
abstract final class AppBreakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  static bool isCompact(double width) => width < medium;

  /// At this width a navigation rail replaces the bottom bar: it keeps the
  /// destinations reachable without consuming a full row of vertical space,
  /// which matters most in landscape.
  static bool prefersNavigationRail(double width) => width >= medium;
}
