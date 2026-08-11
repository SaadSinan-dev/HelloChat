import 'package:hello_chat/core/data/repository_boundary.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/calls/data/datasources/call_local_data_source.dart';
import 'package:hello_chat/features/calls/domain/entities/call_log_entry.dart';
import 'package:hello_chat/features/calls/domain/repositories/call_repository.dart';

final class CallRepositoryImpl with RepositoryBoundary implements CallRepository {
  CallRepositoryImpl({
    required CallLocalDataSource dataSource,
    required this.logger,
  }) : _dataSource = dataSource;

  final CallLocalDataSource _dataSource;

  @override
  final AppLogger logger;

  @override
  Stream<Result<List<CallLogEntry>>> watchCalls() => guardStream(
        _dataSource.watchCalls().map(
              (models) => [for (final model in models) model.toEntity()],
            ),
        description: 'Watching call history',
      );
}
