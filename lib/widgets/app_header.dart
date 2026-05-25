import 'package:flutter/material.dart';
import 'app_logo.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: AppLogo(width: 220, height: 72),
    );
  }
}
