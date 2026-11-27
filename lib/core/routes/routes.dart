import 'package:depi_final_project/features/auth/login/login_screen.dart';
import 'package:depi_final_project/features/auth/register/register_screen.dart';
import 'package:depi_final_project/features/auth/reset_password/forgot_password_screen.dart';
import 'package:depi_final_project/features/welcome/welcome_screen.dart';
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




  static final routes = GoRouter(
      navigatorKey: navigatorKey,
      routes: [
        GoRoute (path: splash , builder: (context , state) => SplashScreen()),
        GoRoute (path: welcome , builder: (context , state) => WelcomeScreen()),
        GoRoute (path: register , builder: (context , state) => RegisterScreen()),
        GoRoute (path: login , builder: (context , state) => LoginScreen()),
        GoRoute (path: resetPassword , builder: (context , state) => ForgotPasswordScreen()),


      ]
  );
}