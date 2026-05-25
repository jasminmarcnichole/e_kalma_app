import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/favorite_item.dart';
import '../../services/article_feed_service.dart';
import '../../widgets/favorite_toggle_button.dart';

class WellnessArticle {
  final String id;
  final String title;
  final String category;
  final String source;
  final String readTime;
  final String date;
  final String summary;
  final IconData icon;
  final Color color;
  final String? link;
  final String? imageUrl;
  final List<ArticleSection> sections;

  const WellnessArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.source,
    required this.readTime,
    required this.date,
    required this.summary,
    required this.icon,
    required this.color,
    required this.sections,
    this.link,
    this.imageUrl,
  });

  bool get isOnline => link != null;
}

class ArticleSection {
  final String heading;
  final String body;

  const ArticleSection({required this.heading, required this.body});
}

const offlineArticles = [
  WellnessArticle(
    id: 'mindfulness-stress',
    title: 'Mindfulness Techniques to Reduce Stress and Anxiety',
    category: 'Stress Management',
    source: 'E-Kalma Guide',
    readTime: '2 mins read',
    date: 'Offline',
    summary:
        'Simple mindfulness practices that can help you pause, breathe, and return to the present moment.',
    icon: Icons.self_improvement,
    color: Color(0xFF9CAF62),
    sections: [
      ArticleSection(
        heading: 'Introduction',
        body:
            'In today\'s fast-paced world, stress and anxiety have become common challenges. Mindfulness helps you notice your thoughts and feelings without rushing to judge them, giving your mind a calmer place to land.',
      ),
      ArticleSection(
        heading: 'Try a one-minute reset',
        body:
            'Sit comfortably, relax your shoulders, and notice your breathing. Count one slow inhale and one slow exhale. Repeat until your body feels a little less tense.',
      ),
      ArticleSection(
        heading: 'Use your senses',
        body:
            'Look around and name five things you can see, four things you can feel, three things you can hear, two things you can smell, and one kind thought you can offer yourself.',
      ),
    ],
  ),
  WellnessArticle(
    id: 'quick-stress-relief',
    title: '10 Quick Stress Relief Strategies for Busy Students',
    category: 'Stress Management',
    source: 'E-Kalma Guide',
    readTime: '3 mins read',
    date: 'Offline',
    summary:
        'Short, practical actions students can use between classes, study sessions, or difficult moments.',
    icon: Icons.bolt_outlined,
    color: Color(0xFF6FA8A0),
    sections: [
      ArticleSection(
        heading: 'Start small',
        body:
            'Stress relief does not need to take a full hour. A glass of water, a short walk, or three slow breaths can interrupt the pressure cycle.',
      ),
      ArticleSection(
        heading: 'Name the next step',
        body:
            'When everything feels urgent, write the single next action you can do in five minutes. This helps your brain move from worry into action.',
      ),
      ArticleSection(
        heading: 'Protect recovery time',
        body:
            'Give yourself small recovery pauses after demanding tasks. Even two quiet minutes can help your energy return.',
      ),
    ],
  ),
  WellnessArticle(
    id: 'sleep-friendly-environment',
    title: 'Creating a Sleep-Friendly Environment That Supports Rest',
    category: 'Sleep',
    source: 'E-Kalma Guide',
    readTime: '4 mins read',
    date: 'Offline',
    summary:
        'Small room and routine adjustments that can make bedtime feel easier and more restorative.',
    icon: Icons.bedtime_outlined,
    color: Color(0xFF7C8CA8),
    sections: [
      ArticleSection(
        heading: 'Make sleep predictable',
        body:
            'Try to keep a regular sleep and wake time when possible. Predictable rhythms help your body understand when it is time to rest.',
      ),
      ArticleSection(
        heading: 'Lower stimulation',
        body:
            'Dim bright lights, lower loud sounds, and move schoolwork away from your bed when you can. Your space should cue rest, not pressure.',
      ),
      ArticleSection(
        heading: 'Create a closing ritual',
        body:
            'A short stretch, gratitude note, or breathing exercise can help mark the end of the day.',
      ),
    ],
  ),
];

