import 'package:depi_final_project/core/routes/auth_refresh_notifier.dart';
import 'package:depi_final_project/features/auth/login/login_screen.dart';
import 'package:depi_final_project/features/auth/register/register_screen.dart';
import 'package:depi_final_project/features/auth/reset_password/forgot_password_screen.dart';
import 'package:depi_final_project/features/dashboard/presentation/dashboard_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/badge_collection_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/level_rewards_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/statistics_screen.dart';
import 'package:depi_final_project/features/welcome/welcome_screen.dart';
import 'package:depi_final_project/core/widgets/app_bottom_navigation.dart';
import 'package:depi_final_project/core/widgets/coming_soon_placeholder.dart';
import 'package:depi_final_project/core/widgets/main_shell_scaffold.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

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

  // --- Main bottom-navigation tabs -------------------------------------
  // Home is [dashboard]. Quests and Challenges use the routes agreed by their
  // owners; Friends and Profile are TEMPORARY until their owners confirm.
  static const String myQuests = '/my-quests';
  static const String friends =
      '/friends'; // TEMPORARY: route not confirmed yet.
  static const String challenges = '/challenges';
  static const String profile =
      '/profile'; // TEMPORARY until Profile is delivered.

  /// Entry screens that a signed-in user should never see.
  static const Set<String> _guestOnly = {welcome, login, register};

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
    // Re-evaluates [redirect] whenever FirebaseAuth sign-in state changes,
    // so a successful login lands on the Dashboard and sign-out leaves it.
    refreshListenable: AuthRefreshNotifier(
      FirebaseAuth.instance.authStateChanges(),
    ),
    redirect: (context, state) {
      final signedIn = FirebaseAuth.instance.currentUser != null;
      final location = state.matchedLocation;
      if (signedIn && _guestOnly.contains(location)) return dashboard;
      if (!signedIn && _authRequired.contains(location)) return welcome;
      return null;
    },
    routes: [
      GoRoute(path: splash, builder: (context, state) => SplashScreen()),
      GoRoute(path: welcome, builder: (context, state) => WelcomeScreen()),
      GoRoute(path: register, builder: (context, state) => RegisterScreen()),
      GoRoute(path: login, builder: (context, state) => LoginScreen()),
      GoRoute(
        path: resetPassword,
        builder: (context, state) => ForgotPasswordScreen(),
      ),
      // ---- Shared bottom-navigation shell: the five main tabs ----------
      // Branch ORDER must match MainTabs.all (app_bottom_navigation.dart):
      // Home, Quests, Friends, Challenges, Profile.
      //
      // To plug in a real screen, replace the ComingSoonPlaceholder in its
      // branch below. Secondary screens that should keep the bottom bar go in
      // the same branch's `routes`; screens that should hide it are declared
      // OUTSIDE this shell (see Statistics / Level Rewards below).
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellScaffold(navigationShell: navigationShell),
        branches: [
          // 0 - Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
              // Not a sixth tab: Badge Collection lives in the Home branch so it
              // keeps the shared bottom bar (as in Figma).
              GoRoute(
                path: badges,
                builder: (context, state) => const BadgeCollectionScreen(),
              ),
            ],
          ),
          // 1 - Quests  (TODO: replace placeholder with MyQuestsScreen)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: myQuests,
                builder: (context, state) => ComingSoonPlaceholder(
                  title: MainTabs.quests.label,
                  icon: MainTabs.quests.icon,
                ),
              ),
            ],
          ),
          // 2 - Friends  (TODO: replace placeholder with FriendsScreen and
          // set the confirmed route in Routes.friends)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: friends,
                builder: (context, state) => ComingSoonPlaceholder(
                  title: MainTabs.friends.label,
                  icon: MainTabs.friends.icon,
                ),
              ),
            ],
          ),
          // 3 - Challenges  (TODO: replace placeholder with ChallengesScreen)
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
          // 4 - Profile  (TODO: replace placeholder with the real ProfileScreen)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: profile,
                builder: (context, state) => ComingSoonPlaceholder(
                  title: MainTabs.profile.label,
                  icon: MainTabs.profile.icon,
                ),
              ),
            ],
          ),
        ],
      ),
      // ---- Outside the shell: no bottom navigation ----------------------
      GoRoute(
        path: statistics,
        builder: (context, state) => StatisticsScreen(),
      ),
      GoRoute(
        path: levelRewards,
        builder: (context, state) => const LevelRewardsScreen(),
      ),
    ],
  );
}
