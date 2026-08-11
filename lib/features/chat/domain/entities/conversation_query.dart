import 'package:equatable/equatable.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';

/// The subset of conversations the user has chosen to see.
enum ConversationFilter { all, unread, groups }

/// A view over the conversation list: which subset, and matching what text.
final class ConversationQuery extends Equatable {
  const ConversationQuery({
    this.filter = ConversationFilter.all,
    this.searchTerm = '',
  });

  static const ConversationQuery initial = ConversationQuery();

  final ConversationFilter filter;
  final String searchTerm;

  bool get isSearching => searchTerm.trim().isNotEmpty;

  /// True when the user has narrowed the list at all — used to decide between
  /// "you have no chats yet" and "nothing matched your search".
  bool get isNarrowed => isSearching || filter != ConversationFilter.all;

  ConversationQuery copyWith({
    ConversationFilter? filter,
    String? searchTerm,
  }) {
    return ConversationQuery(
      filter: filter ?? this.filter,
      searchTerm: searchTerm ?? this.searchTerm,
    );
  }

  @override
  List<Object?> get props => [filter, searchTerm];
}

/// Filtering, searching and ordering rules for the conversation list.
///
/// These are business rules, not layout, so they live in the domain and are
/// unit tested directly. Previously the equivalent logic sat in widget field
/// initialisers, where it ran once at construction and never updated.
extension ConversationQuerying on List<Conversation> {
  /// Applies [query] and returns a new, ordered list.
  ///
  /// Archived conversations are always excluded — the archive is a separate
  /// destination, not a filter over the inbox.
  List<Conversation> applyQuery(ConversationQuery query) {
    final term = query.searchTerm.trim().toLowerCase();

    final matches = where((conversation) {
      if (conversation.isArchived) return false;

      final passesFilter = switch (query.filter) {
        ConversationFilter.all => true,
        ConversationFilter.unread => conversation.hasUnread,
        ConversationFilter.groups => conversation.isGroup,
      };
      if (!passesFilter) return false;

      if (term.isEmpty) return true;
      return conversation.title.toLowerCase().contains(term) ||
          (conversation.lastMessage?.body.toLowerCase().contains(term) ??
              false);
    }).toList();

    matches.sort(_byPinnedThenRecency);
    return matches;
  }

  /// Pinned conversations float to the top, then most recent first.
  ///
  /// Title is the final tiebreaker so that conversations sharing a timestamp
  /// keep a stable order between rebuilds instead of shuffling.
  static int _byPinnedThenRecency(Conversation a, Conversation b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;

    final byRecency = b.updatedAt.compareTo(a.updatedAt);
    if (byRecency != 0) return byRecency;

    return a.title.compareTo(b.title);
  }
}
