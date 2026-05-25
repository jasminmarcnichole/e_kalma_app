import 'package:flutter/material.dart';

import '../../models/assessment_record.dart';
import '../../models/counselor_booking.dart';
import '../../models/journal_entry.dart';
import '../../models/mood_entry.dart';
import '../../models/reward_redemption.dart';
import '../../models/wellness_goal.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class StudentTimelineScreen extends StatefulWidget {
  final List<MoodEntry> moodHistory;

  const StudentTimelineScreen({super.key, required this.moodHistory});

  @override
  State<StudentTimelineScreen> createState() => _StudentTimelineScreenState();
}

class _StudentTimelineScreenState extends State<StudentTimelineScreen> {
  final searchController = TextEditingController();
  List<JournalEntry> journals = [];
  List<AssessmentRecord> assessments = [];
  List<DateTime> selfCareDates = [];
  List<WellnessGoal> goals = [];
  List<CounselorBooking> bookings = [];
  List<RewardRedemption> rewards = [];
  String selectedType = 'All';
  String searchText = '';

  @override
  void initState() {
    super.initState();
    loadTimeline();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadTimeline() async {
    final savedJournals = await LocalAppStorage.loadJournalEntries();
    final savedAssessments = await LocalAppStorage.loadAssessmentRecords();
    final savedSelfCareDates =
        await LocalAppStorage.loadSelfCareCompletionDates();
    final savedGoals = await LocalAppStorage.loadWellnessGoals();
    final savedBookings = await LocalAppStorage.loadCounselorBookings();
    final savedRewards = await LocalAppStorage.loadRewardRedemptions();

    if (!mounted) return;
    setState(() {
      journals = savedJournals;
      assessments = savedAssessments;
      selfCareDates = savedSelfCareDates;
      goals = savedGoals;
      bookings = savedBookings;
      rewards = savedRewards;
    });
  }

  List<_TimelineItem> get allItems {
    final items = <_TimelineItem>[
      ...widget.moodHistory.map(
        (entry) => _TimelineItem(
          type: 'Mood',
          title: '${entry.emoji} ${entry.mood}',
          subtitle: entry.note,
          date: entry.date,
          icon: Icons.mood_outlined,
          color: AppColors.leafGreen,
        ),
      ),
      ...journals.map(
        (entry) => _TimelineItem(
          type: 'Journal',
          title: 'Journal reflection',
          subtitle: entry.prompt,
          date: entry.createdAt,
          icon: Icons.edit_note,
          color: const Color(0xFF6FA8A0),
        ),
      ),
      ...assessments.map(
        (record) => _TimelineItem(
          type: 'Assessment',
          title: record.title,
          subtitle: '${record.resultTitle} - ${record.scorePercent}%',
          date: record.takenAt,
          icon: Icons.fact_check_outlined,
          color: const Color(0xFF6E8CB8),
        ),
      ),
      ...selfCareDates.map(
        (date) => _TimelineItem(
          type: 'Self-care',
          title: 'Self-care completed',
          subtitle: 'You completed a care activity.',
          date: date,
          icon: Icons.self_improvement,
          color: const Color(0xFFD6A667),
        ),
      ),
      ...bookings.map(
        (booking) => _TimelineItem(
          type: 'Counselor',
          title: 'Counselor booking',
          subtitle: '${booking.counselorName} - ${booking.status}',
          date: booking.createdAt,
          icon: Icons.support_agent_outlined,
          color: AppColors.pineGreen,
        ),
      ),
      ...rewards.map(
        (reward) => _TimelineItem(
          type: 'Reward',
          title: reward.title,
          subtitle: '${reward.cost} Calm Coins redeemed',
          date: reward.redeemedAt,
          icon: Icons.card_giftcard_outlined,
          color: const Color(0xFFC89352),
        ),
      ),
    ];

    for (final goal in goals) {
      for (final date in goal.completedDates) {
        items.add(
          _TimelineItem(
            type: 'Goal',
            title: goal.title,
            subtitle: '${goal.category} goal progress',
            date: date,
            icon: Icons.flag_outlined,
            color: const Color(0xFF7FA65B),
          ),
        );
      }
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  List<String> get types {
    final values = allItems.map((item) => item.type).toSet().toList()..sort();
    return ['All', ...values];
  }

  List<_TimelineItem> get filteredItems {
    final normalized = searchText.trim().toLowerCase();
    return allItems.where((item) {
      final matchesType = selectedType == 'All' || item.type == selectedType;
      final matchesSearch =
          normalized.isEmpty ||
          item.title.toLowerCase().contains(normalized) ||
          item.subtitle.toLowerCase().contains(normalized) ||
          item.type.toLowerCase().contains(normalized);
      return matchesType && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = filteredItems;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Student Timeline')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.pineGreen,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.timeline_outlined,
                    color: Colors.white,
                    size: 36,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${allItems.length} saved wellness activities',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 60),
            child: TextField(
              controller: searchController,
              onChanged: (value) => setState(() => searchText = value),
              decoration: const InputDecoration(
                hintText: 'Search timeline',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final type = types[index];
                return ChoiceChip(
                  label: Text(type),
                  selected: selectedType == type,
                  onSelected: (_) => setState(() => selectedType = type),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemCount: types.length,
            ),
          ),
          const SizedBox(height: 22),
          if (items.isEmpty)
            const _TimelineEmptyCard()
          else
            ...List.generate(items.length, (index) {
              final item = items[index];
              return AppFadeSlide(
                delay: Duration(milliseconds: 42 * index),
                child: _TimelineCard(
                  item: item,
                  isLast: index == items.length - 1,
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  final _TimelineItem item;
  final bool isLast;

  const _TimelineCard({required this.item, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: item.color.withValues(alpha: 0.16),
                child: Icon(item.icon, color: item.color, size: 22),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    color: AppColors.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.deepGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        item.type,
                        style: const TextStyle(
                          color: AppColors.pineGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      height: 1.35,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _timelineDate(item.date),
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineEmptyCard extends StatelessWidget {
  const _TimelineEmptyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: const Text(
        'No timeline items found yet.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.deepGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TimelineItem {
  final String type;
  final String title;
  final String subtitle;
  final DateTime date;
  final IconData icon;
  final Color color;

  const _TimelineItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.icon,
    required this.color,
  });
}

String _timelineDate(DateTime date) {
  final month = _months[date.month - 1];
  final hour = date.hour == 0 ? 12 : ((date.hour - 1) % 12) + 1;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour >= 12 ? 'PM' : 'AM';
  return '$month ${date.day}, ${date.year} at $hour:$minute $suffix';
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
