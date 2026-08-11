import 'package:hello_chat/core/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';

/// How recent a timestamp is, relative to the current calendar day.
///
/// Split out from formatting so the bucketing rules — the part with the
/// off-by-one risk — can be unit tested without loading locale data.
enum TimestampBucket { today, yesterday, withinWeek, older }

/// Locale-aware, relative timestamp rendering.
///
/// [now] is injectable so tests can pin "today" instead of depending on when
/// the suite happens to run.
final class TimestampFormatter {
  TimestampFormatter({
    required AppLocalizations l10n,
    required String localeName,
    DateTime Function()? clock,
  })  : _l10n = l10n,
        _localeName = localeName,
        _clock = clock ?? DateTime.now;

  final AppLocalizations _l10n;
  final String _localeName;
  final DateTime Function() _clock;

  /// Compares calendar days rather than elapsed hours: a message sent at 23:55
  /// is "Yesterday" at 00:05, not "10 minutes ago".
  static TimestampBucket bucketFor(DateTime timestamp, DateTime now) {
    final day = DateTime(timestamp.year, timestamp.month, timestamp.day);
    final today = DateTime(now.year, now.month, now.day);
    final daysApart = today.difference(day).inDays;

    return switch (daysApart) {
      <= 0 => TimestampBucket.today,
      1 => TimestampBucket.yesterday,
      < 7 => TimestampBucket.withinWeek,
      _ => TimestampBucket.older,
    };
  }

  /// Trailing label on a conversation row: time today, weekday this week,
  /// short date beyond that.
  String conversationTimestamp(DateTime timestamp) {
    return switch (bucketFor(timestamp, _clock())) {
      TimestampBucket.today => time(timestamp),
      TimestampBucket.yesterday => _l10n.dateYesterday,
      TimestampBucket.withinWeek =>
        DateFormat.EEEE(_localeName).format(timestamp),
      TimestampBucket.older => DateFormat.yMd(_localeName).format(timestamp),
    };
  }

  /// Clock time, in the locale's own convention — 12-hour with AM/PM in
  /// English, 24-hour in Arabic — rather than a hand-rolled `h:mm a`.
  String time(DateTime timestamp) =>
      DateFormat.jm(_localeName).format(timestamp);

  /// Separator shown above the first message of each day in a thread.
  String daySeparator(DateTime timestamp) {
    return switch (bucketFor(timestamp, _clock())) {
      TimestampBucket.today => _l10n.dateToday,
      TimestampBucket.yesterday => _l10n.dateYesterday,
      TimestampBucket.withinWeek =>
        DateFormat.EEEE(_localeName).format(timestamp),
      TimestampBucket.older =>
        DateFormat.yMMMMd(_localeName).format(timestamp),
    };
  }
}
