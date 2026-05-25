import 'package:flutter/material.dart';

import '../../models/student_request.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import 'counselor_inbox_chat_screen.dart';

class StudentDetailScreen extends StatefulWidget {
  final StudentRequest request;

  const StudentDetailScreen({super.key, required this.request});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  final notesController = TextEditingController();
  final followUps = <String, bool>{
    'Review recent mood and journal patterns': false,
    'Send first supportive reply': false,
    'Suggest one coping step': false,
    'Schedule follow-up if needed': false,
  };

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  _RiskSnapshot get risk => _riskFor(widget.request);

  void saveNotes() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Student detail notes saved locally.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Student Detail')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: _StudentHeaderCard(request: widget.request, risk: risk),
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 70),
            child: _RiskCard(risk: risk),
          ),
          const SizedBox(height: 16),
          const AppFadeSlide(
            delay: Duration(milliseconds: 120),
            child: _StudentDataAvailabilityCard(),
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 170),
            child: _SupportPlanCard(request: widget.request),
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 220),
            child: _FollowUpChecklist(
              values: followUps,
              onChanged: (key, value) {
                setState(() => followUps[key] = value);
              },
            ),
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 270),
            child: _NotesCard(controller: notesController, onSave: saveNotes),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CounselorInboxChatScreen(request: widget.request),
              ),
            ),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Open Student Chat'),
          ),
        ],
      ),
    );
  }
}

class _StudentHeaderCard extends StatelessWidget {
  final StudentRequest request;
  final _RiskSnapshot risk;

  const _StudentHeaderCard({required this.request, required this.risk});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.04),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: risk.color.withValues(alpha: 0.16),
            child: Text(
              _initialsFor(request.studentName),
              style: TextStyle(
                color: risk.color,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.studentName,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  request.concern,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatusChip(label: request.status, color: risk.color),
                    _StatusChip(
                      label: request.time,
                      color: AppColors.pineGreen,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskCard extends StatelessWidget {
  final _RiskSnapshot risk;

  const _RiskCard({required this.risk});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: risk.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: risk.color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.health_and_safety_outlined, color: risk.color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${risk.label} support priority',
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            risk.description,
            style: const TextStyle(color: AppColors.mutedText, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _StudentDataAvailabilityCard extends StatelessWidget {
  const _StudentDataAvailabilityCard();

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
          const Text(
            'Student Wellness Data',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Mood patterns and journal context will appear here after student data sync is enabled and the student grants counselor access.',
            style: TextStyle(color: AppColors.mutedText, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _SupportPlanCard extends StatelessWidget {
  final StudentRequest request;

  const _SupportPlanCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final steps = _supportStepsFor(request);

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
          const Text(
            'Suggested Response Plan',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...steps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.leafGreen,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      step,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        height: 1.35,
                      ),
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

class _FollowUpChecklist extends StatelessWidget {
  final Map<String, bool> values;
  final void Function(String key, bool value) onChanged;

  const _FollowUpChecklist({required this.values, required this.onChanged});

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
          const Text(
            'Follow-up Checklist',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          ...values.entries.map(
            (entry) => CheckboxListTile(
              value: entry.value,
              onChanged: (value) => onChanged(entry.key, value ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                entry.key,
                style: const TextStyle(
                  color: AppColors.deepGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSave;

  const _NotesCard({required this.controller, required this.onSave});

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
          const Text(
            'Private Case Notes',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Write observations, next steps, or support context...',
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Notes'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _RiskSnapshot {
  final String label;
  final String description;
  final Color color;

  const _RiskSnapshot({
    required this.label,
    required this.description,
    required this.color,
  });
}

_RiskSnapshot _riskFor(StudentRequest request) {
  final text = '${request.status} ${request.concern}'.toLowerCase();

  if (text.contains('sleep') || text.contains('mood')) {
    return const _RiskSnapshot(
      label: 'Moderate',
      description:
          'The request shows a pattern worth checking, especially if sleep or mood changes are recent.',
      color: Color(0xFFD6A667),
    );
  }

  if (text.contains('new') || text.contains('stress')) {
    return const _RiskSnapshot(
      label: 'High',
      description:
          'Respond soon, validate the concern, and check whether the student needs immediate support.',
      color: Color(0xFFE0643A),
    );
  }

  return const _RiskSnapshot(
    label: 'Normal',
    description:
        'Follow up with supportive questions and offer a next step the student can complete today.',
    color: AppColors.leafGreen,
  );
}

List<String> _supportStepsFor(StudentRequest request) {
  final text = request.concern.toLowerCase();

  if (text.contains('sleep')) {
    return const [
      'Ask about sleep schedule, screen time, and current stressors.',
      'Recommend one evening routine adjustment.',
      'Offer a follow-up session if the pattern continues.',
    ];
  }

  if (text.contains('session')) {
    return const [
      'Confirm the request and preferred schedule.',
      'Ask what they hope to talk about first.',
      'Prepare a short intake note before the session.',
    ];
  }

  return const [
    'Acknowledge the student concern with a calm first response.',
    'Ask one focused question about what feels hardest right now.',
    'Suggest one practical grounding or planning step.',
  ];
}

String _initialsFor(String name) {
  final parts = name
      .split(RegExp(r'\s+'))
      .where((part) => part.trim().isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'ST';
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return '${parts.first.characters.first}${parts.last.characters.first}'
      .toUpperCase();
}
