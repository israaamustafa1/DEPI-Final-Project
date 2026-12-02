import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

/// Rounded translucent card used across the Gamification screens.
class CosmicCard extends StatelessWidget {
  const CosmicCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
    this.borderColor,
    this.radius = 24,
    this.glow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color? borderColor;
  final double radius;
  final bool glow;
  final VoidCallback? onTap;

  /// Purple hero gradient used by the level cards.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4A1FA8), Color(0xFF2E1470)],
  );

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null
            ? AppColors.surfaceContainerColor.withValues(alpha: 0.78)
            : null,
        borderRadius: borderRadius,
        border: Border.all(
          color: borderColor ?? AppColors.outlineColor.withValues(alpha: 0.45),
        ),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: AppColors.secondaryColor.withValues(alpha: 0.35),
                  blurRadius: 28,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
