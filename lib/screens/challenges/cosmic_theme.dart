import 'package:flutter/material.dart';

class CosmicTheme {
  static const Color deepSpace = Color(0xFF120A2A);
  static const Color nebula = Color(0xFF2A1454);
  static const Color violet = Color(0xFF7B3FE4);
  static const Color lavender = Color(0xFFB18CFF);
  static const Color starPink = Color(0xFFE06CFF);
  static const Color starGold = Color(0xFFFFD166);
  static const Color cardSurface = Color(0xFF221344);

  static const LinearGradient background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [deepSpace, nebula, deepSpace],
  );

  static const LinearGradient accent = LinearGradient(
    colors: [violet, starPink],
  );

  static BoxDecoration backgroundDecoration() =>
      const BoxDecoration(gradient: background);

  static TextStyle title(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          );

  static TextStyle subtitle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: lavender,
          );

  static InputDecoration inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: lavender),
        filled: true,
        fillColor: cardSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );

  static Widget gradientButton({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
  }) {
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: accent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon ?? Icons.bolt, color: Colors.white),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
