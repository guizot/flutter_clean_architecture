import 'package:flutter/material.dart';
import '../theme/zinc_palette.dart';

class ThemeServiceValues {
  /// MODE STRING CONSTANTS:
  static const String light = 'Light';
  static const String dark = 'Dark';
  static const String system = 'System';

  static const List<String> themeString = [
    light,
    dark,
    system,
  ];

  /// COLOR STRING CONSTANTS:
  static const String colorZinc = 'Zinc';
  static const String colorBlue = 'Blue';
  static const String colorGreen = 'Green';
  static const String colorPurple = 'Purple';
  static const String colorAmber = 'Amber';
  static const String colorRed = 'Red';

  static const List<String> colorString = [
    colorZinc,
    colorBlue,
    colorGreen,
    colorPurple,
    colorAmber,
    colorRed,
  ];

  static const List<Color> colorValue = [
    ZincPalette.zinc900,
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFF7C3AED),
    Color(0xFFD97706),
    ZincPalette.red600,
  ];

  /// FONT STRING CONSTANTS:
  static const String fontNone = 'None';
  static const String fontPoppins = 'Poppins';
  static const String fontCormorantGaramond = 'Cormorant Garamond';
  static const String fontOutfit = 'Outfit';
  static const String fontRaleway = 'Raleway';

  static const List<String> fontString = [
    fontNone,
    fontPoppins,
    fontCormorantGaramond,
    fontOutfit,
    fontRaleway,
  ];
}
