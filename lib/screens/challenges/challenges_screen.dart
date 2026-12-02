import 'package:flutter/material.dart';

import '../../models/challenge.dart';
import '../../services/challenge_service.dart';
import 'challenge_details_screen.dart';
import 'create_challenge_screen.dart';
import 'cosmic_theme.dart';
import 'challenge_notifications_screen.dart';
class ChallengesScreen extends StatelessWidget {
  final String currentUserId;
  final ChallengeService challengeService;

  const ChallengesScreen({
    super.key,
    required this.currentUserId,
    required this.challengeService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Challenges'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
  IconButton(
    icon: const Icon(Icons.notifications),
    onPressed: () {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChallengeNotificationsScreen(
            currentUserId: currentUserId,
          ),
        ),
      );
    },
  ),
],
      ),
      body: Container(
        decoration: CosmicTheme.backgroundDecoration(),
        child: SafeArea(
          child: StreamBuilder<List<Challenge>>(
            stream: challengeService.getActiveChallenges(currentUserId),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text('Something went wrong: ${snapshot.error}',
                      style: CosmicTheme.subtitle(context)),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final challenges = snapshot.data!;
              if (challenges.isEmpty) {
                return _EmptyState(
                  onCreate: () => _openCreate(context),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: challenges.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _ChallengeCard(
                  challenge: challenges[i],
                  currentUserId: currentUserId,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChallengeDetailsScreen(
                        challengeId: challenges[i].challengeId,
                        currentUserId: currentUserId,
                        challengeService: challengeService,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreate(context),
        backgroundColor: CosmicTheme.violet,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Challenge',
            style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _openCreate(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreateChallengeScreen(
          currentUserId: currentUserId,
          challengeService: challengeService,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreate;
  const _EmptyState({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.rocket_launch,
                size: 72, color: CosmicTheme.lavender),
            const SizedBox(height: 16),
            Text('No active challenges yet',
                style: CosmicTheme.title(context)),
            const SizedBox(height: 8),
            Text(
              'Challenge a friend to a 3-day XP race!',
              style: CosmicTheme.subtitle(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CosmicTheme.gradientButton(
              label: 'Start a Challenge',
              icon: Icons.flag,
              onPressed: onCreate,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final Challenge challenge;
  final String currentUserId;
  final VoidCallback onTap;

  const _ChallengeCard({
    required this.challenge,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final myXP = challenge.xpFor(currentUserId);
    final theirXP = challenge.xpAgainst(currentUserId);
    final remaining = challenge.endDate.difference(DateTime.now());
    final remainingText = remaining.isNegative
        ? 'Ended'
        : '${remaining.inDays}d ${remaining.inHours % 24}h left';

    return Card(
      color: CosmicTheme.cardSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt, color: CosmicTheme.starGold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You vs ${challenge.opponentOf(currentUserId)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(remainingText,
                      style: const TextStyle(color: CosmicTheme.lavender)),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (myXP + theirXP) == 0
                      ? 0.5
                      : myXP / (myXP + theirXP),
                  minHeight: 10,
                  backgroundColor: CosmicTheme.starPink.withOpacity(0.35),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      CosmicTheme.violet),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('You: $myXP XP',
                      style: const TextStyle(color: Colors.white)),
                  Text('Friend: $theirXP XP',
                      style: const TextStyle(color: CosmicTheme.lavender)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
