import 'package:flutter/material.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import '../../services/friend_firestore_service.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() =>
      _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  List<UserModel> incomingRequests = [];
  List<UserModel> outgoingRequests = [];

  bool isLoading = true;
  final Set<String> processingRequests = {};

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  Future<void> loadRequests() async {
    setState(() {
      isLoading = true;
    });

    try {
      final results = await Future.wait([
        getIncomingRequests(),
        getOutgoingRequests(),
      ]);

      if (!mounted) return;

      setState(() {
        incomingRequests = results[0];
        outgoingRequests = results[1];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> acceptRequest(UserModel user) async {
    if (processingRequests.contains(user.uid)) return;

    setState(() {
      processingRequests.add(user.uid);
    });

    try {
      await acceptFriendRequest(user.uid);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You are now friends with ${user.username}!'),
        ),
      );

      await loadRequests();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          processingRequests.remove(user.uid);
        });
      }
    }
  }

  Future<void> rejectRequest(UserModel user) async {
    if (processingRequests.contains(user.uid)) return;

    setState(() {
      processingRequests.add(user.uid);
    });

    try {
      await rejectFriendRequest(user.uid);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Friend request rejected.'),
        ),
      );

      await loadRequests();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          processingRequests.remove(user.uid);
        });
      }
    }
  }

  Widget buildUserCard(
      UserModel user, {
        required bool isIncoming,
      }) {
    final isProcessing = processingRequests.contains(user.uid);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outlineColor.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primaryColor,
            child: Text(
              user.username.isNotEmpty
                  ? user.username[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: AppColors.whiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: const TextStyle(
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "LV ${user.level}",
                  style: const TextStyle(
                    color: AppColors.greyColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          if (isIncoming) ...[
            IconButton(
              onPressed: isProcessing
                  ? null
                  : () => acceptRequest(user),
              icon: const Icon(
                Icons.check_circle,
                color: AppColors.successColor,
              ),
              tooltip: 'Accept',
            ),
            IconButton(
              onPressed: isProcessing
                  ? null
                  : () => rejectRequest(user),
              icon: const Icon(
                Icons.cancel,
                color: AppColors.errorColor,
              ),
              tooltip: 'Reject',
            ),
          ] else
            const Text(
              'Pending',
              style: TextStyle(
                color: AppColors.tertiaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),

          if (isProcessing)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.tertiaryColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget buildRequestSection({
    required String title,
    required List<UserModel> users,
    required bool isIncoming,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.whiteColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),

        if (users.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: Text(
                isIncoming
                    ? 'No incoming requests.'
                    : 'No outgoing requests.',
                style: const TextStyle(
                  color: AppColors.greyColor,
                ),
              ),
            ),
          )
        else
          ...users.map(
                (user) => buildUserCard(
              user,
              isIncoming: isIncoming,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        title: const Text(
          'Friend Requests',
          style: TextStyle(
            color: AppColors.whiteColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: AppColors.whiteColor,
        ),
        actions: [
          IconButton(
            onPressed: loadRequests,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: AppColors.tertiaryColor,
          ),
        )
            : RefreshIndicator(
          onRefresh: loadRequests,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              buildRequestSection(
                title: 'Incoming Requests',
                users: incomingRequests,
                isIncoming: true,
              ),
              const SizedBox(height: 30),
              buildRequestSection(
                title: 'Outgoing Requests',
                users: outgoingRequests,
                isIncoming: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
