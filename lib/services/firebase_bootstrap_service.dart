import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import 'app_telemetry_service.dart';

class FirebaseBootstrapService {
  static bool initialized = false;
  static Object? initializationError;

  const FirebaseBootstrapService._();

  static Future<void> initialize() async {
    if (initialized || Firebase.apps.isNotEmpty) {
      initialized = true;
      return;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      initialized = true;

      if (!kDebugMode) {
        await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
      }
    } catch (error, stackTrace) {
      initializationError = error;
      initialized = false;
      await AppTelemetryService.recordError(
        error,
        stackTrace,
        source: 'firebase-init',
      );
    }
  }
}
