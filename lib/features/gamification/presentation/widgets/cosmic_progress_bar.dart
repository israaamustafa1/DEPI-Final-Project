import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

/// Animated gradient progress bar. [value] must be in 0..1.
class CosmicProgressBar extends StatelessWidget {
  const CosmicProgressBar({
    super.key,
    required this.value,
    this.height = 10,
    this.trackColor,
  });

  final double value;
  final double height;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final safeValue = value.isNaN ? 0.0 : value.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: trackColor ?? Colors.white.withValues(alpha: 0.12),
              ),
            ),
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: safeValue),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, animated, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: animated,
                    heightFactor: 1,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondaryColor,
                            AppColors.tertiaryColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
