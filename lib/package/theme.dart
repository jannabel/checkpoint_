import 'package:employee_checkpoint/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

var labelColor = const Color(0xFF20294A);
var _bgColor = const Color(0xFFF1F4F9);
var _primaryColor = AppTheme.primary;
var _secondaryColor = const Color.fromARGB(255, 11, 21, 33);

class CustomTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      cardColor: const Color.fromARGB(255, 248, 248, 248),
      disabledColor: const Color.fromARGB(255, 181, 181, 182),
      shadowColor: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.1),
      splashColor: Colors.transparent,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: Colors.white,
      textTheme: TextTheme(
        displayMedium:
            GoogleFonts.inter(fontSize: 16.0, fontWeight: FontWeight.bold),
        displaySmall:
            GoogleFonts.inter(fontSize: 17.0, fontWeight: FontWeight.w500),
        titleLarge:
            GoogleFonts.inter(fontSize: 14.0, fontWeight: FontWeight.w400),
        titleMedium:
            GoogleFonts.inter(fontSize: 12.0, fontWeight: FontWeight.bold),
        titleSmall:
            GoogleFonts.inter(fontSize: 12.0, fontWeight: FontWeight.w500),
        bodyMedium:
            GoogleFonts.inter(fontSize: 12.0, fontWeight: FontWeight.bold),
        labelLarge:
            GoogleFonts.inter(fontSize: 15.0, fontWeight: FontWeight.w600),
        labelMedium:
            GoogleFonts.inter(fontSize: 15.0, fontWeight: FontWeight.w500),
      ),
      colorScheme: ColorScheme.light(
        surface: _bgColor,
        primary: _primaryColor,
        onPrimary: Colors.white,
        tertiary: labelColor,
        secondary: _secondaryColor,
        error: const Color.fromARGB(255, 250, 100, 90),
        shadow: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.1),
        primaryContainer: Colors.grey[400]!,
      ),
    );
  }
}

var theme = CustomTheme.lightTheme;
var textTheme = CustomTheme.lightTheme.textTheme;
