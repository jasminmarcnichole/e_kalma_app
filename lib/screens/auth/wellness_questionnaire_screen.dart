import 'package:flutter/material.dart';

import '../../models/wellness_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/question_widgets.dart';
import 'preparing_plan_screen.dart';

class WellnessQuestionnaireScreen extends StatefulWidget {
  final String initialName;
  final Function(WellnessProfile profile) onComplete;

  const WellnessQuestionnaireScreen({
    super.key,
    required this.initialName,
    required this.onComplete,
  });

  @override
  State<WellnessQuestionnaireScreen> createState() =>
      _WellnessQuestionnaireScreenState();
}

class _WellnessQuestionnaireScreenState
    extends State<WellnessQuestionnaireScreen> {
  static const totalSteps = 10;

  final pageController = PageController();
  final nameController = TextEditingController();
  final trustedContactController = TextEditingController();

  int step = 0;
  int selectedAge = 18;
  bool preparing = false;
  String gender = '';
  String stress = '';
  String sleep = '';
  String supportLevel = '';
  String selfCareStyle = '';
  String preferredReminderTime = '8:00 PM';
  final goals = <String>[];
  final causes = <String>[];

  @override
  void initState() {
    super.initState();
    nameController.text = widget.initialName;
  }

  @override
  void dispose() {
    pageController.dispose();
    nameController.dispose();
    trustedContactController.dispose();
    super.dispose();
  }

  void next() {
    if (!valid()) return;
    if (step == totalSteps - 1) {
      prepare();
      return;
    }

    pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  bool valid() {
    if (step == 0 && nameController.text.trim().isEmpty) {
      return message('Please enter your name.');
    }
    if (step == 1 && gender.isEmpty) {
      return message('Please select your gender.');
    }
    if (step == 3 && goals.isEmpty) {
      return message('Please select at least one goal.');
    }
    if (step == 4 && causes.isEmpty) {
      return message('Please select at least one stress source.');
    }
    if (step == 5 && stress.isEmpty) {
      return message('Please choose how often you feel stressed.');
    }
    if (step == 6 && sleep.isEmpty) {
      return message('Please choose your sleep quality.');
    }
    if (step == 7 && supportLevel.isEmpty) {
      return message('Please choose your support preference.');
    }
    if (step == 8 && selfCareStyle.isEmpty) {
      return message('Please choose your self-care style.');
    }
    return true;
  }

  bool message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    return false;
  }

  void prepare() {
    setState(() => preparing = true);
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      widget.onComplete(
        WellnessProfile(
          name: nameController.text.trim(),
          gender: gender,
          age: selectedAge,
          goals: goals,
          causes: causes,
          stressFrequency: stress,
          supportLevel: supportLevel,
          preferredReminderTime: preferredReminderTime,
          selfCareStyle: selfCareStyle,
          trustedContactName: trustedContactController.text.trim(),
          eatingHabit: 'Sometimes',
          meditationExperience: selfCareStyle == 'Meditation and breathing'
              ? 'I have tried meditation before'
              : 'No, I have never tried meditation',
          sleepQuality: sleep,
          happinessLevel: 'Neutral',
        ),
      );
    });
  }

  void toggle(List<String> list, String value) {
    setState(() {
      list.contains(value) ? list.remove(value) : list.add(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (preparing) return const PreparingPlanScreen();

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              _QuestionnaireProgress(
                step: step,
                totalSteps: totalSteps,
                onBack: step == 0
                    ? null
                    : () => pageController.previousPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                      ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: PageView(
                  controller: pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) => setState(() => step = index),
                  children: [
                    _nameStep(),
                    _genderStep(),
                    _ageStep(),
                    _goalsStep(),
                    _causesStep(),
                    _stressStep(),
                    _sleepStep(),
                    _supportStep(),
                    _styleStep(),
                    _reminderStep(),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: next,
                  child: Text(step == totalSteps - 1 ? 'Finish' : 'Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nameStep() {
    return AppFadeSlide(
      child: QuestionBody(
        title: 'What should we call you?',
        subtitle: 'Your plan will use your name in reminders and reports.',
        child: TextField(
          controller: nameController,
          textAlign: TextAlign.center,
          decoration: const InputDecoration(hintText: 'Your name'),
        ),
      ),
    );
  }

  Widget _genderStep() {
    return AppFadeSlide(
      child: QuestionBody(
        title: 'What is your gender?',
        subtitle: 'This is only used to personalize your experience.',
        child: Column(
          children: [
            GenderButton(
              label: 'Male',
              icon: Icons.male,
              selected: gender == 'Male',
              onTap: () => setState(() => gender = 'Male'),
            ),
            const SizedBox(height: 12),
            GenderButton(
              label: 'Female',
              icon: Icons.female,
              selected: gender == 'Female',
              onTap: () => setState(() => gender = 'Female'),
            ),
            const SizedBox(height: 12),
            ChoiceButton(
              text: 'Prefer not to say',
              selected: gender == 'Prefer not to say',
              onTap: () => setState(() => gender = 'Prefer not to say'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ageStep() {
    return AppFadeSlide(
      child: QuestionBody(
        title: 'How old are you?',
        subtitle: 'Age helps keep recommendations age-appropriate.',
        child: Column(
          children: [
            AppAnimatedValue(
              value: '$selectedAge years',
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AppColors.leafGreen,
              ),
            ),
            Slider(
              value: selectedAge.toDouble(),
              min: 13,
              max: 60,
              divisions: 47,
              onChanged: (value) => setState(() => selectedAge = value.round()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _goalsStep() {
    return _choiceListStep(
      title: 'What are your main goals?',
      subtitle: 'Select all that apply.',
      options: const [
        'Manage Anxiety',
        'Reduce Stress',
        'Improve Mood',
        'Improve Sleep',
        'Boost Confidence',
      ],
      selected: goals,
      onTap: (value) => toggle(goals, value),
    );
  }

  Widget _causesStep() {
    return _choiceListStep(
      title: 'What usually causes stress?',
      subtitle: 'This helps the app suggest better exercises.',
      options: const [
        'Work/school',
        'Relationships',
        'Finances',
        'Health Concerns',
        'Life Changes',
        'Other',
      ],
      selected: causes,
      onTap: (value) => toggle(causes, value),
    );
  }

  Widget _stressStep() {
    return _singleChoiceStep(
      title: 'How often do you feel stressed?',
      subtitle: 'Choose the answer that feels closest.',
      options: const [
        'Almost Daily',
        'Frequently',
        'Occasionally',
        'Rarely',
        'Never',
      ],
      value: stress,
      onChanged: (value) => setState(() => stress = value),
    );
  }

  Widget _sleepStep() {
    return _singleChoiceStep(
      title: 'How has your sleep been?',
      subtitle: 'Sleep patterns can affect mood and focus.',
      options: const ['Very Poor', 'Poor', 'Average', 'Good', 'Excellent'],
      value: sleep,
      onChanged: (value) => setState(() => sleep = value),
    );
  }

  Widget _supportStep() {
    return _singleChoiceStep(
      title: 'What support feels right?',
      subtitle: 'The app will adjust check-ins around your preference.',
      options: const [
        'I want frequent support',
        'I can manage with occasional support',
        'I mostly want private tools',
      ],
      value: supportLevel,
      onChanged: (value) => setState(() => supportLevel = value),
    );
  }

  Widget _styleStep() {
    return _singleChoiceStep(
      title: 'What self-care style fits you?',
      subtitle: 'Your daily plan will prioritize this kind of activity.',
      options: const [
        'Short guided activities',
        'Writing and reflection',
        'Meditation and breathing',
        'Practical reminders',
      ],
      value: selfCareStyle,
      onChanged: (value) => setState(() => selfCareStyle = value),
    );
  }

  Widget _reminderStep() {
    return AppFadeSlide(
      child: QuestionBody(
        title: 'Set up gentle support',
        subtitle:
            'Choose a reminder time and optionally name a trusted person.',
        child: Column(
          children: [
            ...['7:00 AM', '12:00 PM', '6:00 PM', '8:00 PM'].map(
              (time) => ChoiceButton(
                text: time,
                selected: preferredReminderTime == time,
                onTap: () => setState(() => preferredReminderTime = time),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: trustedContactController,
              decoration: const InputDecoration(
                labelText: 'Trusted contact (optional)',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choiceListStep({
    required String title,
    required String subtitle,
    required List<String> options,
    required List<String> selected,
    required ValueChanged<String> onTap,
  }) {
    return AppFadeSlide(
      child: QuestionBody(
        title: title,
        subtitle: subtitle,
        child: Column(
          children: options
              .map(
                (option) => ChoiceButton(
                  text: option,
                  selected: selected.contains(option),
                  onTap: () => onTap(option),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _singleChoiceStep({
    required String title,
    required String subtitle,
    required List<String> options,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return AppFadeSlide(
      child: QuestionBody(
        title: title,
        subtitle: subtitle,
        child: Column(
          children: options
              .map(
                (option) => ChoiceButton(
                  text: option,
                  selected: value == option,
                  onTap: () => onChanged(option),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _QuestionnaireProgress extends StatelessWidget {
  final int step;
  final int totalSteps;
  final VoidCallback? onBack;

  const _QuestionnaireProgress({
    required this.step,
    required this.totalSteps,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
          color: AppColors.deepGreen,
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: (step + 1) / totalSteps,
            minHeight: 8,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${step + 1}/$totalSteps',
          style: const TextStyle(
            color: AppColors.mutedText,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
