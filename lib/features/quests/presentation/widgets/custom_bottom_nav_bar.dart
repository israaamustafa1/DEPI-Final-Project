
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<BottomNavigationBarItem> _items = [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.check_circle_outline),
      activeIcon: Icon(Icons.check_circle_rounded),
      label: 'Quests',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.people_outline),
      activeIcon: Icon(Icons.people_rounded),
      label: 'Friends',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.bolt_outlined),
      activeIcon: Icon(Icons.bolt_rounded),
      label: 'Challenges',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person_outline),
      activeIcon: Icon(Icons.person_rounded),
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: _items,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.surfaceContainerColor,
      selectedItemColor: AppColors.tertiaryColor,
      unselectedItemColor: AppColors.outlineColor,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      elevation: 8,
    );
  }
}
