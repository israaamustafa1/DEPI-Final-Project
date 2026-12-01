import 'dart:math' as math;

import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

/// Hexagon medallion that holds a badge/title icon.
class HexagonBadge extends StatelessWidget {
  const HexagonBadge({
    super.key,
    required this.icon,
    required this.unlocked,
    this.size = 64,
  });

  final IconData icon;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HexagonPainter(unlocked: unlocked),
        child: Center(
          child: Icon(
            unlocked ? icon : Icons.lock_outline_rounded,
            size: size * 0.42,
            color: unlocked
                ? Colors.white
                : Colors.white.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}

class _HexagonPainter extends CustomPainter {
  const _HexagonPainter({required this.unlocked});

  final bool unlocked;

  Path _hexagon(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 2;
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 3 * i - math.pi / 2;
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _hexagon(size);
    if (unlocked) {
      canvas.drawShadow(
        path,
        AppColors.secondaryColor.withValues(alpha: 0.9),
        10,
        true,
      );
    }
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: unlocked
            ? const [AppColors.secondaryColor, Color(0xFF3A0C89)]
            : [
                Colors.white.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.03),
              ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = unlocked
            ? AppColors.tertiaryColor
            : AppColors.outlineColor.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(covariant _HexagonPainter oldDelegate) =>
      oldDelegate.unlocked != unlocked;
}
