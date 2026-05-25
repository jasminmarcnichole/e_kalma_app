import 'package:flutter/material.dart';

const appLogoAsset = 'assets/images/e_kalma_logo.png';

class AppLogo extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const AppLogo({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      appLogoAsset,
      width: width,
      height: height,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      filterQuality: FilterQuality.high,
    );

    return Semantics(
      label: 'E-Kalma logo',
      image: true,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: logo,
      ),
    );
  }
}
