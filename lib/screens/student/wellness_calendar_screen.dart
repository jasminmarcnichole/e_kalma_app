import 'package:flutter/material.dart';

import '../../models/counselor_booking.dart';
import '../../models/journal_entry.dart';
import '../../models/mood_entry.dart';
import '../../models/reminder_config.dart';
import '../../models/wellness_goal.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class WellnessCalendarScreen extends StatefulWidget {
  final List<MoodEntry> moodHistory;

  const WellnessCalendarScreen({super.key, required this.moodHistory});

  @override
  State<WellnessCalendarScreen> createState() => _WellnessCalendarScreenState();
}

class _WellnessCalendarScreenState extends State<WellnessCalendarScreen> {
  DateTime focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selectedDate = _dayOnly(DateTime.now());
  List<JournalEntry> journals = [];
  List<DateTime> selfCareDates = [];
  List<ReminderConfig> reminders = [];
  List<WellnessGoal> goals = [];
  List<CounselorBooking> bookings = [];

  @override
  void initState() {
    super.initState();
    loadCalendarData();
  }

  Future<void> loadCalendarData() async {
    final savedJournals = await LocalAppStorage.loadJournalEntries();
    final savedSelfCareDates =
        await LocalAppStorage.loadSelfCareCompletionDates();
    final savedReminders = await LocalAppStorage.loadReminders() ?? [];
    final savedGoals = await LocalAppStorage.loadWellnessGoals();
    final savedBookings = await LocalAppStorage.loadCounselorBookings();

    if (!mounted) return;
    setState(() {
      journals = savedJournals;
      selfCareDates = savedSelfCareDates;
      reminders = savedReminders;
      goals = savedGoals;
      bookings = savedBookings;
    });
  }

  List<_CalendarEvent> eventsFor(DateTime date) {
    final day = _dayOnly(date);
    final events = <_CalendarEvent>[];

    for (final entry in widget.moodHistory) {
      if (_sameDay(entry.date, day)) {
        events.add(
          _CalendarEvent(
            title: '${entry.emoji} ${entry.mood} mood',
            subtitle: entry.note,
            icon: Icons.mood_outlined,
            color: AppColors.leafGreen,
            date: entry.date,
          ),
        );
      }
    }

    for (final entry in journals) {
      if (_sameDay(entry.createdAt, day)) {
        events.add(
          _CalendarEvent(
            title: 'Journal reflection',
            subtitle: entry.prompt,
            icon: Icons.edit_note,
            color: const Color(0xFF6FA8A0),
            date: entry.createdAt,
          ),
        );
      }
    }

    for (final date in selfCareDates) {
      if (_sameDay(date, day)) {
        events.add(
          _CalendarEvent(
            title: 'Self-care completed',
            subtitle: 'You made time for a reset.',
            icon: Icons.self_improvement,
            color: const Color(0xFFD6A667),
            date: date,
          ),
        );
      }
    }

    for (final goal in goals) {
      for (final completedDate in goal.completedDates) {
        if (_sameDay(completedDate, day)) {
          events.add(
            _CalendarEvent(
              title: goal.title,
              subtitle: '${goal.category} goal completed',
              icon: Icons.flag_outlined,
              color: const Color(0xFF6E8CB8),
              date: completedDate,
            ),
          );
        }
      }
    }

    for (final booking in bookings) {
      if (_sameDay(booking.createdAt, day)) {
        events.add(
          _CalendarEvent(
            title: 'Counselor booking',
            subtitle: '${booking.counselorName} - ${booking.timeSlot}',
            icon: Icons.calendar_month_outlined,
            color: AppColors.pineGreen,
            date: booking.createdAt,
          ),
        );
      }
    }

    if (_sameDay(DateTime.now(), day)) {
      for (final reminder in reminders.where((item) => item.enabled)) {
        final timeText =
            '${reminder.time.hour.toString().padLeft(2, '0')}:${reminder.time.minute.toString().padLeft(2, '0')}';
        events.add(
          _CalendarEvent(
            title: reminder.title,
            subtitle: '${reminder.frequency} reminder at $timeText',
            icon: reminder.icon,
            color: AppColors.leafGreen,
            date: DateTime(
              day.year,
              day.month,
              day.day,
              reminder.time.hour,
              reminder.time.minute,
            ),
          ),
        );
      }
    }

    events.sort((a, b) => a.date.compareTo(b.date));
    return events;
  }

