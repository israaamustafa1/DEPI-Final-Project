
import 'package:depi_final_project/core/routes/auth_refresh_notifier.dart';
import 'package:depi_final_project/features/auth/login/login_screen.dart';
import 'package:depi_final_project/features/auth/register/register_screen.dart';
import 'package:depi_final_project/features/auth/reset_password/forgot_password_screen.dart';
import 'package:depi_final_project/features/dashboard/presentation/dashboard_screen.dart';
import 'package:depi_final_project/features/friends/presentation/screens/friends_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/badge_collection_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/level_rewards_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/statistics_screen.dart';
import 'package:depi_final_project/features/profile/screens/edit_profile_screen.dart';
import 'package:depi_final_project/features/profile/screens/profile_screen.dart';
import 'package:depi_final_project/features/profile/screens/settings_screen.dart';
import 'package:depi_final_project/features/profile/screens/update_password_screen.dart';
import 'package:depi_final_project/features/quests/presentation/screens/my_quests_screen.dart';
import 'package:depi_final_project/features/welcome/welcome_screen.dart';
import 'package:depi_final_project/core/widgets/app_bottom_navigation.dart';
import 'package:depi_final_project/core/widgets/coming_soon_placeholder.dart';
import 'package:depi_final_project/core/widgets/main_shell_scaffold.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/model/user_model.dart';
import '../../features/friends/presentation/screens/friend_profile_screen.dart';
import '../../features/friends/presentation/screens/friend_requests_screen.dart';
import '../../features/friends/presentation/screens/search_users_screen.dart';
import '../../features/splash/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

class Routes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String register = '/register';
  static const String login = '/login';
  static const String resetPassword = '/resetPassword';

  static const String dashboard = '/dashboard';
  static const String statistics = '/statistics';
  static const String badges = '/badges';
  static const String levelRewards = '/levelRewards';

  static const String myQuests = '/my-quests';
  static const String challenges = '/challenges';
  static const String profile = '/profile';
  static const String editProfile = '/editProfile';
  static const String settings = '/settings';
  static const String updatePassword = '/updatePassword';

  static const String friends = '/friends';
  static const String searchUsers = '/searchUsers';
  static const String friendRequests = '/friendRequests';
  static const String friendProfile = '/friendProfile';



  /// Entry screens that a signed-in user should never see.
  static const Set<String> _guestOnly = {
    welcome,
    login,
    register,
  };

  /// Screens that need an authenticated user.
  static const Set<String> _authRequired = {
    dashboard,
    statistics,
    badges,
    levelRewards,
    myQuests,
    friends,
    challenges,
    profile,
  };

  static final routes = GoRouter(
    navigatorKey: navigatorKey,

    // Re-evaluates redirect whenever FirebaseAuth sign-in state changes.
    refreshListenable: AuthRefreshNotifier(
      FirebaseAuth.instance.authStateChanges(),
    ),

    redirect: (context, state) {
      final signedIn = FirebaseAuth.instance.currentUser != null;
      final location = state.matchedLocation;

      if (signedIn && _guestOnly.contains(location)) {
        return dashboard;
      }

      if (!signedIn && _authRequired.contains(location)) {
        return welcome;
      }

      return null;
    },

    routes: [
      GoRoute(
        path: splash,
        builder: (context, state) => SplashScreen(),
      ),
      GoRoute(
        path: welcome,
        builder: (context, state) => WelcomeScreen(),
      ),
      GoRoute(
        path: register,
        builder: (context, state) => RegisterScreen(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        path: resetPassword,
        builder: (context, state) => ForgotPasswordScreen(),
      ),

      GoRoute(
        path: settings ,
        builder: (context, state) => SettingsScreen(),
      ),

      GoRoute(
        path: updatePassword ,
        builder: (context, state) => UpdatePasswordScreen(),
      ),

      GoRoute(
        path: editProfile ,
        builder: (context, state) => EditProfileScreen(),
      ),

      GoRoute(
        path: searchUsers,
        builder: (context, state) => const SearchUsersScreen(),
      ),

      GoRoute(
        path: friendRequests,
        builder: (context, state) => const FriendRequestsScreen(),
      ),

      GoRoute(
        path: friendProfile,
        builder: (context, state) {
          final friend = state.extra as UserModel;

          return FriendProfileScreen(
            friend: friend,
          );
        },
      ),

      // Main bottom-navigation shell:
      // Home, Quests, Friends, Challenges, Profile.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScaffold(
            navigationShell: navigationShell,
          );
        },
        branches: [
          // 0 - Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
              GoRoute(
                path: badges,
                builder: (context, state) =>
                    const BadgeCollectionScreen(),
              ),

              GoRoute(
                path: Routes.editProfile,
                builder: (context, state) => const EditProfileScreen(),
              ),
            ],
          ),

          // 1 - Quests
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: myQuests,
                builder: (context, state) => MyQuestsScreen(),
              ),
            ],
          ),

          // 2 - Friends
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: friends,
                builder: (context, state) => FriendsScreen(),
              ),
            ],
          ),

          // 3 - Challenges
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: challenges,
                builder: (context, state) => ComingSoonPlaceholder(
                  title: MainTabs.challenges.label,
                  icon: MainTabs.challenges.icon,
                ),
              ),
            ],
          ),

          // 4 - Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: profile,
                builder: (context, state) => ProfileScreen(),
              ),
            ],
          ),


        ],
      ),

      // Screens outside the bottom-navigation shell.
      GoRoute(
        path: statistics,
        builder: (context, state) => const StatisticsScreen(),
      ),
      GoRoute(
        path: levelRewards,
        builder: (context, state) => const LevelRewardsScreen(),
      ),
    ],
  );
}