class ArticlesScreen extends StatefulWidget {
  const ArticlesScreen({super.key});

  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  final searchController = TextEditingController();
  late Future<List<WellnessArticle>> articlesFuture;
  String selectedCategory = 'All';
  String searchText = '';

  @override
  void initState() {
    super.initState();
    articlesFuture = loadArticles();
  }

  Future<List<WellnessArticle>> loadArticles() async {
    final feedArticles = await ArticleFeedService.fetchArticles();
    if (feedArticles.isEmpty) {
      return offlineArticles;
    }

    return feedArticles.map(_fromFeedArticle).toList();
  }

  WellnessArticle _fromFeedArticle(FeedArticle article) {
    final style = _styleFor(article.category, article.source);

    return WellnessArticle(
      id: article.link,
      title: article.title,
      category: article.category,
      source: article.source,
      readTime: _readTimeFor(article.summary),
      date: _dateLabelFor(article.publishedAt),
      summary: article.summary,
      icon: style.icon,
      color: style.color,
      link: article.link,
      imageUrl: article.imageUrl,
      sections: const [],
    );
  }

  void refreshArticles() {
    setState(() {
      articlesFuture = loadArticles();
      selectedCategory = 'All';
    });
  }

  List<String> categoriesFor(List<WellnessArticle> articles) {
    final categories = <String>{'All'};
    for (final article in articles) {
      categories.add(article.category);
    }
    return categories.toList();
  }

