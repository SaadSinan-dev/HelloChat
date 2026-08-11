import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';

void main() {
  // Bucketing is tested directly rather than through the formatted string, so
  // these assertions do not depend on locale data being loaded.
  group('bucketFor', () {
    final now = DateTime(2026, 8, 10, 14, 30);

    test('treats any time earlier the same day as today', () {
      expect(
        TimestampFormatter.bucketFor(DateTime(2026, 8, 10, 0, 1), now),
        TimestampBucket.today,
      );
    });

    test('compares calendar days, not elapsed hours', () {
      // 35 minutes earlier, but on the previous calendar day.
      final justBeforeMidnight = DateTime(2026, 8, 9, 23, 55);
      final justAfterMidnight = DateTime(2026, 8, 10, 0, 5);

      expect(
        TimestampFormatter.bucketFor(justBeforeMidnight, justAfterMidnight),
        TimestampBucket.yesterday,
      );
    });

    test('marks the previous calendar day as yesterday', () {
      expect(
        TimestampFormatter.bucketFor(DateTime(2026, 8, 9, 23), now),
        TimestampBucket.yesterday,
      );
    });

    test('marks two to six days back as within the week', () {
      for (var daysBack = 2; daysBack <= 6; daysBack++) {
        expect(
          TimestampFormatter.bucketFor(
            now.subtract(Duration(days: daysBack)),
            now,
          ),
          TimestampBucket.withinWeek,
          reason: '$daysBack days back should still be within the week',
        );
      }
    });

    test('marks seven days back as older', () {
      expect(
        TimestampFormatter.bucketFor(DateTime(2026, 8, 3, 14), now),
        TimestampBucket.older,
      );
    });

    test('treats a future timestamp as today rather than falling through', () {
      // Clock skew should not produce a negative-day bucket.
      expect(
        TimestampFormatter.bucketFor(DateTime(2026, 8, 12), now),
        TimestampBucket.today,
      );
    });

    test('handles a month boundary', () {
      final firstOfMonth = DateTime(2026, 9, 1, 9);

      expect(
        TimestampFormatter.bucketFor(DateTime(2026, 8, 31, 23), firstOfMonth),
        TimestampBucket.yesterday,
      );
    });

    test('handles a year boundary', () {
      final newYear = DateTime(2027, 1, 1, 9);

      expect(
        TimestampFormatter.bucketFor(DateTime(2026, 12, 31, 23), newYear),
        TimestampBucket.yesterday,
      );
    });
  });
}
