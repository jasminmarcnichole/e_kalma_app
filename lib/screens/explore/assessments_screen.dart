import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/assessment_record.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class Assessment {
  final String id;
  final String title;
  final String category;
  final String duration;
  final String participants;
  final String description;
  final IconData icon;
  final Color color;
  final List<AssessmentQuestion> questions;

  const Assessment({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    required this.participants,
    required this.description,
    required this.icon,
    required this.color,
    required this.questions,
  });
}

class AssessmentQuestion {
  final String text;
  final bool reverseScore;

  const AssessmentQuestion({required this.text, this.reverseScore = false});
}

class AssessmentResult {
  final Assessment assessment;
  final String title;
  final String subtitle;
  final IconData icon;
  final int scorePercent;
  final List<String> recommendations;
  final List<ResultTrait> traits;

  const AssessmentResult({
    required this.assessment,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.scorePercent,
    required this.recommendations,
    required this.traits,
  });
}

class ResultTrait {
  final String leftLabel;
  final String rightLabel;
  final int leftValue;
  final int rightValue;
  final Color color;

  const ResultTrait({
    required this.leftLabel,
    required this.rightLabel,
    required this.leftValue,
    required this.rightValue,
    required this.color,
  });
}

const assessments = [
  Assessment(
    id: 'personality',
    title: 'Personality Assessment Test',
    category: 'Personality',
    duration: '12 mins',
    participants: '120 questions',
    description:
        'This test is designed to provide insight into your unique personality traits, preferences, and behaviors. It considers how you make decisions, connect with others, and respond to daily situations.',
    icon: Icons.diversity_3_outlined,
    color: Color(0xFFD78770),
    questions: [
      AssessmentQuestion(
        text:
            'I prefer spending time alone rather than in large social gatherings.',
      ),
      AssessmentQuestion(
        text: 'I enjoy trying new approaches even when the outcome is unclear.',
      ),
      AssessmentQuestion(
        text: 'I usually make choices by focusing on facts more than feelings.',
      ),
      AssessmentQuestion(
        text: 'I like having a clear plan before starting important tasks.',
      ),
      AssessmentQuestion(
        text: 'I stay calm when a plan suddenly changes.',
        reverseScore: true,
      ),
      AssessmentQuestion(
        text: 'I often notice small emotional changes in people around me.',
        reverseScore: true,
      ),
      AssessmentQuestion(
        text: 'I feel energized after meeting new people.',
        reverseScore: true,
      ),
    ],
  ),
  Assessment(
    id: 'emotional-intelligence',
    title: 'Emotional Intelligence Test',
    category: 'Mental Wellness',
    duration: '8 mins',
    participants: '40 questions',
    description:
        'Reflect on how you notice, understand, and respond to emotions in yourself and others.',
    icon: Icons.favorite_border,
    color: Color(0xFFCA8E9A),
    questions: [
      AssessmentQuestion(
        text: 'I can name what I am feeling most of the time.',
      ),
      AssessmentQuestion(
        text: 'I pause before reacting when emotions feel intense.',
      ),
      AssessmentQuestion(text: 'I can tell when someone needs support.'),
      AssessmentQuestion(text: 'I apologize when I realize I hurt someone.'),
      AssessmentQuestion(
        text: 'I ignore uncomfortable emotions until they disappear.',
        reverseScore: true,
      ),
      AssessmentQuestion(text: 'I know which habits help me calm down.'),
    ],
  ),
  Assessment(
    id: 'stress-resilience',
    title: 'Stress Resilience Test',
    category: 'Stress Management',
    duration: '7 mins',
    participants: '30 questions',
    description:
        'Explore how you recover from pressure, manage stress, and protect your energy.',
    icon: Icons.spa_outlined,
    color: Color(0xFF6FA8A0),
    questions: [
      AssessmentQuestion(text: 'I recover quickly after stressful days.'),
      AssessmentQuestion(text: 'I can ask for help when pressure is too much.'),
      AssessmentQuestion(text: 'I know when I need a break.'),
      AssessmentQuestion(
        text: 'One setback can affect my whole day.',
        reverseScore: true,
      ),
      AssessmentQuestion(
        text: 'I use healthy routines when I feel overwhelmed.',
      ),
      AssessmentQuestion(text: 'I can focus on what I can control.'),
    ],
  ),
  Assessment(
    id: 'career-aptitude',
    title: 'Career Aptitude Test',
    category: 'Popular',
    duration: '10 mins',
    participants: '60 questions',
    description:
        'Discover the working styles and strengths that may fit your future goals.',
    icon: Icons.work_outline,
    color: Color(0xFFD6A667),
    questions: [
      AssessmentQuestion(text: 'I enjoy solving practical problems.'),
      AssessmentQuestion(text: 'I like explaining ideas to other people.'),
      AssessmentQuestion(text: 'I prefer creative tasks over routine tasks.'),
      AssessmentQuestion(text: 'I enjoy organizing people or projects.'),
      AssessmentQuestion(text: 'I feel curious about how systems work.'),
      AssessmentQuestion(text: 'I value work that helps others directly.'),
    ],
  ),
  Assessment(
    id: 'growth-mindset',
    title: 'Growth Mindset Test',
    category: 'Mental Wellness',
    duration: '6 mins',
    participants: '20 questions',
    description:
        'Reflect on how you approach learning, effort, setbacks, and personal growth.',
    icon: Icons.trending_up,
    color: Color(0xFF8AA96B),
    questions: [
      AssessmentQuestion(text: 'I can improve skills through practice.'),
      AssessmentQuestion(text: 'Feedback helps me grow.'),
      AssessmentQuestion(
        text: 'When something is difficult, I want to give up quickly.',
        reverseScore: true,
      ),
      AssessmentQuestion(text: 'Mistakes can teach me something useful.'),
      AssessmentQuestion(text: 'I can learn from people who are ahead of me.'),
      AssessmentQuestion(text: 'Effort matters as much as talent.'),
    ],
  ),
  Assessment(
    id: 'anxiety-screening',
    title: 'Anxiety Screening Test',
    category: 'Mental Wellness',
    duration: '5 mins',
    participants: '12 questions',
    description:
        'A gentle check-in about anxious thoughts, body signals, and coping habits. This is not a diagnosis.',
    icon: Icons.health_and_safety_outlined,
    color: Color(0xFF7C8CA8),
    questions: [
      AssessmentQuestion(text: 'I find it hard to relax after a busy day.'),
      AssessmentQuestion(text: 'Worry makes it difficult to focus.'),
      AssessmentQuestion(text: 'My body feels tense when I am stressed.'),
      AssessmentQuestion(
        text: 'I can calm myself when anxious thoughts appear.',
        reverseScore: true,
      ),
      AssessmentQuestion(text: 'I avoid things because of worry.'),
      AssessmentQuestion(
        text: 'I know who I can talk to when anxiety feels heavy.',
        reverseScore: true,
      ),
    ],
  ),
];

