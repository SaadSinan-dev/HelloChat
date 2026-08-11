import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/calls/domain/entities/call_log_entry.dart';

/// Read-only access to the call history.
///
/// Filtering is applied by the domain's `applyFilter` on the emitted list
/// rather than being pushed into the query, so switching tabs re-derives from
/// memory instead of re-reading the source.
abstract interface class CallRepository {
  Stream<Result<List<CallLogEntry>>> watchCalls();
}
