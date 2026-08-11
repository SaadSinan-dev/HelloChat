import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/avatar_identity.dart';

/// Circular avatar with a deterministic colour, initials fallback and an
/// optional presence dot.
///
/// One widget for every avatar in the app. The four previous copies each had
/// slightly different sizes, palettes and initials rules, so the same person
/// appeared in a different colour depending on which screen you were looking at.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.name,
    super.key,
    this.imageUrl,
    this.radius = AppSizes.avatarRadiusMedium,
    this.isGroup = false,
    this.showPresence = false,
    this.semanticLabel,
  });

  final String name;
  final String? imageUrl;
  final double radius;
  final bool isGroup;

  /// Draws the online indicator. The caller decides — a group is never online.
  final bool showPresence;

  /// Left null when the surrounding row already announces the name, so a
  /// screen reader does not read it twice.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final identity = AvatarIdentity.forName(name);
    final color = context.chatColors.avatarColor(identity.seed);
    final diameter = radius * 2;

    final avatar = SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: _Face(
              identity: identity,
              color: color,
              imageUrl: imageUrl,
              isGroup: isGroup,
              radius: radius,
            ),
          ),
          if (showPresence)
            // Directional rather than `right`, so the dot stays on the outer
            // edge of the avatar when the app is in Arabic.
            const PositionedDirectional(
              end: 0,
              bottom: 0,
              child: _PresenceDot(),
            ),
        ],
      ),
    );

    if (semanticLabel == null) {
      return ExcludeSemantics(child: avatar);
    }
    return Semantics(label: semanticLabel, image: true, child: avatar);
  }
}

class _Face extends StatelessWidget {
  const _Face({
    required this.identity,
    required this.color,
    required this.isGroup,
    required this.radius,
    this.imageUrl,
  });

  final AvatarIdentity identity;
  final Color color;
  final String? imageUrl;
  final bool isGroup;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: isGroup
            ? Icon(Icons.group_rounded, color: color, size: radius)
            : Text(
                identity.initials,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  // Scales with the avatar so one widget serves every size.
                  fontSize: radius * 0.62,
                ),
              ),
      ),
    );

    final url = imageUrl;
    if (url == null) return placeholder;

    return ClipOval(
      child: Image.network(
        url,
        fit: BoxFit.cover,
        // A dead avatar URL must degrade to initials, never to a broken-image
        // glyph or an exception in the middle of a list.
        errorBuilder: (_, __, ___) => placeholder,
        frameBuilder: (_, child, frame, wasSynchronous) {
          if (wasSynchronous || frame != null) return child;
          return placeholder;
        },
      ),
    );
  }
}

class _PresenceDot extends StatelessWidget {
  const _PresenceDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.presenceDot,
      height: AppSizes.presenceDot,
      decoration: BoxDecoration(
        color: context.chatColors.presenceOnline,
        shape: BoxShape.circle,
        // Ringed in the surface colour so the dot reads as separate from the
        // avatar rather than as part of the image.
        border: Border.all(
          color: context.colors.surface,
          width: AppSizes.presenceDotBorder,
        ),
      ),
    );
  }
}
