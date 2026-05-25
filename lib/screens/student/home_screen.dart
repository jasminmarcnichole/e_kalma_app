import 'package:flutter/material.dart';
import '../../models/journal_entry.dart';
import '../../models/mood_entry.dart';
import '../../models/wellness_profile.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/app_header.dart';
import '../../widgets/home_quick_action_card.dart';
import '../../widgets/mood_face_button.dart';
import '../../widgets/auto_daily_plan_section.dart';
import '../chat/counselor_directory_screen.dart';
import '../chat/lau_chat_screen.dart';
import '../explore/crisis_contacts_screen.dart';
import '../explore/safety_support_screen.dart';
import 'mood_trigger_insights_screen.dart';
import 'smart_suggestions_screen.dart';
import 'wellness_plan_builder_screen.dart';

class HomeScreen extends StatelessWidget {
  final int calmCoins;
  final String selectedMood;
  final bool Function(String mood, {String note, List<String> tags})
  onMoodSelected;
  final WellnessProfile? wellnessProfile;
  final VoidCallback onGoToExplore;
  final List<MoodEntry> moodHistory;
  final void Function(int coins) onEarnCoins;

  const HomeScreen({
    super.key,
    required this.calmCoins,
    required this.selectedMood,
    required this.onMoodSelected,
    required this.wellnessProfile,
    required this.onGoToExplore,
    required this.moodHistory,
    required this.onEarnCoins,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = wellnessProfile?.name ?? 'Student';
    final moods = [
      {
        'label': 'Awful',
        'icon': Icons.sentiment_very_dissatisfied,
        'color': const Color(0xFFE95A4A),
      },
      {
        'label': 'Sad',
        'icon': Icons.sentiment_dissatisfied,
        'color': const Color(0xFFF5A623),
      },
      {
        'label': 'Okay',
        'icon': Icons.sentiment_neutral,
        'color': const Color(0xFF5F6C7B),
      },
      {
        'label': 'Good',
        'icon': Icons.sentiment_satisfied,
        'color': const Color(0xFF9AC35D),
      },
      {
        'label': 'Great',
        'icon': Icons.sentiment_very_satisfied,
        'color': const Color(0xFF55B85A),
      },
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppFadeSlide(child: AppHeader()),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 40),
              child: Text(
                'Hello, $displayName',
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF345C45),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 10),
            AppFadeSlide(
              delay: const Duration(milliseconds: 80),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.line),
                  boxShadow: AppTheme.elevatedShadow(alpha: 0.055),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'How do you feel today?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF123524),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: moods.map((m) {
                        final label = m['label'] as String;
                        final isSelected = selectedMood == label;

                        return Expanded(
                          child: Column(
                            children: [
                              MoodFaceButton(
                                emoji: '',
                                faceIcon: m['icon'] as IconData,
                                color: m['color'] as Color,
                                isSelected: isSelected,
                                onTap: () {
                                  final earned = onMoodSelected(label);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        earned
                                            ? 'Mood saved. You earned 10 Calm Coins.'
                                            : "Today's mood updated.",
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 7),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                style: TextStyle(
                                  color: isSelected
                                      ? AppColors.deepGreen
                                      : AppColors.mutedText,
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w700,
                                ),
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: HomeQuickActionCard(
                            icon: Icons.smart_toy_outlined,
                            title: 'Chat with\nLau',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LauChatScreen(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: HomeQuickActionCard(
                            icon: Icons.support_agent_outlined,
                            title: 'Talk with\nCounselor',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const CounselorDirectoryScreen(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _EmergencyHelpButton(
                      onSafetyTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SafetySupportScreen(),
                        ),
                      ),
                      onContactsTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CrisisContactsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 130),
              child: HomeTodaySummary(
                moodHistory: moodHistory,
                selectedMood: selectedMood,
                wellnessProfile: wellnessProfile,
                onGoToExplore: onGoToExplore,
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 180),
              child: SmartSuggestionShortcut(
                moodHistory: moodHistory,
                wellnessProfile: wellnessProfile,
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 230),
              child: HomeInsightAndPlanCard(
                moodHistory: moodHistory,
                onOpenPlan: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WellnessPlanBuilderScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 280),
              child: HomeStreaksCard(moodHistory: moodHistory),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 330),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.pineGreen, Color(0xFF2F7A4D)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppTheme.elevatedShadow(alpha: 0.075),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: Color(0xFFFFD966),
                      size: 38,
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Calm Coins',
                          style: TextStyle(color: Colors.white70),
                        ),
                        AppAnimatedValue(
                          value: '$calmCoins coins',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 380),
              child: AutoDailyPlanSection(
                wellnessProfile: wellnessProfile,
                moodHistory: moodHistory,
                onEarnCoins: onEarnCoins,
                onGoToExplore: onGoToExplore,
                onMoodSaved: onMoodSelected,
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 430),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4E4),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Text(
                  'You are not alone. Small steps matter, and your feelings are valid.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF123524),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyHelpButton extends StatelessWidget {
  final VoidCallback onSafetyTap;
  final VoidCallback onContactsTap;

  const _EmergencyHelpButton({
    required this.onSafetyTap,
    required this.onContactsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFD4BD)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.health_and_safety_outlined,
            color: Color(0xFFE0643A),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Need help now?',
              style: TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton(onPressed: onContactsTap, child: const Text('Contacts')),
          const SizedBox(width: 4),
          FilledButton(onPressed: onSafetyTap, child: const Text('Open')),
        ],
      ),
    );
  }
}

class HomeInsightAndPlanCard extends StatelessWidget {
  final List<MoodEntry> moodHistory;
  final VoidCallback onOpenPlan;

  const HomeInsightAndPlanCard({
    super.key,
    required this.moodHistory,
    required this.onOpenPlan,
  });

  @override
  Widget build(BuildContext context) {
    final trigger = _lowestMoodTag(moodHistory);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.045),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Plan & Insights',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SmallActionTile(
                  icon: Icons.psychology_alt_outlined,
                  title: 'Mood Insights',
                  subtitle: trigger == null
                      ? 'Find patterns'
                      : '$trigger pattern',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MoodTriggerInsightsScreen(moodHistory: moodHistory),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SmallActionTile(
                  icon: Icons.route_outlined,
                  title: 'Weekly Plan',
                  subtitle: 'Build routine',
                  onTap: onOpenPlan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SmallActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.frost,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            children: [
              Icon(icon, color: AppColors.pineGreen),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.deepGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
    );
  }
}

class SmartSuggestionShortcut extends StatelessWidget {
  final List<MoodEntry> moodHistory;
  final WellnessProfile? wellnessProfile;

  const SmartSuggestionShortcut({
    super.key,
    required this.moodHistory,
    required this.wellnessProfile,
  });

  @override
  Widget build(BuildContext context) {
    final lowTag = _lowestMoodTag(moodHistory);
    final average = _weeklyAverage(moodHistory);
    final text = lowTag == null
        ? 'Open personalized suggestions based on your local mood and journal patterns.'
        : '$lowTag appears in your mood pattern. Review a smart next step.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.045),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.auto_awesome, color: AppColors.pineGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart suggestion',
                  style: TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  average > 0 && average <= 2.5
                      ? 'Recent mood is low. Start with a grounding action today.'
                      : text,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SmartSuggestionsScreen(
                  moodHistory: moodHistory,
                  wellnessProfile: wellnessProfile,
                ),
              ),
            ),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class HomeStreaksCard extends StatefulWidget {
  final List<MoodEntry> moodHistory;

  const HomeStreaksCard({super.key, required this.moodHistory});

  @override
  State<HomeStreaksCard> createState() => _HomeStreaksCardState();
}

class _HomeStreaksCardState extends State<HomeStreaksCard> {
  List<JournalEntry> journals = [];
  List<DateTime> selfCareDates = [];

  @override
  void initState() {
    super.initState();
    loadStreakData();
  }

  Future<void> loadStreakData() async {
    final savedJournals = await LocalAppStorage.loadJournalEntries();
    final savedSelfCareDates =
        await LocalAppStorage.loadSelfCareCompletionDates();
    if (!mounted) return;
    setState(() {
      journals = savedJournals;
      selfCareDates = savedSelfCareDates;
    });
  }

  @override
  Widget build(BuildContext context) {
    final moodStreak = _streakForDates(
      widget.moodHistory.map((entry) => entry.date),
    );
    final journalStreak = _streakForDates(
      journals.map((entry) => entry.createdAt),
    );
    final selfCareStreak = _streakForDates(selfCareDates);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.045),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Consistency Streaks',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StreakTile(
                  icon: Icons.mood_outlined,
                  label: 'Mood',
                  streak: moodStreak,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StreakTile(
                  icon: Icons.edit_note,
                  label: 'Journal',
                  streak: journalStreak,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StreakTile(
                  icon: Icons.self_improvement,
                  label: 'Self-care',
                  streak: selfCareStreak,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreakTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int streak;

  const _StreakTile({
    required this.icon,
    required this.label,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.frost,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.leafGreen),
          const SizedBox(height: 8),
          AppAnimatedValue(
            value: '$streak',
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeTodaySummary extends StatelessWidget {
  final List<MoodEntry> moodHistory;
  final String selectedMood;
  final WellnessProfile? wellnessProfile;
  final VoidCallback onGoToExplore;

  const HomeTodaySummary({
    super.key,
    required this.moodHistory,
    required this.selectedMood,
    required this.wellnessProfile,
    required this.onGoToExplore,
  });

  @override
  Widget build(BuildContext context) {
    final streak = _moodStreak(moodHistory);
    final weeklyAverage = _weeklyAverage(moodHistory);
    final commonTag = _commonTag(moodHistory);
    final goal = wellnessProfile?.goals.isNotEmpty == true
        ? wellnessProfile!.goals.first
        : 'Build a calmer routine';
    final moodLabel = selectedMood.isEmpty ? 'No check-in yet' : selectedMood;
    final suggestion = selectedMood.isEmpty
        ? 'Start with a quick mood check-in so E-Kalma can personalize today.'
        : _suggestionForMood(selectedMood, goal);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.045),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Today's Summary",
                  style: TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  moodLabel,
                  style: const TextStyle(
                    color: AppColors.pineGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  icon: Icons.local_fire_department_outlined,
                  label: 'Streak',
                  value: '$streak day${streak == 1 ? '' : 's'}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryMetric(
                  icon: Icons.insights_outlined,
                  label: 'Week avg',
                  value: weeklyAverage == 0
                      ? '-'
                      : weeklyAverage.toStringAsFixed(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryMetric(
                  icon: Icons.sell_outlined,
                  label: 'Top tag',
                  value: commonTag ?? '-',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.frost,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome_outlined,
                  color: AppColors.leafGreen,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    suggestion,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onGoToExplore,
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Find a helpful tool'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mint.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.pineGreen, size: 21),
          const SizedBox(height: 7),
          AppAnimatedValue(
            value: value,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

int _moodStreak(List<MoodEntry> entries) {
  if (entries.isEmpty) return 0;
  final days = entries
      .map(
        (entry) => DateTime(entry.date.year, entry.date.month, entry.date.day),
      )
      .toSet();
  var cursor = DateTime.now();
  var streak = 0;

  while (days.contains(DateTime(cursor.year, cursor.month, cursor.day))) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return streak;
}

int _streakForDates(Iterable<DateTime> dates) {
  final days = dates
      .map((date) => DateTime(date.year, date.month, date.day))
      .toSet();
  var cursor = DateTime.now();
  var streak = 0;

  while (days.contains(DateTime(cursor.year, cursor.month, cursor.day))) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return streak;
}

double _weeklyAverage(List<MoodEntry> entries) {
  final cutoff = DateTime.now().subtract(const Duration(days: 7));
  final recent = entries.where((entry) => entry.date.isAfter(cutoff)).toList();
  if (recent.isEmpty) return 0;
  return recent.map((entry) => entry.score).reduce((a, b) => a + b) /
      recent.length;
}

String? _commonTag(List<MoodEntry> entries) {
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

String? _lowestMoodTag(List<MoodEntry> entries) {
  final scores = <String, List<int>>{};
  for (final entry in entries) {
    for (final tag in entry.tags) {
      scores.putIfAbsent(tag, () => []).add(entry.score);
    }
  }
  if (scores.isEmpty) return null;
  final averages = scores.entries.map((entry) {
    final average = entry.value.reduce((a, b) => a + b) / entry.value.length;
    return MapEntry(entry.key, average);
  }).toList()..sort((a, b) => a.value.compareTo(b.value));
  return averages.first.key;
}

String _suggestionForMood(String mood, String goal) {
  if (mood == 'Awful' || mood == 'Sad') {
    return 'Start with a grounding activity, then consider reaching out to a counselor if this feeling stays heavy.';
  }
  if (mood == 'Okay') {
    return 'A short journal entry can help you see what is affecting your day and support your goal: $goal.';
  }
  return 'Keep your momentum. Pick one self-care tool today that supports your goal: $goal.';
}