const answerOptions = [
  'Strongly Disagree',
  'Disagree',
  'Somewhat Disagree',
  'Neutral',
  'Somewhat Agree',
  'Agree',
  'Strongly Agree',
];

class AssessmentsScreen extends StatefulWidget {
  const AssessmentsScreen({super.key});

  @override
  State<AssessmentsScreen> createState() => _AssessmentsScreenState();
}

class _AssessmentsScreenState extends State<AssessmentsScreen> {
  final searchController = TextEditingController();
  String selectedCategory = 'All';
  String searchText = '';
  List<AssessmentRecord> recentResults = [];

  @override
  void initState() {
    super.initState();
    loadRecentResults();
  }

  Future<void> loadRecentResults() async {
    final records = await LocalAppStorage.loadAssessmentRecords();
    if (!mounted) return;
    setState(() => recentResults = records.take(3).toList());
  }

  List<String> get categories {
    return {
      'All',
      'Popular',
      ...assessments.map((test) => test.category),
    }.toList();
  }

  List<Assessment> get filteredAssessments {
    return assessments.where((assessment) {
      final matchesCategory =
          selectedCategory == 'All' ||
          assessment.category == selectedCategory ||
          (selectedCategory == 'Popular' &&
              assessment.category == 'Personality');
      final query = searchText.toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          assessment.title.toLowerCase().contains(query) ||
          assessment.category.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tests = filteredAssessments;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: const Text(
          'Assessments',
          style: TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
        children: [
          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchText = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search assessments',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;

                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                  selectedColor: const Color(0xFF9CAF62),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF567262),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  side: BorderSide.none,
                  backgroundColor: Colors.white,
                  shape: const StadiumBorder(),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          if (recentResults.isNotEmpty) ...[
            RecentAssessmentResults(records: recentResults),
            const SizedBox(height: 18),
          ],
          ...tests.map(
            (assessment) => AssessmentListTile(
              assessment: assessment,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AssessmentIntroScreen(assessment: assessment),
                  ),
                );
                if (!mounted) return;
                loadRecentResults();
              },
            ),
          ),
          if (tests.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'No assessments found. Try another topic.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF567262),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AssessmentListTile extends StatelessWidget {
  final Assessment assessment;
  final VoidCallback onTap;

  const AssessmentListTile({
    super.key,
    required this.assessment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                AssessmentThumbnail(assessment: assessment, size: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assessment.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF123524),
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${assessment.duration} - ${assessment.participants}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF8A9A8A),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Color(0xFF567262)),
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'save', child: Text('Save test')),
                    PopupMenuItem(value: 'share', child: Text('Share')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RecentAssessmentResults extends StatelessWidget {
  final List<AssessmentRecord> records;

  const RecentAssessmentResults({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.history, color: AppColors.leafGreen),
                SizedBox(width: 8),
                Text(
                  'Recent results',
                  style: TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...records.map(
              (record) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.paleMint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.mint,
                      child: Text(
                        '${record.scorePercent}',
                        style: const TextStyle(
                          color: AppColors.pineGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.resultTitle,
                            style: const TextStyle(
                              color: AppColors.deepGreen,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            record.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AssessmentIntroScreen extends StatelessWidget {
  final Assessment assessment;

  const AssessmentIntroScreen({super.key, required this.assessment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        actions: [
          IconButton(
            onPressed: () => ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Assessment saved.'))),
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share option opened.')),
            ),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 26),
        children: [
          AssessmentThumbnail(assessment: assessment, height: 220),
          const SizedBox(height: 20),
          Text(
            assessment.title,
            style: const TextStyle(
              color: Color(0xFF123524),
              fontSize: 24,
              height: 1.18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${assessment.duration} - ${assessment.participants}',
            style: const TextStyle(
              color: Color(0xFF8A9A8A),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            assessment.description,
            style: const TextStyle(
              color: Color(0xFF567262),
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Throughout the assessment, you will answer a short series of statements. Choose the response that feels most honest today.',
            style: TextStyle(
              color: Color(0xFF567262),
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AssessmentQuestionScreen(assessment: assessment),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9CAF62),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'Start',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AssessmentQuestionScreen extends StatefulWidget {
  final Assessment assessment;

  const AssessmentQuestionScreen({super.key, required this.assessment});

  @override
  State<AssessmentQuestionScreen> createState() =>
      _AssessmentQuestionScreenState();
}

class _AssessmentQuestionScreenState extends State<AssessmentQuestionScreen> {
  int currentQuestion = 0;
  late final List<int?> answers = List<int?>.filled(
    widget.assessment.questions.length,
    null,
  );

  void selectAnswer(int value) {
    setState(() {
      answers[currentQuestion] = value;
    });
  }

  Future<void> goNext() async {
    if (answers[currentQuestion] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose an answer to continue.')),
      );
      return;
    }

    if (currentQuestion == widget.assessment.questions.length - 1) {
      final result = buildResult(widget.assessment, answers.cast<int>());
      await LocalAppStorage.saveAssessmentRecord(_recordFromResult(result));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AssessmentResultScreen(result: result),
        ),
      );
      return;
    }

    setState(() {
      currentQuestion++;
    });
  }

  void goPrevious() {
    if (currentQuestion == 0) {
      return;
    }

    setState(() {
      currentQuestion--;
    });
  }

  @override
  Widget build(BuildContext context) {
    final assessment = widget.assessment;
    final question = assessment.questions[currentQuestion];
    final progress = (currentQuestion + 1) / assessment.questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Color(0xFF123524)),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(99),
                      backgroundColor: const Color(0xFFE1E8D7),
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF9CAF62),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${currentQuestion + 1}/${assessment.questions.length}',
                    style: const TextStyle(
                      color: Color(0xFF123524),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                question.text,
                style: const TextStyle(
                  color: Color(0xFF123524),
                  fontSize: 23,
                  height: 1.25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: ListView.separated(
                  itemCount: answerOptions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final value = index + 1;
                    final selected = answers[currentQuestion] == value;
                    return AssessmentOptionTile(
                      label: answerOptions[index],
                      selected: selected,
                      onTap: () => selectAnswer(value),
                    );
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: currentQuestion == 0 ? null : goPrevious,
                      style: TextButton.styleFrom(
                        fixedSize: const Size.fromHeight(48),
                        foregroundColor: const Color(0xFF9CAF62),
                        backgroundColor: const Color(0xFFF1F5EA),
                        disabledForegroundColor: const Color(0xFFB9C6A9),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Previous',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: goNext,
                      style: ElevatedButton.styleFrom(
                        fixedSize: const Size.fromHeight(48),
                        backgroundColor: const Color(0xFF9CAF62),
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        currentQuestion == assessment.questions.length - 1
                            ? 'Finish'
                            : 'Next',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AssessmentOptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AssessmentOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFEAF4E4) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? const Color(0xFF9CAF62)
                        : const Color(0xFFB8C4B0),
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF9CAF62),
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF123524),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AssessmentResultScreen extends StatelessWidget {
  final AssessmentResult result;

  const AssessmentResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: const Text(
          'Your Results',
          style: TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
        children: [
          ResultSummary(result: result, showTitle: true),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => saveResult(context),
                  style: TextButton.styleFrom(
                    fixedSize: const Size.fromHeight(48),
                    foregroundColor: const Color(0xFF9CAF62),
                    backgroundColor: const Color(0xFFF1F5EA),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ShareAssessmentResultScreen(result: result),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    fixedSize: const Size.fromHeight(48),
                    backgroundColor: const Color(0xFF9CAF62),
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Share Results',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> saveResult(BuildContext context) async {
    await LocalAppStorage.saveAssessmentRecord(_recordFromResult(result));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Results saved.')));
  }
}

class ShareAssessmentResultScreen extends StatelessWidget {
  final AssessmentResult result;

  const ShareAssessmentResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: const Text(
          'Share Results',
          style: TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
        children: [
          ResultSummary(result: result),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => copyResult(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9CAF62),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'Share',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> copyResult(BuildContext context) async {
    final text = [
      result.assessment.title,
      'Result: ${result.title}',
      'Score: ${result.scorePercent}%',
      'Focus: ${result.recommendations.join(' ')}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Results copied.')));
  }
}

class ResultSummary extends StatelessWidget {
  final AssessmentResult result;
  final bool showTitle;

  const ResultSummary({
    super.key,
    required this.result,
    this.showTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          if (showTitle) ...[
            const Text(
              'Your Results',
              style: TextStyle(
                color: Color(0xFF123524),
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
          ],
          CircleAvatar(
            radius: 42,
            backgroundColor: result.assessment.color.withValues(alpha: 0.18),
            child: Icon(result.icon, size: 48, color: result.assessment.color),
          ),
          const SizedBox(height: 16),
          Text(
            result.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF123524),
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            result.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8A9A8A),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4E4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  '${result.scorePercent}%',
                  style: const TextStyle(
                    color: Color(0xFF123524),
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'wellness score for this check-in',
                  style: TextStyle(
                    color: Color(0xFF567262),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          ...result.traits.map(
            (trait) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ResultTraitBar(trait: trait),
            ),
          ),
          if (result.recommendations.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Recommended next steps',
                style: TextStyle(
                  color: Color(0xFF123524),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ...result.recommendations.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: Color(0xFF9CAF62),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: Color(0xFF567262),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ResultTraitBar extends StatelessWidget {
  final ResultTrait trait;

  const ResultTraitBar({super.key, required this.trait});

  @override
  Widget build(BuildContext context) {
    final value = trait.rightValue / 100;

    return Column(
      children: [
        Row(
          children: [
            Text(
              '${trait.leftValue}%',
              style: const TextStyle(
                color: Color(0xFF123524),
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              '${trait.rightValue}%',
              style: TextStyle(color: trait.color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: const Color(0xFFE7ECE2),
            valueColor: AlwaysStoppedAnimation(trait.color),
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Text(
              trait.leftLabel,
              style: const TextStyle(
                color: Color(0xFF8A9A8A),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              trait.rightLabel,
              style: TextStyle(
                color: trait.color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AssessmentThumbnail extends StatelessWidget {
  final Assessment assessment;
  final double? size;
  final double? height;

  const AssessmentThumbnail({
    super.key,
    required this.assessment,
    this.size,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size ?? height,
      decoration: BoxDecoration(
        color: assessment.color,
        borderRadius: BorderRadius.circular(size == null ? 18 : 12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -30,
            right: -28,
            child: CircleAvatar(
              radius: size == null ? 90 : 38,
              backgroundColor: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            left: -26,
            bottom: -24,
            child: CircleAvatar(
              radius: size == null ? 72 : 30,
              backgroundColor: Colors.black.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            top: size == null ? 26 : 13,
            left: size == null ? 32 : 12,
            child: Icon(
              Icons.auto_awesome,
              color: Colors.white.withValues(alpha: 0.65),
              size: size == null ? 32 : 16,
            ),
          ),
          Center(
            child: Icon(
              assessment.icon,
              color: Colors.white,
              size: size == null ? 82 : 34,
            ),
          ),
        ],
      ),
    );
  }
}

AssessmentResult buildResult(Assessment assessment, List<int> answers) {
  final scoredAnswers = <int>[];

  for (var index = 0; index < answers.length; index++) {
    final question = assessment.questions[index];
    final answer = answers[index];
    scoredAnswers.add(question.reverseScore ? 8 - answer : answer);
  }

  final average =
      scoredAnswers.reduce((value, element) => value + element) /
      scoredAnswers.length;
  final stability = _percentageFor(scoredAnswers, 0);
  final insight = _percentageFor(scoredAnswers, 1);
  final drive = _percentageFor(scoredAnswers, 2);
  final connection = _percentageFor(scoredAnswers, 3);
  final balance = _percentageFor(scoredAnswers, 4);

  return AssessmentResult(
    assessment: assessment,
    title: _resultTitleFor(assessment, average),
    subtitle: _resultSubtitleFor(assessment, average),
    icon: _resultIconFor(assessment, average),
    scorePercent: _scorePercentFor(average),
    recommendations: _recommendationsFor(assessment, average),
    traits: [
      ResultTrait(
        leftLabel: 'Reserved',
        rightLabel: 'Expressive',
        leftValue: 100 - connection,
        rightValue: connection,
        color: const Color(0xFF2F9DE6),
      ),
      ResultTrait(
        leftLabel: 'Practical',
        rightLabel: 'Insightful',
        leftValue: 100 - insight,
        rightValue: insight,
        color: const Color(0xFFF0A11A),
      ),
      ResultTrait(
        leftLabel: 'Steady',
        rightLabel: 'Driven',
        leftValue: 100 - drive,
        rightValue: drive,
        color: const Color(0xFF43A75E),
      ),
      ResultTrait(
        leftLabel: 'Flexible',
        rightLabel: 'Structured',
        leftValue: 100 - stability,
        rightValue: stability,
        color: const Color(0xFF9D4FB4),
      ),
      ResultTrait(
        leftLabel: 'Sensitive',
        rightLabel: 'Balanced',
        leftValue: 100 - balance,
        rightValue: balance,
        color: const Color(0xFFE64D45),
      ),
    ],
  );
}

AssessmentRecord _recordFromResult(AssessmentResult result) {
  return AssessmentRecord(
    assessmentId: result.assessment.id,
    title: result.assessment.title,
    category: result.assessment.category,
    resultTitle: result.title,
    scorePercent: result.scorePercent,
    recommendations: result.recommendations,
    takenAt: DateTime.now(),
  );
}

int _scorePercentFor(double average) {
  return math.max(0, math.min(100, ((average - 1) / 6 * 100).round()));
}

int _percentageFor(List<int> answers, int seed) {
  var total = 0;
  var count = 0;

  for (var index = seed; index < answers.length; index += 2) {
    total += answers[index];
    count++;
  }

  final average = count == 0 ? 4.0 : total / count;
  final percent = ((average - 1) / 6 * 100).round();
  return math.max(24, math.min(86, percent));
}

String _resultTitleFor(Assessment assessment, double average) {
  if (assessment.id == 'career-aptitude') {
    return average >= 4.8 ? 'Pathfinder' : 'Explorer';
  }
  if (assessment.id == 'stress-resilience') {
    return average >= 4.8 ? 'Steady Navigator' : 'Resilient Builder';
  }
  if (assessment.id == 'growth-mindset') {
    return average >= 4.8 ? 'Growth Seeker' : 'Learning Builder';
  }
  if (assessment.id == 'anxiety-screening') {
    return average >= 4.8 ? 'Calm Builder' : 'Support Seeker';
  }
  if (assessment.id == 'emotional-intelligence') {
    return average >= 4.8 ? 'Empathic Guide' : 'Reflective Observer';
  }

  return average >= 4.8 ? 'Adventurer' : 'Thoughtful Explorer';
}

String _resultSubtitleFor(Assessment assessment, double average) {
  if (assessment.id == 'anxiety-screening') {
    return average >= 4.8
        ? 'Grounded - Self-Aware Coping'
        : 'Sensitive - Needs Gentle Support';
  }

  if (average >= 4.8) {
    return 'Expressive - Confident Individualism';
  }

  return 'Reflective - Growing Self-Awareness';
}

IconData _resultIconFor(Assessment assessment, double average) {
  if (assessment.id == 'career-aptitude') {
    return Icons.explore_outlined;
  }
  if (assessment.id == 'stress-resilience') {
    return Icons.spa_outlined;
  }
  if (assessment.id == 'growth-mindset') {
    return Icons.trending_up;
  }
  if (assessment.id == 'anxiety-screening') {
    return Icons.health_and_safety_outlined;
  }
  if (assessment.id == 'emotional-intelligence') {
    return Icons.favorite_border;
  }
  return average >= 4.8
      ? Icons.emoji_people_outlined
      : Icons.psychology_outlined;
}

List<String> _recommendationsFor(Assessment assessment, double average) {
  if (assessment.id == 'anxiety-screening') {
    return average >= 4.8
        ? [
            'Keep using grounding or breathing when worry appears.',
            'Track anxiety tags so you can see what helps most.',
          ]
        : [
            'Try the Safety Support screen if anxiety feels heavy.',
            'Use a short breathing exercise before difficult tasks.',
            'Consider talking with a counselor or trusted adult.',
          ];
  }

  if (assessment.id == 'stress-resilience') {
    return average >= 4.8
        ? [
            'Repeat the routines that helped you recover this week.',
            'Use reminders to protect breaks before stress builds up.',
          ]
        : [
            'Schedule one self-care break on high-pressure days.',
            'Write a quick journal entry after stressful events.',
          ];
  }

  if (assessment.id == 'growth-mindset') {
    return [
      'Choose one small skill to practice for the next 7 days.',
      'Use mistakes as journal prompts instead of stopping points.',
    ];
  }

  if (assessment.id == 'career-aptitude') {
    return [
      'Save work styles that match your strengths.',
      'Ask a counselor about school paths connected to your interests.',
    ];
  }

  if (assessment.id == 'emotional-intelligence') {
    return [
      'Name your mood before responding during tense moments.',
      'Use reflection prompts to understand recurring emotions.',
    ];
  }

  return [
    'Compare this result with mood trends over the next week.',
    'Try one recommended self-care activity and rate whether it helped.',
  ];
}
