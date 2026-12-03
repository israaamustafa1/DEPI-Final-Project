import 'package:depi_final_project/core/constant/app_images.dart';
import 'package:depi_final_project/core/routes/navigation.dart';
import 'package:depi_final_project/core/routes/routes.dart';
import 'package:depi_final_project/features/welcome/widgets/feature_chip.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../component/buttons/main_button.dart';


class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(AppImages.logoWithIcon),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImages.background),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Gap(20),
                  Gap(40),
                  Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.secondaryColor.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondaryColor.withValues(alpha: 0.3),
                          blurRadius: 40,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        AppImages.purpleGalaxy,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Gap(32),
                  Text(
                    'Turn Your Goals Into Quests',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.whiteColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Gap(12),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Build daily focus, earn XP, level up your cosmic rank, '
                          'and challenge friends in 1-on-1 productivity duels.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                  Gap(24),
                  Row(
                    children: [
                      Expanded(
                        child: FeatureChip(
                          icon: Icons.check_circle_outline,
                          label: 'Daily Quests',
                        ),
                      ),
                      Gap(10),
                      Expanded(
                        child: FeatureChip(
                          icon: Icons.military_tech_outlined,
                          label: '4 Badge Paths',
                        ),
                      ),
                      Gap(10),
                      Expanded(
                        child: FeatureChip(
                          icon: Icons.bolt,
                          label: '1v1 Duels',
                        ),
                      ),
                    ],
                  ),
                  // Spacer(),
                  Gap(12),
                  MainButtons(
                    text: 'Get Started',
                    onPressed: () {
                      pushTo(context, Routes.register);
                    },
                  ),
                  Gap(12),
                  MainButtons(
                    text: 'Login',
                    bgColor: AppColors.surfaceContainerColor,
                    borderColor: AppColors.outlineColor.withValues(alpha: 0.5),
                    onPressed: () {
                      pushTo(context, Routes.login);
                    },
                  ),
                  Gap(24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}