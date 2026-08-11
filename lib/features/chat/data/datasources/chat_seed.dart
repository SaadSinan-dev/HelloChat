/// First-run fixture for the local chat store.
///
/// Written as JSON rather than as Dart objects on purpose: it flows through the
/// same `fromJson` path that persisted data does, so the serialisation layer is
/// exercised from the very first launch instead of being dead code that only a
/// future backend would reach.
///
/// Timestamps are relative to [now] so the seeded list always shows a plausible
/// spread of "today", "yesterday" and older, rather than dates frozen at
/// whenever this file was written.
abstract final class ChatSeed {
  static Map<String, dynamic> build(DateTime now) {
    final conversations = <Map<String, dynamic>>[];
    final messages = <String, List<Map<String, dynamic>>>{};

    void add(
      Map<String, dynamic> conversation,
      List<Map<String, dynamic>> thread,
    ) {
      conversations.add(conversation);
      messages[conversation['id']! as String] = thread;
    }

    add(
      _conversation(
        id: 'c1',
        title: 'Ahmed Al-Hassan',
        updatedAt: now.subtract(const Duration(minutes: 4)),
        unreadCount: 3,
        isOnline: true,
        isPinned: true,
      ),
      [
        _message(
          id: 'c1-m1',
          conversationId: 'c1',
          body: 'Morning! Did the release build finish overnight?',
          sentAt: now.subtract(const Duration(hours: 3)),
          isOutgoing: false,
        ),
        _message(
          id: 'c1-m2',
          conversationId: 'c1',
          body: 'It did. Signing worked this time, no keystore errors.',
          sentAt: now.subtract(const Duration(hours: 2, minutes: 51)),
          isOutgoing: true,
          status: 'read',
        ),
        _message(
          id: 'c1-m3',
          conversationId: 'c1',
          body: 'Good. How long did the whole pipeline take?',
          sentAt: now.subtract(const Duration(hours: 2, minutes: 48)),
          isOutgoing: false,
        ),
        _message(
          id: 'c1-m4',
          conversationId: 'c1',
          body: 'Eleven minutes, most of it the asset step.',
          sentAt: now.subtract(const Duration(hours: 2, minutes: 44)),
          isOutgoing: true,
          status: 'read',
          quotedMessageId: 'c1-m3',
          quotedPreview: 'Good. How long did the whole pipeline take?',
        ),
        _message(
          id: 'c1-m5',
          conversationId: 'c1',
          body: 'We can cache that between runs, I will look at it.',
          sentAt: now.subtract(const Duration(hours: 2, minutes: 40)),
          isOutgoing: false,
        ),
        _message(
          id: 'c1-m6',
          conversationId: 'c1',
          body: 'Can you review the branch before standup?',
          sentAt: now.subtract(const Duration(minutes: 12)),
          isOutgoing: false,
        ),
        _message(
          id: 'c1-m7',
          conversationId: 'c1',
          body: 'Also left two comments on the routing change.',
          sentAt: now.subtract(const Duration(minutes: 8)),
          isOutgoing: false,
        ),
        _message(
          id: 'c1-m8',
          conversationId: 'c1',
          body: 'Let us go through them at 9.',
          sentAt: now.subtract(const Duration(minutes: 4)),
          isOutgoing: false,
        ),
      ],
    );

    add(
      _conversation(
        id: 'c2',
        title: 'Family 🏠',
        updatedAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        unreadCount: 12,
        isGroup: true,
      ),
      [
        _message(
          id: 'c2-m1',
          conversationId: 'c2',
          body: 'The photos from Saturday are uploaded.',
          sentAt: now.subtract(const Duration(hours: 2)),
          isOutgoing: false,
          senderName: 'Sara',
        ),
        _message(
          id: 'c2-m2',
          conversationId: 'c2',
          body: 'Dinner is at seven, do not be late again.',
          sentAt: now.subtract(const Duration(hours: 1, minutes: 20)),
          isOutgoing: false,
          senderName: 'Mama',
        ),
      ],
    );

    add(
      _conversation(
        id: 'c3',
        title: 'Fatima Khalil',
        updatedAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      [
        _message(
          id: 'c3-m1',
          conversationId: 'c3',
          body: 'Are we still on for Thursday?',
          sentAt: now.subtract(const Duration(days: 1, hours: 3)),
          isOutgoing: false,
        ),
        _message(
          id: 'c3-m2',
          conversationId: 'c3',
          body: 'Yes, same place as last time.',
          sentAt: now.subtract(const Duration(days: 1, hours: 2)),
          isOutgoing: true,
          status: 'read',
        ),
      ],
    );

    add(
      _conversation(
        id: 'c4',
        title: 'Work Team',
        updatedAt: now.subtract(const Duration(days: 1, hours: 6)),
        unreadCount: 5,
        isGroup: true,
        isMuted: true,
      ),
      [
        _message(
          id: 'c4-m1',
          conversationId: 'c4',
          body: 'Staging is back up.',
          sentAt: now.subtract(const Duration(days: 1, hours: 7)),
          isOutgoing: false,
          senderName: 'Omar',
        ),
        _message(
          id: 'c4-m2',
          conversationId: 'c4',
          body: 'Please re-run your failed jobs.',
          sentAt: now.subtract(const Duration(days: 1, hours: 6)),
          isOutgoing: false,
          senderName: 'Omar',
        ),
      ],
    );

    add(
      _conversation(
        id: 'c5',
        title: 'Omar Nasser',
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
      [
        _message(
          id: 'c5-m1',
          conversationId: 'c5',
          body: 'Sent you the updated mockups.',
          sentAt: now.subtract(const Duration(days: 3)),
          isOutgoing: true,
          status: 'delivered',
        ),
      ],
    );

    add(
      _conversation(
        id: 'c6',
        title: 'Layla Kareem',
        updatedAt: now.subtract(const Duration(days: 3, hours: 4)),
        isOnline: true,
      ),
      [
        _message(
          id: 'c6-m1',
          conversationId: 'c6',
          body: 'That bug report was very thorough, thank you.',
          sentAt: now.subtract(const Duration(days: 3, hours: 4)),
          isOutgoing: false,
        ),
      ],
    );

    add(
      _conversation(
        id: 'c7',
        title: 'Khaled Samir',
        updatedAt: now.subtract(const Duration(days: 4)),
        isMuted: true,
      ),
      [
        _message(
          id: 'c7-m1',
          conversationId: 'c7',
          body: 'Call me when you get a chance.',
          sentAt: now.subtract(const Duration(days: 4)),
          isOutgoing: false,
        ),
      ],
    );

    add(
      _conversation(
        id: 'c8',
        title: 'Sara Mahmoud',
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      [
        _message(
          id: 'c8-m1',
          conversationId: 'c8',
          body: 'Thanks for covering the shift.',
          sentAt: now.subtract(const Duration(days: 5)),
          isOutgoing: true,
        ),
      ],
    );

    add(
      _conversation(
        id: 'c9',
        title: 'Dev Community 👨‍💻',
        updatedAt: now.subtract(const Duration(days: 11)),
        isGroup: true,
      ),
      [
        _message(
          id: 'c9-m1',
          conversationId: 'c9',
          body: 'Has anyone moved to the new predictive back gesture yet?',
          sentAt: now.subtract(const Duration(days: 11)),
          isOutgoing: false,
          senderName: 'Rami',
        ),
      ],
    );

    add(
      _conversation(
        id: 'c10',
        title: 'Nour Al-Din',
        updatedAt: now.subtract(const Duration(days: 24)),
      ),
      [
        _message(
          id: 'c10-m1',
          conversationId: 'c10',
          body: 'See you at the conference.',
          sentAt: now.subtract(const Duration(days: 24)),
          isOutgoing: false,
        ),
      ],
    );

    // Archived, so the list can demonstrate that archiving actually removes a
    // row rather than only showing a snackbar.
    add(
      _conversation(
        id: 'c11',
        title: 'Old Project Group',
        updatedAt: now.subtract(const Duration(days: 90)),
        isGroup: true,
        isArchived: true,
      ),
      [
        _message(
          id: 'c11-m1',
          conversationId: 'c11',
          body: 'Wrapping this one up. Thanks everyone.',
          sentAt: now.subtract(const Duration(days: 90)),
          isOutgoing: false,
          senderName: 'Tarek',
        ),
      ],
    );

    return {'conversations': conversations, 'messages': messages};
  }

  static Map<String, dynamic> _conversation({
    required String id,
    required String title,
    required DateTime updatedAt,
    int unreadCount = 0,
    bool isGroup = false,
    bool isOnline = false,
    bool isMuted = false,
    bool isPinned = false,
    bool isArchived = false,
  }) =>
      {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'unreadCount': unreadCount,
        'isGroup': isGroup,
        'isOnline': isOnline,
        'isMuted': isMuted,
        'isPinned': isPinned,
        'isArchived': isArchived,
      };

  static Map<String, dynamic> _message({
    required String id,
    required String conversationId,
    required String body,
    required DateTime sentAt,
    required bool isOutgoing,
    String status = 'sent',
    String? senderName,
    String? quotedMessageId,
    String? quotedPreview,
  }) =>
      {
        'id': id,
        'conversationId': conversationId,
        'body': body,
        'sentAt': sentAt.toIso8601String(),
        'isOutgoing': isOutgoing,
        'status': status,
        if (senderName != null) 'senderName': senderName,
        if (quotedMessageId != null) 'quotedMessageId': quotedMessageId,
        if (quotedPreview != null) 'quotedPreview': quotedPreview,
        'isDeleted': false,
      };
}
