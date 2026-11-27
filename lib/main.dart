import 'package:depi_final_project/core/routes/routes.dart';
import 'package:flutter/material.dart';
import 'utils/theme.dart';

Future<void> main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: Routes.routes,
      theme: AppTheme.darkTheme,
    );
  }
}