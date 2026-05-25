import 'package:flutter/material.dart';

class AnimatedTapScale extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double pressedScale;

  const AnimatedTapScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.975,
  });

  @override
  State<AnimatedTapScale> createState() => _AnimatedTapScaleState();
}

class _AnimatedTapScaleState extends State<AnimatedTapScale> {
  bool pressed = false;

  void setPressed(bool value) {
    if (!widget.enabled || pressed == value) return;
    setState(() => pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return widget.child;
    }

    return MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: Listener(
        onPointerDown: (_) => setPressed(true),
        onPointerUp: (_) => setPressed(false),
        onPointerCancel: (_) => setPressed(false),
        child: AnimatedScale(
          scale: pressed ? widget.pressedScale : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
