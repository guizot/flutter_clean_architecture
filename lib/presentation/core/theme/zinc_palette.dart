import 'package:flutter/material.dart';

class ZincPalette {
  const ZincPalette._();

  // Tailwind / shadcn Zinc neutral scale
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color zinc50 = Color(0xFFFAFAFA);
  static const Color zinc100 = Color(0xFFF4F4F5);
  static const Color zinc200 = Color(0xFFE4E4E7);
  static const Color zinc300 = Color(0xFFD4D4D8);
  static const Color zinc400 = Color(0xFFA1A1AA);
  static const Color zinc500 = Color(0xFF71717A);
  static const Color zinc600 = Color(0xFF52525B);
  static const Color zinc700 = Color(0xFF3F3F46);
  static const Color zinc800 = Color(0xFF27272A);
  static const Color zinc900 = Color(0xFF18181B);
  static const Color zinc950 = Color(0xFF09090B);

  // Semantic colors
  static const Color rose600 = Color(0xFFE11D48);
  static const Color rose400 = Color(0xFFFB7185);
  static const Color red600 = Color(0xFFDC2626);
  static const Color red400 = Color(0xFFF87171);
  static const Color red100 = Color(0xFFFEE2E2);
  static const Color red950 = Color(0xFF450A0A);

  static Color favoriteColor(Brightness brightness) =>
      brightness == Brightness.dark ? rose400 : rose600;

  static ({
    Color lightPrimary,
    Color onLightPrimary,
    Color lightContainer,
    Color darkPrimary,
    Color onDarkPrimary,
    Color darkContainer,
  }) accentTokens(String accentName) {
    switch (accentName) {
      case 'Blue':
        return (
          lightPrimary: const Color(0xFF2563EB),
          onLightPrimary: pureWhite,
          lightContainer: const Color(0xFFDBEAFE),
          darkPrimary: const Color(0xFF60A5FA),
          onDarkPrimary: zinc950,
          darkContainer: const Color(0xFF1E3A8A),
        );
      case 'Green':
        return (
          lightPrimary: const Color(0xFF16A34A),
          onLightPrimary: pureWhite,
          lightContainer: const Color(0xFFDCFCE7),
          darkPrimary: const Color(0xFF4ADE80),
          onDarkPrimary: zinc950,
          darkContainer: const Color(0xFF14532D),
        );
      case 'Purple':
        return (
          lightPrimary: const Color(0xFF7C3AED),
          onLightPrimary: pureWhite,
          lightContainer: const Color(0xFFEDE9FE),
          darkPrimary: const Color(0xFFA78BFA),
          onDarkPrimary: zinc950,
          darkContainer: const Color(0xFF4C1D95),
        );
      case 'Amber':
      case 'Orange':
      case 'Yellow':
        return (
          lightPrimary: const Color(0xFFD97706),
          onLightPrimary: pureWhite,
          lightContainer: const Color(0xFFFEF3C7),
          darkPrimary: const Color(0xFFFBBF24),
          onDarkPrimary: zinc950,
          darkContainer: const Color(0xFF78350F),
        );
      case 'Red':
        return (
          lightPrimary: red600,
          onLightPrimary: pureWhite,
          lightContainer: red100,
          darkPrimary: red400,
          onDarkPrimary: zinc950,
          darkContainer: const Color(0xFF7F1D1D),
        );
      case 'Zinc':
      default:
        return (
          lightPrimary: zinc900,
          onLightPrimary: zinc50,
          lightContainer: zinc200,
          darkPrimary: zinc50,
          onDarkPrimary: zinc900,
          darkContainer: zinc800,
        );
    }
  }

  static ColorScheme buildColorScheme(
    Brightness brightness,
    String accentName,
  ) {
    final accent = accentTokens(accentName);

    if (brightness == Brightness.dark) {
      return ColorScheme(
        brightness: Brightness.dark,
        primary: accent.darkPrimary,
        onPrimary: accent.onDarkPrimary,
        primaryContainer: accent.darkContainer,
        onPrimaryContainer: zinc50,
        secondary: zinc300,
        onSecondary: zinc900,
        secondaryContainer: zinc800,
        onSecondaryContainer: zinc100,
        tertiary: zinc400,
        onTertiary: zinc950,
        tertiaryContainer: zinc800,
        onTertiaryContainer: zinc100,
        error: red400,
        onError: zinc950,
        errorContainer: red950,
        onErrorContainer: red100,
        surface: zinc900,
        onSurface: zinc50,
        surfaceContainerLowest: zinc950,
        surfaceContainerLow: zinc900,
        surfaceContainer: zinc900,
        surfaceContainerHigh: zinc800,
        surfaceContainerHighest: zinc700,
        onSurfaceVariant: zinc400,
        outline: zinc700,
        outlineVariant: zinc800,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: zinc100,
        onInverseSurface: zinc900,
        inversePrimary: zinc900,
      );
    }

    return ColorScheme(
      brightness: Brightness.light,
      primary: accent.lightPrimary,
      onPrimary: accent.onLightPrimary,
      primaryContainer: accent.lightContainer,
      onPrimaryContainer: zinc950,
      secondary: zinc700,
      onSecondary: zinc50,
      secondaryContainer: zinc100,
      onSecondaryContainer: zinc900,
      tertiary: zinc600,
      onTertiary: pureWhite,
      tertiaryContainer: zinc100,
      onTertiaryContainer: zinc900,
      error: red600,
      onError: pureWhite,
      errorContainer: red100,
      onErrorContainer: red600,
      surface: pureWhite,
      onSurface: zinc950,
      surfaceContainerLowest: zinc50,
      surfaceContainerLow: zinc50,
      surfaceContainer: zinc100,
      surfaceContainerHigh: zinc100,
      surfaceContainerHighest: zinc200,
      onSurfaceVariant: zinc500,
      outline: zinc300,
      outlineVariant: zinc200,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: zinc900,
      onInverseSurface: zinc50,
      inversePrimary: zinc50,
    );
  }
}
