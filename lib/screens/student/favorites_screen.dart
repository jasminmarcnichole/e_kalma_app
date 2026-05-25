import 'package:flutter/material.dart';

import '../../models/favorite_item.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../chat/counselor_directory_screen.dart';
import '../explore/articles_screen.dart';
import '../explore/guided_programs_screen.dart';
import '../self_care/self_care_tools_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final searchController = TextEditingController();
  List<FavoriteItem> favorites = [];
  String selectedType = 'All';
  String searchText = '';

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadFavorites() async {
    final savedFavorites = await LocalAppStorage.loadFavorites();
    if (!mounted) return;
    setState(() => favorites = savedFavorites);
  }

  Future<void> removeFavorite(FavoriteItem item) async {
    await LocalAppStorage.toggleFavorite(item);
    await loadFavorites();
  }

  List<String> get types {
    final values = favorites.map((item) => item.type).toSet().toList()..sort();
    return ['All', ...values];
  }

  List<FavoriteItem> get filteredFavorites {
    final normalized = searchText.trim().toLowerCase();
    return favorites.where((item) {
      final matchesType = selectedType == 'All' || item.type == selectedType;
      final matchesSearch =
          normalized.isEmpty ||
          item.title.toLowerCase().contains(normalized) ||
          item.subtitle.toLowerCase().contains(normalized) ||
          item.type.toLowerCase().contains(normalized);
      return matchesType && matchesSearch;
    }).toList();
  }

  void openFavorite(FavoriteItem item) {
    final screen = switch (item.type) {
      'Article' => const ArticlesScreen(),
      'Counselor' => const CounselorDirectoryScreen(),
      'Program' => const GuidedProgramsScreen(),
      'Self-care' => const SelfCareToolsScreen(),
      _ => null,
    };

    if (screen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.title} is saved in your favorites.')),
      );
      return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final shownFavorites = filteredFavorites;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Favorites')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const AppFadeSlide(
            child: Text(
              'Keep useful articles, counselors, programs, and tools in one quick-access space.',
              style: TextStyle(color: AppColors.mutedText, height: 1.45),
            ),
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 60),
            child: TextField(
              controller: searchController,
              onChanged: (value) => setState(() => searchText = value),
              decoration: const InputDecoration(
                hintText: 'Search favorites',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final type = types[index];
                final selected = selectedType == type;

                return ChoiceChip(
                  label: Text(type),
                  selected: selected,
                  onSelected: (_) => setState(() => selectedType = type),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemCount: types.length,
            ),
          ),
          const SizedBox(height: 18),
          if (favorites.isEmpty)
            const _FavoritesEmptyState()
          else if (shownFavorites.isEmpty)
            const _FavoritesEmptyState(
              title: 'No matching favorites',
              message: 'Try another search term or filter.',
            )
          else
            ...List.generate(shownFavorites.length, (index) {
              final item = shownFavorites[index];
              return AppFadeSlide(
                delay: Duration(milliseconds: 45 * index),
                child: _FavoriteCard(
                  item: item,
                  onTap: () => openFavorite(item),
                  onRemove: () => removeFavorite(item),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final FavoriteItem item;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavoriteCard({
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: _colorForType(item.type).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(
                    _iconForType(item.type),
                    color: _colorForType(item.type),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.deepGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove favorite',
                  onPressed: onRemove,
                  icon: const Icon(Icons.favorite, color: AppColors.leafGreen),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoritesEmptyState extends StatelessWidget {
  final String title;
  final String message;

  const _FavoritesEmptyState({
    this.title = 'No favorites yet',
    this.message =
        'Tap the heart button on articles, tools, programs, or counselors to save them here.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.favorite_border,
            color: AppColors.leafGreen,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.deepGreen,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText, height: 1.45),
          ),
        ],
      ),
    );
  }
}

IconData _iconForType(String type) {
  return switch (type) {
    'Article' => Icons.article_outlined,
    'Counselor' => Icons.support_agent_outlined,
    'Program' => Icons.route_outlined,
    'Self-care' => Icons.self_improvement,
    _ => Icons.favorite_border,
  };
}

Color _colorForType(String type) {
  return switch (type) {
    'Article' => const Color(0xFF6FA8A0),
    'Counselor' => const Color(0xFF6E8CB8),
    'Program' => const Color(0xFFD6A667),
    'Self-care' => AppColors.leafGreen,
    _ => AppColors.pineGreen,
  };
}
