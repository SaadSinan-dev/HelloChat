import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:hello_chat/app/app.dart';
import 'package:hello_chat/core/di/injector.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/core/routing/app_router.dart';
import 'package:hello_chat/features/settings/presentation/cubit/settings_cubit.dart';

/// Composes the app and starts it.
///
/// Kept separate from `main` so the startup sequence is testable and so a
/// future flavour entry point can reuse it with different configuration.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await configureDependencies();
  final logger = getIt<AppLogger>();

  _installErrorHandlers(logger);

  // Settings are loaded before the first frame so the app opens directly in the
  // user's chosen theme and language, instead of painting the default and then
  // visibly correcting itself.
  await getIt<SettingsCubit>().load();

  runApp(HelloChatApp(router: createAppRouter()));
}

/// Routes both error channels into the app logger.
///
/// Without these, a build-phase exception in release goes to the platform
/// console and nowhere else. This is also the single place a crash reporter
/// would be attached.
void _installErrorHandlers(AppLogger logger) {
  final previousOnError = FlutterError.onError;

  FlutterError.onError = (details) {
    logger.error(
      'Uncaught framework error',
      error: details.exception,
      stackTrace: details.stack,
    );
    // Delegates onward so the red error box still appears in debug.
    previousOnError?.call(details);
  };

  // Catches errors outside the widget tree — async gaps, platform callbacks —
  // which `FlutterError.onError` never sees.
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error(
      'Uncaught platform error',
      error: error,
      stackTrace: stackTrace,
    );
    // Reported as handled: the app stays alive, and the failure is in the log
    // rather than only in a terminated process.
    return true;
  };
}
