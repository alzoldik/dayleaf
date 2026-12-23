import 'package:flutter/material.dart';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

abstract final class AppColors {
  static const desk = Color(0xFFE9EDE5);
  static const card = Color(0xFFFBFCF9);
  static const ink = Color(0xFF1D2A24);
  static const soft = Color(0xFF5F6D65);
  static const line = Color(0xFFD3DACE);
  static const cloth = Color(0xFF2F5D4A);
  static const accent = Color(0xFFC9431F);
}

/// The paper of an event and the ink on it.
({Color paper, Color ink}) eventColors(EventTint tint) => switch (tint) {
  EventTint.leaf => (
    paper: const Color(0xFFD5E5CC),
    ink: const Color(0xFF41703A),
  ),
  EventTint.sky => (
    paper: const Color(0xFFD0E2EF),
    ink: const Color(0xFF32668F),
  ),
  EventTint.plum => (
    paper: const Color(0xFFE1D6EC),
    ink: const Color(0xFF6D4E98),
  ),
  EventTint.clay => (
    paper: const Color(0xFFF5D6C9),
    ink: const Color(0xFFA64526),
  ),
  EventTint.sun => (
    paper: const Color(0xFFF6E6B4),
    ink: const Color(0xFF80600B),
  ),
};

/// The lettering of the language on the screen.
extension Letters on BuildContext {
  TextStyle title(
    double size, {
    Color color = AppColors.ink,
    double height = 1.1,
    bool italic = true,
  }) => Lettering.title.style(
    language,
    size,
    color: color,
    // Arabic letters reach further below the line.
    height: language.isArabic ? height * 1.2 : height,
    italic: italic,
  );

  TextStyle plain(double size, {Color? color, double? height, int? weight}) =>
      Lettering.plain.style(
        language,
        size,
        color: color,
        height: height,
        weight: weight,
      );
}

ThemeData appTheme(Language language) => ThemeData(
  colorScheme: const ColorScheme.light(
    primary: AppColors.ink,
    onPrimary: AppColors.card,
    surface: AppColors.card,
    onSurface: AppColors.ink,
    error: AppColors.accent,
  ),
  scaffoldBackgroundColor: AppColors.desk,
  fontFamily: Lettering.plain.family(language),
  fontFamilyFallback: Lettering.plain.partner(language),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: const StadiumBorder(),
      textStyle: Lettering.plain.style(language, 16.5, weight: 700),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      textStyle: Lettering.plain.style(language, 16, weight: 700),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.desk,
    hintStyle: const TextStyle(color: AppColors.soft),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  ),
);
