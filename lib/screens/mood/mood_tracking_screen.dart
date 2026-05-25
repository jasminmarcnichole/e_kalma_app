import 'package:flutter/material.dart';

import '../../models/mood_entry.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/app_header.dart';
import 'mood_charts_screen.dart';

enum MoodHistoryView { calendar, week, year }

class MoodOption {
  final String label;
  final String emoji;
  final int score;
  final Color color;

  const MoodOption({
    required this.label,
    required this.emoji,
    required this.score,
    required this.color,
  });
}

const moodOptions = [
  MoodOption(
    label: 'Awful',
    emoji: '\u{1F61E}',
    score: 1,
    color: Color(0xFFE95A4A),
  ),
  MoodOption(
    label: 'Sad',
    emoji: '\u{1F614}',
    score: 2,
    color: Color(0xFFF5A623),
  ),
  MoodOption(
    label: 'Okay',
    emoji: '\u{1F610}',
    score: 3,
    color: Color(0xFF5F6C7B),
  ),
  MoodOption(
    label: 'Good',
    emoji: '\u{1F642}',
    score: 4,
    color: Color(0xFF9AC35D),
  ),
  MoodOption(
    label: 'Great',
    emoji: '\u{1F60A}',
    score: 5,
    color: Color(0xFF55B85A),
  ),
];

const moodTags = [
  'School',
  'Sleep',
  'Stress',
  'Family',
  'Friends',
  'Health',
  'Energy',
  'Rest',
];

class MoodTrackingScreen extends StatefulWidget {
  final String selectedMood;
  final List<MoodEntry> moodHistory;
  final bool Function(String mood, {String note, List<String> tags})
  onMoodSaved;

  const MoodTrackingScreen({
    super.key,
    required this.selectedMood,
    required this.moodHistory,
    required this.onMoodSaved,
  });

  @override
  State<MoodTrackingScreen> createState() => _MoodTrackingScreenState();
}

class _MoodTrackingScreenState extends State<MoodTrackingScreen> {
  String currentMood = 'Good';
  MoodHistoryView historyView = MoodHistoryView.calendar;
  DateTime focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selectedDate = DateTime.now();
  String? historyTagFilter;
  final Set<String> selectedTags = {};

  final noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    currentMood = widget.selectedMood.isEmpty ? 'Good' : widget.selectedMood;
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Map<DateTime, MoodEntry> get entriesByDate {
    final entries = historyTagFilter == null
        ? widget.moodHistory
        : widget.moodHistory
              .where((entry) => entry.tags.contains(historyTagFilter))
              .toList();

    return {for (final entry in entries) _dateOnly(entry.date): entry};
  }

  MoodEntry? get selectedEntry => entriesByDate[_dateOnly(selectedDate)];

