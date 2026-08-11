import 'package:flutter/material.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/l10n/failure_l10n.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';

/// Shown when a screen loaded successfully but has nothing to display.
///
/// Distinct from [ErrorStateView] on purpose: "you have no chats yet" and
/// "we could not load your chats" call for different words and different
/// actions, and collapsing them into one grey spinner is how apps end up
/// telling users nothing.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return _CenteredMessage(
      icon: icon,
      iconColor: context.colors.onSurfaceVariant.withValues(alpha: 0.5),
      title: title,
      message: message,
      action: action,
    );
  }
}

/// Renders a [Failure] as localised copy, with a retry only where retrying can
/// actually change the outcome.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({required this.failure, super.key, this.onRetry});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canRetry = onRetry != null && failure.isRetryable;

    return _CenteredMessage(
      icon: _iconFor(failure),
      iconColor: context.colors.error,
      title: failure.title(l10n),
      message: failure.body(l10n),
      action: canRetry
          ? FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.actionRetry),
            )
          : null,
    );
  }

  static IconData _iconFor(Failure failure) => switch (failure) {
        NetworkFailure() => Icons.wifi_off_rounded,
        TimeoutFailure() => Icons.hourglass_disabled_rounded,
        NotFoundFailure() => Icons.search_off_rounded,
        UnauthorizedFailure() => Icons.lock_outline_rounded,
        CacheFailure() => Icons.sd_card_alert_outlined,
        ValidationFailure() || UnexpectedFailure() =>
          Icons.error_outline_rounded,
      };
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      // Scrollable so the content never overflows in landscape on a short
      // screen, which is where fixed-height empty states usually break.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSizes.iconEmptyState, color: iconColor),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Placeholder rows shown while a list loads.
///
/// Preferred over a centred spinner because it preserves the layout the user is
/// about to see, so the screen settles instead of jumping.
class ListSkeleton extends StatefulWidget {
  const ListSkeleton({super.key, this.rows = 8});

  final int rows;

  @override
  State<ListSkeleton> createState() => _ListSkeletonState();
}

class _ListSkeletonState extends State<ListSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.colors.onSurface;

    return ExcludeSemantics(
      child: ListView.builder(
        // Placeholders are not interactive; scrolling them serves no purpose
        // and would let the user fling an empty list.
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.rows,
        itemBuilder: (context, index) => FadeTransition(
          opacity: Tween<double>(begin: 0.35, end: 0.7).animate(_pulse),
          child: _SkeletonRow(color: base.withValues(alpha: 0.10)),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.avatarRadiusMedium * 2,
            height: AppSizes.avatarRadiusMedium * 2,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bar(color: color, widthFactor: 0.45),
                const SizedBox(height: AppSpacing.sm),
                _Bar(color: color, widthFactor: 0.75),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.color, required this.widthFactor});

  final Color color;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: 11,
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppRadius.smAll,
        ),
      ),
    );
  }
}
