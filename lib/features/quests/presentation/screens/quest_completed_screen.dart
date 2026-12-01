
import 'package:flutter/material.dart';
import 'package:depi_final_project/component/buttons/main_button.dart';

class QuestCompletedScreen extends StatelessWidget {
  final String questTitle;
  final int xpEarned;
  final int level;
  final int currentLevelXp;
  final int? xpForNextLevel;
  final bool leveledUp;
  final VoidCallback onContinue;

  const QuestCompletedScreen({
    super.key,
    required this.questTitle,
    required this.xpEarned,
    required this.level,
    required this.currentLevelXp,
    required this.xpForNextLevel,
    required this.leveledUp,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMaxLevel = xpForNextLevel == null ||
        xpForNextLevel! <= 0;

    final double progress = isMaxLevel
        ? 1.0
        : (currentLevelXp / xpForNextLevel!).clamp(0.0, 1.0);

    final int remainingXp = isMaxLevel
        ? 0
        : (xpForNextLevel! - currentLevelXp).clamp(0, xpForNextLevel!);

    return Scaffold(
      backgroundColor: const Color(0xFF17152D),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF211B3D),
              Color(0xFF17152D),
              Color(0xFF17152D),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned(
                top: 120,
                left: 75,
                child: _StarDot(),
              ),
              const Positioned(
                top: 260,
                right: 70,
                child: _StarDot(),
              ),
              const Positioned(
                top: 545,
                left: 105,
                child: _StarDot(),
              ),
              const Positioned(
                bottom: 210,
                right: 35,
                child: _StarDot(),
              ),

              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 55),

                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF351080),
                          border: Border.all(
                            color: const Color(0xFFB58AFF),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF8747FF)
                                  .withValues(alpha: 0.35),
                              blurRadius: 25,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      const SizedBox(height: 26),

                      const Text(
                        'QUEST COMPLETED',
                        style: TextStyle(
                          color: Color(0xFFB6A6E4),
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        leveledUp
                            ? 'Level $level Reached!'
                            : 'Quest Completed!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        questTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFD0C6E8),
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 26),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF30166B)
                              .withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: const Color(0xFF7650B5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'XP Earned',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '+$xpEarned XP',
                                  style: const TextStyle(
                                    color: Color(0xFFC39AFF),
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            Row(
                              children: [
                                const Text(
                                  'Level Progress',
                                  style: TextStyle(
                                    color: Color(0xFFD0C6E8),
                                    fontSize: 12,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  isMaxLevel
                                      ? 'MAX LEVEL'
                                      : '$currentLevelXp / $xpForNextLevel XP',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 9),

                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor:
                                    const Color(0xFF554078),
                                valueColor:
                                    const AlwaysStoppedAnimation(
                                  Color(0xFFC09AFF),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            Text(
                              isMaxLevel
                                  ? 'You have reached the highest level!'
                                  : '$remainingXp XP to the next level',
                              style: const TextStyle(
                                color: Color(0xFFC0B9D2),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 35),

                      MainButtons(
                        text: 'Continue',
                        height: 48,
                        bgColor: const Color(0xFF6336B5),
                        textColor: Colors.white,
                        bRadius: 13,
                        onPressed: onContinue,
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarDot extends StatelessWidget {
  const _StarDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: 3,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.35),
        shape: BoxShape.circle,
      ),
    );
  }
}
