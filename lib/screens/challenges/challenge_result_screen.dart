import 'package:flutter/material.dart';

import '../../models/challenge.dart';
import 'cosmic_theme.dart';

class ChallengeResultScreen extends StatelessWidget {
  final Challenge challenge;
  final String currentUserId;

  const ChallengeResultScreen({
    super.key,
    required this.challenge,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final myXP = challenge.xpFor(currentUserId);
    final theirXP = challenge.xpAgainst(currentUserId);

    final bool isTie = challenge.isTie;
    final bool iWon =
        !isTie && challenge.winnerId == currentUserId;

    final String headline;
    final IconData icon;
    final Color iconColor;
    if (isTie) {
      headline = "It's a tie!";
      icon = Icons.handshake;
      iconColor = CosmicTheme.lavender;
    } else if (iWon) {
      headline = 'You won!';
      icon = Icons.emoji_events;
      iconColor = CosmicTheme.starGold;
    } else {
      headline = 'You lost this one';
      icon = Icons.sentiment_dissatisfied;
      iconColor = CosmicTheme.starPink;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Challenge Result'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: CosmicTheme.backgroundDecoration(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Icon(icon, size: 96, color: iconColor),
                const SizedBox(height: 16),
                Text(
                  headline,
                  style: CosmicTheme.title(context)
                      .copyWith(fontSize: 32),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'The 3-day challenge is over.',
                  style: CosmicTheme.subtitle(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Card(
                  color: CosmicTheme.cardSurface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _FinalScore(label: 'You', xp: myXP),
                        const Text('vs',
                            style:
                                TextStyle(color: CosmicTheme.lavender)),
                        _FinalScore(
                          label:
                              challenge.opponentOf(currentUserId),
                          xp: theirXP,
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                CosmicTheme.gradientButton(
                  label: 'Back to Challenges',
                  icon: Icons.arrow_back,
                  onPressed: () =>
                      Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FinalScore extends StatelessWidget {
  final String label;
  final int xp;
  const _FinalScore({required this.label, required this.xp});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: CosmicTheme.subtitle(context),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          '$xp',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text('XP', style: CosmicTheme.subtitle(context)),
      ],
    );
  }
}
