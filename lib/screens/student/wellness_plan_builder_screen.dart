import 'package:flutter/material.dart';

import '../../models/wellness_plan.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class WellnessPlanBuilderScreen extends StatefulWidget {
  const WellnessPlanBuilderScreen({super.key});

  @override
  State<WellnessPlanBuilderScreen> createState() =>
      _WellnessPlanBuilderScreenState();
}

class _WellnessPlanBuilderScreenState extends State<WellnessPlanBuilderScreen> {
  WellnessPlan plan = WellnessPlan.initial();
  bool loading = true;

  static const focusOptions = [
    'Build a calmer routine',
    'Handle school pressure',
    'Sleep better',
    'Reduce anxiety',
    'Improve confidence',
    'Ask for support earlier',
  ];

  static const selfCareOptions = [
    'Breathing',
    'Gratitude',
    'Stretching',
    'Grounding',
    'Hydration',
    'Walk outside',
  ];

  static const supportOptions = [
    'Message a trusted person',
    'Book a counselor session',
    'Use Safety Support',
    'Talk with Lau',
    'Write a concern before it grows',
  ];

  @override
  void initState() {
    super.initState();
    loadPlan();
  }

  Future<void> loadPlan() async {
    final savedPlan = await LocalAppStorage.loadWellnessPlan();
    if (!mounted) return;
    setState(() {
      plan = savedPlan;
      loading = false;
    });
  }

  Future<void> savePlan() async {
    final savedPlan = plan.copyWith(updatedAt: DateTime.now());
    setState(() => plan = savedPlan);
    await LocalAppStorage.saveWellnessPlan(savedPlan);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Weekly wellness plan saved.')),
    );
  }

  void toggleDay({required int day, required bool journal}) {
    final source = journal ? [...plan.journalDays] : [...plan.checkInDays];
    if (source.contains(day)) {
      source.remove(day);
    } else {
      source.add(day);
    }
    source.sort();
    setState(() {
      plan = journal
          ? plan.copyWith(journalDays: source)
          : plan.copyWith(checkInDays: source);
    });
  }

  void toggleActivity(String activity) {
    final activities = [...plan.selfCareActivities];
    if (activities.contains(activity)) {
      activities.remove(activity);
    } else {
      activities.add(activity);
    }
    setState(() => plan = plan.copyWith(selfCareActivities: activities));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Wellness Plan Builder')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(child: _PlanPreview(plan: plan)),
          const SizedBox(height: 18),
          AppFadeSlide(
            delay: const Duration(milliseconds: 70),
            child: _PlanSection(
              title: 'Weekly Focus',
              icon: Icons.flag_outlined,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: focusOptions.map((focus) {
                  return ChoiceChip(
                    label: Text(focus),
                    selected: plan.weeklyFocus == focus,
                    onSelected: (_) {
                      setState(() => plan = plan.copyWith(weeklyFocus: focus));
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppFadeSlide(
            delay: const Duration(milliseconds: 120),
            child: _PlanSection(
              title: 'Mood Check-in Days',
              icon: Icons.mood_outlined,
              child: _DayPicker(
                selectedDays: plan.checkInDays,
                onTap: (day) => toggleDay(day: day, journal: false),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppFadeSlide(
            delay: const Duration(milliseconds: 170),
            child: _PlanSection(
              title: 'Journal Days',
              icon: Icons.edit_note,
              child: _DayPicker(
                selectedDays: plan.journalDays,
                onTap: (day) => toggleDay(day: day, journal: true),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppFadeSlide(
            delay: const Duration(milliseconds: 220),
            child: _PlanSection(
              title: 'Self-care Activities',
              icon: Icons.self_improvement,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selfCareOptions.map((activity) {
                  return FilterChip(
                    label: Text(activity),
                    selected: plan.selfCareActivities.contains(activity),
                    onSelected: (_) => toggleActivity(activity),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppFadeSlide(
            delay: const Duration(milliseconds: 270),
            child: _PlanSection(
              title: 'Support Action',
              icon: Icons.volunteer_activism_outlined,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: supportOptions.map((action) {
                  return ChoiceChip(
                    label: Text(action),
                    selected: plan.supportAction == action,
                    onSelected: (_) {
                      setState(
                        () => plan = plan.copyWith(supportAction: action),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: savePlan,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Weekly Plan'),
          ),
        ],
      ),
    );
  }
}

class _PlanPreview extends StatelessWidget {
  final WellnessPlan plan;

  const _PlanPreview({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.pineGreen,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.route_outlined, color: Colors.white, size: 34),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'My Weekly Wellness Plan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _PreviewLine(label: 'Focus', value: plan.weeklyFocus),
          _PreviewLine(label: 'Mood', value: _daysLabel(plan.checkInDays)),
          _PreviewLine(label: 'Journal', value: _daysLabel(plan.journalDays)),
          _PreviewLine(
            label: 'Self-care',
            value: plan.selfCareActivities.isEmpty
                ? 'None selected'
                : plan.selfCareActivities.join(', '),
          ),
          _PreviewLine(label: 'Support', value: plan.supportAction),
        ],
      ),
    );
  }
}

class _PreviewLine extends StatelessWidget {
  final String label;
  final String value;

  const _PreviewLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                height: 1.35,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _PlanSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.pineGreen),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.deepGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _DayPicker extends StatelessWidget {
  final List<int> selectedDays;
  final ValueChanged<int> onTap;

  const _DayPicker({required this.selectedDays, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_dayLabels.length, (index) {
        final day = index + 1;
        final selected = selectedDays.contains(day);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == _dayLabels.length - 1 ? 0 : 6,
            ),
            child: InkWell(
              onTap: () => onTap(day),
              borderRadius: BorderRadius.circular(16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? AppColors.pineGreen : AppColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _dayLabels[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.deepGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

String _daysLabel(List<int> days) {
  if (days.isEmpty) return 'None selected';
  final sorted = [...days]..sort();
  return sorted.map((day) => _dayLabels[day - 1]).join(', ');
}

const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
