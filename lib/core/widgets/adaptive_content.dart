import 'package:flutter/material.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';

/// Centres content and caps its width.
///
/// Without this, a list row on a tablet or a resized desktop window stretches
/// to the full viewport, leaving the avatar and the timestamp separated by a
/// hand's width of nothing.
class AdaptiveContent extends StatelessWidget {
  const AdaptiveContent({
    required this.child,
    super.key,
    this.maxWidth = AppSizes.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
