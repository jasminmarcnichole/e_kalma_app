import 'package:flutter/material.dart';

import '../../models/journal_entry.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/app_header.dart';

class JournalScreen extends StatefulWidget {
  final VoidCallback onJournalSaved;
  final bool closeOnSave;
  final String? currentMood;

  const JournalScreen({
    super.key,
    required this.onJournalSaved,
    this.closeOnSave = false,
    this.currentMood,
  });

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final controller = TextEditingController();
  final searchController = TextEditingController();
  final entries = <JournalEntry>[];
  final selectedTags = <String>{};

  String selectedPromptId = promptLibrary.first.id;
  String selectedPromptCategory = 'All';
  String searchText = '';

  static const promptLibrary = [
    _JournalPrompt(
      id: 'daily-feeling',
      category: 'Daily Check-in',
      prompt: 'What happened today, and how did it make you feel?',
      icon: Icons.today_outlined,
      color: AppColors.leafGreen,
    ),
    _JournalPrompt(
      id: 'daily-tomorrow',
      category: 'Daily Check-in',
      prompt: 'Name one small action that could make tomorrow easier.',
      icon: Icons.light_mode_outlined,
      color: AppColors.leafGreen,
    ),
    _JournalPrompt(
      id: 'stress-body',
      category: 'Stress',
      prompt: 'Where do you feel stress in your body right now?',
      icon: Icons.spa_outlined,
      color: Color(0xFF6FA8A0),
    ),
    _JournalPrompt(
      id: 'stress-control',
      category: 'Stress',
      prompt: 'What is one thing you can control in this situation?',
      icon: Icons.tune_outlined,
      color: Color(0xFF6FA8A0),
    ),
    _JournalPrompt(
      id: 'gratitude-three',
      category: 'Gratitude',
      prompt: 'Write three small things that made today lighter.',
      icon: Icons.local_florist_outlined,
      color: Color(0xFFD6A667),
    ),
    _JournalPrompt(
      id: 'gratitude-person',
      category: 'Gratitude',
      prompt: 'Who helped you recently, even in a small way?',
      icon: Icons.favorite_border,
      color: Color(0xFFD6A667),
    ),
    _JournalPrompt(
      id: 'sleep-evening',
      category: 'Sleep',
      prompt: 'What would help your mind feel safer before sleeping?',
      icon: Icons.bedtime_outlined,
      color: Color(0xFF6E8CB8),
    ),
    _JournalPrompt(
      id: 'sleep-energy',
      category: 'Sleep',
      prompt: 'How did your rest affect your energy today?',
      icon: Icons.nightlight_round,
      color: Color(0xFF6E8CB8),
    ),
    _JournalPrompt(
      id: 'confidence-proof',
      category: 'Confidence',
      prompt: 'What is one thing you handled better than before?',
      icon: Icons.trending_up,
      color: Color(0xFF7FA65B),
    ),
    _JournalPrompt(
      id: 'confidence-friend',
      category: 'Confidence',
      prompt: 'What would you tell a friend who had the same worry?',
      icon: Icons.psychology_outlined,
      color: Color(0xFF7FA65B),
    ),
    _JournalPrompt(
      id: 'relationships-boundary',
      category: 'Relationships',
      prompt: 'What boundary or support do you need from someone?',
      icon: Icons.groups_outlined,
      color: Color(0xFF8A6A4A),
    ),
    _JournalPrompt(
      id: 'school-pressure',
      category: 'School',
      prompt: 'What school task feels heavy, and what is the next small step?',
      icon: Icons.school_outlined,
      color: Color(0xFF2F5D74),
    ),
    _JournalPrompt(
      id: 'anxiety-thought',
      category: 'Anxiety',
      prompt: 'What thought keeps repeating, and what evidence supports calm?',
      icon: Icons.bubble_chart_outlined,
      color: Color(0xFFE0643A),
    ),
  ];

  static const promptCategories = [
    'All',
    'Daily Check-in',
    'Stress',
    'Gratitude',
    'Sleep',
    'Confidence',
    'Relationships',
    'School',
    'Anxiety',
  ];

  static const tags = [
    'Mood',
    'School',
    'Stress',
    'Sleep',
    'Gratitude',
    'Relationships',
    'Self-care',
    'Confidence',
    'Anxiety',
    'Energy',
  ];

  List<_JournalPrompt> get visiblePrompts {
    if (selectedPromptCategory == 'All') return promptLibrary;
    return promptLibrary
        .where((prompt) => prompt.category == selectedPromptCategory)
        .toList();
  }

