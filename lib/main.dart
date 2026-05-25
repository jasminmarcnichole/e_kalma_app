import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'models/app_settings.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/landing/website_screen.dart';
import 'services/app_settings_controller.dart';
import 'services/app_telemetry_service.dart';
import 'services/firebase_bootstrap_service.dart';
import 'theme/app_theme.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        AppTelemetryService.recordError(
          details.exception,
          details.stack,
          source: 'flutter',
        );
      };
      await FirebaseBootstrapService.initialize();
      runApp(const EKalmaApp());
    },
    (error, stackTrace) {
      AppTelemetryService.recordError(error, stackTrace, source: 'zone');
    },
  );
}

class EKalmaApp extends StatefulWidget {
  const EKalmaApp({super.key});

  @override
  State<EKalmaApp> createState() => _EKalmaAppState();
}

class _EKalmaAppState extends State<EKalmaApp> {
  @override
  void initState() {
    super.initState();
    AppSettingsController.load();
  }

  Widget get initialHome {
    if (!kIsWeb) {
      return const SplashScreen();
    }

    final uri = Uri.base;
    final opensApp =
        uri.pathSegments.contains('app') || uri.queryParameters['app'] == '1';

    return opensApp ? const SplashScreen() : const WebsiteScreen();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppSettings>(
      valueListenable: AppSettingsController.notifier,
      builder: (context, settings, child) {
        return MaterialApp(
          title: 'E-Kalma',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final textScaler = settings.largerText
                ? const TextScaler.linear(1.1)
                : media.textScaler;

            return MediaQuery(
              data: media.copyWith(
                disableAnimations: settings.reducedMotion,
                textScaler: textScaler,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: child,
        );
      },
      child: initialHome,
    );
  }
}
