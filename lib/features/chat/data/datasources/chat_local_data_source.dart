import 'dart:async';
import 'dart:convert';

import 'package:hello_chat/core/error/app_exception.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/features/chat/data/datasources/chat_seed.dart';
import 'package:hello_chat/features/chat/data/models/conversation_model.dart';
import 'package:hello_chat/features/chat/data/models/conversation_snapshot.dart';
import 'package:hello_chat/features/chat/data/models/message_model.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local store for conversations and messages.
///
/// Reads are streams so that a write in one screen is observed by every other
/// screen watching the same data — sending a message updates the open thread
/// and the conversation list's preview from a single mutation.
abstract interface class ChatLocalDataSource {
  /// Conversations pre-joined with their latest message.
  Stream<List<ConversationSnapshot>> watchConversations();

  Stream<List<MessageModel>> watchMessages(String conversationId);

  Future<ConversationModel> getConversation(String conversationId);

  /// Returns the conversation with [conversationId], creating an empty one
  /// titled [title] if it does not exist yet.
  Future<ConversationModel> ensureConversation({
    required String conversationId,
    required String title,
  });

  Future<MessageModel> appendMessage(MessageModel message);

  Future<void> markMessageDeleted({
    required String conversationId,
    required String messageId,
  });

  Future<void> setUnreadCount(String conversationId, int count);

  Future<void> setPinned(String conversationId, {required bool isPinned});

  Future<void> setMuted(String conversationId, {required bool isMuted});

  Future<void> setArchived(String conversationId, {required bool isArchived});

  Future<void> deleteConversation(String conversationId);

  /// Cancels pending work and closes the change stream.
  Future<void> dispose();
}

/// In-memory store, mirrored to `SharedPreferences` as JSON.
///
/// The app has no backend, so this stands in for one. It is deliberately shaped
/// like a remote source — asynchronous, latency-bearing, stream-based — so that
/// replacing it with a REST or realtime implementation is a change to this file
/// and the DI registration, and to nothing else.
final class ChatLocalDataSourceImpl implements ChatLocalDataSource {
  ChatLocalDataSourceImpl({
    required SharedPreferences preferences,
    required AppLogger logger,
    Duration readLatency = const Duration(milliseconds: 320),
    DateTime Function() clock = DateTime.now,
  })  : _preferences = preferences,
        _logger = logger,
        _readLatency = readLatency,
        _clock = clock;

  static const String _storageKey = 'chat_store.v1';

  final SharedPreferences _preferences;
  final AppLogger _logger;

  /// Stands in for round-trip time, so loading states are real rather than
  /// theoretical. Set to [Duration.zero] in tests.
  final Duration _readLatency;

  final DateTime Function() _clock;

  final Map<String, ConversationModel> _conversations = {};
  final Map<String, List<MessageModel>> _messages = {};

  /// Broadcasts "something changed"; watchers re-read their own snapshot rather
  /// than receiving a diff, which keeps the store simple and the reads cheap.
  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Outstanding delivery-acknowledgement timers, tracked so [dispose] can
  /// cancel them. An un-cancelled timer firing after teardown is exactly the
  /// kind of leak that produces "setState after dispose" in release builds.
  final Set<Timer> _pendingAcknowledgements = {};

  Future<void>? _hydration;

  @override
  Stream<List<ConversationSnapshot>> watchConversations() async* {
    await _ensureHydrated();
    await Future<void>.delayed(_readLatency);
    yield _conversationSnapshot();
    yield* _changes.stream.map((_) => _conversationSnapshot());
  }

  @override
  Stream<List<MessageModel>> watchMessages(String conversationId) async* {
    await _ensureHydrated();
    await Future<void>.delayed(_readLatency);
    yield _messageSnapshot(conversationId);
    yield* _changes.stream.map((_) => _messageSnapshot(conversationId));
  }

  @override
  Future<ConversationModel> getConversation(String conversationId) async {
    await _ensureHydrated();
    final conversation = _conversations[conversationId];
    if (conversation == null) throw const NotFoundException();
    return conversation;
  }

