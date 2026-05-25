import 'package:flutter/material.dart';

import '../../services/local_app_storage.dart';
import '../../widgets/mood_face_button.dart';

class TimedSelfCareScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<String> steps;
  final int secondsPerStep;

  const TimedSelfCareScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.steps,
    required this.secondsPerStep,
  });

  @override
  State<TimedSelfCareScreen> createState() => _TimedSelfCareScreenState();
}

class _TimedSelfCareScreenState extends State<TimedSelfCareScreen> {
  int step = 0;
  int left = 0;
  bool paused = false;
  bool finishing = false;

  @override
  void initState() {
    super.initState();
    left = widget.secondsPerStep;
    timer();
  }

  Future<void> timer() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) {
        return;
      }

      if (paused || finishing) {
        continue;
      }

      setState(() => left--);

      if (left <= 0) {
        if (step == widget.steps.length - 1) {
          await finish();
          return;
        }

        setState(() {
          step++;
          left = widget.secondsPerStep;
        });
      }
    }
  }

  Future<void> finish() async {
    if (finishing) {
      return;
    }

    setState(() {
      finishing = true;
    });

    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FinishedSelfCareScreen(
          title: widget.title,
          icon: widget.icon,
          subtitle: '${widget.steps.length} mindful steps completed',
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    if (completed == true) {
      Navigator.pop(context, true);
      return;
    }

    setState(() {
      finishing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111B18),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (step + 1) / widget.steps.length,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF9CAF62),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${step + 1}/${widget.steps.length}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
              const Spacer(),
              CircleAvatar(
                radius: 80,
                backgroundColor: const Color(0xFF9CAF62),
                child: Icon(widget.icon, color: Colors.white, size: 70),
              ),
              const SizedBox(height: 34),
              Text(
                widget.steps[step],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$left sec',
                style: const TextStyle(
                  color: Color(0xFF9CAF62),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => paused = !paused),
                      icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                      label: Text(paused ? 'Resume' : 'Pause'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (step == widget.steps.length - 1) {
                          finish();
                          return;
                        }

                        setState(() {
                          step++;
                          left = widget.secondsPerStep;
                        });
                      },
                      child: Text(
                        step == widget.steps.length - 1 ? 'Finish' : 'Next',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class BreathingExerciseScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final int rounds;

  const BreathingExerciseScreen({
    super.key,
    this.title = 'Deep Breathing',
    this.icon = Icons.air,
    this.rounds = 4,
  });

  @override
  State<BreathingExerciseScreen> createState() =>
      _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen> {
  static const phases = [
    _BreathingPhase(
      label: 'Inhale',
      cue: 'Breathe in slowly through your nose.',
      seconds: 4,
      scale: 1.18,
    ),
    _BreathingPhase(
      label: 'Hold',
      cue: 'Hold gently. Keep your shoulders soft.',
      seconds: 4,
      scale: 1.18,
    ),
    _BreathingPhase(
      label: 'Exhale',
      cue: 'Exhale slowly and let your body settle.',
      seconds: 6,
      scale: 0.72,
    ),
  ];

  int phaseIndex = 0;
  int round = 0;
  int left = phases.first.seconds;
  bool paused = false;
  bool finishing = false;

  _BreathingPhase get phase => phases[phaseIndex];

  @override
  void initState() {
    super.initState();
    timer();
  }

  Future<void> timer() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      if (paused || finishing) continue;

      setState(() => left--);

      if (left <= 0) {
        await nextPhase();
      }
    }
  }

  Future<void> nextPhase() async {
    if (phaseIndex == phases.length - 1) {
      if (round == widget.rounds - 1) {
        await finish();
        return;
      }

      setState(() {
        round++;
        phaseIndex = 0;
        left = phases.first.seconds;
      });
      return;
    }

    setState(() {
      phaseIndex++;
      left = phases[phaseIndex].seconds;
    });
  }

  Future<void> finish() async {
    if (finishing) return;
    setState(() => finishing = true);

    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FinishedSelfCareScreen(
          title: widget.title,
          icon: widget.icon,
          subtitle: '${widget.rounds} breathing rounds completed',
        ),
      ),
    );

    if (!mounted) return;
    if (completed == true) {
      Navigator.pop(context, true);
      return;
    }

    setState(() => finishing = false);
  }

  @override
  Widget build(BuildContext context) {
    final progress =
        ((round * phases.length) + phaseIndex + 1) /
        (widget.rounds * phases.length);

    return Scaffold(
      backgroundColor: const Color(0xFF111B18),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF9CAF62),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${round + 1}/${widget.rounds}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
              const Spacer(),
              TweenAnimationBuilder<double>(
                key: ValueKey<String>('${phase.label}-$round'),
                tween: Tween<double>(begin: 0.76, end: phase.scale),
                duration: Duration(seconds: phase.seconds),
                curve: Curves.easeInOutCubic,
                builder: (context, scale, child) {
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  height: 190,
                  width: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF9CAF62).withValues(alpha: 0.24),
                    border: Border.all(
                      color: const Color(0xFFB9D879),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9CAF62).withValues(alpha: 0.26),
                        blurRadius: 48,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      height: 112,
                      width: 112,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF9CAF62),
                      ),
                      child: Icon(widget.icon, color: Colors.white, size: 54),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 42),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: Text(
                  phase.label,
                  key: ValueKey<String>(phase.label),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                phase.cue,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, height: 1.45),
              ),
              const SizedBox(height: 16),
              Text(
                '$left sec',
                style: const TextStyle(
                  color: Color(0xFFB9D879),
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => paused = !paused),
                      icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                      label: Text(paused ? 'Resume' : 'Pause'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: finish,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Finish'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreathingPhase {
  final String label;
  final String cue;
  final int seconds;
  final double scale;

  const _BreathingPhase({
    required this.label,
    required this.cue,
    required this.seconds,
    required this.scale,
  });
}

class GuidedWritingScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<String> prompts;

  const GuidedWritingScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.prompts,
  });

  @override
  State<GuidedWritingScreen> createState() => _GuidedWritingScreenState();
}

