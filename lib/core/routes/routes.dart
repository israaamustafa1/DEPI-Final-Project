
import 'package:depi_final_project/core/routes/auth_refresh_notifier.dart';
import 'package:depi_final_project/features/auth/login/login_screen.dart';
import 'package:depi_final_project/features/auth/register/register_screen.dart';
import 'package:depi_final_project/features/auth/reset_password/forgot_password_screen.dart';
import 'package:depi_final_project/features/dashboard/presentation/dashboard_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/badge_collection_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/level_rewards_screen.dart';
import 'package:depi_final_project/features/gamification/presentation/screens/statistics_screen.dart';
import 'package:depi_final_project/features/quests/presentation/screens/my_quests_screen.dart';
import 'package:depi_final_project/features/welcome/welcome_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
        path: dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: statistics,
        builder: (context, state) => const StatisticsScreen(),
      ),
      GoRoute(
        path: badges,
        builder: (context, state) => const BadgeCollectionScreen(),
      ),
      GoRoute(
        path: levelRewards,
        builder: (context, state) => const LevelRewardsScreen(),
      ),
      GoRoute(
        path: myQuests,
        builder: (context, state) => MyQuestsScreen(),
      ),
    ],
  );
}
