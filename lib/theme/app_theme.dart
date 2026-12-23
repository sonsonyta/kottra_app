import 'package:flutter/material.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';

const BorderRadius _inputBorderRadius = BorderRadius.all(Radius.circular(18));

/// Draws Khmer in Kantumruy Pro while Latin text keeps the system font.
///
/// The system font comes first because Flutter's default iOS family may not
/// resolve, and Kantumruy would then draw Latin text too. Android skips it.
///
/// A style that replaces the theme's instead of merging with it, such as a
/// button's `textStyle`, must be copied from the text theme to keep this.
const List<String> kKhmerFontFallback = ['.AppleSystemUIFont', 'KantumruyPro'];

ThemeData buildLightTheme() => _buildTheme(Brightness.light, AppColors.light);
ThemeData buildDarkTheme() => _buildTheme(Brightness.dark, AppColors.dark);

ThemeData _buildTheme(Brightness brightness, AppColors c) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: kBrandPrimary,
    brightness: brightness,
    primary: c.primary,
    onPrimary: Colors.white,
    // Selected segments and the time picker's AM/PM switch.
    secondaryContainer: c.infoLight,
    onSecondaryContainer: c.textPrimary,
    tertiaryContainer: c.infoLight,
    onTertiaryContainer: c.textPrimary,
    surface: c.surface,
    error: c.error,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    fontFamilyFallback: kKhmerFontFallback,
    scaffoldBackgroundColor: c.background,
    extensions: [c],
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: TextStyle(color: colorScheme.primary),
      floatingLabelStyle: TextStyle(color: colorScheme.primary),
      enabledBorder: OutlineInputBorder(
        borderRadius: _inputBorderRadius,
        borderSide: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.45),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: _inputBorderRadius,
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      border: OutlineInputBorder(
        borderRadius: _inputBorderRadius,
        borderSide: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.45),
        ),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colorScheme.primary,
      selectionHandleColor: colorScheme.primary,
    ),
  );
}
