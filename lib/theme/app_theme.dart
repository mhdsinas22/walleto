import 'package:flutter/material.dart';

/// Centralizes the Material 3 theming for quick tweaks.
class AppTheme {
  // Primary Color: rgba(73, 204, 245) = #49CCF5
  static const Color primaryColor = Color(0xFF49CCF5);
  // Secondary Color: White
  static const Color secondaryColor = Colors.white;

  static ThemeData get light {
    final colorScheme = ColorScheme.light(
      primary: primaryColor,
      onPrimary: Colors.white, // White text on blue buttons/AppBar
      secondary: secondaryColor,
      onSecondary: Colors.black, // Black text on white
      surface: secondaryColor, // White background
      onSurface: Colors.black, // Black text on white background
      error: Colors.red,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: secondaryColor, // White background
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor, // Blue AppBar
        foregroundColor: Colors.white, // White text on blue AppBar
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor, // Blue buttons
          foregroundColor: Colors.white, // White text on blue buttons
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor, // Blue FAB
        foregroundColor: Colors.white, // White icon on blue FAB
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      cardTheme: CardTheme(
        color: secondaryColor, // White cards
        elevation: 1,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.grey[200],
        selectedColor: primaryColor, // Blue for selected chips
        labelStyle: const TextStyle(color: Colors.black),
        secondaryLabelStyle: const TextStyle(color: Colors.white), // White text on blue
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        bodyMedium: TextStyle(fontSize: 16, color: Colors.black),
      ),
    );
  }
}
