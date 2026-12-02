import 'package:depi_final_project/core/routes/routes.dart';
import 'package:depi_final_project/features/auth/cubit/auth_cubit.dart';
import 'package:depi_final_project/features/gamification/cubit/gamification_cubit.dart';
import 'package:depi_final_project/features/gamification/presentation/gamification_host.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';
import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        // App-wide so Quest Management can call completeQuest from any screen
        // and the Level Up dialog can appear wherever the user is.
        BlocProvider(create: (context) => GamificationCubit()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: Routes.routes,
        theme: AppTheme.darkTheme,
        builder: (context, child) =>
            GamificationHost(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
