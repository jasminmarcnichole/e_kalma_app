import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import 'local_app_storage.dart';

class AppSettingsController {
  static final ValueNotifier<AppSettings> notifier = ValueNotifier<AppSettings>(
    const AppSettings(),
  );

  const AppSettingsController._();

  static Future<void> load() async {
    notifier.value = await LocalAppStorage.loadSettings();
  }

  static Future<void> update(AppSettings settings) async {
    notifier.value = settings;
    await LocalAppStorage.saveSettings(settings);
  }

  static Future<void> resetLocalData() async {
    await LocalAppStorage.clearLocalData();
    notifier.value = const AppSettings();
  }
}
