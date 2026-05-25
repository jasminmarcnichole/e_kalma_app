import 'package:flutter/material.dart';

class ReminderConfig {
  final String title;
  final IconData icon;
  final TimeOfDay time;
  final String frequency;
  final bool enabled;

  const ReminderConfig({
    required this.title,
    required this.icon,
    required this.time,
    required this.frequency,
    required this.enabled,
  });

  ReminderConfig copyWith({TimeOfDay? time, String? frequency, bool? enabled}) {
    return ReminderConfig(
      title: title,
      icon: icon,
      time: time ?? this.time,
      frequency: frequency ?? this.frequency,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, Object> toJson() {
    return {
      'title': title,
      'timeHour': time.hour,
      'timeMinute': time.minute,
      'frequency': frequency,
      'enabled': enabled,
    };
  }

  factory ReminderConfig.fromJson(Map<String, dynamic> json) {
    final title = json['title']?.toString() ?? 'Reminder';
    return ReminderConfig(
      title: title,
      icon: iconForTitle(title),
      time: TimeOfDay(
        hour: (json['timeHour'] as num?)?.toInt() ?? 8,
        minute: (json['timeMinute'] as num?)?.toInt() ?? 0,
      ),
      frequency: json['frequency']?.toString() ?? 'Daily',
      enabled: json['enabled'] == true,
    );
  }

  static IconData iconForTitle(String title) {
    return switch (title) {
      'Mood Check-in' => Icons.mood_outlined,
      'Self-Care Break' => Icons.self_improvement,
      'Guided Journal' => Icons.edit_note,
      'Hydration Pause' => Icons.water_drop_outlined,
      _ => Icons.notifications,
    };
  }
}
