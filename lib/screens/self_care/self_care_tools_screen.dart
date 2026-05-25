import 'package:flutter/material.dart';

import '../../models/favorite_item.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/favorite_toggle_button.dart';
import '../../widgets/self_care_tool_card.dart';
import 'activity_templates.dart';

class SelfCareToolsScreen extends StatelessWidget {
  const SelfCareToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = [
      const _SelfCareTool(
        title: 'Deep Breathing',
        description: 'Animated inhale, hold, and exhale rounds.',
        icon: Icons.air,
        keyName: 'breathing',
      ),
      const _SelfCareTool(
        title: 'Gratitude Moment',
        description: 'Write three gentle reflections.',
        icon: Icons.favorite_border,
        keyName: 'gratitude',
      ),
      const _SelfCareTool(
        title: 'Stretch Break',
        description: 'Guided body reset.',
        icon: Icons.accessibility_new,
        keyName: 'stretch',
      ),
      const _SelfCareTool(
        title: 'Grounding Exercise',
        description: '5-4-3-2-1 calming activity.',
        icon: Icons.center_focus_strong_outlined,
        keyName: 'grounding',
      ),
      const _SelfCareTool(
        title: 'Hydration Pause',
        description: 'Mindful water break.',
        icon: Icons.water_drop_outlined,
        keyName: 'water',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Self-Care Tools')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const AppFadeSlide(
            child: Text(
              'Choose a self-care activity that can help you pause, breathe, and reset.',
              style: TextStyle(color: AppColors.mutedText, height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(tools.length, (index) {
            final tool = tools[index];
            return AppFadeSlide(
              delay: Duration(milliseconds: 55 * index),
              child: SelfCareToolCard(
                title: tool.title,
                description: tool.description,
                icon: tool.icon,
                onTap: () => open(context, tool.keyName),
                trailing: FavoriteToggleButton(
                  item: FavoriteItem(
                    id: tool.keyName,
                    title: tool.title,
                    type: 'Self-care',
                    subtitle: tool.description,
                    createdAt: DateTime.now(),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void open(BuildContext context, String key) {
    final Widget screen = switch (key) {
      'breathing' => const BreathingExerciseScreen(),
      'stretch' => const TimedSelfCareScreen(
        title: 'Stretch Break',
        icon: Icons.accessibility_new,
        steps: ['Neck relax', 'Shoulder rolls', 'Hand stretch', 'Back reset'],
        secondsPerStep: 20,
      ),
      'water' => const TimedSelfCareScreen(
        title: 'Hydration Pause',
        icon: Icons.water_drop_outlined,
        steps: [
          'Hold your water',
          'Take a slow sip',
          'Pause and breathe',
          'One more kind sip',
        ],
        secondsPerStep: 15,
      ),
      'grounding' => const GuidedWritingScreen(
        title: 'Grounding Exercise',
        icon: Icons.center_focus_strong_outlined,
        prompts: [
          '5 things you can see',
          '4 things you can feel',
          '3 things you can hear',
          '2 things you can smell',
          '1 kind thought',
        ],
      ),
      _ => const GuidedWritingScreen(
        title: 'Gratitude Moment',
        icon: Icons.local_florist_outlined,
        prompts: [
          'One small thing you are thankful for',
          'Who or what made your day lighter?',
          'One kind thing you can do for yourself',
        ],
      ),
    };

    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _SelfCareTool {
  final String title;
  final String description;
  final IconData icon;
  final String keyName;

  const _SelfCareTool({
    required this.title,
    required this.description,
    required this.icon,
    required this.keyName,
  });
}