  @override
  Future<ConversationModel> ensureConversation({
    required String conversationId,
    required String title,
  }) async {
    await _ensureHydrated();

    final existing = _conversations[conversationId];
    if (existing != null) {
      // Re-opening a contact must reuse the thread, not start a second one.
      // Unarchiving is deliberate: deliberately opening a chat is a clear
      // signal that it belongs back in the inbox.
      if (!existing.isArchived) return existing;
      final restored = existing.copyWith(isArchived: false);
      _conversations[conversationId] = restored;
      _publish();
      return restored;
    }

    final created = ConversationModel(
      id: conversationId,
      title: title,
      updatedAt: _clock(),
    );
    _conversations[conversationId] = created;
    _messages.putIfAbsent(conversationId, () => []);
    _publish();
    return created;
  }

  @override
  Future<MessageModel> appendMessage(MessageModel message) async {
    await _ensureHydrated();
    if (!_conversations.containsKey(message.conversationId)) {
      throw const NotFoundException();
    }

    _messages.putIfAbsent(message.conversationId, () => []).add(message);
    _mutateConversation(
      message.conversationId,
      (conversation) => conversation.copyWith(updatedAt: message.sentAt),
    );

    _publish();
    _scheduleAcknowledgements(message);
    return message;
  }

  @override
  Future<void> markMessageDeleted({
    required String conversationId,
    required String messageId,
  }) async {
    await _ensureHydrated();
    final thread = _messages[conversationId];
    final index = thread?.indexWhere((message) => message.id == messageId) ?? -1;
    if (thread == null || index < 0) throw const NotFoundException();

    // Body is cleared rather than kept: a deleted message must not leave its
    // text recoverable in local storage.
    thread[index] = thread[index].copyWith(isDeleted: true, body: '');
    _publish();
  }

  @override
  Future<void> setUnreadCount(String conversationId, int count) async {
    await _ensureHydrated();
    _mutateConversation(
      conversationId,
      (conversation) => conversation.copyWith(unreadCount: count),
    );
    _publish();
  }

  @override
  Future<void> setPinned(
    String conversationId, {
    required bool isPinned,
  }) async {
    await _ensureHydrated();
    _mutateConversation(
      conversationId,
      (conversation) => conversation.copyWith(isPinned: isPinned),
    );
    _publish();
  }

  @override
  Future<void> setMuted(String conversationId, {required bool isMuted}) async {
    await _ensureHydrated();
    _mutateConversation(
      conversationId,
      (conversation) => conversation.copyWith(isMuted: isMuted),
    );
    _publish();
  }

  @override
  Future<void> setArchived(
    String conversationId, {
    required bool isArchived,
  }) async {
    await _ensureHydrated();
    _mutateConversation(
      conversationId,
      (conversation) => conversation.copyWith(isArchived: isArchived),
    );
    _publish();
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    await _ensureHydrated();
    if (_conversations.remove(conversationId) == null) {
      throw const NotFoundException();
    }
    _messages.remove(conversationId);
    _publish();
  }

  @override
  Future<void> dispose() async {
    for (final timer in _pendingAcknowledgements) {
      timer.cancel();
    }
    _pendingAcknowledgements.clear();
    await _changes.close();
  }

  // --- Internals ---------------------------------------------------------

  Future<void> _ensureHydrated() => _hydration ??= _hydrate();

