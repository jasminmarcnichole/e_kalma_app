import 'package:firebase_analytics/firebase_analytics.dart';

import '../models/consent_settings.dart';
import '../models/diagnostic_log_entry.dart';
import 'firebase_bootstrap_service.dart';
import 'local_app_storage.dart';

class AppTelemetryService {
  const AppTelemetryService._();

  static Future<void> recordEvent(
    String message, {
    String source = 'app',
  }) async {
    final consent = await LocalAppStorage.loadConsentSettings();
    if (!consent.analyticsEnabled && source != 'diagnostics') return;

    if (consent.analyticsEnabled && FirebaseBootstrapService.initialized) {
      await FirebaseAnalytics.instance.logEvent(
        name: 'ekalma_event',
        parameters: {'source': source, 'message': _sanitizeEvent(message)},
      );
    }

    await _record(
      level: 'event',
      message: message,
      source: source,
      consent: consent,
    );
  }

  static Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String source = 'app',
  }) async {
    final consent = await LocalAppStorage.loadConsentSettings();
    await _record(
      level: 'error',
      message: _compactError(error, stackTrace),
      source: source,
      consent: consent,
    );
  }

  static Future<void> recordInfo(
    String message, {
    String source = 'app',
  }) async {
    final consent = await LocalAppStorage.loadConsentSettings();
    await _record(
      level: 'info',
      message: message,
      source: source,
      consent: consent,
    );
  }

  static Future<void> _record({
    required String level,
    required String message,
    required String source,
    required ConsentSettings consent,
  }) async {
    if (!consent.diagnosticsEnabled && level != 'event') return;

    await LocalAppStorage.addDiagnosticLog(
      DiagnosticLogEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        level: level,
        message: message,
        source: source,
        createdAt: DateTime.now(),
      ),
    );
  }

  static String _compactError(Object error, StackTrace? stackTrace) {
    final stackLine = stackTrace
        ?.toString()
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .take(1)
        .join();
    if (stackLine == null || stackLine.isEmpty) return error.toString();
    return '${error.toString()} | $stackLine';
  }

  static String _sanitizeEvent(String message) {
    return message.length <= 80 ? message : message.substring(0, 80);
  }
}
