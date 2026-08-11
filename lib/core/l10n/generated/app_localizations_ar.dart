// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Hello Chat';

  @override
  String get navChats => 'المحادثات';

  @override
  String get navContacts => 'جهات الاتصال';

  @override
  String get navCalls => 'المكالمات';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionArchive => 'أرشفة';

  @override
  String get actionReply => 'رد';

  @override
  String get actionCopy => 'نسخ';

  @override
  String get actionForward => 'إعادة توجيه';

  @override
  String get actionPin => 'تثبيت';

  @override
  String get actionUnpin => 'إلغاء التثبيت';

  @override
  String get actionMute => 'كتم';

  @override
  String get actionUnmute => 'إلغاء الكتم';

  @override
  String get actionMarkAsRead => 'تعليم كمقروء';

  @override
  String get actionSearch => 'بحث';

  @override
  String get actionClear => 'مسح';

  @override
  String get actionUndo => 'تراجع';

  @override
  String get actionOpenMenu => 'فتح القائمة';

  @override
  String get actionMoreOptions => 'خيارات إضافية';

  @override
  String get errorNetworkTitle => 'لا يوجد اتصال';

  @override
  String get errorNetworkBody => 'تحقق من اتصالك بالإنترنت ثم أعد المحاولة.';

  @override
  String get errorTimeoutTitle => 'العملية تستغرق وقتًا طويلًا';

  @override
  String get errorTimeoutBody => 'لم يستجب الخادم في الوقت المحدد.';

  @override
  String get errorNotFoundTitle => 'غير موجود';

  @override
  String get errorNotFoundBody => 'لم يعد هذا المحتوى متاحًا.';

  @override
  String get errorUnauthorizedTitle => 'تم رفض الوصول';

  @override
  String get errorUnauthorizedBody => 'ليس لديك إذن لعرض هذا المحتوى.';

  @override
  String get errorCacheTitle => 'مشكلة في التخزين';

  @override
  String get errorCacheBody => 'تعذّرت قراءة البيانات المحفوظة على هذا الجهاز.';

  @override
  String get errorUnexpectedTitle => 'حدث خطأ ما';

  @override
  String get errorUnexpectedBody =>
      'وقع خطأ غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String get conversationsSearchHint => 'البحث في المحادثات';

  @override
  String get conversationsEmptyTitle => 'لا توجد محادثات بعد';

  @override
  String get conversationsEmptyBody => 'ابدأ محادثة وستظهر هنا.';

  @override
  String get conversationsNoResultsTitle => 'لا توجد نتائج';

  @override
  String conversationsNoResultsBody(String query) {
    return 'لا شيء يطابق «$query».';
  }

  @override
  String get filterAll => 'الكل';

  @override
  String get filterUnread => 'غير المقروءة';

  @override
  String get filterGroups => 'المجموعات';

  @override
  String conversationArchived(String name) {
    return 'تمت أرشفة $name';
  }

  @override
  String get deleteConversationTitle => 'حذف المحادثة؟';

  @override
  String deleteConversationBody(String name) {
    return 'ستتم إزالة المحادثة مع $name من هذا الجهاز.';
  }

  @override
  String get newChat => 'محادثة جديدة';

  @override
  String get youPrefix => 'أنت';

  @override
  String get presenceOnline => 'متصل';

  @override
  String get presenceLastSeenRecently => 'آخر ظهور قريبًا';

  @override
  String unreadMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسالة غير مقروءة',
      many: '$count رسالة غير مقروءة',
      few: '$count رسائل غير مقروءة',
      two: 'رسالتان غير مقروءتين',
      one: 'رسالة واحدة غير مقروءة',
      zero: 'لا رسائل غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String get conversationPinned => 'مثبتة';

  @override
  String get conversationMuted => 'مكتومة';

  @override
  String get messageHint => 'رسالة';

  @override
  String get actionSend => 'إرسال';

  @override
  String get actionRecordVoice => 'تسجيل رسالة صوتية';

  @override
  String get actionAttach => 'إرفاق ملف';

  @override
  String get actionEmoji => 'إدراج رمز تعبيري';

  @override
  String get actionCamera => 'التقاط صورة';

  @override
  String get actionVoiceCall => 'مكالمة صوتية';

  @override
  String get actionVideoCall => 'مكالمة فيديو';

  @override
  String get messageCopied => 'تم نسخ الرسالة';

  @override
  String get messageDeleted => 'تم حذف هذه الرسالة';

  @override
  String get deleteMessageTitle => 'حذف الرسالة؟';

  @override
  String get deleteMessageBody => 'ستتم إزالة هذه الرسالة لديك.';

  @override
  String replyingTo(String name) {
    return 'رد على $name';
  }

  @override
  String get threadEmptyTitle => 'لا توجد رسائل بعد';

  @override
  String get threadEmptyBody => 'ألقِ التحية لبدء المحادثة.';

  @override
  String get dateToday => 'اليوم';

  @override
  String get dateYesterday => 'أمس';

  @override
  String get messageStatusSent => 'أُرسلت';

  @override
  String get messageStatusDelivered => 'وصلت';

  @override
  String get messageStatusRead => 'قُرئت';

  @override
  String get validationEmptyMessage => 'اكتب رسالة أولًا.';

  @override
  String validationMessageTooLong(int max) {
    return 'الحد الأقصى للرسالة هو $max حرف.';
  }

  @override
  String get contactsSearchHint => 'ابحث بالاسم أو الرقم';

  @override
  String get contactsEmptyTitle => 'لا توجد جهات اتصال';

  @override
  String get contactsEmptyBody => 'ستظهر جهات الاتصال التي تضيفها هنا.';

  @override
  String get contactsNoResultsTitle => 'لم يتم العثور على جهات اتصال';

  @override
  String get newContactTitle => 'جهة اتصال جديدة';

  @override
  String get newContactSubtitle => 'أضف شخصًا إلى جهات اتصالك';

  @override
  String messageContact(String name) {
    return 'مراسلة $name';
  }

  @override
  String get callsFilterAll => 'الكل';

  @override
  String get callsFilterMissed => 'الفائتة';

  @override
  String get callsEmptyTitle => 'لا توجد مكالمات بعد';

  @override
  String get callsEmptyBody => 'ستظهر مكالماتك الأخيرة هنا.';

  @override
  String get callsNoMissedTitle => 'لا توجد مكالمات فائتة';

  @override
  String get callsNoMissedBody => 'لا يوجد ما يحتاج انتباهك.';

  @override
  String get callIncoming => 'واردة';

  @override
  String get callOutgoing => 'صادرة';

  @override
  String get callMissed => 'فائتة';

  @override
  String get profileRole => 'طالب هندسة برمجيات';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageSystem => 'لغة النظام';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get drawerSavedMessages => 'الرسائل المحفوظة';

  @override
  String get drawerArchived => 'الأرشيف';

  @override
  String get drawerSettings => 'الإعدادات';

  @override
  String get drawerLogout => 'تسجيل الخروج';

  @override
  String semanticsAvatar(String name) {
    return 'صورة $name الشخصية';
  }

  @override
  String semanticsConversationTile(String name, String preview) {
    return '$name. $preview';
  }

  @override
  String semanticsSentByMe(String message) {
    return 'أنت قلت: $message';
  }

  @override
  String semanticsReceivedMessage(String name, String message) {
    return '$name قال: $message';
  }
}
