import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../component/buttons/main_button.dart';
import '../../../../core/routes/routes.dart';
import '../../../../utils/app_colors.dart';
import '../../../auth/data/model/user_model.dart';
import '../../services/friend_firestore_service.dart';
import 'friend_requests_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  List<UserModel> friends = [];
  int requestsCount = 0;

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadFriends();
  }

  Future<void> loadFriends() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        getFriends(),
        getIncomingRequests(),
      ]);

      if (!mounted) return;

      setState(() {
        friends = results[0];
        requestsCount = results[1].length;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Could not load friends. Please try again.';
      });
    }
  }

  Future<void> openRequests() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FriendRequestsScreen(),
      ),
    );

    if (!mounted) return;
    loadFriends();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceColor,

      appBar: AppBar(
        titleSpacing: 20,

        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.secondaryColor.withValues(alpha: 0.5),
                ),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: AppColors.tertiaryColor,
                size: 20,
              ),
            ),

            const SizedBox(width: 10),

            const Text(
              'RAVEX',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              color: AppColors.whiteColor,
              size: 24,
            ),
          ),

          const SizedBox(width: 4),

          IconButton(
            tooltip: 'Profile',
            onPressed: () {},
            icon: const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryColor,
              child: Icon(
                Icons.person,
                color: AppColors.whiteColor,
                size: 20,
              ),
            ),
          ),

          const SizedBox(width: 12),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Friends',
                  style: TextStyle(
                    color: AppColors.whiteColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                TextButton(
                  onPressed: openRequests,
                  child: Row(
                    children: [
                      const Text('Requests'),
                      const SizedBox(width: 6),
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: AppColors.tertiaryColor,
                        child: Text(
                          '$requestsCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 5,),
                IconButton(
                  icon: const Icon(Icons.person_add_alt_1),
                  onPressed: () {
                    context.push(Routes.searchUsers);
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: _buildFriendsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendsList() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              errorMessage!,
              style: const TextStyle(color: AppColors.whiteColor),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: loadFriends,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (friends.isEmpty) {
      return const Center(
        child: Text(
          'No friends yet. Start adding friends!',
          style: TextStyle(
            color: AppColors.whiteColor,
            fontSize: 16,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadFriends,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: friends.length,
        itemBuilder: (context, index) {
          final friend = friends[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.outlineColor,
                width: 0.1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.surfaceContainerColor,
                      child: Icon(
                        Icons.person,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(width: 15),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            friend.username,
                            style: const TextStyle(
                              color: AppColors.whiteColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            "LV  ${friend.level}",
                            style: const TextStyle(
                              color: AppColors.tertiaryColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Expanded(
                      child: MainButtons(
                        text: 'View Profile',
                        height: 40,
                        bgColor: AppColors.surfaceContainerColor,
                        borderColor: AppColors.surfaceContainerColor,
                        bRadius: 12,
                        fontSize: 11,
                        onPressed: () {
                          context.push(
                            Routes.friendProfile,
                            extra: friend,
                          );                        },
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: MainButtons(
                        text: 'Challenge',
                        height: 40,
                        fontSize: 11,
                        bRadius: 12,
                        onPressed: () {
                          // Connect to the Challenges screen.
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
