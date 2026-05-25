import 'package:flutter/material.dart';

class PreparingPlanScreen extends StatelessWidget {
  const PreparingPlanScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(seconds: 4),
            builder: (context, value, child) {
              final percent = (value * 100).round();
              return Column(
                children: [
                  const Spacer(),
                  const Text(
                    'Preparing personalized\nplan for you...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123524),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    percent < 100 ? 'Please wait.' : 'Your plan is ready.',
                    style: const TextStyle(color: Color(0xFF567262)),
                  ),
                  const SizedBox(height: 60),
                  SizedBox(
                    height: 170,
                    width: 170,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: value,
                          strokeWidth: 12,
                          backgroundColor: const Color(0xFFE5EDE0),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF9CAF62),
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF123524),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'This will just take a moment. Get ready for an amazing well-being experience.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF567262), height: 1.5),
                  ),
                  const SizedBox(height: 30),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
