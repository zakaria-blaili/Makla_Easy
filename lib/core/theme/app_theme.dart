// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';

class AppTheme {
  // ========== COLORS ==========
  static const Color primaryColor = Color.fromARGB(255, 242, 112, 65);
  static const Color backgroundColor = Color.fromARGB(255, 255, 249, 244);
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.black54;
  static const Color accentColor = Colors.redAccent;

  // 🔥 ADD (no breaking changes)
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkCard = Color(0xFF1E1E1E);
  static const Color darkSurface = Color(0xFF222222);

  // ========== SPACING ==========
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0;
  static const double spacingL = 16.0;
  static const double spacingXL = 20.0;
  static const double spacingXXL = 24.0;

  // ========== BORDER RADIUS ==========
  static const double radiusS = 8.0;
  static const double radiusM = 10.0;
  static const double radiusL = 15.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 25.0;

  // ========== ELEVATION ==========
  static const double elevationNone = 0.0;
  static const double elevationLow = 1.0;
  static const double elevationMedium = 3.0;
  static const double elevationHigh = 5.0;

  // ========== FONT SIZES ==========
  static const double fontSizeXS = 12.0;
  static const double fontSizeS = 14.0;
  static const double fontSizeM = 16.0;
  static const double fontSizeL = 18.0;
  static const double fontSizeXL = 20.0;
  static const double fontSizeXXL = 22.0;
  static const double fontSizeTitle = 24.0;

  // ========== LIGHT THEME ==========
  static final ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: backgroundColor,
    primaryColor: primaryColor,
    cardColor: cardColor,
    appBarTheme: AppBarTheme(
      backgroundColor: primaryColor,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: fontSizeXL,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        textStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: primaryColor),
      ),
      labelStyle: TextStyle(color: primaryColor),
    ),
  );

  // ========== DARK THEME (FIXED) ==========
  static final ThemeData darkTheme = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: darkBackground,
    primaryColor: primaryColor,
    cardColor: darkCard,
    appBarTheme: AppBarTheme(
      backgroundColor: darkBackground, // 🔥 not orange anymore
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: fontSizeXL,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        textStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkSurface, // 🔥 key fix

      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: primaryColor),
      ),

      labelStyle: TextStyle(color: Colors.white70), // 🔥 better contrast
    ),
  );
}

// ========== INPUT DECORATION (FIXED, NO SIGNATURE CHANGE) ==========
class Inputdeco {
  static getDeco(String labelText, String hintText, String? ErrorName) {
    return InputDecoration(
      errorText: ErrorName,
      labelText: labelText,
      hintText: hintText,

      // 🔥 IMPORTANT FIX
      filled: true,

      labelStyle: TextStyle(
        color: Colors.grey,
      ),

      floatingLabelStyle: TextStyle(
        color: AppTheme.primaryColor,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        borderSide: BorderSide(
          color: Color(0xffE9EBED), // stays same for light
          width: 1,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        borderSide: BorderSide(
          width: 2,
          color: Colors.transparent,
        ),
      ),
    );
  }
}
