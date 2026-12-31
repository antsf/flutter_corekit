/// Text theme configurations for consistent typography across the app.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/colors.dart';

// Add a way to override the font function for testing
typedef FontBuilder = TextStyle Function(
    {double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing});

// Default uses Google Fonts
FontBuilder _fontStyleBuilder = (
        {double? fontSize,
        FontWeight? fontWeight,
        Color? color,
        double? letterSpacing}) =>
    GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing);

// Allow test to replace it
void setFontBuilderForTesting(FontBuilder builder) {
  _fontStyleBuilder = builder;
}

/// Text theme configurations
class TextThemes {
  TextThemes._();

  // Font weights
  static const FontWeight lightWeight = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  /// Creates a base text theme
  static TextTheme get base => TextTheme(
        displayLarge: _fontStyleBuilder(fontSize: 57, fontWeight: bold),
        displayMedium: _fontStyleBuilder(fontSize: 45, fontWeight: bold),
        displaySmall: _fontStyleBuilder(fontSize: 36, fontWeight: bold),
        headlineLarge: _fontStyleBuilder(fontSize: 32, fontWeight: semiBold),
        headlineMedium: _fontStyleBuilder(fontSize: 28, fontWeight: semiBold),
        headlineSmall: _fontStyleBuilder(fontSize: 22, fontWeight: semiBold),
        titleLarge: _fontStyleBuilder(
            fontSize: 18,
            letterSpacing: 0,
            color: FcColors.primaryText,
            fontWeight: bold),
        titleMedium: _fontStyleBuilder(
            fontSize: 16,
            letterSpacing: 0,
            fontWeight: bold,
            color: FcColors.primaryText),
        titleSmall: _fontStyleBuilder(
          fontSize: 14,
          letterSpacing: 0,
          fontWeight: bold,
          color: FcColors.primaryText,
        ),
        bodyLarge: _fontStyleBuilder(
            fontSize: 14,
            letterSpacing: 0,
            fontWeight: regular,
            color: FcColors.primaryText),
        bodyMedium: _fontStyleBuilder(
            fontSize: 12,
            letterSpacing: 0,
            fontWeight: regular,
            color: FcColors.primaryText),
        bodySmall: _fontStyleBuilder(
            fontSize: 10,
            letterSpacing: 0,
            fontWeight: medium,
            color: FcColors.secondaryText),
        labelLarge: _fontStyleBuilder(
            fontSize: 16,
            letterSpacing: 0,
            fontWeight: bold,
            color: FcColors.primaryText),
        labelMedium: _fontStyleBuilder(
            fontSize: 14,
            letterSpacing: 0,
            fontWeight: regular,
            color: FcColors.primaryText),
        labelSmall: _fontStyleBuilder(
            fontSize: 12,
            letterSpacing: 0,
            fontWeight: medium,
            color: FcColors.primaryText),
      );

  /// Creates a light text theme
  static TextTheme get light => base.apply(
        bodyColor: FcColors.primaryText,
        displayColor: FcColors.primaryText,
      );

  /// Creates a dark text theme
  static TextTheme get dark => base.apply(
        bodyColor: FcColors.darkText,
        displayColor: FcColors.darkText,
      );
}
