import 'package:depi_final_project/features/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Splash screen shows the RAVEX brand', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text('RAVEX'), findsOneWidget);
    expect(find.text('Level Up Your Life'), findsOneWidget);

    // Drop the splash before its timer calls GoRouter. MyApp is not pumped
    // here because that reads Firebase Auth before Firebase is initialized.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
