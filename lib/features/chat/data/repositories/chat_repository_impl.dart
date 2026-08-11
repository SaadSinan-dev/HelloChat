import 'package:hello_chat/core/data/repository_boundary.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:hello_chat/features/chat/data/models/conversation_snapshot.dart';
import 'package:hello_chat/features/chat/data/models/message_model.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';

/// Translates the local store into domain terms.
///
/// Two responsibilities, and only these two: mapping models to entities, and
/// converting thrown faults into [Result] values. Business rules live in the
/// domain; storage details live in the data source.
final class ChatRepositoryImpl with RepositoryBoundary implements ChatRepository {
  ChatRepositoryImpl({
    required ChatLocalDataSource dataSource,
    required this.logger,
    String Function()? idGenerator,
    DateTime Function() clock = DateTime.now,
  })  : _dataSource = dataSource,
        _clock = clock,
        _newId = idGenerator ?? _defaultIdGenerator;

  final ChatLocalDataSource _dataSource;
  final DateTime Function() _clock;
  final String Function() _newId;

  @override
  final AppLogger logger;

  @override
  Stream<Result<List<Conversation>>> watchConversations() {
    return guardStream(
      _dataSource.watchConversations().map(_toConversations),
      description: 'Watching conversations',
    );
  }

  @override
  Stream<Result<List<Message>>> watchMessages(String conversationId) {
    return guardStream(
      _dataSource
          .watchMessages(conversationId)
          .map((models) => [for (final model in models) model.toEntity()]),
      description: 'Watching messages for $conversationId',
    );
  }

  @override
  Future<Result<Conversation>> getConversation(String conversationId) {
    return guard(
      () async {
        final model = await _dataSource.getConversation(conversationId);
        return model.toEntity();
      },
      description: 'Loading conversation $conversationId',
    );
  }

  @override
  Future<Result<Conversation>> startDirectConversation({
    required String contactId,
    required String title,
  }) {
    return guard(
      () async {
        final model = await _dataSource.ensureConversation(
          conversationId: directConversationId(contactId),
          title: title,
        );
        return model.toEntity();
      },
      description: 'Starting conversation with $contactId',
    );
  }

  /// Derived from the contact id rather than generated, so the mapping from
  /// contact to thread is stable across launches without a lookup table.
  static String directConversationId(String contactId) => 'dm_$contactId';

  @override
  Future<Result<Message>> sendMessage(MessageDraft draft) {
    return guard(
      () async {
        final message = MessageModel(
          id: _newId(),
          conversationId: draft.conversationId,
          body: draft.body,
          sentAt: _clock(),
          isOutgoing: true,
          status: MessageDeliveryStatus.sent,
          quotedMessageId: draft.quotedMessage?.id,
          quotedPreview: draft.quotedMessage?.body,
        );

        final stored = await _dataSource.appendMessage(message);
        return stored.toEntity();
      },
      description: 'Sending message to ${draft.conversationId}',
    );
  }

  @override
  Future<Result<void>> deleteMessage({
    required String conversationId,
    required String messageId,
  }) {
    return guard(
      () => _dataSource.markMessageDeleted(
        conversationId: conversationId,
        messageId: messageId,
      ),
      description: 'Deleting message $messageId',
    );
  }

  @override
  Future<Result<void>> markConversationAsRead(String conversationId) {
    return guard(
      () => _dataSource.setUnreadCount(conversationId, 0),
      description: 'Marking $conversationId read',
    );
  }

  @override
  Future<Result<void>> setConversationPinned(
    String conversationId, {
    required bool isPinned,
  }) {
    return guard(
      () => _dataSource.setPinned(conversationId, isPinned: isPinned),
      description: 'Setting pinned=$isPinned on $conversationId',
    );
  }

  @override
  Future<Result<void>> setConversationMuted(
    String conversationId, {
    required bool isMuted,
  }) {
    return guard(
      () => _dataSource.setMuted(conversationId, isMuted: isMuted),
      description: 'Setting muted=$isMuted on $conversationId',
    );
  }

  @override
  Future<Result<void>> setConversationArchived(
    String conversationId, {
    required bool isArchived,
  }) {
    return guard(
      () => _dataSource.setArchived(conversationId, isArchived: isArchived),
      description: 'Setting archived=$isArchived on $conversationId',
    );
  }

  @override
  Future<Result<void>> deleteConversation(String conversationId) {
    return guard(
      () => _dataSource.deleteConversation(conversationId),
      description: 'Deleting conversation $conversationId',
    );
  }

  List<Conversation> _toConversations(List<ConversationSnapshot> snapshots) {
    return [
      for (final snapshot in snapshots)
        snapshot.conversation.toEntity(
          lastMessage: snapshot.lastMessage?.toEntity(),
        ),
    ];
  }

  /// Timestamp plus a counter: unique within a session without pulling in a
  /// UUID package for what is, today, a local-only identifier.
  static String _defaultIdGenerator() =>
      'm${DateTime.now().microsecondsSinceEpoch}_${_sequence++}';

  static int _sequence = 0;
}
