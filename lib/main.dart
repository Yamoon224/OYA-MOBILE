import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sentry/sentry.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app.dart';
import 'core/config.dart';
import 'core/providers.dart';
import 'core/push/push_tokens.dart';
import 'core/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await initializeDateFormatting('fr_FR');

  // No silent automatic retries: failures are shown with a "retry" button.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      Tokens.fontFamily,
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });

  final app = ProviderScope(
    overrides: [
      pushTokensProvider.overrideWithValue(pushTokensFromEnvironment()),
    ],
    child: const ReservationApp(),
  );

  // Error monitoring (spec 6.3), only when a Sentry project is given. The pure
  // Dart client is used: it reports the errors of the app without native code.
  if (sentryDsn.isEmpty) return runApp(app);
  await Sentry.init((options) => options.dsn = sentryDsn);
  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    report?.call(details);
    Sentry.captureException(details.exception, stackTrace: details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    Sentry.captureException(error, stackTrace: stack);
    return false;
  };
  runApp(app);
}