  Future<void> _hydrate() async {
    final stored = _preferences.getString(_storageKey);

    if (stored != null) {
      try {
        _load(jsonDecode(stored) as Map<String, dynamic>);
        return;
      } on Object catch (error, stackTrace) {
        // A store written by an incompatible build should not brick the app.
        // Falling back to the seed loses local history, which is the lesser
        // harm compared to an app that cannot open.
        _logger.warning(
          'Stored chat data could not be read; reseeding',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    _load(ChatSeed.build(_clock()));
    unawaited(_persist());
  }

  void _load(Map<String, dynamic> json) {
    final conversations = (json['conversations']! as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(ConversationModel.fromJson);

    _conversations
      ..clear()
      ..addEntries(
        conversations.map((conversation) => MapEntry(conversation.id, conversation)),
      );

    final threads = json['messages']! as Map<String, dynamic>;
    _messages
      ..clear()
      ..addAll({
        for (final entry in threads.entries)
          entry.key: (entry.value as List<dynamic>)
              .cast<Map<String, dynamic>>()
              .map(MessageModel.fromJson)
              .toList(),
      });
  }

  /// Notifies watchers, then writes through to disk.
  void _publish() {
    if (!_changes.isClosed) _changes.add(null);
    unawaited(_persist());
  }

  /// Persistence is best-effort and off the critical path: a full disk should
  /// not make sending a message fail, so the write is logged and swallowed.
  Future<void> _persist() async {
    try {
      final payload = <String, dynamic>{
        'conversations': [
          for (final conversation in _conversations.values) conversation.toJson(),
        ],
        'messages': {
          for (final entry in _messages.entries)
            entry.key: [for (final message in entry.value) message.toJson()],
        },
      };
      await _preferences.setString(_storageKey, jsonEncode(payload));
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'Chat store could not be persisted',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _mutateConversation(
    String conversationId,
    ConversationModel Function(ConversationModel) update,
  ) {
    final current = _conversations[conversationId];
    if (current == null) throw const NotFoundException();
    _conversations[conversationId] = update(current);
  }

  List<ConversationSnapshot> _conversationSnapshot() {
    return List.unmodifiable([
      for (final conversation in _conversations.values)
        ConversationSnapshot(
          conversation: conversation,
          lastMessage: _latestMessageIn(conversation.id),
        ),
    ]);
  }

  /// The newest message in a thread, or null if there is none.
  ///
  /// Deleted messages still count: a thread whose last message was deleted
  /// shows the tombstone as its preview, matching what the thread itself shows.
  MessageModel? _latestMessageIn(String conversationId) {
    final thread = _messages[conversationId];
    if (thread == null || thread.isEmpty) return null;

    return thread.reduce(
      (newest, candidate) =>
          candidate.sentAt.isAfter(newest.sentAt) ? candidate : newest,
    );
  }

  List<MessageModel> _messageSnapshot(String conversationId) {
    final thread = [...?_messages[conversationId]]
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return List.unmodifiable(thread);
  }

  /// Fakes the server acknowledging a sent message: `sent` → `delivered` →
  /// `read`.
  ///
  /// This is the one piece of this class that has no counterpart in a real
  /// backend — with a server, these transitions arrive as push events. It lives
  /// here rather than in the UI (where it used to) so the status is a property
  /// of the stored message rather than of whichever widget happens to be alive.
  void _scheduleAcknowledgements(MessageModel message) {
    if (!message.isOutgoing) return;
    _acknowledge(
      message,
      MessageDeliveryStatus.delivered,
      const Duration(milliseconds: 800),
    );
    _acknowledge(
      message,
      MessageDeliveryStatus.read,
      const Duration(milliseconds: 2200),
    );
  }

  void _acknowledge(
    MessageModel message,
    MessageDeliveryStatus status,
    Duration delay,
  ) {
    late final Timer timer;
    timer = Timer(delay, () {
      _pendingAcknowledgements.remove(timer);
      _applyStatus(message.conversationId, message.id, status);
    });
    _pendingAcknowledgements.add(timer);
  }

  void _applyStatus(
    String conversationId,
    String messageId,
    MessageDeliveryStatus status,
  ) {
    final thread = _messages[conversationId];
    final index = thread?.indexWhere((message) => message.id == messageId) ?? -1;
    if (thread == null || index < 0) return;

    final current = thread[index];
    // Never move a message backwards through the delivery states.
    if (current.isDeleted || current.status.index >= status.index) return;

    thread[index] = current.copyWith(status: status);
    _publish();
  }
}
