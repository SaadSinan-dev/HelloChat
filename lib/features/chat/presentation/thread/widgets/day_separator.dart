import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';

/// Date heading above the first message of each day.
///
/// The previous version rendered a hardcoded "Today" chip above the first row
/// regardless of when the messages were actually sent.
class DaySeparator extends StatelessWidget {
  const DaySeparator({required this.day, required this.formatter, super.key});

  final DateTime day;
  final TimestampFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final chatColors = context.chatColors;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 1,
        ),
        decoration: BoxDecoration(
          color: chatColors.dateChipBackground,
          borderRadius: AppRadius.smAll,
        ),
        child: Text(
          formatter.daySeparator(day),
          style: context.textTheme.labelSmall?.copyWith(
            color: chatColors.onDateChip,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
