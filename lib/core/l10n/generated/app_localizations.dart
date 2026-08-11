import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// Product name shown in the drawer wordmark and about section.
  ///
  /// In en, this message translates to:
  /// **'Hello Chat'**
  String get appName;

  /// No description provided for @navChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get navChats;

  /// No description provided for @navContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get navContacts;

  /// No description provided for @navCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get navCalls;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get actionArchive;

  /// No description provided for @actionReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get actionReply;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get actionForward;

  /// No description provided for @actionPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get actionPin;

  /// No description provided for @actionUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get actionUnpin;

  /// No description provided for @actionMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get actionMute;

  /// No description provided for @actionUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get actionUnmute;

  /// No description provided for @actionMarkAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get actionMarkAsRead;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionOpenMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get actionOpenMenu;

  /// No description provided for @actionMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get actionMoreOptions;

  /// No description provided for @errorNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get errorNetworkTitle;

  /// No description provided for @errorNetworkBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get errorNetworkBody;

  /// No description provided for @errorTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'This is taking too long'**
  String get errorTimeoutTitle;

  /// No description provided for @errorTimeoutBody.
  ///
  /// In en, this message translates to:
  /// **'The server did not respond in time.'**
  String get errorTimeoutBody;

  /// No description provided for @errorNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get errorNotFoundTitle;

  /// No description provided for @errorNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This content is no longer available.'**
  String get errorNotFoundBody;

  /// No description provided for @errorUnauthorizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get errorUnauthorizedTitle;

  /// No description provided for @errorUnauthorizedBody.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this.'**
  String get errorUnauthorizedBody;

  /// No description provided for @errorCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage problem'**
  String get errorCacheTitle;

  /// No description provided for @errorCacheBody.
  ///
  /// In en, this message translates to:
  /// **'Saved data could not be read on this device.'**
  String get errorCacheBody;

  /// No description provided for @errorUnexpectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorUnexpectedTitle;

  /// No description provided for @errorUnexpectedBody.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errorUnexpectedBody;

  /// No description provided for @conversationsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get conversationsSearchHint;

  /// No description provided for @conversationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get conversationsEmptyTitle;

  /// No description provided for @conversationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start a chat and it will show up here.'**
  String get conversationsEmptyBody;

  /// No description provided for @conversationsNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get conversationsNoResultsTitle;

  /// No description provided for @conversationsNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched “{query}”.'**
  String conversationsNoResultsBody(String query);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get filterUnread;

  /// No description provided for @filterGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get filterGroups;

  /// No description provided for @conversationArchived.
  ///
  /// In en, this message translates to:
  /// **'{name} archived'**
  String conversationArchived(String name);

  /// No description provided for @deleteConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete chat?'**
  String get deleteConversationTitle;

  /// No description provided for @deleteConversationBody.
  ///
  /// In en, this message translates to:
  /// **'The conversation with {name} will be removed from this device.'**
  String deleteConversationBody(String name);

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// No description provided for @youPrefix.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youPrefix;

  /// No description provided for @presenceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get presenceOnline;

  /// No description provided for @presenceLastSeenRecently.
  ///
  /// In en, this message translates to:
  /// **'Last seen recently'**
  String get presenceLastSeenRecently;

  /// Screen-reader label for the unread badge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread message} other{{count} unread messages}}'**
  String unreadMessagesCount(int count);

  /// No description provided for @conversationPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get conversationPinned;

  /// No description provided for @conversationMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get conversationMuted;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageHint;

  /// No description provided for @actionSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get actionSend;

  /// No description provided for @actionRecordVoice.
  ///
  /// In en, this message translates to:
  /// **'Record voice message'**
  String get actionRecordVoice;

  /// No description provided for @actionAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get actionAttach;

  /// No description provided for @actionEmoji.
  ///
  /// In en, this message translates to:
  /// **'Insert emoji'**
  String get actionEmoji;

  /// No description provided for @actionCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get actionCamera;

  /// No description provided for @actionVoiceCall.
  ///
  /// In en, this message translates to:
  /// **'Voice call'**
  String get actionVoiceCall;

  /// No description provided for @actionVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get actionVideoCall;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get messageCopied;

  /// No description provided for @messageDeleted.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get messageDeleted;

  /// No description provided for @deleteMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete message?'**
  String get deleteMessageTitle;

  /// No description provided for @deleteMessageBody.
  ///
  /// In en, this message translates to:
  /// **'This message will be removed for you.'**
  String get deleteMessageBody;

  /// No description provided for @replyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String replyingTo(String name);

  /// No description provided for @threadEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get threadEmptyTitle;

  /// No description provided for @threadEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Say hello to start the conversation.'**
  String get threadEmptyBody;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @messageStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get messageStatusSent;

  /// No description provided for @messageStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get messageStatusDelivered;

  /// No description provided for @messageStatusRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get messageStatusRead;

  /// No description provided for @validationEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message first.'**
  String get validationEmptyMessage;

  /// No description provided for @validationMessageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Messages are limited to {max} characters.'**
  String validationMessageTooLong(int max);

  /// No description provided for @contactsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name or number'**
  String get contactsSearchHint;

  /// No description provided for @contactsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No contacts'**
  String get contactsEmptyTitle;

  /// No description provided for @contactsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Contacts you add will appear here.'**
  String get contactsEmptyBody;

  /// No description provided for @contactsNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No contacts found'**
  String get contactsNoResultsTitle;

  /// No description provided for @newContactTitle.
  ///
  /// In en, this message translates to:
  /// **'New contact'**
  String get newContactTitle;

  /// No description provided for @newContactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add someone to your contacts'**
  String get newContactSubtitle;

  /// No description provided for @messageContact.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String messageContact(String name);

  /// No description provided for @callsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get callsFilterAll;

  /// No description provided for @callsFilterMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get callsFilterMissed;

  /// No description provided for @callsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No calls yet'**
  String get callsEmptyTitle;

  /// No description provided for @callsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your recent calls will appear here.'**
  String get callsEmptyBody;

  /// No description provided for @callsNoMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'No missed calls'**
  String get callsNoMissedTitle;

  /// No description provided for @callsNoMissedBody.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up.'**
  String get callsNoMissedBody;

  /// No description provided for @callIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get callIncoming;

  /// No description provided for @callOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get callOutgoing;

  /// No description provided for @callMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get callMissed;

  /// No description provided for @profileRole.
  ///
  /// In en, this message translates to:
  /// **'Software Engineering Student'**
  String get profileRole;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @drawerSavedMessages.
  ///
  /// In en, this message translates to:
  /// **'Saved messages'**
  String get drawerSavedMessages;

  /// No description provided for @drawerArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get drawerArchived;

  /// No description provided for @drawerSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get drawerSettings;

  /// No description provided for @drawerLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get drawerLogout;

  /// No description provided for @semanticsAvatar.
  ///
  /// In en, this message translates to:
  /// **'{name} profile picture'**
  String semanticsAvatar(String name);

  /// Combined label so a screen reader announces a conversation row as one unit.
  ///
  /// In en, this message translates to:
  /// **'{name}. {preview}'**
  String semanticsConversationTile(String name, String preview);

  /// No description provided for @semanticsSentByMe.
  ///
  /// In en, this message translates to:
  /// **'You said: {message}'**
  String semanticsSentByMe(String message);

  /// No description provided for @semanticsReceivedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} said: {message}'**
  String semanticsReceivedMessage(String name, String message);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
