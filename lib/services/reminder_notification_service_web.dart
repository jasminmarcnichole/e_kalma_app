import 'dart:async';
import 'dart:js_interop';

import '../models/reminder_config.dart';

@JS('Notification')
external JSAny? get _notificationApi;

@JS('Notification')
extension type _BrowserNotification._(JSObject _) implements JSObject {
  external factory _BrowserNotification(
    String title,
    _BrowserNotificationOptions options,
  );

  external static String get permission;

  external static JSPromise<JSString> requestPermission();
}

extension type _BrowserNotificationOptions._(JSObject _) implements JSObject {
  external factory _BrowserNotificationOptions({String body, String icon});
}

class ReminderNotificationService {
  static final List<Timer> _timers = [];

  static bool get isSupported => _notificationApi != null;

  static Future<bool> requestPermission() async {
    if (!isSupported) return false;
    if (_BrowserNotification.permission == 'granted') return true;
    final permission = await _BrowserNotification.requestPermission().toDart;
    return permission.toDart == 'granted';
  }

  static Future<void> scheduleReminders(List<ReminderConfig> reminders) async {
    cancelAll();
    if (!isSupported || _BrowserNotification.permission != 'granted') return;

    for (final reminder in reminders.where((item) => item.enabled)) {
      _scheduleNext(reminder);
    }
  }

  static void cancelAll() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  static void _scheduleNext(ReminderConfig reminder) {
    final next = _nextOccurrence(reminder);
    final delay = next.difference(DateTime.now());
    final timer = Timer(delay.isNegative ? Duration.zero : delay, () {
      _BrowserNotification(
        'E-Kalma: ${reminder.title}',
        _BrowserNotificationOptions(
          body: _bodyFor(reminder.title),
          icon: 'assets/images/e_kalma_logo.png',
        ),
      );
      _scheduleNext(reminder);
    });
    _timers.add(timer);
  }

  static DateTime _nextOccurrence(ReminderConfig reminder) {
    final now = DateTime.now();
    var candidate = DateTime(
      now.year,
      now.month,
      now.day,
      reminder.time.hour,
      reminder.time.minute,
    );

    while (!candidate.isAfter(now) || !_matchesFrequency(candidate, reminder)) {
      candidate = candidate.add(const Duration(days: 1));
    }

    return candidate;
  }

  static bool _matchesFrequency(DateTime date, ReminderConfig reminder) {
    return switch (reminder.frequency) {
      'Weekdays' =>
        date.weekday >= DateTime.monday && date.weekday <= DateTime.friday,
      'Weekends' =>
        date.weekday == DateTime.saturday || date.weekday == DateTime.sunday,
      _ => true,
    };
  }

  static String _bodyFor(String title) {
    if (title.contains('Mood')) return 'Take a gentle mood check-in.';
    if (title.contains('Journal')) return 'Write a short reflection.';
    if (title.contains('Self-Care')) return 'Pause for a quick reset.';
    if (title.contains('Hydration')) return 'Take a mindful water break.';
    return 'Your wellness reminder is ready.';
  }
}
