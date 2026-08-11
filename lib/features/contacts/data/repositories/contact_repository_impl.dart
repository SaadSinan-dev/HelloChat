import 'package:hello_chat/core/data/repository_boundary.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/contacts/data/datasources/contact_local_data_source.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';
import 'package:hello_chat/features/contacts/domain/repositories/contact_repository.dart';

final class ContactRepositoryImpl
    with RepositoryBoundary
    implements ContactRepository {
  ContactRepositoryImpl({
    required ContactLocalDataSource dataSource,
    required this.logger,
  }) : _dataSource = dataSource;

  final ContactLocalDataSource _dataSource;

  @override
  final AppLogger logger;

  @override
  Stream<Result<List<Contact>>> watchContacts() => guardStream(
        _dataSource.watchContacts().map(
              (models) => [for (final model in models) model.toEntity()],
            ),
        description: 'Watching contacts',
      );
}
