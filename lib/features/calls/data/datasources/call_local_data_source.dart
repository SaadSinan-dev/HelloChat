import 'package:hello_chat/features/calls/data/models/call_log_model.dart';

abstract interface class CallLocalDataSource {
  Stream<List<CallLogModel>> watchCalls();
}

/// Seeded, read-only call history.
///
/// Placing calls is not something this build can do — there is no telephony or
/// WebRTC layer — so the log is fixture data. It is shaped and parsed exactly
/// as a real source would be, which is what makes it replaceable.
final class CallLocalDataSourceImpl implements CallLocalDataSource {
  CallLocalDataSourceImpl({
    Duration readLatency = const Duration(milliseconds: 240),
    DateTime Function() clock = DateTime.now,
  })  : _readLatency = readLatency,
        _clock = clock;

  final Duration _readLatency;
  final DateTime Function() _clock;

  @override
  Stream<List<CallLogModel>> watchCalls() async* {
    await Future<void>.delayed(_readLatency);
    yield [for (final json in _seed(_clock())) CallLogModel.fromJson(json)];
  }

  static List<Map<String, dynamic>> _seed(DateTime now) {
    const entries = [
      ('Ahmed Al-Hassan', 'missed', 'voice', 25),
      ('Fatima Khalil', 'outgoing', 'video', 90),
      ('Work Team', 'incoming', 'voice', 300),
      ('Omar Nasser', 'outgoing', 'voice', 480),
      ('Layla Kareem', 'missed', 'video', 1500),
      ('Sara Mahmoud', 'incoming', 'voice', 2880),
      ('Khaled Samir', 'outgoing', 'voice', 4320),
      ('Nour Al-Din', 'missed', 'voice', 7200),
      ('Rami Ziad', 'incoming', 'video', 10080),
      ('Maya Faris', 'outgoing', 'voice', 20160),
    ];

    return [
      for (var index = 0; index < entries.length; index++)
        {
          'id': 'call_$index',
          'contactName': entries[index].$1,
          'direction': entries[index].$2,
          'medium': entries[index].$3,
          'occurredAt': now
              .subtract(Duration(minutes: entries[index].$4))
              .toIso8601String(),
        },
    ];
  }
}
