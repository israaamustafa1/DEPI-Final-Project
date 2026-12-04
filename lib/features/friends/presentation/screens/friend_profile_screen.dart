
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:depi_final_project/core/config/level_config.dart';
import 'package:depi_final_project/features/gamification/data/models/gamification_models.dart';
import 'package:depi_final_project/features/gamification/data/services/gamification_firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:depi_final_project/features/challenges/services/challenge_service.dart';
import 'package:depi_final_project/features/challenges/screens/challenges_screen.dart';


import '../../../auth/data/model/user_model.dart';

class FriendProfileScreen extends StatefulWidget {
  const FriendProfileScreen({
    super.key,
    required this.friend,
  });

  final UserModel friend;

  @override
  State<FriendProfileScreen> createState() =>
      _FriendProfileScreenState();
}

class _FriendProfileScreenState extends State<FriendProfileScreen> {
  final GamificationFirestoreService _gamificationService =
  GamificationFirestoreService();

  late Future<GamificationProgress> _progressFuture;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  void _loadProgress() {
    _progressFuture =
        _gamificationService.getProgress(widget.friend.uid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceColor,

      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        title: const Text('Cosmic Profile'),
      ),

      body: FutureBuilder<GamificationProgress>(
        future: _progressFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Could not load friend progress.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.whiteColor,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.tertiaryColor,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(height: 15),

                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _loadProgress();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final progress =
              snapshot.data ?? const GamificationProgress();

          // Calculate level using the project's LevelConfig.
          final currentLevel =
          LevelConfig.calculateLevel(progress.totalXp);

          final previousLevelXp =
          LevelConfig.getPreviousLevelXp(currentLevel);

          final nextLevelXp =
          LevelConfig.getNextLevelXp(currentLevel);

          // Calculate XP progress inside the current level.
          final double xpPercentage;

          if (nextLevelXp == null) {
            xpPercentage = 1.0;
          } else {
            final requiredXp = nextLevelXp - previousLevelXp;

            xpPercentage = requiredXp <= 0
                ? 1.0
                : ((progress.totalXp - previousLevelXp) /
                requiredXp)
                .clamp(0.0, 1.0)
                .toDouble();
          }

          final xpText = nextLevelXp == null
              ? '${progress.totalXp} XP · Max Level'
              : '${progress.totalXp} / $nextLevelXp XP';

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 20),

              const CircleAvatar(
                radius: 75,
                backgroundColor: AppColors.secondaryColor,
                child: Icon(
                  Icons.person,
                  size: 70,
                  color: AppColors.whiteColor,
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: Text(
                  widget.friend.username,
                  style: const TextStyle(
                    color: AppColors.whiteColor,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Center(
                child: Text(
                  'Level $currentLevel',
                  style: const TextStyle(
                    color: AppColors.lavenderColor,
                    fontSize: 18,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerColor,
                  borderRadius: BorderRadius.circular(24),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'XP Progress',
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),

                        Flexible(
                          child: Text(
                            xpText,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              color: AppColors.whiteColor,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    LinearProgressIndicator(
                      value: xpPercentage,
                      minHeight: 10,
                      backgroundColor:
                      AppColors.deepIndigoColor,
                      valueColor:
                      const AlwaysStoppedAnimation(
                        AppColors.lavenderColor,
                      ),
                    ),

                    const SizedBox(height: 25),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '🔥 Current Streak',
                                style: TextStyle(
                                  color: AppColors.whiteColor,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                '${progress.currentStreak} Days',
                                style: const TextStyle(
                                  color: AppColors.tertiaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '🏆 Badges Earned',
                                style: TextStyle(
                                  color: AppColors.whiteColor,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                '${progress.unlockedBadgeIds.length}',
                                style: const TextStyle(
                                  color: AppColors.tertiaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Highlighted Badges',
                style: TextStyle(
                  color: AppColors.whiteColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              if (progress.unlockedBadgeIds.isEmpty)
                const Text(
                  'No badges unlocked yet.',
                  style: TextStyle(
                    color: AppColors.tertiaryColor,
                  ),
                )
              else
                Text(
                  '${progress.unlockedBadgeIds.length} badges unlocked',
                  style: const TextStyle(
                    color: AppColors.tertiaryColor,
                  ),
                ),

              const SizedBox(height: 40),
ElevatedButton.icon(
  onPressed: () {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in first.'),
        ),
      );
      return;
    }

    if (currentUser.uid == widget.friend.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You cannot challenge yourself.'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChallengesScreen(
          currentUserId: currentUser.uid,
          challengeService: ChallengeService(),
        ),
      ),
    );
  },
  icon: const Icon(Icons.flash_on),
  label: const Text('Challenge Friend'),
  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF5A35A6),
    foregroundColor: AppColors.whiteColor,
    minimumSize: const Size(
      double.infinity,
      55,
    ),
  ),
),
            ],
          );
        },
      ),
    );
  }
}
