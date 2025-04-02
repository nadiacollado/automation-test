import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';

import 'core/firebase/remote_config.dart';
import 'core/logger/google_cloud_logging_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/navigation/app_router.dart';
import 'firebase_options.dart';
import 'l10n/arb/app_localizations.dart';
import 'l10n/translate.dart';

final GoogleCloudLoggingService googleCloudLoggingService =
    GoogleCloudLoggingService();

Future<void> initFirebase() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initRemoteConfig();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initFirebase();
  await googleCloudLoggingService.setupLoggingApi();

  Logger.addOutputListener((OutputEvent event) {
    googleCloudLoggingService.writeLog(
      level: event.level,
      message: event.lines.join('\n'),
    );
    debugPrint('Automation Test will log output to Cloud Logging');
  });

  FlutterError.onError = (FlutterErrorDetails errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(goRouterProvider);
    final ThemeMode themeMode = ref.watch(themeControllerProvider);

    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (BuildContext context) => context.t.global_title,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // 'en' is the language code. We could optionally provide a country code as the second param,
      // e.g. Locale('en', 'US'). If we do that, we may want to provide an additional app_en_US.arb
      // file for region-specific translations. Any locale with a country code should have one
      // without as a fallback, so with Locale('en', 'US') we should also have Locale('en', '')
      supportedLocales: const <Locale>[
        Locale('en', ''),
        // Locales added here should be added to ios/Runner/Info.plist as well, in the
        // CFBundleLocalizations array.
      ],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
    );
  }
}
