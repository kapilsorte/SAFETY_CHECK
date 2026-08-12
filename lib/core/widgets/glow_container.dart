import 'package:flutter/material.dart';

class GlowContainer extends StatelessWidget {
  final Widget child;
  final Color glowColor;
  final bool isGlowActive;
  final double borderRadius;
  final BoxBorder? border;
  final Color backgroundColor;

  const GlowContainer({
    super.key,
    required this.child,
    required this.glowColor,
    this.isGlowActive = false,
    this.borderRadius = 20,
    this.border,
    this.backgroundColor = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: isGlowActive
            ? [
          BoxShadow(
            color: glowColor.withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 0,
          )
        ]
            : [],
      ),
      child: child,
    );
  }
}