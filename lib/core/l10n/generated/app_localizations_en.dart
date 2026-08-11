// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Hello Chat';

  @override
  String get navChats => 'Chats';

  @override
  String get navContacts => 'Contacts';

  @override
  String get navCalls => 'Calls';

  @override
  String get navProfile => 'Profile';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionArchive => 'Archive';

  @override
  String get actionReply => 'Reply';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionForward => 'Forward';

  @override
  String get actionPin => 'Pin';

  @override
  String get actionUnpin => 'Unpin';

  @override
  String get actionMute => 'Mute';

  @override
  String get actionUnmute => 'Unmute';

  @override
  String get actionMarkAsRead => 'Mark as read';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionOpenMenu => 'Open menu';

  @override
  String get actionMoreOptions => 'More options';

  @override
  String get errorNetworkTitle => 'No connection';

  @override
  String get errorNetworkBody =>
      'Check your internet connection and try again.';

  @override
  String get errorTimeoutTitle => 'This is taking too long';

  @override
  String get errorTimeoutBody => 'The server did not respond in time.';

  @override
  String get errorNotFoundTitle => 'Not found';

  @override
  String get errorNotFoundBody => 'This content is no longer available.';

  @override
  String get errorUnauthorizedTitle => 'Access denied';

  @override
  String get errorUnauthorizedBody =>
      'You do not have permission to view this.';

  @override
  String get errorCacheTitle => 'Storage problem';

  @override
  String get errorCacheBody => 'Saved data could not be read on this device.';

  @override
  String get errorUnexpectedTitle => 'Something went wrong';

  @override
  String get errorUnexpectedBody =>
      'An unexpected error occurred. Please try again.';

  @override
  String get conversationsSearchHint => 'Search conversations';

  @override
  String get conversationsEmptyTitle => 'No conversations yet';

  @override
  String get conversationsEmptyBody => 'Start a chat and it will show up here.';

  @override
  String get conversationsNoResultsTitle => 'No matches';

  @override
  String conversationsNoResultsBody(String query) {
    return 'Nothing matched “$query”.';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterUnread => 'Unread';

  @override
  String get filterGroups => 'Groups';

  @override
  String conversationArchived(String name) {
    return '$name archived';
  }

  @override
  String get deleteConversationTitle => 'Delete chat?';

  @override
  String deleteConversationBody(String name) {
    return 'The conversation with $name will be removed from this device.';
  }

  @override
  String get newChat => 'New chat';

  @override
  String get youPrefix => 'You';

  @override
  String get presenceOnline => 'Online';

  @override
  String get presenceLastSeenRecently => 'Last seen recently';

  @override
  String unreadMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String get conversationPinned => 'Pinned';

  @override
  String get conversationMuted => 'Muted';

  @override
  String get messageHint => 'Message';

  @override
  String get actionSend => 'Send';

  @override
  String get actionRecordVoice => 'Record voice message';

  @override
  String get actionAttach => 'Attach file';

  @override
  String get actionEmoji => 'Insert emoji';

  @override
  String get actionCamera => 'Take photo';

  @override
  String get actionVoiceCall => 'Voice call';

  @override
  String get actionVideoCall => 'Video call';

  @override
  String get messageCopied => 'Message copied';

  @override
  String get messageDeleted => 'This message was deleted';

  @override
  String get deleteMessageTitle => 'Delete message?';

  @override
  String get deleteMessageBody => 'This message will be removed for you.';

  @override
  String replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get threadEmptyTitle => 'No messages yet';

  @override
  String get threadEmptyBody => 'Say hello to start the conversation.';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get messageStatusSent => 'Sent';

  @override
  String get messageStatusDelivered => 'Delivered';

  @override
  String get messageStatusRead => 'Read';

  @override
  String get validationEmptyMessage => 'Type a message first.';

  @override
  String validationMessageTooLong(int max) {
    return 'Messages are limited to $max characters.';
  }

  @override
  String get contactsSearchHint => 'Search name or number';

  @override
  String get contactsEmptyTitle => 'No contacts';

  @override
  String get contactsEmptyBody => 'Contacts you add will appear here.';

  @override
  String get contactsNoResultsTitle => 'No contacts found';

  @override
  String get newContactTitle => 'New contact';

  @override
  String get newContactSubtitle => 'Add someone to your contacts';

  @override
  String messageContact(String name) {
    return 'Message $name';
  }

  @override
  String get callsFilterAll => 'All';

  @override
  String get callsFilterMissed => 'Missed';

  @override
  String get callsEmptyTitle => 'No calls yet';

  @override
  String get callsEmptyBody => 'Your recent calls will appear here.';

  @override
  String get callsNoMissedTitle => 'No missed calls';

  @override
  String get callsNoMissedBody => 'You are all caught up.';

  @override
  String get callIncoming => 'Incoming';

  @override
  String get callOutgoing => 'Outgoing';

  @override
  String get callMissed => 'Missed';

  @override
  String get profileRole => 'Software Engineering Student';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get drawerSavedMessages => 'Saved messages';

  @override
  String get drawerArchived => 'Archived';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get drawerLogout => 'Log out';

  @override
  String semanticsAvatar(String name) {
    return '$name profile picture';
  }

  @override
  String semanticsConversationTile(String name, String preview) {
    return '$name. $preview';
  }

  @override
  String semanticsSentByMe(String message) {
    return 'You said: $message';
  }

  @override
  String semanticsReceivedMessage(String name, String message) {
    return '$name said: $message';
  }
}
