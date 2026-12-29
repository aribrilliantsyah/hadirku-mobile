import 'package:flutter/material.dart';

/// Brand and semantic color tokens from design/DESIGN.md and design/hadirku-mobile.figcraft.
abstract final class HadirkuColors {
  static const blue = Color(0xFF1A54E6);
  static const blueInk = Color(0xFF123FB0);
  static const blueSoft = Color(0xFFE6EDFD);
  static const blueMutedText = Color(0xFFD6E2FC);
  static const blueLightAccent = Color(0xFF9EB5F5);

  static const ink = Color(0xFF0E1627);
  static const muted = Color(0xFF566174);
  static const neutralText = Color(0xFF3D4A5E);
  static const mist = Color(0xFFF1F4F9);
  static const line = Color(0xFFDCE2EC);
  static const subtleLine = Color(0xFFEEF1F6);
  static const track = Color(0xFFE7EBF1);
  static const mapSurface = Color(0xFFE3E8F0);
  static const checkboxBorder = Color(0xFFB9C3D3);

  static const late = Color(0xFF9A4A00);
  static const lateSoft = Color(0xFFFDF0DC);

  static const error = Color(0xFFB4232B);
  static const errorSoft = Color(0xFFFBE5E6);

  static const white = Color(0xFFFFFFFF);
}

/// Shared spacing and radius constants matching design/DESIGN.md & FigCraft.
abstract final class HadirkuMetrics {
  static const double screenHorizontal = 24;
  static const double screenTop = 8;
  static const double screenBottom = 24;
  static const double sectionGap = 16;
  static const double formGap = 12;

  static const double heroRadius = 16;
  static const double heroPadding = 20;
  static const double cardRadius = 14;
  static const double attendanceCardRadius = 12;
  static const double cardPadding = 16;
  static const double rowVerticalPadding = 14;
  static const double buttonRadius = 10;
  static const double buttonHeight = 44;
  static const double heroButtonHeight = 46;
  static const double inputRadius = 10;
  static const double badgeRadius = 6;
  static const double chipRadius = 9;
}

/// Builds the light-only Hadirku theme.
ThemeData buildHadirkuTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HadirkuColors.blue,
      primary: HadirkuColors.blue,
      surface: HadirkuColors.white,
      error: HadirkuColors.error,
    ),
    scaffoldBackgroundColor: HadirkuColors.mist,
    fontFamily: 'Inter',
    dividerColor: HadirkuColors.line,
    appBarTheme: const AppBarTheme(
      backgroundColor: HadirkuColors.mist,
      foregroundColor: HadirkuColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: HadirkuColors.ink,
      contentTextStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: HadirkuColors.white,
      ),
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.fromLTRB(24, 16, 24, 84),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