  List<WellnessArticle> filteredArticlesFor(List<WellnessArticle> articles) {
    return articles.where((article) {
      final matchesCategory =
          selectedCategory == 'All' || article.category == selectedCategory;
      final normalizedSearch = searchText.toLowerCase();
      final matchesSearch =
          normalizedSearch.isEmpty ||
          article.title.toLowerCase().contains(normalizedSearch) ||
          article.summary.toLowerCase().contains(normalizedSearch) ||
          article.category.toLowerCase().contains(normalizedSearch) ||
          article.source.toLowerCase().contains(normalizedSearch);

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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: const Text(
          'Articles',
          style: TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh articles',
            onPressed: refreshArticles,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<WellnessArticle>>(
        future: articlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _ArticlesLoadingState();
          }

          final articles = snapshot.data ?? offlineArticles;
          final filteredArticles = filteredArticlesFor(articles);
          final categories = categoriesFor(articles);
          final isOnline = articles.any((article) => article.isOnline);

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
            children: [
              _ArticleStatusBanner(isOnline: isOnline),
              const SizedBox(height: 14),
              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search wellness articles',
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
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF567262),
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
              ...filteredArticles.map(
                (article) => ArticleListTile(
                  article: article,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ArticleDetailScreen(article: article),
                    ),
                  ),
                ),
              ),
              if (filteredArticles.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    'No articles found. Try another topic.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF567262),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class ArticleListTile extends StatelessWidget {
  final WellnessArticle article;
  final VoidCallback onTap;

  const ArticleListTile({
    super.key,
    required this.article,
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
                Hero(
                  tag: article.id,
                  child: ArticleThumbnail(article: article, size: 72),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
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
                        '${article.source} - ${article.date} - ${article.readTime}',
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
                IconButton(
                  tooltip: article.isOnline ? 'Open online' : 'Read article',
                  onPressed: onTap,
                  icon: Icon(
                    article.isOnline ? Icons.open_in_new : Icons.chevron_right,
                    color: const Color(0xFF567262),
                  ),
                ),
                FavoriteToggleButton(item: _favoriteForArticle(article)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ArticleDetailScreen extends StatelessWidget {
  final WellnessArticle article;

  const ArticleDetailScreen({super.key, required this.article});

  Future<void> openArticle(BuildContext context) async {
    final link = article.link;
    if (link == null) {
      return;
    }

    final url = Uri.tryParse(link);
    if (url == null) {
      return;
    }

    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the article link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        actions: [
          FavoriteToggleButton(item: _favoriteForArticle(article)),
          if (article.isOnline)
            IconButton(
              onPressed: () => openArticle(context),
              icon: const Icon(Icons.open_in_new),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          Hero(
            tag: article.id,
            child: ArticleThumbnail(article: article, height: 210),
          ),
          const SizedBox(height: 22),
          Text(
            article.title,
            style: const TextStyle(
              color: Color(0xFF123524),
              fontSize: 24,
              height: 1.18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${article.source} - ${article.date} - ${article.readTime}',
            style: const TextStyle(
              color: Color(0xFF8A9A8A),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            article.summary,
            style: const TextStyle(
              color: Color(0xFF567262),
              height: 1.6,
              fontSize: 14,
            ),
          ),
          if (article.isOnline) ...[
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => openArticle(context),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Read Full Article Online'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F5132),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
          if (!article.isOnline) ...[
            const SizedBox(height: 20),
            ...article.sections.map(
              (section) => Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.heading,
                      style: const TextStyle(
                        color: Color(0xFF123524),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      section.body,
                      style: const TextStyle(
                        color: Color(0xFF567262),
                        height: 1.6,
                        fontSize: 14,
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

class ArticleThumbnail extends StatelessWidget {
  final WellnessArticle article;
  final double? size;
  final double? height;

  const ArticleThumbnail({
    super.key,
    required this.article,
    this.size,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: size,
        height: size ?? height,
        decoration: BoxDecoration(
          color: article.color,
          borderRadius: BorderRadius.circular(size == null ? 18 : 12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (article.imageUrl != null)
              Image.network(
                article.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _ArticleIcon(article: article),
              )
            else
              _ArticleIcon(article: article),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.18),
                    ],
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

class _ArticleIcon extends StatelessWidget {
  final WellnessArticle article;

  const _ArticleIcon({required this.article});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          right: -24,
          top: -28,
          child: CircleAvatar(
            radius: 82,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
          ),
        ),
        Positioned(
          left: -18,
          bottom: -26,
          child: CircleAvatar(
            radius: 68,
            backgroundColor: Colors.black.withValues(alpha: 0.08),
          ),
        ),
        Center(child: Icon(article.icon, color: Colors.white, size: 64)),
      ],
    );
  }
}

class _ArticleStatusBanner extends StatelessWidget {
  final bool isOnline;

  const _ArticleStatusBanner({required this.isOnline});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isOnline ? const Color(0xFFEAF4E4) : const Color(0xFFFFF3D8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            isOnline ? Icons.public : Icons.wifi_off_outlined,
            color: isOnline ? const Color(0xFF0F5132) : const Color(0xFF9A6A00),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isOnline
                  ? 'Showing live wellness articles from online sources.'
                  : 'Offline wellness articles are shown because online feeds are unavailable.',
              style: TextStyle(
                color: isOnline
                    ? const Color(0xFF123524)
                    : const Color(0xFF6F4D00),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticlesLoadingState extends StatelessWidget {
  const _ArticlesLoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Color(0xFF0F5132)),
          SizedBox(height: 14),
          Text(
            'Loading online articles...',
            style: TextStyle(
              color: Color(0xFF567262),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleVisualStyle {
  final IconData icon;
  final Color color;

  const _ArticleVisualStyle({required this.icon, required this.color});
}

_ArticleVisualStyle _styleFor(String category, String source) {
  final normalized = '$category $source'.toLowerCase();

  if (normalized.contains('stress')) {
    return const _ArticleVisualStyle(
      icon: Icons.spa_outlined,
      color: Color(0xFF6FA8A0),
    );
  }
  if (normalized.contains('mental')) {
    return const _ArticleVisualStyle(
      icon: Icons.psychology_outlined,
      color: Color(0xFF7C8CA8),
    );
  }
  if (normalized.contains('sleep')) {
    return const _ArticleVisualStyle(
      icon: Icons.bedtime_outlined,
      color: Color(0xFF7C8CA8),
    );
  }

  return const _ArticleVisualStyle(
    icon: Icons.self_improvement,
    color: Color(0xFF9CAF62),
  );
}

String _readTimeFor(String text) {
  final words = text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
  final minutes = (words.length / 180).ceil().clamp(1, 10);
  return '$minutes min read';
}

String _dateLabelFor(DateTime? date) {
  if (date == null) {
    return 'Online';
  }

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

FavoriteItem _favoriteForArticle(WellnessArticle article) {
  return FavoriteItem(
    id: article.id,
    title: article.title,
    type: 'Article',
    subtitle: '${article.category} - ${article.readTime}',
    createdAt: DateTime.now(),
  );
}
