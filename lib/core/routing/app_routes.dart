/// Every path in the app, in one place.
///
/// Kept free of any `go_router` import so that screens can build a destination
/// without depending on the routing package, and so a typo in a path is a
/// compile error rather than a blank screen at runtime.
abstract final class AppRoutes {
  static const String chats = '/chats';
  static const String contacts = '/contacts';
  static const String calls = '/calls';
  static const String profile = '/profile';

  /// Full-screen conversation, deliberately outside the shell so the thread
  /// covers the navigation bar the way a detail screen should.
  static const String threadPattern = '/chat/:conversationId';
  static const String conversationIdParam = 'conversationId';

  static String thread(String conversationId) => '/chat/$conversationId';

  /// Order matters: it is the order of the navigation destinations.
  static const List<String> shellBranches = [chats, contacts, calls, profile];
}
