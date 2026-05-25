import 'package:flutter/material.dart';

import '../models/favorite_item.dart';
import '../services/local_app_storage.dart';
import '../theme/app_theme.dart';

class FavoriteToggleButton extends StatefulWidget {
  final FavoriteItem item;
  final Color? activeColor;

  const FavoriteToggleButton({super.key, required this.item, this.activeColor});

  @override
  State<FavoriteToggleButton> createState() => _FavoriteToggleButtonState();
}

class _FavoriteToggleButtonState extends State<FavoriteToggleButton> {
  bool favorite = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadFavoriteState();
  }

  @override
  void didUpdateWidget(covariant FavoriteToggleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.key != widget.item.key) {
      loadFavoriteState();
    }
  }

  Future<void> loadFavoriteState() async {
    setState(() => loading = true);
    final saved = await LocalAppStorage.isFavorite(
      widget.item.type,
      widget.item.id,
    );
    if (!mounted) return;
    setState(() {
      favorite = saved;
      loading = false;
    });
  }

  Future<void> toggleFavorite() async {
    final saved = await LocalAppStorage.toggleFavorite(widget.item);
    if (!mounted) return;
    setState(() => favorite = saved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? '${widget.item.title} added to favorites.'
              : '${widget.item.title} removed from favorites.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.activeColor ?? AppColors.leafGreen;

    return IconButton(
      tooltip: favorite ? 'Remove favorite' : 'Add favorite',
      onPressed: loading ? null : toggleFavorite,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: Icon(
          favorite ? Icons.favorite : Icons.favorite_border,
          key: ValueKey<bool>(favorite),
          color: favorite ? color : AppColors.mutedText,
        ),
      ),
    );
  }
}
