import 'package:depi_final_project/features/auth/cubit/auth_cubit.dart';
import 'package:depi_final_project/features/gamification/cubit/gamification_cubit.dart';
import 'package:depi_final_project/features/quests/presentation/screens/my_quests_screen.dart';
import 'package:depi_final_project/firebase_options.dart';
import 'package:depi_final_project/utils/theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

//import 'firebase_options.dart';
//import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
debugPrint(
  'CURRENT USER: ${FirebaseAuth.instance.currentUser?.uid}',
);
  runApp(const QuestsTestApp());
}

class QuestsTestApp extends StatelessWidget {
  const QuestsTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => GamificationCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MyQuestsScreen(),
      ),
    );
  }
}