import 'package:flutter/material.dart';

const diaryCream = Color(0xFFF8F4EC);
const diaryPaper = Color(0xFFFFFEFB);
const diaryLavender = Color(0xFFD8CFEA);
const diaryInk = Color(0xFF403C46);
const diaryMuted = Color(0xFF77717C);
const diarySage = Color(0xFFDCE6D8);
const diaryRose = Color(0xFFEBCBC5);

ThemeData buildDiaryTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: diaryLavender,
    brightness: Brightness.light,
    surface: diaryCream,
  ).copyWith(
    primary: const Color(0xFF75658F),
    secondary: const Color(0xFF8A9B82),
    error: const Color(0xFFB75655),
    surface: diaryCream,
    onSurface: diaryInk,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: diaryCream,
    appBarTheme: const AppBarTheme(
      backgroundColor: diaryCream,
      foregroundColor: diaryInk,
      centerTitle: false,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: diaryPaper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE9E2D9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF9A89B5), width: 1.5),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: diaryInk,
        fontFamily: 'Georgia',
        fontWeight: FontWeight.w600,
      ),
      titleLarge: TextStyle(
        color: diaryInk,
        fontFamily: 'Georgia',
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(color: diaryInk, height: 1.45),
      bodyMedium: TextStyle(color: diaryMuted, height: 1.4),
    ),
  );
}