  int eventCountFor(DateTime date) => eventsFor(date).length;

  void changeMonth(int amount) {
    setState(() {
      focusedMonth = DateTime(focusedMonth.year, focusedMonth.month + amount);
      selectedDate = DateTime(focusedMonth.year, focusedMonth.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = eventsFor(selectedDate);

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Wellness Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
                boxShadow: AppTheme.elevatedShadow(alpha: 0.04),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous month',
                        onPressed: () => changeMonth(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          _monthLabel(focusedMonth),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.deepGreen,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        onPressed: () => changeMonth(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _WeekHeader(),
                  const SizedBox(height: 8),
                  _CalendarGrid(
                    focusedMonth: focusedMonth,
                    selectedDate: selectedDate,
                    eventCountFor: eventCountFor,
                    onDateSelected: (date) {
                      setState(() => selectedDate = _dayOnly(date));
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          AppFadeSlide(
            delay: const Duration(milliseconds: 80),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryPill(
                    label: 'Mood logs',
                    value: '${widget.moodHistory.length}',
                    icon: Icons.mood_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryPill(
                    label: 'Journal',
                    value: '${journals.length}',
                    icon: Icons.edit_note,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryPill(
                    label: 'Self-care',
                    value: '${selfCareDates.length}',
                    icon: Icons.self_improvement,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            _dateLabel(selectedDate),
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          if (selectedEvents.isEmpty)
            const _EmptyDayCard()
          else
            ...List.generate(selectedEvents.length, (index) {
              final event = selectedEvents[index];
              return AppFadeSlide(
                delay: Duration(milliseconds: 50 * index),
                child: _CalendarEventCard(event: event),
              );
            }),
        ],
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final int Function(DateTime date) eventCountFor;
  final ValueChanged<DateTime> onDateSelected;

  const _CalendarGrid({
    required this.focusedMonth,
    required this.selectedDate,
    required this.eventCountFor,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final startOffset = firstDay.weekday % 7;
    final gridStart = firstDay.subtract(Duration(days: startOffset));

    return GridView.builder(
      itemCount: 42,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 7,
        crossAxisSpacing: 7,
      ),
      itemBuilder: (context, index) {
        final date = gridStart.add(Duration(days: index));
        final inMonth = date.month == focusedMonth.month;
        final selected = _sameDay(date, selectedDate);
        final today = _sameDay(date, DateTime.now());
        final count = eventCountFor(date);

        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => onDateSelected(date),
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.pineGreen
                    : today
                    ? AppColors.mint
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? AppColors.pineGreen
                      : today
                      ? AppColors.leafGreen
                      : Colors.transparent,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : inMonth
                          ? AppColors.deepGreen
                          : AppColors.mutedText.withValues(alpha: 0.45),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 6,
                    child: count > 0
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              count.clamp(1, 3).toInt(),
                              (_) => Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                height: 5,
                                width: 5,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? Colors.white
                                      : AppColors.leafGreen,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WeekHeader extends StatelessWidget {
  const _WeekHeader();

  @override
  Widget build(BuildContext context) {
    const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Row(
      children: days
          .map(
            (day) => Expanded(
              child: Text(
                day,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryPill({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.pineGreen),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _CalendarEventCard extends StatelessWidget {
  final _CalendarEvent event;

  const _CalendarEventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: event.color.withValues(alpha: 0.16),
            child: Icon(event.icon, color: event.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  event.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.35,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDayCard extends StatelessWidget {
  const _EmptyDayCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'No activity saved for this day yet.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.deepGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CalendarEvent {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final DateTime date;

  const _CalendarEvent({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.date,
  });
}

DateTime _dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _monthLabel(DateTime date) => '${_months[date.month - 1]} ${date.year}';

String _dateLabel(DateTime date) {
  return '${_months[date.month - 1]} ${date.day}, ${date.year}';
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
