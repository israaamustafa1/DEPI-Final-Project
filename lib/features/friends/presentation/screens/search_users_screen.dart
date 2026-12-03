import 'dart:async';
import 'package:flutter/material.dart';
import 'package:depi_final_project/features/auth/data/model/user_model.dart';
import 'package:depi_final_project/component/buttons/main_button.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import '../../services/friend_firestore_service.dart';

class SearchUsersScreen extends StatefulWidget {
  const SearchUsersScreen({super.key});

  @override
  State<SearchUsersScreen> createState() => _SearchUsersScreenState();
}

class _SearchUsersScreenState extends State<SearchUsersScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  List<UserModel> _users = [];
  final Map<String, String> _statuses = {};
  final Set<String> _sendingRequests = {};

  bool _isLoading = false;
  String? _errorMessage;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    if (value.trim().isEmpty) {
      setState(() {
        _users = [];
        _statuses.clear();
        _errorMessage = null;
        _isLoading = false;
      });
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 400),
          () => _searchUsers(value),
    );
  }

  Future<void> _searchUsers(String value) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await searchUsers(value);

      final statuses = <String, String>{};

      for (final user in results) {
        statuses[user.uid] = await getFriendshipStatus(user.uid);
      }

      if (!mounted) return;

      setState(() {
        _users = results;
        _statuses
          ..clear()
          ..addAll(statuses);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _sendRequest(UserModel user) async {
    if (_sendingRequests.contains(user.uid)) return;

    setState(() {
      _sendingRequests.add(user.uid);
    });

    try {
      await sendFriendRequest(user.uid);

      if (!mounted) return;

      setState(() {
        _statuses[user.uid] = 'request_sent';
        _sendingRequests.remove(user.uid);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Friend request sent successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _sendingRequests.remove(user.uid);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );

      // Refresh the relationship status in case it changed.
      try {
        final status = await getFriendshipStatus(user.uid);
        if (!mounted) return;

        setState(() {
          _statuses[user.uid] = status;
        });
      } catch (_) {}
    }
  }

  String _buttonText(String? status) {
    switch (status) {
      case 'friends':
        return 'Friends';
      case 'request_sent':
        return 'Request Sent';
      case 'request_received':
        return 'Respond';
      default:
        return 'Add Friend';
    }
  }

  Widget _buildUserCard(UserModel user) {
    final status = _statuses[user.uid] ?? 'none';
    final isSending = _sendingRequests.contains(user.uid);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
            radius: 24,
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "LV ${user.level}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.greyColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          SizedBox(
            width: 112,
            child: MainButtons(
              text: isSending ? 'Sending...' : _buttonText(status),
              width: 112,
              height: 38,
              fontSize: 11,
              onPressed: status == 'none' && !isSending
                  ? () => _sendRequest(user)
                  : () {
                if (status == 'request_received') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Open Friend Requests to respond.',
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        title: const Text(
          'Search Friends',
          style: TextStyle(
            color: AppColors.whiteColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: AppColors.whiteColor,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: const TextStyle(
                  color: AppColors.whiteColor,
                ),
                decoration: InputDecoration(
                  hintText: 'Search by username...',
                  hintStyle: const TextStyle(
                    color: AppColors.greyColor,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.tertiaryColor,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceContainerColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Expanded(
                child: _isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.tertiaryColor,
                  ),
                )
                    : _errorMessage != null
                    ? Center(
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.errorColor,
                    ),
                  ),
                )
                    : _searchController.text.trim().isEmpty
                    ? const Center(
                  child: Text(
                    'Search for users by username',
                    style: TextStyle(
                      color: AppColors.greyColor,
                    ),
                  ),
                )
                    : _users.isEmpty
                    ? const Center(
                  child: Text(
                    'No users found.',
                    style: TextStyle(
                      color: AppColors.greyColor,
                    ),
                  ),
                )
                    : ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    return _buildUserCard(
                      _users[index],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
