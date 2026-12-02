import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

class XpBadge extends StatelessWidget {
  const XpBadge({
    super.key,
    required this.xp,
    this.color = AppColors.tertiaryColor,
  });

  final int xp;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '+$xp XP',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
