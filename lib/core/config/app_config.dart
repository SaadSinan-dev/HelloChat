/// Build-wide constants.
///
/// This app has no backend, so there are no endpoints, keys or secrets to
/// configure — which is why there is no `.env` file and no flavour setup. If a
/// server is added later, this is where its per-environment configuration
/// belongs, supplied via `--dart-define` rather than committed.
abstract final class AppConfig {
  /// Mirrors the version in `pubspec.yaml`.
  ///
  /// Hardcoded rather than read through `package_info_plus`: a whole plugin,
  /// with its platform channels, is a steep price for one string on one screen.
  static const String version = '1.0.0';

  /// The signed-in user.
  ///
  /// Static because there is no authentication layer. When one is added this
  /// becomes a value on the session, not a constant.
  static const String currentUserName = 'Saad Senan';
}
