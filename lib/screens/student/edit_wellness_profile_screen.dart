import 'package:flutter/material.dart';

import '../../models/wellness_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class EditWellnessProfileScreen extends StatefulWidget {
  final WellnessProfile? profile;
  final ValueChanged<WellnessProfile> onSaved;

  const EditWellnessProfileScreen({
    super.key,
    required this.profile,
    required this.onSaved,
  });

  @override
  State<EditWellnessProfileScreen> createState() =>
      _EditWellnessProfileScreenState();
}

class _EditWellnessProfileScreenState extends State<EditWellnessProfileScreen> {
  final nameController = TextEditingController();
  final trustedContactController = TextEditingController();
  int age = 18;
  String gender = 'Prefer not to say';
  String stressFrequency = 'Occasionally';
  String supportLevel = 'I can manage with occasional support';
  String reminderTime = '8:00 PM';
  String selfCareStyle = 'Short guided activities';
  String sleepQuality = 'Average';
  final selectedGoals = <String>{};
  final selectedCauses = <String>{};

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    nameController.text = profile?.name ?? 'Student User';
    trustedContactController.text = profile?.trustedContactName ?? '';
    age = profile?.age ?? 18;
    gender = profile?.gender ?? 'Prefer not to say';
    stressFrequency = profile?.stressFrequency ?? 'Occasionally';
    supportLevel =
        profile?.supportLevel ?? 'I can manage with occasional support';
    reminderTime = profile?.preferredReminderTime ?? '8:00 PM';
    selfCareStyle = profile?.selfCareStyle ?? 'Short guided activities';
    sleepQuality = profile?.sleepQuality ?? 'Average';
    selectedGoals.addAll(profile?.goals ?? const ['Improve Mood']);
    selectedCauses.addAll(profile?.causes ?? const []);
  }

  @override
  void dispose() {
    nameController.dispose();
    trustedContactController.dispose();
    super.dispose();
  }

  void save() {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a name.')));
      return;
    }

    final current = widget.profile;
    final profile = WellnessProfile(
      name: name,
      gender: gender,
      age: age,
      goals: selectedGoals.toList(),
      causes: selectedCauses.toList(),
      stressFrequency: stressFrequency,
      supportLevel: supportLevel,
      preferredReminderTime: reminderTime,
      selfCareStyle: selfCareStyle,
      trustedContactName: trustedContactController.text.trim(),
      eatingHabit: current?.eatingHabit ?? 'Sometimes',
      meditationExperience:
          current?.meditationExperience ?? 'No, I have never tried meditation',
      sleepQuality: sleepQuality,
      happinessLevel: current?.happinessLevel ?? 'Neutral',
    );

    widget.onSaved(profile);
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Wellness profile updated.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Edit Wellness Profile')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _SectionCard(
            title: 'Basic details',
            children: [
              DropdownButtonFormField<String>(
                initialValue: gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: const ['Male', 'Female', 'Prefer not to say']
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => gender = value);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$age years old',
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Slider(
                      value: age.toDouble(),
                      min: 13,
                      max: 60,
                      divisions: 47,
                      onChanged: (value) => setState(() => age = value.round()),
                    ),
                  ),
                ],
              ),
            ],
          ),
          _ChoiceSection(
            title: 'Goals',
            options: const [
              'Manage Anxiety',
              'Reduce Stress',
              'Improve Mood',
              'Improve Sleep',
              'Boost Confidence',
            ],
            selected: selectedGoals,
            onToggle: (option) => setState(() {
              selectedGoals.contains(option)
                  ? selectedGoals.remove(option)
                  : selectedGoals.add(option);
            }),
          ),
          _ChoiceSection(
            title: 'Stress sources',
            options: const [
              'Work/school',
              'Relationships',
              'Finances',
              'Health Concerns',
              'Life Changes',
              'Other',
            ],
            selected: selectedCauses,
            onToggle: (option) => setState(() {
              selectedCauses.contains(option)
                  ? selectedCauses.remove(option)
                  : selectedCauses.add(option);
            }),
          ),
          _SectionCard(
            title: 'Personalization',
            children: [
              _Dropdown(
                label: 'Stress frequency',
                value: stressFrequency,
                options: const [
                  'Almost Daily',
                  'Frequently',
                  'Occasionally',
                  'Rarely',
                  'Never',
                ],
                onChanged: (value) => setState(() => stressFrequency = value),
              ),
              _Dropdown(
                label: 'Sleep quality',
                value: sleepQuality,
                options: const [
                  'Very Poor',
                  'Poor',
                  'Average',
                  'Good',
                  'Excellent',
                ],
                onChanged: (value) => setState(() => sleepQuality = value),
              ),
              _Dropdown(
                label: 'Support preference',
                value: supportLevel,
                options: const [
                  'I want frequent support',
                  'I can manage with occasional support',
                  'I mostly want private tools',
                ],
                onChanged: (value) => setState(() => supportLevel = value),
              ),
              _Dropdown(
                label: 'Self-care style',
                value: selfCareStyle,
                options: const [
                  'Short guided activities',
                  'Writing and reflection',
                  'Meditation and breathing',
                  'Practical reminders',
                ],
                onChanged: (value) => setState(() => selfCareStyle = value),
              ),
              _Dropdown(
                label: 'Preferred reminder',
                value: reminderTime,
                options: const ['7:00 AM', '12:00 PM', '6:00 PM', '8:00 PM'],
                onChanged: (value) => setState(() => reminderTime = value),
              ),
              TextField(
                controller: trustedContactController,
                decoration: const InputDecoration(
                  labelText: 'Trusted contact',
                  prefixIcon: Icon(Icons.person_pin_outlined),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Profile'),
          ),
        ],
      ),
    );
  }
}

class _ChoiceSection extends StatelessWidget {
  final String title;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  const _ChoiceSection({
    required this.title,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: title,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected.contains(option);
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (_) => onToggle(option),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 80),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _Dropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: options
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    );
  }
}
