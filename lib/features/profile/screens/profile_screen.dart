
import 'package:depi_final_project/core/constant/app_images.dart';
import 'package:depi_final_project/core/routes/navigation.dart';
import 'package:depi_final_project/core/routes/routes.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';
import 'package:depi_final_project/features/auth/data/services/firestore_service.dart';
import 'package:depi_final_project/features/gamification/cubit/gamification_cubit.dart';
import 'package:depi_final_project/features/gamification/cubit/gamification_state.dart';
import 'package:depi_final_project/features/gamification/data/services/gamification_service.dart';
import 'package:depi_final_project/features/profile/widgets/profile_menu_tile.dart';
import 'package:depi_final_project/features/profile/widgets/profile_state_item.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirestoreService firestoreService = FirestoreService();

  late Future<UserModel> userFuture;

  @override
  void initState() {
    super.initState();
    userFuture = loadUser();
  }

  Future<UserModel> loadUser() async {
    final user = await firestoreService.getCurrentUser();

    if (mounted) {
      context.read<GamificationCubit>().loadProgress(user.uid);
    }

    return user;
  }

  Future<void> openSettings() async {
    await pushTo(context, Routes.settings);

    if (!mounted) return;

    setState(() {
      userFuture = loadUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          AppImages.logoWithIcon,
          height: 35,
        ),
        titleSpacing: -60,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            onPressed: openSettings,
            icon: const Icon(Icons.settings),
          ),
          Gap(8),
        ],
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
          child: FutureBuilder<UserModel>(
            future: userFuture,
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.tertiaryColor,
                  ),
                );
              }

              if (userSnapshot.hasError || !userSnapshot.hasData) {
                return Center(
                  child: Text(
                    'Unable to load profile data.',
                    style: TextStyle(color: AppColors.whiteColor),
                  ),
                );
              }

              final user = userSnapshot.data!;

              return BlocBuilder<GamificationCubit, GamificationState>(
                builder: (context, state) {
                  final progress = state.progress;

                  if (progress == null) {
                    if (state.status == GamificationStatus.error) {
                      return Center(
                        child: Text(
                          state.errorMessage ?? 'Something went wrong.',
                          style: TextStyle(
                            color: AppColors.whiteColor,
                          ),
                        ),
                      );
                    }

                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.tertiaryColor,
                      ),
                    );
                  }

                  final levelProgress =
                  GamificationService.getLevelProgress(
                    progress.totalXp,
                  );

                  final totalBadges = GamificationService.badges
                      .where((badge) => badge.isEnabled)
                      .length;

                  final unlockedBadges = progress.unlockedBadgeIds
                      .where(
                        (id) => GamificationService.badges.any(
                          (badge) => badge.id == id && badge.isEnabled,
                    ),
                  )
                      .length;

                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        children: [
                          Gap(16),

                          Container(
                            width: 94,
                            height: 94,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.tertiaryColor,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.secondaryColor
                                      .withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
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

                          Gap(10),

                          Text(
                            '@${user.username}',
                            style: TextStyle(
                              color: AppColors.whiteColor,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Gap(4),

                          Text(
                            'Level ${levelProgress.currentLevel}',
                            style: TextStyle(
                              color: AppColors.tertiaryColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),

                          Gap(18),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.outlineColor
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      levelProgress.isMaxLevel
                                          ? 'Maximum Level'
                                          : 'XP to Level ${levelProgress.currentLevel + 1}',
                                      style: TextStyle(
                                        color: AppColors.greyColor,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      levelProgress.isMaxLevel
                                          ? '${levelProgress.totalXp} XP'
                                          : '${levelProgress.xpIntoCurrentLevel} / ${levelProgress.xpRequiredForNextLevel} XP',
                                      style: TextStyle(
                                        color: AppColors.whiteColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),

                                Gap(12),

                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: LinearProgressIndicator(
                                    value: levelProgress.progressPercentage,
                                    minHeight: 8,
                                    backgroundColor: AppColors.surfaceColor,
                                    valueColor: AlwaysStoppedAnimation(
                                      AppColors.tertiaryColor,
                                    ),
                                  ),
                                ),

                                Gap(14),

                                Divider(
                                  color: AppColors.outlineColor
                                      .withValues(alpha: 0.3),
                                  height: 1,
                                ),

                                Gap(12),

                                Row(
                                  children: [
                                    Expanded(
                                      child: ProfileStatItem(
                                        value: '${progress.currentStreak}d',
                                        label: 'Streak',
                                      ),
                                    ),
                                    Expanded(
                                      child: ProfileStatItem(
                                        value:
                                        '${progress.completedQuestCount}',
                                        label: 'Quests',
                                      ),
                                    ),
                                    Expanded(
                                      child: ProfileStatItem(
                                        value:
                                        '$unlockedBadges / $totalBadges',
                                        label: 'Badges',
                                        isHighlighted: true,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          Gap(14),

                          ProfileMenuTile(
                            icon: Icons.military_tech_outlined,
                            title: 'Badge Collection',
                            subtitle:
                            '$unlockedBadges of $totalBadges crests unlocked',
                            onTap: () {
                              pushTo(context, Routes.badges);
                            },
                          ),

                          Gap(8),

                          ProfileMenuTile(
                            icon: Icons.analytics_outlined,
                            title: 'Productivity Statistics',
                            subtitle: 'Category & XP breakdown',
                            onTap: () {
                              pushTo(context, Routes.statistics);
                            },
                          ),

                          Gap(20),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
