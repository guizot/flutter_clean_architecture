import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_clean_architecture/data/data_source/shared/shared_preferences_data_source.dart';
import 'package:flutter_clean_architecture/presentation/core/constant/theme_service_values.dart';
import 'package:flutter_clean_architecture/presentation/core/theme/zinc_palette.dart';
import '../../../data/core/constant/shared_preferences_values.dart';

class ThemeService extends ChangeNotifier {
  final SharedPreferenceDataSource sharedPreferenceDataSource;
  ThemeService({required this.sharedPreferenceDataSource}) {
    _themeMode = ThemeServiceValues.system;
    _colorSeed = ThemeServiceValues.colorZinc;
    _fontFamily = ThemeServiceValues.fontNone;
    getPreferences();
  }

  late String _themeMode;
  String get themeMode => _themeMode;

  set themeMode(String value) {
    _themeMode = value;
    sharedPreferenceDataSource.setString(
      SharedPreferencesValues.currentTheme,
      value,
    );
    notifyListeners();
  }

  late String _colorSeed;
  String get colorSeed => _colorSeed;

  set colorSeed(String value) {
    _colorSeed = _normalizeColorSeed(value);
    sharedPreferenceDataSource.setString(
      SharedPreferencesValues.currentColor,
      _colorSeed,
    );
    notifyListeners();
  }

  late String _fontFamily;
  String get fontFamily => _fontFamily;

  set fontFamily(String value) {
    _fontFamily = value;
    sharedPreferenceDataSource.setString(
      SharedPreferencesValues.currentFont,
      value,
    );
    notifyListeners();
  }

  String _normalizeColorSeed(String value) {
    if (value == 'Orange' || value == 'Yellow') {
      return ThemeServiceValues.colorAmber;
    }
    if (ThemeServiceValues.colorString.contains(value)) {
      return value;
    }
    return ThemeServiceValues.colorZinc;
  }

  Future<void> getPreferences() async {
    _themeMode = await sharedPreferenceDataSource
        .getString(SharedPreferencesValues.currentTheme);
    if (_themeMode.isEmpty) {
      themeMode = ThemeServiceValues.system;
    }
    final storedColor = await sharedPreferenceDataSource
        .getString(SharedPreferencesValues.currentColor);
    if (storedColor.isEmpty) {
      colorSeed = ThemeServiceValues.colorZinc;
    } else {
      _colorSeed = _normalizeColorSeed(storedColor);
    }
    _fontFamily = await sharedPreferenceDataSource
        .getString(SharedPreferencesValues.currentFont);
    if (_fontFamily.isEmpty) {
      fontFamily = ThemeServiceValues.fontNone;
    }
    notifyListeners();
  }

  ThemeMode get currentThemeMode {
    switch (themeMode) {
      case ThemeServiceValues.light:
        return ThemeMode.light;
      case ThemeServiceValues.dark:
        return ThemeMode.dark;
      case ThemeServiceValues.system:
      default:
        return ThemeMode.system;
    }
  }

  ThemeData currentThemeData(String brightness) {
    return getThemeData(brightness, _normalizeColorSeed(colorSeed));
  }

  ThemeData getThemeData(String brightness, String color) {
    final brightnessTheme = brightness == ThemeServiceValues.dark
        ? Brightness.dark
        : Brightness.light;
    final resolvedAccent = _normalizeColorSeed(color);
    final colorScheme = ZincPalette.buildColorScheme(
      brightnessTheme,
      resolvedAccent,
    );
    final effectiveFont =
        fontFamily == ThemeServiceValues.fontNone ? null : fontFamily;
    final scaffoldBg = brightnessTheme == Brightness.dark
        ? ZincPalette.zinc950
        : ZincPalette.zinc50;

    final isDark = brightnessTheme == Brightness.dark;
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightnessTheme,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      fontFamily: effectiveFont,
      appBarTheme: AppBarTheme(
        systemOverlayStyle: overlayStyle,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: effectiveFont,
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        shape: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        selectedColor: colorScheme.primary,
        checkmarkColor: colorScheme.onPrimary,
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
          fontFamily: effectiveFont,
        ),
        secondaryLabelStyle: TextStyle(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
          fontFamily: effectiveFont,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return BorderSide(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
          );
        }),
        shape: const StadiumBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: colorScheme.onInverseSurface,
          fontFamily: effectiveFont,
        ),
        actionTextColor: colorScheme.primary == colorScheme.inverseSurface
            ? colorScheme.onInverseSurface
            : colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
