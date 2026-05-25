import 'package:flutter/material.dart';

import '../../models/reminder_config.dart';
import '../../services/local_app_storage.dart';
import '../../services/reminder_notification_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  var reminders = _defaultReminders();
  bool notificationSupported = false;
  bool notificationEnabled = false;

  @override
  void initState() {
    super.initState();
    notificationSupported = ReminderNotificationService.isSupported;
    loadReminders();
  }

  Future<void> loadReminders() async {
    final savedReminders = await LocalAppStorage.loadReminders();
    if (!mounted) return;
    if (savedReminders != null && savedReminders.isNotEmpty) {
      setState(() => reminders = savedReminders);
    }
    ReminderNotificationService.scheduleReminders(reminders);
  }

  Future<void> saveReminders() => LocalAppStorage.saveReminders(reminders);

  void updateReminder(int index, ReminderConfig reminder) {
    setState(() => reminders[index] = reminder);
    saveReminders();
    ReminderNotificationService.scheduleReminders(reminders);
  }

  Future<void> enableNotifications() async {
    final allowed = await ReminderNotificationService.requestPermission();
    if (!mounted) return;

    setState(() => notificationEnabled = allowed);

    if (allowed) {
      await ReminderNotificationService.scheduleReminders(reminders);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          allowed
              ? 'Reminder notifications are enabled while the app is open.'
              : 'Notifications are not available or permission was denied.',
        ),
      ),
    );
  }

  Future<void> pickTime(int index) async {
    final reminder = reminders[index];
    final picked = await showTimePicker(
      context: context,
      initialTime: reminder.time,
    );
    if (picked == null) return;
    updateReminder(index, reminder.copyWith(time: picked));
  }

  @override
  Widget build(BuildContext context) {
    final active = reminders.where((reminder) => reminder.enabled).toList();
    final nextReminder = _nextReminder(active);

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Reminders')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.pineGreen,
                    size: 34,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppAnimatedValue(
                          value:
                              '${active.length} active reminder${active.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                            color: AppColors.deepGreen,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          child: Text(
                            nextReminder == null
                                ? 'Turn on a reminder to build a steady routine.'
                                : 'Next: ${nextReminder.title} at ${nextReminder.time.format(context)}',
                            key: ValueKey<String>(
                              nextReminder == null
                                  ? 'none'
                                  : '${nextReminder.title}-${nextReminder.time}',
                            ),
                            style: const TextStyle(
                              color: AppColors.mutedText,
                              height: 1.35,
                            ),
                          ),
                        ),
                        if (notificationSupported) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: notificationEnabled
                                  ? null
                                  : enableNotifications,
                              icon: Icon(
                                notificationEnabled
                                    ? Icons.notifications_active
                                    : Icons.notifications_none,
                              ),
                              label: Text(
                                notificationEnabled
                                    ? 'Notifications enabled'
                                    : 'Enable notifications',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(reminders.length, (index) {
            final reminder = reminders[index];
            return AppFadeSlide(
              delay: Duration(milliseconds: 55 * (index + 1)),
              child: _ReminderCard(
                reminder: reminder,
                onTimeTap: () => pickTime(index),
                onEnabledChanged: (value) {
                  updateReminder(index, reminder.copyWith(enabled: value));
                },
                onFrequencyChanged: (value) {
                  updateReminder(index, reminder.copyWith(frequency: value));
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  final ReminderConfig reminder;
  final VoidCallback onTimeTap;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<String> onFrequencyChanged;

  const _ReminderCard({
    required this.reminder,
    required this.onTimeTap,
    required this.onEnabledChanged,
    required this.onFrequencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.035),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.mint,
                child: Icon(reminder.icon, color: AppColors.pineGreen),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${reminder.frequency} at ${reminder.time.format(context)}',
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(value: reminder.enabled, onChanged: onEnabledChanged),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onTimeTap,
                  icon: const Icon(Icons.schedule),
                  label: Text(reminder.time.format(context)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: reminder.frequency,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: const ['Daily', 'Weekdays', 'Weekends']
                      .map(
                        (frequency) => DropdownMenuItem(
                          value: frequency,
                          child: Text(frequency),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) onFrequencyChanged(value);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

ReminderConfig? _nextReminder(List<ReminderConfig> active) {
  if (active.isEmpty) return null;
  final sorted = [...active]
    ..sort((a, b) {
      final aMinutes = a.time.hour * 60 + a.time.minute;
      final bMinutes = b.time.hour * 60 + b.time.minute;
      return aMinutes.compareTo(bMinutes);
    });
  return sorted.first;
}

List<ReminderConfig> _defaultReminders() {
  return const [
    ReminderConfig(
      title: 'Mood Check-in',
      icon: Icons.mood_outlined,
      time: TimeOfDay(hour: 8, minute: 0),
      frequency: 'Daily',
      enabled: true,
    ),
    ReminderConfig(
      title: 'Self-Care Break',
      icon: Icons.self_improvement,
      time: TimeOfDay(hour: 15, minute: 0),
      frequency: 'Weekdays',
      enabled: false,
    ),
    ReminderConfig(
      title: 'Guided Journal',
      icon: Icons.edit_note,
      time: TimeOfDay(hour: 20, minute: 30),
      frequency: 'Daily',
      enabled: true,
    ),
    ReminderConfig(
      title: 'Hydration Pause',
      icon: Icons.water_drop_outlined,
      time: TimeOfDay(hour: 12, minute: 0),
      frequency: 'Daily',
      enabled: false,
    ),
  ];
}
