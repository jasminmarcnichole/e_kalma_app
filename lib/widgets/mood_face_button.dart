import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'animated_tap_scale.dart';

class MoodFaceButton extends StatelessWidget {
  final String emoji;
  final IconData? faceIcon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const MoodFaceButton({
    super.key,
    required this.emoji,
    this.faceIcon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: AnimatedTapScale(
        pressedScale: 0.94,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: isSelected ? 48 : 44,
            width: isSelected ? 48 : 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.deepGreen : Colors.white,
                width: isSelected ? 3 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: isSelected ? 0.42 : 0.26),
                  blurRadius: isSelected ? 14 : 8,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: faceIcon == null
                  ? Text(emoji, style: const TextStyle(fontSize: 20))
                  : Icon(faceIcon, color: Colors.white, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
