import 'package:depi_final_project/features/welcome/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class Routes {
  static const String splash = '/';
  static const String welcome = '/welcome';




  static final routes = GoRouter(
      navigatorKey: navigatorKey,
      routes: [
        GoRoute (path: splash , builder: (context , state) => SplashScreen()),
        GoRoute (path: welcome , builder: (context , state) => WelcomeScreen()),
      ]
  );
}