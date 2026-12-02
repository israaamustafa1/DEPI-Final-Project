import 'package:flutter/material.dart';

import '../../services/challenge_service.dart';
import '../../services/challenge_stubs.dart';
import 'cosmic_theme.dart';

class CreateChallengeScreen extends StatefulWidget {
  final String currentUserId;
  final ChallengeService challengeService;

  final MockFriendsService friendsService;

  const CreateChallengeScreen({
    super.key,
    required this.currentUserId,
    required this.challengeService,
    MockFriendsService? friendsService,
  }) : friendsService = friendsService ?? const MockFriendsService();

  @override
  State<CreateChallengeScreen> createState() => _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends State<CreateChallengeScreen> {
  late Future<List<FriendEntry>> _friendsFuture;
  FriendEntry? _selected;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _friendsFuture = widget.friendsService.getFriends(widget.currentUserId);
  }

  Future<void> _create() async {
    final friend = _selected;
    if (friend == null || _creating) return;
    setState(() => _creating = true);
    try {
      await widget.challengeService.createChallenge(
        creatorId: widget.currentUserId,
        opponentId: friend.uid,
        isFriend: (opponentId) async {
          final friends =
              await widget.friendsService.getFriends(widget.currentUserId);
          return friends.any((f) => f.uid == opponentId);
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Challenge started! 3 days, go!')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Create Challenge'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: CosmicTheme.backgroundDecoration(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Pick a friend', style: CosmicTheme.title(context)),
                const SizedBox(height: 4),
                Text(
                  'The challenge lasts 3 days and starts right away. '
                  'Only XP earned during those 3 days counts.',
                  style: CosmicTheme.subtitle(context),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: FutureBuilder<List<FriendEntry>>(
                    future: _friendsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Could not load friends.',
                              style: CosmicTheme.subtitle(context)),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }
                      final friends = snapshot.data!;
                      if (friends.isEmpty) {
                        return Center(
                          child: Text(
                            'You need friends first. Add friends, then come back!',
                            style: CosmicTheme.subtitle(context),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      return ListView.separated(
                        itemCount: friends.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final f = friends[i];
                          final selected = _selected?.uid == f.uid;
                          return Card(
                            color: selected
                                ? CosmicTheme.violet
                                : CosmicTheme.cardSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: CosmicTheme.nebula,
                                child: Text(
                                  f.username.isNotEmpty
                                      ? f.username[0].toUpperCase()
                                      : '?',
                                  style:
                                      const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(
                                f.username,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600),
                              ),
                              trailing: selected
                                  ? const Icon(Icons.check_circle,
                                      color: Colors.white)
                                  : const Icon(Icons.circle_outlined,
                                      color: CosmicTheme.lavender),
                              onTap: () =>
                                  setState(() => _selected = f),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                CosmicTheme.gradientButton(
                  label: _creating
                      ? 'Starting...'
                      : 'Start 3-Day Challenge',
                  icon: Icons.flag,
                  onPressed:
                      (_selected == null || _creating) ? null : _create,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
