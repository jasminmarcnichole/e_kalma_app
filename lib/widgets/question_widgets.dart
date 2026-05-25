import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'animated_tap_scale.dart';

class QuestionBody extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const QuestionBody({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.deepGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 30),
          child,
        ],
      ),
    );
  }
}

class ChoiceButton extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;

  const ChoiceButton({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: AnimatedTapScale(
        child: Material(
          color: selected ? AppColors.mint : Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? AppColors.leafGreen : AppColors.line,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepGreen,
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    child: selected
                        ? const Icon(
                            Icons.check_circle,
                            key: ValueKey('selected'),
                            size: 20,
                            color: AppColors.leafGreen,
                          )
                        : const SizedBox(key: ValueKey('empty'), width: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GenderButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const GenderButton({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedTapScale(
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              height: 88,
              width: 88,
              decoration: BoxDecoration(
                color: selected ? AppColors.leafGreen : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.leafGreen : AppColors.line,
                  width: selected ? 2 : 1,
                ),
                boxShadow: selected
                    ? AppTheme.elevatedShadow(alpha: 0.07)
                    : const [],
              ),
              child: Icon(
                icon,
                size: 44,
                color: selected ? Colors.white : AppColors.deepGreen,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedText,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
