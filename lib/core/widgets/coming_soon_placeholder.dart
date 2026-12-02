import 'package:depi_final_project/features/gamification/presentation/widgets/cosmic_background.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

/// TEMPORARY, REPLACEABLE placeholder for a main tab whose real screen has not
/// been delivered yet.
///
/// It has no logic and no data. To replace it, edit the matching branch in
/// `Routes.routes` (lib/core/routes/routes.dart): swap
/// `const ComingSoonPlaceholder(...)` for the real screen. Nothing else
/// (shared bottom navigation, shell, other branches) needs to change.
class ComingSoonPlaceholder extends StatelessWidget {
  const ComingSoonPlaceholder({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceContainerColor,
                      border: Border.all(
                        color: AppColors.outlineColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Icon(icon, size: 32, color: AppColors.tertiaryColor),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Coming Soon',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
