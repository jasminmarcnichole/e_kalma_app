import '../models/reminder_config.dart';

class ReminderNotificationService {
  static bool get isSupported => false;

  static Future<bool> requestPermission() async => false;

  static Future<void> scheduleReminders(List<ReminderConfig> reminders) async {}

  static void cancelAll() {}
}
