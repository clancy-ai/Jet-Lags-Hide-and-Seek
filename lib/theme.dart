import 'package:flutter/material.dart';

/// Colours matched to the approved mockups.
abstract final class AppColors {
  static const navy = Color(0xFF0D1426);
  static const card = Color(0xFF18223A);
  static const card2 = Color(0xFF1F2B48);
  static const yellow = Color(0xFFFFC928);
  static const teal = Color(0xFF2DD4BF);
  static const red = Color(0xFFF87171);
  static const grey = Color(0xFF94A3B8);
  static const curseBg = Color(0xFF261020);
}

ThemeData appTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
    scaffoldBackgroundColor: AppColors.navy,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.yellow,
      secondary: AppColors.teal,
      error: AppColors.red,
      surface: AppColors.card,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.navy,
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 17, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.card2,
      labelStyle: const TextStyle(fontFamily: 'Roboto', color: AppColors.yellow),
      side: BorderSide.none,
    ),
  );
}
