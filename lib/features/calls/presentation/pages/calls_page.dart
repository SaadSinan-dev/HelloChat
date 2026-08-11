import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/core/widgets/adaptive_content.dart';
import 'package:hello_chat/core/widgets/state_views.dart';
import 'package:hello_chat/features/calls/domain/entities/call_log_entry.dart';
import 'package:hello_chat/features/calls/presentation/cubit/calls_cubit.dart';
import 'package:hello_chat/features/calls/presentation/cubit/calls_state.dart';
import 'package:hello_chat/features/calls/presentation/widgets/call_tile.dart';

/// The calls tab.
class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AdaptiveContent(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: BlocSelector<CallsCubit, CallsState, CallFilter>(
              selector: (state) => state.filter,
              builder: (context, filter) => SegmentedButton<CallFilter>(
                segments: [
                  ButtonSegment(
                    value: CallFilter.all,
                    label: Text(l10n.callsFilterAll),
                  ),
                  ButtonSegment(
                    value: CallFilter.missed,
                    label: Text(l10n.callsFilterMissed),
                  ),
                ],
                selected: {filter},
                showSelectedIcon: false,
                onSelectionChanged: (selection) =>
                    context.read<CallsCubit>().filterBy(selection.first),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<CallsCubit, CallsState>(builder: _buildBody),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, CallsState state) {
    if (state.isBusy && state.source.isEmpty) return const ListSkeleton();

    if (state.hasFailed && state.source.isEmpty) {
      return ErrorStateView(
        failure: state.failure!,
        onRetry: () => unawaited(context.read<CallsCubit>().load()),
      );
    }

    if (state.isEmpty) {
      final l10n = context.l10n;
      // "No missed calls" is good news; "no calls yet" is a blank slate. They
      // deserve different words.
      final isMissedFilter = state.filter == CallFilter.missed;
      return EmptyStateView(
        icon: isMissedFilter
            ? Icons.check_circle_outline_rounded
            : Icons.call_outlined,
        title: isMissedFilter ? l10n.callsNoMissedTitle : l10n.callsEmptyTitle,
        message: isMissedFilter ? l10n.callsNoMissedBody : l10n.callsEmptyBody,
      );
    }

    final formatter = TimestampFormatter(
      l10n: context.l10n,
      localeName: Localizations.localeOf(context).toLanguageTag(),
    );

    return ListView.builder(
      itemCount: state.visible.length,
      itemBuilder: (context, index) {
        final entry = state.visible[index];
        return CallTile(
          key: ValueKey(entry.id),
          entry: entry,
          formatter: formatter,
        );
      },
    );
  }
}
