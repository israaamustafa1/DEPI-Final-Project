import 'package:depi_final_project/core/routes/routes.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Centered screen title with a round back button.
class CosmicHeader extends StatelessWidget {
  const CosmicHeader({super.key, required this.title});

  final String title;

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          Material(
            color: AppColors.surfaceContainerColor,
            shape: CircleBorder(
              side: BorderSide(
                color: AppColors.outlineColor.withValues(alpha: 0.5),
              ),
            ),
            child: IconButton(
              tooltip: 'Back',
              onPressed: () => _goBack(context),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          // Keeps the title visually centered against the back button.
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}
