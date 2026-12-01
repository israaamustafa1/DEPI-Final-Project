import 'dart:math' as math;

import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

/// Dark navy/purple space backdrop with a soft nebula glow and static stars.
class CosmicBackground extends StatelessWidget {
  const CosmicBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF2A1F5C),
                AppColors.surfaceColor,
                Color(0xFF100E24),
              ],
              stops: [0, 0.35, 1],
            ),
          ),
        ),
        Positioned(
          top: -140,
          left: -60,
          right: -60,
          height: 360,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColors.secondaryColor.withValues(alpha: 0.28),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _StarPainter())),
          ),
        ),
        child,
      ],
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint();
    for (var i = 0; i < 70; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final radius = 0.4 + random.nextDouble() * 1.1;
      paint.color = Colors.white.withValues(
        alpha: 0.12 + random.nextDouble() * 0.45,
      );
      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
