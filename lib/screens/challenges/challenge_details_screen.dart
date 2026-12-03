import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/challenge.dart';
import '../../services/challenge_service.dart';
import 'challenge_result_screen.dart';
import 'cosmic_theme.dart';

class ChallengeDetailsScreen extends StatefulWidget {
  final String challengeId;
  final String currentUserId;
  final ChallengeService challengeService;

  const ChallengeDetailsScreen({
    super.key,
    required this.challengeId,
    required this.currentUserId,
    required this.challengeService,
  });

  @override
  State<ChallengeDetailsScreen> createState() =>
      _ChallengeDetailsScreenState();
}

class _ChallengeDetailsScreenState extends State<ChallengeDetailsScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _finishIfNeeded(Challenge c) async {
    if (_finishing || c.isCompleted || !c.isExpired(_now)) return;
    _finishing = true;
    try {
      final finished =
          await widget.challengeService.finishChallenge(c.challengeId);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ChallengeResultScreen(
            challenge: finished,
            currentUserId: widget.currentUserId,
          ),
        ),
      );
    } catch (_) {
      _finishing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Challenge Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: CosmicTheme.backgroundDecoration(),
        child: SafeArea(
          child: StreamBuilder<Challenge?>(
            stream:
                widget.challengeService.watchChallenge(widget.challengeId),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text('Something went wrong.',
                      style: CosmicTheme.subtitle(context)),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final c = snapshot.data;
              if (c == null) {
                return Center(
                  child: Text('Challenge not found.',
                      style: CosmicTheme.subtitle(context)),
                );
              }

              WidgetsBinding.instance
                  .addPostFrameCallback((_) => _finishIfNeeded(c));

              if (c.isCompleted) {
                if (!_finishing) {
                  _finishing = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => ChallengeResultScreen(
                          challenge: c,
                          currentUserId: widget.currentUserId,
                        ),
                      ),
                    );
                  });
                }
                return const Center(child: CircularProgressIndicator());
              }

              final myXP = c.xpFor(widget.currentUserId);
              final theirXP = c.xpAgainst(widget.currentUserId);
              final remaining = c.endDate.difference(_now);
              final total = myXP + theirXP;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Text('You vs ${c.opponentOf(widget.currentUserId)}',
                        style: CosmicTheme.title(context),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    _Countdown(remaining:
                        remaining.isNegative ? Duration.zero : remaining),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                            child: _ScoreCard(
                                label: 'You',
                                xp: myXP,
                                highlight: myXP >= theirXP)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _ScoreCard(
                                label: 'Friend',
                                xp: theirXP,
                                highlight: theirXP > myXP)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0.5 : myXP / total,
                        minHeight: 14,
                        backgroundColor:
                            CosmicTheme.starPink.withOpacity(0.35),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            CosmicTheme.violet),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      color: CosmicTheme.cardSurface,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Only XP earned between the start and the end of '
                          'this challenge counts. Finish quests to gain XP '
                          'and pull ahead!',
                          style: CosmicTheme.subtitle(context),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  final Duration remaining;
  const _Countdown({required this.remaining});

  @override
  Widget build(BuildContext context) {
    final d = remaining.inDays;
    final h = remaining.inHours % 24;
    final m = remaining.inMinutes % 60;
    final s = remaining.inSeconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');

    return Column(
      children: [
        Text('Time left', style: CosmicTheme.subtitle(context)),
        const SizedBox(height: 8),
        Text(
          '${d}d ${two(h)}:${two(m)}:${two(s)}',
          style: const TextStyle(
            color: CosmicTheme.starGold,
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String label;
  final int xp;
  final bool highlight;

  const _ScoreCard({
    required this.label,
    required this.xp,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: CosmicTheme.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlight ? CosmicTheme.starGold : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(label, style: CosmicTheme.subtitle(context)),
          const SizedBox(height: 8),
          Text(
            '$xp',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text('XP', style: CosmicTheme.subtitle(context)),
        ],
      ),
    );
  }
}
