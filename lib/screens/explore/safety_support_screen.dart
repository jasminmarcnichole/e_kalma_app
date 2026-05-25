import 'package:flutter/material.dart';

import '../../models/safety_plan.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../chat/counselor_directory_screen.dart';
import '../chat/lau_chat_screen.dart';
import 'crisis_contacts_screen.dart';

class SafetySupportScreen extends StatefulWidget {
  const SafetySupportScreen({super.key});

  @override
  State<SafetySupportScreen> createState() => _SafetySupportScreenState();
}

class _SafetySupportScreenState extends State<SafetySupportScreen> {
  final warningSignsController = TextEditingController();
  final copingStepsController = TextEditingController();
  final trustedPeopleController = TextEditingController();
  final safePlacesController = TextEditingController();
  final emergencyNumbersController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadPlan();
  }

  @override
  void dispose() {
    warningSignsController.dispose();
    copingStepsController.dispose();
    trustedPeopleController.dispose();
    safePlacesController.dispose();
    emergencyNumbersController.dispose();
    super.dispose();
  }

  Future<void> loadPlan() async {
    final plan = await LocalAppStorage.loadSafetyPlan();
    if (!mounted) return;
    warningSignsController.text = plan.warningSigns;
    copingStepsController.text = plan.copingSteps;
    trustedPeopleController.text = plan.trustedPeople;
    safePlacesController.text = plan.safePlaces;
    emergencyNumbersController.text = plan.emergencyNumbers;
  }

  Future<void> savePlan() async {
    await LocalAppStorage.saveSafetyPlan(
      SafetyPlan(
        warningSigns: warningSignsController.text.trim(),
        copingSteps: copingStepsController.text.trim(),
        trustedPeople: trustedPeopleController.text.trim(),
        safePlaces: safePlacesController.text.trim(),
        emergencyNumbers: emergencyNumbersController.text.trim(),
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Safety plan saved on this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Safety Support')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFFFD4BD)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.health_and_safety_outlined,
                    color: Color(0xFFE0643A),
                    size: 38,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'If you might hurt yourself or someone else, seek immediate help now.',
                    style: TextStyle(
                      color: AppColors.deepGreen,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Contact local emergency services, go to the nearest safe adult, or ask someone you trust to stay with you.',
                    style: TextStyle(color: AppColors.mutedText, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          AppFadeSlide(
            delay: const Duration(milliseconds: 70),
            child: _SafetyActionCard(
              icon: Icons.support_agent_outlined,
              title: 'Talk with a counselor',
              description: 'Open the counselor directory and request support.',
              buttonLabel: 'Open Counselors',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CounselorDirectoryScreen(),
                ),
              ),
            ),
          ),
          AppFadeSlide(
            delay: const Duration(milliseconds: 120),
            child: _SafetyActionCard(
              icon: Icons.smart_toy_outlined,
              title: 'Talk with Lau',
              description: 'Use the chat space to name what is happening.',
              buttonLabel: 'Open Chat',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LauChatScreen()),
              ),
            ),
          ),
          AppFadeSlide(
            delay: const Duration(milliseconds: 150),
            child: _SafetyActionCard(
              icon: Icons.contact_emergency_outlined,
              title: 'Open crisis contacts',
              description:
                  'Call or copy trusted contacts saved on this device.',
              buttonLabel: 'Manage Contacts',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CrisisContactsScreen()),
              ),
            ),
          ),
          const AppFadeSlide(
            delay: Duration(milliseconds: 200),
            child: _GroundingCard(),
          ),
          AppFadeSlide(
            delay: const Duration(milliseconds: 250),
            child: _SafetyPlanCard(
              warningSignsController: warningSignsController,
              copingStepsController: copingStepsController,
              trustedPeopleController: trustedPeopleController,
              safePlacesController: safePlacesController,
              emergencyNumbersController: emergencyNumbersController,
              onSave: savePlan,
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _SafetyActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onPressed,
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
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.mint,
            child: Icon(icon, color: AppColors.pineGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    onPressed: onPressed,
                    child: Text(buttonLabel),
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

class _GroundingCard extends StatelessWidget {
  const _GroundingCard();

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Name 5 things you can see.',
      'Touch 4 things near you.',
      'Listen for 3 sounds.',
      'Notice 2 things you can smell.',
      'Say 1 kind sentence to yourself.',
    ];

    return Container(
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
          const Text(
            'Two-minute grounding',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ...steps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.leafGreen,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step,
                      style: const TextStyle(color: AppColors.mutedText),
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

class _SafetyPlanCard extends StatelessWidget {
  final TextEditingController warningSignsController;
  final TextEditingController copingStepsController;
  final TextEditingController trustedPeopleController;
  final TextEditingController safePlacesController;
  final TextEditingController emergencyNumbersController;
  final VoidCallback onSave;

  const _SafetyPlanCard({
    required this.warningSignsController,
    required this.copingStepsController,
    required this.trustedPeopleController,
    required this.safePlacesController,
    required this.emergencyNumbersController,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My safety plan',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keep short notes that can guide you when emotions feel intense.',
            style: TextStyle(color: AppColors.mutedText, height: 1.4),
          ),
          const SizedBox(height: 14),
          _SafetyTextField(
            controller: warningSignsController,
            label: 'Warning signs',
            hint: 'Thoughts, feelings, or situations to notice',
          ),
          _SafetyTextField(
            controller: copingStepsController,
            label: 'Coping steps',
            hint: 'Breathing, grounding, music, walk, journaling',
          ),
          _SafetyTextField(
            controller: trustedPeopleController,
            label: 'Trusted people',
            hint: 'Names of people you can message or approach',
          ),
          _SafetyTextField(
            controller: safePlacesController,
            label: 'Safe places',
            hint: 'Places where you can be around support',
          ),
          _SafetyTextField(
            controller: emergencyNumbersController,
            label: 'Emergency numbers',
            hint: 'Local emergency, family, school office, counselor',
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Safety Plan'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;

  const _SafetyTextField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: 2,
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}
