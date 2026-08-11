import 'package:equatable/equatable.dart';

/// Which way the call went, and whether it connected.
///
/// `missed` is a direction rather than a flag because a missed call is always
/// incoming — modelling it as `incoming + wasMissed` would allow the
/// nonsensical "missed outgoing call".
enum CallDirection { incoming, outgoing, missed }

enum CallMedium { voice, video }

/// One entry in the call history.
final class CallLogEntry extends Equatable {
  const CallLogEntry({
    required this.id,
    required this.contactName,
    required this.direction,
    required this.medium,
    required this.occurredAt,
  });

  final String id;
  final String contactName;
  final CallDirection direction;
  final CallMedium medium;
  final DateTime occurredAt;

  bool get isMissed => direction == CallDirection.missed;

  @override
  List<Object?> get props => [id, contactName, direction, medium, occurredAt];
}

/// Which slice of the history to show.
enum CallFilter { all, missed }

extension CallLogQuerying on List<CallLogEntry> {
  /// Filters and orders the log, most recent first.
  List<CallLogEntry> applyFilter(CallFilter filter) {
    final matches = switch (filter) {
      CallFilter.all => [...this],
      CallFilter.missed => where((entry) => entry.isMissed).toList(),
    };

    return matches..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  }
}
