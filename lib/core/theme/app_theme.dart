import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/theme/chat_colors.dart';

/// Builds the light and dark themes from a single brand seed.
///
/// Both brightnesses are designed, not inverted: bubble fills, the chat
/// backdrop and the avatar palette each have hand-picked values per brightness,
/// because a mechanically inverted mint bubble becomes an unreadable slab.
abstract final class AppTheme {
  /// Brand teal. Every `ColorScheme` role derives from this one value, so
  /// rebranding is a one-line change.
  static const Color _seed = Color(0xFF0F766E);

  /// Built once and reused.
  ///
  /// `ColorScheme.fromSeed` runs a full tonal-palette derivation, which is not
  /// something to repeat on every rebuild of `MaterialApp`. Dart initialises
  /// `static final` lazily, so neither theme is built until first used.
  static final ThemeData light = _build(Brightness.light);

  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    final chatColors = isLight ? _lightChatColors : _darkChatColors;
    final baseText = isLight
        ? Typography.material2021().black
        : Typography.material2021().white;
    final textTheme = _textTheme(baseText);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      brightness: brightness,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.adaptivePlatformDensity,

      // The bundled Arabic face is registered as a fallback rather than as the
      // primary family: Latin keeps the platform face it was designed for, and
      // Arabic renders identically on every device instead of depending on
      // whatever the OS happens to ship.
      fontFamilyFallback: const ['NotoKufiArabic'],

      extensions: [chatColors],

      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        systemOverlayStyle:
            isLight ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        elevation: 3,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),

      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
      ),

      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.lgAll,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.secondaryContainer,
        side: BorderSide.none,
        labelStyle: textTheme.labelLarge,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
      ),

      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 0.8,
        space: 0.8,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        elevation: 2,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Tightens the default scale slightly: dense list rows read better with a
  /// little negative tracking on titles and a taller body line height.
  static TextTheme _textTheme(TextTheme base) => base.copyWith(
        titleLarge: base.titleLarge?.copyWith(letterSpacing: -0.2),
        titleMedium: base.titleMedium?.copyWith(letterSpacing: -0.1),
        bodyLarge: base.bodyLarge?.copyWith(height: 1.35),
        bodyMedium: base.bodyMedium?.copyWith(height: 1.35),
      );

  static const ChatColors _lightChatColors = ChatColors(
    chatBackground: Color(0xFFF3F1EC),
    outgoingBubble: Color(0xFFD5F0E7),
    onOutgoingBubble: Color(0xFF0B2E28),
    incomingBubble: Color(0xFFFFFFFF),
    onIncomingBubble: Color(0xFF16201F),
    bubbleMeta: Color(0xFF64756F),
    readReceipt: Color(0xFF2F8FD0),
    dateChipBackground: Color(0xFFE2E6E3),
    onDateChip: Color(0xFF505C59),
    presenceOnline: Color(0xFF1F9D5C),
    archiveAction: Color(0xFF0F766E),
    destructiveAction: Color(0xFFB3261E),
    avatarPalette: [
      Color(0xFF1D6FD6),
      Color(0xFF2E7D46),
      Color(0xFFB45309),
      Color(0xFF6D28D9),
      Color(0xFFB91C1C),
      Color(0xFF0F766E),
      Color(0xFF0369A1),
      Color(0xFFBE185D),
    ],
  );

  static const ChatColors _darkChatColors = ChatColors(
    chatBackground: Color(0xFF0D1211),
    outgoingBubble: Color(0xFF17453E),
    onOutgoingBubble: Color(0xFFDFF3EE),
    incomingBubble: Color(0xFF1C2422),
    onIncomingBubble: Color(0xFFE4EAE8),
    bubbleMeta: Color(0xFF93A5A0),
    readReceipt: Color(0xFF6BBCEA),
    dateChipBackground: Color(0xFF222B29),
    onDateChip: Color(0xFFA6B4B0),
    presenceOnline: Color(0xFF3FCB86),
    archiveAction: Color(0xFF2A9D8F),
    destructiveAction: Color(0xFFE5726F),
    avatarPalette: [
      Color(0xFF7DB1F5),
      Color(0xFF7FD1A0),
      Color(0xFFF0BA6B),
      Color(0xFFB79BF7),
      Color(0xFFF08F8C),
      Color(0xFF5FCBBE),
      Color(0xFF74C6F2),
      Color(0xFFF191B8),
    ],
  );
}