  _JournalPrompt get currentPrompt {
    return promptLibrary.firstWhere(
      (prompt) => prompt.id == selectedPromptId,
      orElse: () => promptLibrary.first,
    );
  }

  @override
  void initState() {
    super.initState();
    loadEntries();
  }

  Future<void> loadEntries() async {
    final savedEntries = await LocalAppStorage.loadJournalEntries();
    if (!mounted) return;
    setState(() {
      entries
        ..clear()
        ..addAll(savedEntries);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    searchController.dispose();
    super.dispose();
  }

  void save() {
    final entryText = controller.text.trim();
    if (entryText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write something before saving.')),
      );
      return;
    }

    setState(() {
      entries.insert(
        0,
        JournalEntry(
          prompt: currentPrompt.prompt,
          text: entryText,
          tags: {...selectedTags, currentPrompt.category}.toList(),
          mood: widget.currentMood,
          moodScore: _scoreForMood(widget.currentMood),
          createdAt: DateTime.now(),
        ),
      );
      controller.clear();
      selectedTags.clear();
    });

    LocalAppStorage.saveJournalEntries(entries);
    widget.onJournalSaved();

    if (widget.closeOnSave) {
      Navigator.pop(context, true);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Journal saved. You earned 20 Calm Coins.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredEntries = entries.where((entry) {
      final query = searchText.toLowerCase();
      return query.isEmpty ||
          entry.text.toLowerCase().contains(query) ||
          entry.prompt.toLowerCase().contains(query) ||
          entry.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();
    final analytics = _JournalAnalytics.from(entries);
    final prompt = currentPrompt;
    final prompts = visiblePrompts;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Guided Journaling')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppFadeSlide(child: AppHeader()),
            const SizedBox(height: 22),
            const AppFadeSlide(
              delay: Duration(milliseconds: 50),
              child: Text(
                'Prompt library',
                style: TextStyle(
                  color: AppColors.deepGreen,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppFadeSlide(
              delay: const Duration(milliseconds: 75),
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: promptCategories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = promptCategories[index];
                    final selected = selectedPromptCategory == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          selectedPromptCategory = category;
                          final nextPrompts = visiblePrompts;
                          selectedPromptId = nextPrompts.isEmpty
                              ? promptLibrary.first.id
                              : nextPrompts.first.id;
                        });
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppFadeSlide(
              delay: const Duration(milliseconds: 90),
              child: SizedBox(
                height: 116,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: prompts.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final item = prompts[index];
                    final selected = selectedPromptId == item.id;
                    return GestureDetector(
                      onTap: () => setState(() => selectedPromptId = item.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 230,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.mint : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected
                                ? AppColors.leafGreen
                                : AppColors.line,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(item.icon, color: item.color, size: 18),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item.category,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: item.color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.prompt,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.deepGreen,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            AppFadeSlide(
              delay: const Duration(milliseconds: 130),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.line),
                  boxShadow: AppTheme.elevatedShadow(alpha: 0.04),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Text(
                        prompt.prompt,
                        key: ValueKey<String>(prompt.id),
                        style: const TextStyle(
                          color: AppColors.deepGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        hintText: 'Today, I noticed...',
                      ),
                    ),
                    if (widget.currentMood != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.mint,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.link,
                              color: AppColors.pineGreen,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Linked to today\'s mood: ${widget.currentMood}',
                                style: const TextStyle(
                                  color: AppColors.deepGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: tags.map((tag) {
                        final selected = selectedTags.contains(tag);
                        return FilterChip(
                          label: Text(tag),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              selected
                                  ? selectedTags.remove(tag)
                                  : selectedTags.add(tag);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: save,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Journal'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 165),
              child: _JournalAnalyticsCard(analytics: analytics),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 180),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Recent Reflections',
                      style: TextStyle(
                        color: AppColors.deepGreen,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  AppAnimatedValue(
                    value: '${entries.length}',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppFadeSlide(
              delay: const Duration(milliseconds: 210),
              child: TextField(
                controller: searchController,
                onChanged: (value) => setState(() => searchText = value),
                decoration: const InputDecoration(
                  hintText: 'Search reflections...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: entries.isEmpty
                  ? const _JournalEmptyState(key: ValueKey('empty'))
                  : filteredEntries.isEmpty
                  ? const _JournalEmptyState(
                      key: ValueKey('no-match'),
                      title: 'No matching entries',
                      message: 'Try a different word or tag.',
                    )
                  : Column(
                      key: ValueKey<int>(filteredEntries.length),
                      children: List.generate(filteredEntries.length, (index) {
                        return AppFadeSlide(
                          delay: Duration(milliseconds: 45 * index),
                          child: _JournalEntryCard(
                            entry: filteredEntries[index],
                          ),
                        );
                      }),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JournalPrompt {
  final String id;
  final String category;
  final String prompt;
  final IconData icon;
  final Color color;

  const _JournalPrompt({
    required this.id,
    required this.category,
    required this.prompt,
    required this.icon,
    required this.color,
  });
}

class _JournalEntryCard extends StatelessWidget {
  final JournalEntry entry;

  const _JournalEntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.prompt,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            entry.text,
            style: const TextStyle(color: AppColors.mutedText, height: 1.45),
          ),
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: entry.tags
                  .map(
                    (tag) => Chip(
                      label: Text(tag),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (entry.mood != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.mood_outlined,
                  color: AppColors.leafGreen,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  'Mood: ${entry.mood}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Text(
            _formatJournalDate(entry.createdAt),
            style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _JournalEmptyState extends StatelessWidget {
  final String title;
  final String message;

  const _JournalEmptyState({
    super.key,
    this.title = 'No reflections yet',
    this.message = 'Save a journal entry and it will appear here.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(Icons.edit_note, color: AppColors.pineGreen, size: 36),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _JournalAnalyticsCard extends StatelessWidget {
  final _JournalAnalytics analytics;

  const _JournalAnalyticsCard({required this.analytics});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
              Icon(Icons.psychology_outlined, color: AppColors.leafGreen),
              SizedBox(width: 8),
              Text(
                'Journal Analytics',
                style: TextStyle(
                  color: AppColors.deepGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _AnalyticsPill(
                  label: 'Entries',
                  value: '${analytics.entryCount}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AnalyticsPill(
                  label: 'Top mood',
                  value: analytics.topMood ?? '-',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AnalyticsPill(
                  label: 'Top tag',
                  value: analytics.topTag ?? '-',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (analytics.keywords.isEmpty)
            const Text(
              'Write a few reflections to reveal common themes.',
              style: TextStyle(color: AppColors.mutedText, height: 1.4),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: analytics.keywords
                  .map(
                    (keyword) => Chip(
                      avatar: const Icon(Icons.tag, size: 16),
                      label: Text(keyword),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _AnalyticsPill extends StatelessWidget {
  final String label;
  final String value;

  const _AnalyticsPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.paleMint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          AppAnimatedValue(
            value: value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _JournalAnalytics {
  final int entryCount;
  final String? topMood;
  final String? topTag;
  final List<String> keywords;

  const _JournalAnalytics({
    required this.entryCount,
    required this.topMood,
    required this.topTag,
    required this.keywords,
  });

  factory _JournalAnalytics.from(List<JournalEntry> entries) {
    return _JournalAnalytics(
      entryCount: entries.length,
      topMood: _mostCommon(
        entries.map((entry) => entry.mood).whereType<String>(),
      ),
      topTag: _mostCommon(entries.expand((entry) => entry.tags)),
      keywords: _topKeywords(entries),
    );
  }
}

String? _mostCommon(Iterable<String> values) {
  final counts = <String, int>{};
  for (final value in values) {
    if (value.trim().isEmpty) continue;
    counts[value] = (counts[value] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;
  final sorted = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.first.key;
}

List<String> _topKeywords(List<JournalEntry> entries) {
  const stopWords = {
    'about',
    'after',
    'again',
    'because',
    'before',
    'being',
    'could',
    'feel',
    'felt',
    'from',
    'have',
    'just',
    'like',
    'more',
    'need',
    'that',
    'their',
    'there',
    'this',
    'today',
    'want',
    'were',
    'when',
    'with',
    'would',
    'your',
  };
  final counts = <String, int>{};
  final wordPattern = RegExp(r"[A-Za-z']+");

  for (final entry in entries) {
    for (final match in wordPattern.allMatches(entry.text.toLowerCase())) {
      final word = match.group(0)!.replaceAll("'", '');
      if (word.length < 4 || stopWords.contains(word)) continue;
      counts[word] = (counts[word] ?? 0) + 1;
    }
  }

  final sorted = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted.take(6).map((entry) => entry.key).toList();
}

int? _scoreForMood(String? mood) {
  return switch (mood) {
    'Awful' => 1,
    'Sad' => 2,
    'Okay' => 3,
    'Good' => 4,
    'Great' => 5,
    _ => null,
  };
}

String _formatJournalDate(DateTime date) {
  final hour = date.hour > 12 ? date.hour - 12 : date.hour;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour >= 12 ? 'PM' : 'AM';
  return '${date.month}/${date.day}/${date.year} at $hour:$minute $suffix';
}
