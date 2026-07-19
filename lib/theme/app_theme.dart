import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const midnight = Color(0xFF07111F);
  static const surface = Color(0xFF101D2E);
  static const raisedSurface = Color(0xFF17263A);
  static const offWhite = Color(0xFFF4F6FB);
  static const muted = Color(0xFFA9B6CA);
  static const border = Color(0xFF40516A);
  static const accent = Color(0xFF7C83FD);
  static const feedbackGray = Color(0xFF394655);
  static const feedbackGreen = Color(0xFF538D4E);
  static const feedbackYellow = Color(0xFFB59F3B);

  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: accent,
      onPrimary: Color(0xFF090D2C),
      secondary: Color(0xFF9EA5FF),
      onSecondary: Color(0xFF090D2C),
      surface: surface,
      onSurface: offWhite,
      error: Color(0xFFFF7F8A),
      onError: Color(0xFF330008),
      outline: border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: midnight,
      fontFamily: 'sans-serif',
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displaySmall: base.textTheme.displaySmall?.copyWith(
          color: offWhite,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.2,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          color: offWhite,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(color: muted),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: const TextStyle(color: muted),
        floatingLabelStyle: const TextStyle(color: Color(0xFFC3C7FF)),
        hintStyle: const TextStyle(color: Color(0xFF77869C)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFF7F8A)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFC3C7FF),
          minimumSize: const Size(48, 44),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: const Color(0xFF25354B),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: offWhite),
      ),
    );
  }
}
