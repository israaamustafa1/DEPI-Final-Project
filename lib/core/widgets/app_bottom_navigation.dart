import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

/// One destination in [AppBottomNavigation].
class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;

  /// Outlined icon, shown while the tab is not selected.
  final IconData icon;

  /// Filled icon, shown while the tab is selected.
  final IconData activeIcon;
}

/// The five main tabs of RAVEX, in display order.
///
/// The order here MUST match the order of the `StatefulShellBranch`es in
/// `Routes.routes` (lib/core/routes/routes.dart).
class MainTabs {
  const MainTabs._();

  static const home = AppNavItem(
    label: 'Home',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  );
  static const quests = AppNavItem(
    label: 'Quests',
    icon: Icons.check_circle_outline_rounded,
    activeIcon: Icons.check_circle_rounded,
  );
  static const friends = AppNavItem(
    label: 'Friends',
    icon: Icons.people_outline_rounded,
    activeIcon: Icons.people_rounded,
  );
  static const challenges = AppNavItem(
    label: 'Challenges',
    icon: Icons.bolt_outlined,
    activeIcon: Icons.bolt_rounded,
  );
  static const profile = AppNavItem(
    label: 'Profile',
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
  );

  static const List<AppNavItem> all = [
    home,
    quests,
    friends,
    challenges,
    profile,
  ];
}

/// The shared RAVEX bottom navigation bar (Figma: Home / Quests / Friends /
/// Challenges / Profile).
///
/// Purely visual: it knows nothing about GoRouter. The owner passes the
/// selected index and an [onTap] callback (see `MainShellScaffold`).
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items = MainTabs.all,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppNavItem> items;

  static const double _barHeight = 64;

  @override
  Widget build(BuildContext context) {
    // Keeps labels (e.g. "Challenges") from overflowing at large font scales.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      // Material (not a colored DecoratedBox) so tap ripples stay visible.
      child: Material(
        color: AppColors.surfaceContainerColor,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: AppColors.outlineColor.withValues(alpha: 0.35),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: _barHeight,
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavButton(
                        item: items[i],
                        selected: i == currentIndex,
                        onTap: () => onTap(i),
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

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? AppColors.tertiaryColor : Colors.white.withValues(alpha: 0.6);

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? item.activeIcon : item.icon, size: 24, color: color),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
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