  void saveMood() {
    final earned = widget.onMoodSaved(
      currentMood,
      note: noteController.text.trim(),
      tags: selectedTags.toList(),
    );

    noteController.clear();
    setState(() {
      selectedDate = DateTime.now();
      focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
      selectedTags.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          earned
              ? 'Mood saved. You earned 10 Calm Coins.'
              : "Today's mood was updated.",
        ),
      ),
    );
  }

  void changeMonth(int offset) {
    setState(() {
      focusedMonth = DateTime(focusedMonth.year, focusedMonth.month + offset);
      selectedDate = focusedMonth;
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = entriesByDate;
    final availableTags =
        widget.moodHistory.expand((entry) => entry.tags).toSet().toList()
          ..sort();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppFadeSlide(child: AppHeader()),
            const SizedBox(height: 24),
            const AppFadeSlide(
              delay: Duration(milliseconds: 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mood Tracker',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123524),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Record your mood and view your emotional pattern.',
                    style: TextStyle(color: Color(0xFF567262)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppFadeSlide(
              delay: const Duration(milliseconds: 100),
              child: MoodCheckInCard(
                currentMood: currentMood,
                noteController: noteController,
                selectedTags: selectedTags,
                onMoodChanged: (mood) => setState(() => currentMood = mood),
                onTagToggled: (tag) {
                  setState(() {
                    selectedTags.contains(tag)
                        ? selectedTags.remove(tag)
                        : selectedTags.add(tag);
                  });
                },
                onSave: saveMood,
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 150),
              child: MoodInsightPanel(moodHistory: widget.moodHistory),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 180),
              child: MoodChartsShortcut(moodHistory: widget.moodHistory),
            ),
            const SizedBox(height: 14),
            AppFadeSlide(
              delay: const Duration(milliseconds: 210),
              child: MoodHistoryFilter(
                tags: availableTags,
                selectedTag: historyTagFilter,
                onChanged: (tag) => setState(() => historyTagFilter = tag),
              ),
            ),
            const SizedBox(height: 12),
            AppFadeSlide(
              delay: const Duration(milliseconds: 250),
              child: MoodHistoryPanel(
                view: historyView,
                focusedMonth: focusedMonth,
                selectedDate: selectedDate,
                entriesByDate: entries,
                selectedEntry: selectedEntry,
                onViewChanged: (view) => setState(() => historyView = view),
                onDateSelected: (date) => setState(() => selectedDate = date),
                onMonthChanged: changeMonth,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MoodCheckInCard extends StatelessWidget {
  final String currentMood;
  final TextEditingController noteController;
  final Set<String> selectedTags;
  final ValueChanged<String> onMoodChanged;
  final ValueChanged<String> onTagToggled;
  final VoidCallback onSave;

  const MoodCheckInCard({
    super.key,
    required this.currentMood,
    required this.noteController,
    required this.selectedTags,
    required this.onMoodChanged,
    required this.onTagToggled,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How are you feeling today?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF123524),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: moodOptions.map((mood) {
              final isSelected = currentMood == mood.label;
              return GestureDetector(
                onTap: () => onMoodChanged(mood.label),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 56,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? mood.color.withValues(alpha: 0.16)
                        : const Color(0xFFF8FBF6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? mood.color : const Color(0xFFE5EDE0),
                      width: isSelected ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(mood.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(height: 4),
                      Text(
                        mood.label,
                        style: const TextStyle(
                          color: Color(0xFF123524),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          const Text(
            'What affected it?',
            style: TextStyle(
              color: Color(0xFF123524),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: moodTags.map((tag) {
              final selected = selectedTags.contains(tag);
              return FilterChip(
                label: Text(tag),
                selected: selected,
                onSelected: (_) => onTagToggled(tag),
                selectedColor: const Color(0xFFEAF4E4),
                checkmarkColor: const Color(0xFF0F5132),
                side: BorderSide(
                  color: selected
                      ? const Color(0xFF9CAF62)
                      : const Color(0xFFE5EDE0),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Add a short note...',
              filled: true,
              fillColor: const Color(0xFFF8FBF6),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Save Mood'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F5132),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MoodInsightPanel extends StatelessWidget {
  final List<MoodEntry> moodHistory;

  const MoodInsightPanel({super.key, required this.moodHistory});

  @override
  Widget build(BuildContext context) {
    final recent = [...moodHistory]..sort((a, b) => b.date.compareTo(a.date));
    final lastSeven = recent.take(7).toList();
    final average = lastSeven.isEmpty
        ? 0.0
        : lastSeven.map((entry) => entry.score).reduce((a, b) => a + b) /
              lastSeven.length;
    final lowCount = lastSeven.where((entry) => entry.score <= 2).length;
    final commonTag = _mostCommonTag(lastSeven);
    final insight = lastSeven.isEmpty
        ? 'Start with one check-in today to unlock mood insights.'
        : lowCount >= 2
        ? 'You have had a few difficult check-ins recently. Try a grounding exercise or talk with a counselor.'
        : average >= 4
        ? 'Your recent mood trend is steady. Keep repeating what helped this week.'
        : 'Your mood has been mixed lately. A short note and tag can help reveal what affects it.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EDE0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mood Insights',
            style: TextStyle(
              color: Color(0xFF123524),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _InsightStat(
                  label: '7-day avg',
                  value: average == 0 ? '-' : average.toStringAsFixed(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightStat(label: 'Low days', value: '$lowCount'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightStat(label: 'Top tag', value: commonTag ?? '-'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            insight,
            style: const TextStyle(color: Color(0xFF567262), height: 1.45),
          ),
        ],
      ),
    );
  }
}

class MoodChartsShortcut extends StatelessWidget {
  final List<MoodEntry> moodHistory;

  const MoodChartsShortcut({super.key, required this.moodHistory});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EDE0)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFEAF4E4),
            child: Icon(Icons.show_chart, color: Color(0xFF0F5132)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mood charts',
                  style: TextStyle(
                    color: Color(0xFF123524),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${moodHistory.length} logs ready for visual patterns.',
                  style: const TextStyle(color: Color(0xFF567262)),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MoodChartsScreen(moodHistory: moodHistory),
              ),
            ),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class MoodHistoryFilter extends StatelessWidget {
  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String?> onChanged;

  const MoodHistoryFilter({
    super.key,
    required this.tags,
    required this.selectedTag,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EDE0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter by tag',
            style: TextStyle(
              color: Color(0xFF123524),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: selectedTag == null,
                onSelected: (_) => onChanged(null),
              ),
              ...tags.map(
                (tag) => FilterChip(
                  label: Text(tag),
                  selected: selectedTag == tag,
                  onSelected: (_) => onChanged(tag),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InsightStat extends StatelessWidget {
  final String label;
  final String value;

  const _InsightStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBF6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          AppAnimatedValue(
            value: value,
            style: const TextStyle(
              color: Color(0xFF123524),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF567262), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class MoodHistoryPanel extends StatelessWidget {
  final MoodHistoryView view;
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final Map<DateTime, MoodEntry> entriesByDate;
  final MoodEntry? selectedEntry;
  final ValueChanged<MoodHistoryView> onViewChanged;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onMonthChanged;

  const MoodHistoryPanel({
    super.key,
    required this.view,
    required this.focusedMonth,
    required this.selectedDate,
    required this.entriesByDate,
    required this.selectedEntry,
    required this.onViewChanged,
    required this.onDateSelected,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    final historyViewWidget = switch (view) {
      MoodHistoryView.calendar => MoodMonthCalendar(
        focusedMonth: focusedMonth,
        selectedDate: selectedDate,
        entriesByDate: entriesByDate,
        onDateSelected: onDateSelected,
        onMonthChanged: onMonthChanged,
      ),
      MoodHistoryView.week => MoodWeekView(
        selectedDate: selectedDate,
        entriesByDate: entriesByDate,
        onDateSelected: onDateSelected,
      ),
      MoodHistoryView.year => MoodYearView(entriesByDate: entriesByDate),
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Mood History',
                  style: TextStyle(
                    color: Color(0xFF123524),
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              MoodViewSelector(value: view, onChanged: onViewChanged),
            ],
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey<MoodHistoryView>(view),
              child: historyViewWidget,
            ),
          ),
          const SizedBox(height: 18),
          SelectedMoodDetails(selectedDate: selectedDate, entry: selectedEntry),
        ],
      ),
    );
  }
}

class MoodViewSelector extends StatelessWidget {
  final MoodHistoryView value;
  final ValueChanged<MoodHistoryView> onChanged;

  const MoodViewSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<MoodHistoryView>(
      selected: {value},
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: const Color(0xFFF8FBF6),
        selectedBackgroundColor: const Color(0xFF0F5132),
        selectedForegroundColor: Colors.white,
        foregroundColor: const Color(0xFF567262),
        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
      ),
      segments: const [
        ButtonSegment(value: MoodHistoryView.calendar, label: Text('Month')),
        ButtonSegment(value: MoodHistoryView.week, label: Text('Week')),
        ButtonSegment(value: MoodHistoryView.year, label: Text('Year')),
      ],
      onSelectionChanged: (selected) => onChanged(selected.first),
    );
  }
}

class MoodMonthCalendar extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final Map<DateTime, MoodEntry> entriesByDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onMonthChanged;

  const MoodMonthCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.entriesByDate,
    required this.onDateSelected,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    final days = _calendarDaysFor(focusedMonth);

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => onMonthChanged(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${_monthName(focusedMonth.month)} ${focusedMonth.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF123524),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: () => onMonthChanged(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map(
                (day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        color: Color(0xFF8A9A8A),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          itemCount: days.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 6,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final date = days[index];
            final entry = entriesByDate[_dateOnly(date)];
            final isCurrentMonth = date.month == focusedMonth.month;
            final isSelected = _isSameDay(date, selectedDate);

            return MoodCalendarDay(
              date: date,
              entry: entry,
              isCurrentMonth: isCurrentMonth,
              isSelected: isSelected,
              onTap: () => onDateSelected(date),
            );
          },
        ),
      ],
    );
  }
}

class MoodCalendarDay extends StatelessWidget {
  final DateTime date;
  final MoodEntry? entry;
  final bool isCurrentMonth;
  final bool isSelected;
  final VoidCallback onTap;

  const MoodCalendarDay({
    super.key,
    required this.date,
    required this.entry,
    required this.isCurrentMonth,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = entry == null
        ? const Color(0xFFE5EDE0)
        : _moodColor(entry!.score);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEAF4E4) : const Color(0xFFF8FBF6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF0F5132) : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                color: isCurrentMonth
                    ? const Color(0xFF123524)
                    : const Color(0xFFB8C4B0),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            if (entry != null)
              Text(entry!.emoji, style: const TextStyle(fontSize: 15))
            else
              Container(
                height: 7,
                width: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }
}

class MoodWeekView extends StatelessWidget {
  final DateTime selectedDate;
  final Map<DateTime, MoodEntry> entriesByDate;
  final ValueChanged<DateTime> onDateSelected;

  const MoodWeekView({
    super.key,
    required this.selectedDate,
    required this.entriesByDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final start = selectedDate.subtract(
      Duration(days: selectedDate.weekday % 7),
    );
    final days = List.generate(
      7,
      (index) => _dateOnly(start.add(Duration(days: index))),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_shortDate(days.first)} - ${_shortDate(days.last)}',
          style: const TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: days.map((date) {
            final entry = entriesByDate[date];
            final isSelected = _isSameDay(date, selectedDate);

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: GestureDetector(
                  onTap: () => onDateSelected(date),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFEAF4E4)
                          : const Color(0xFFF8FBF6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF0F5132)
                            : const Color(0xFFE5EDE0),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _weekdayShort(date.weekday),
                          style: const TextStyle(
                            color: Color(0xFF8A9A8A),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          entry?.emoji ?? '-',
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${date.day}',
                          style: const TextStyle(
                            color: Color(0xFF123524),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class MoodYearView extends StatelessWidget {
  final Map<DateTime, MoodEntry> entriesByDate;

  const MoodYearView({super.key, required this.entriesByDate});

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;

    return GridView.builder(
      itemCount: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.3,
      ),
      itemBuilder: (context, index) {
        final month = index + 1;
        final entries = entriesByDate.values
            .where(
              (entry) => entry.date.year == year && entry.date.month == month,
            )
            .toList();
        final average = entries.isEmpty
            ? 0.0
            : entries.map((entry) => entry.score).reduce((a, b) => a + b) /
                  entries.length;

        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: entries.isEmpty
                ? const Color(0xFFF8FBF6)
                : _moodColor(average.round()).withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5EDE0)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _monthName(month).substring(0, 3),
                style: const TextStyle(
                  color: Color(0xFF123524),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                entries.isEmpty ? '-' : _emojiForScore(average.round()),
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 4),
              Text(
                '${entries.length} entries',
                style: const TextStyle(
                  color: Color(0xFF8A9A8A),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SelectedMoodDetails extends StatelessWidget {
  final DateTime selectedDate;
  final MoodEntry? entry;

  const SelectedMoodDetails({
    super.key,
    required this.selectedDate,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    if (entry == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FBF6),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          'No mood recorded for ${_fullDate(selectedDate)}.',
          style: const TextStyle(
            color: Color(0xFF567262),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4E4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry!.emoji, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry!.mood} - ${_fullDate(entry!.date)}',
                  style: const TextStyle(
                    color: Color(0xFF123524),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  entry!.note,
                  style: const TextStyle(color: Color(0xFF567262), height: 1.4),
                ),
                if (entry!.tags.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: entry!.tags
                        .map(
                          (tag) => Chip(
                            label: Text(tag),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

List<DateTime> _calendarDaysFor(DateTime month) {
  final first = DateTime(month.year, month.month);
  final firstSunday = first.subtract(Duration(days: first.weekday % 7));
  return List.generate(42, (index) => firstSunday.add(Duration(days: index)));
}

Color _moodColor(int score) {
  if (score <= 1) return const Color(0xFFE95A4A);
  if (score == 2) return const Color(0xFFF5A623);
  if (score == 3) return const Color(0xFF5F6C7B);
  if (score == 4) return const Color(0xFF9AC35D);
  return const Color(0xFF55B85A);
}

String _emojiForScore(int score) {
  if (score <= 1) return '\u{1F61E}';
  if (score == 2) return '\u{1F614}';
  if (score == 3) return '\u{1F610}';
  if (score == 4) return '\u{1F642}';
  return '\u{1F60A}';
}

String _monthName(int month) {
  const names = [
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
  return names[month - 1];
}

String _weekdayShort(int weekday) {
  const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return names[weekday - 1];
}

String _shortDate(DateTime date) =>
    '${_monthName(date.month).substring(0, 3)} ${date.day}';

String _fullDate(DateTime date) =>
    '${_monthName(date.month)} ${date.day}, ${date.year}';

String? _mostCommonTag(List<MoodEntry> entries) {
  final counts = <String, int>{};
  for (final entry in entries) {
    for (final tag in entry.tags) {
      counts[tag] = (counts[tag] ?? 0) + 1;
    }
  }
  if (counts.isEmpty) return null;
  final sorted = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.first.key;
}