class _GuidedWritingScreenState extends State<GuidedWritingScreen> {
  int step = 0;
  bool finishing = false;
  late final List<TextEditingController> controllers = List.generate(
    widget.prompts.length,
    (_) => TextEditingController(),
  );

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> finish() async {
    if (finishing) {
      return;
    }

    setState(() {
      finishing = true;
    });

    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FinishedSelfCareScreen(
          title: widget.title,
          icon: widget.icon,
          subtitle: '${widget.prompts.length} reflections completed',
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    if (completed == true) {
      Navigator.pop(context, true);
      return;
    }

    setState(() {
      finishing = false;
    });
  }

  void next() {
    if (controllers[step].text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write a short answer before continuing.'),
        ),
      );
      return;
    }

    if (step == widget.prompts.length - 1) {
      finish();
      return;
    }

    setState(() => step++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111B18),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (step + 1) / widget.prompts.length,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF9CAF62),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${step + 1}/${widget.prompts.length}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
              const Spacer(),
              CircleAvatar(
                radius: 70,
                backgroundColor: const Color(0xFF9CAF62),
                child: Icon(widget.icon, color: Colors.white, size: 60),
              ),
              const SizedBox(height: 34),
              Text(
                widget.prompts[step],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 22),
              TextField(
                controller: controllers[step],
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Write your reflection here...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: next,
                  child: Text(
                    step == widget.prompts.length - 1 ? 'Finish' : 'Continue',
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class FinishedSelfCareScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const FinishedSelfCareScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.subtitle,
  });

  Future<void> recordAndClose(
    BuildContext context, {
    required bool helpful,
  }) async {
    await LocalAppStorage.recordSelfCareCompletion(title, helpful: helpful);
    if (!context.mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final moods = [
      ['\u2639', const Color(0xFFE95A4A)],
      ['\u{1F641}', const Color(0xFFF5A623)],
      ['\u{1F610}', const Color(0xFF5F6C7B)],
      ['\u{1F642}', const Color(0xFF9AC35D)],
      ['\u{1F604}', const Color(0xFF55B85A)],
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Text(
                "You've just finished",
                style: TextStyle(
                  color: Color(0xFF123524),
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              CircleAvatar(
                radius: 70,
                backgroundColor: const Color(0xFFEAF4E4),
                child: Icon(icon, size: 80, color: const Color(0xFF9CAF62)),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF123524),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF567262),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Text(
                'How do you feel?',
                style: TextStyle(
                  color: Color(0xFF123524),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: moods
                    .map(
                      (mood) => MoodFaceButton(
                        emoji: mood[0] as String,
                        color: mood[1] as Color,
                        isSelected: false,
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Feeling recorded.')),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => recordAndClose(context, helpful: false),
                      icon: const Icon(Icons.do_not_disturb_on_outlined),
                      label: const Text('Not helpful'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => recordAndClose(context, helpful: true),
                      icon: const Icon(Icons.thumb_up_alt_outlined),
                      label: const Text('Helpful'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => recordAndClose(context, helpful: true),
                  child: const Text("I'm Done Now"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
