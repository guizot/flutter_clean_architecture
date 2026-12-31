import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_architecture/presentation/core/services/language_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:toastification/toastification.dart';
import '../../core/languages/languages.dart';
import '../../core/services/permission_service.dart';
import '../../core/services/theme_service.dart';
import 'package:provider/provider.dart';
import '../../core/constant/language_service_values.dart';
import '../../core/constant/theme_service_values.dart';
import '../../core/theme/zinc_palette.dart';
import '../../core/utils/string_utils.dart';
import 'cubit/setting_cubit.dart';
import '../../../injector.dart';

class SettingWrapperProvider extends StatelessWidget {
  const SettingWrapperProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<SettingCubit>(),
      child: const SettingPage(title: "Settings"),
    );
  }
}

class SettingPage extends StatefulWidget {
  const SettingPage({super.key, required this.title});
  final String title;

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {

  @override
  Widget build(BuildContext context) {

    Column itemSetting(String title, Widget widget) {
      final colorScheme = Theme.of(context).colorScheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                widget,
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      );
    }

    void showToast(String title, String description) {
      final colorScheme = Theme.of(context).colorScheme;
      toastification.show(
        context: context,
        title: Text(title),
        description: Text(description),
        style: ToastificationStyle.flat,
        primaryColor: colorScheme.primary,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        autoCloseDuration: const Duration(seconds: 5),
      );
    }

    FilterChip buildChoiceChip({
      required String label,
      required bool isSelected,
      required VoidCallback onTap,
    }) {
      final colorScheme = Theme.of(context).colorScheme;
      return FilterChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        selected: isSelected,
        selectedColor: colorScheme.primary,
        backgroundColor: colorScheme.surfaceContainerHigh,
        checkmarkColor: colorScheme.onPrimary,
        side: BorderSide(
          color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
        ),
        onSelected: (_) => onTap(),
      );
    }

    return Consumer2<ThemeService, LanguageService> (
        builder: (context, ThemeService themeService, LanguageService languageService, child) {
          return Scaffold(
              appBar: AppBar(
                title: Text(widget.title),
                actions: const [],
              ),
              body: ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  itemSetting(
                    Languages.of(context)!.themeMode,
                    Wrap(
                        spacing: 10,
                        runSpacing: 0,
                        children: List.generate(ThemeServiceValues.themeString.length, (index) {
                          final value = ThemeServiceValues.themeString[index];
                          return buildChoiceChip(
                            label: value,
                            isSelected: themeService.themeMode == value,
                            onTap: () {
                              BlocProvider.of<SettingCubit>(context).toggleTheme(themeService, value);
                            },
                          );
                        })
                    )
                  ),
                  itemSetting(
                    Languages.of(context)!.themeColor,
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: List.generate(
                          ThemeServiceValues.colorString.length,
                          (index) {
                            final colorName =
                                ThemeServiceValues.colorString[index];
                            final isSelected =
                                themeService.colorSeed == colorName;
                            final isDark =
                                Theme.of(context).brightness == Brightness.dark;
                            final colorScheme = Theme.of(context).colorScheme;
                            final tokens = ZincPalette.accentTokens(colorName);
                            final swatchBg = isDark
                                ? tokens.darkPrimary
                                : tokens.lightPrimary;
                            final checkTint = isDark
                                ? tokens.onDarkPrimary
                                : tokens.onLightPrimary;

                            return Tooltip(
                              message: colorName,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  BlocProvider.of<SettingCubit>(context)
                                      .toggleColor(themeService, colorName);
                                },
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: swatchBg,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? colorScheme.onSurface
                                          : colorScheme.outline,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: isSelected
                                      ? Icon(
                                          Icons.check,
                                          size: 18,
                                          color: checkTint,
                                        )
                                      : null,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  itemSetting(
                    Languages.of(context)!.language,
                    Wrap(
                        spacing: 10,
                        runSpacing: 0,
                        children: List.generate(LanguageServiceValues.localeString.length, (index) {
                          final value = LanguageServiceValues.localeString[index];
                          return buildChoiceChip(
                            label: value,
                            isSelected: languageService.language == value,
                            onTap: () {
                              BlocProvider.of<SettingCubit>(context).toggleLanguage(languageService, value);
                            },
                          );
                        })
                    )
                  ),
                  itemSetting(
                    Languages.of(context)!.fonts,
                    Wrap(
                        spacing: 10,
                        runSpacing: 0,
                        children: List.generate(ThemeServiceValues.fontString.length, (index) {
                          final value = ThemeServiceValues.fontString[index];
                          return buildChoiceChip(
                            label: value,
                            isSelected: themeService.fontFamily == value,
                            onTap: () {
                              BlocProvider.of<SettingCubit>(context).toggleFont(themeService, value);
                            },
                          );
                        })
                    )
                  ),
                  itemSetting(
                    Languages.of(context)!.permission,
                    Wrap(
                        spacing: 10,
                        runSpacing: 0,
                        children: List.generate(Permission.values.length, (index) {
                          return FilterChip(
                            label: SizedBox(
                                width: double.infinity,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      StringUtils().convertToTitleCase(Permission.values[index].toString().replaceAll("Permission.", "")),
                                    ),
                                    FutureBuilder<PermissionStatus>(
                                      future: Permission.values[index].status,
                                      builder: (BuildContext context, AsyncSnapshot<PermissionStatus> snapshot) {
                                        String status = snapshot.data.toString().replaceAll("PermissionStatus.", "");
                                        String sts = status.substring(0, 1).toUpperCase() + status.substring(1);
                                        return Text(
                                          sts,
                                          style: TextStyle(
                                            color: sts == 'Granted' ? Colors.green : Colors.red
                                          ),
                                        );
                                      }
                                    ),
                                  ],
                                )
                            ),
                            onSelected: (bool value) async {
                              String permissionName = StringUtils().convertToTitleCase(Permission.values[index].toString().replaceAll("Permission.", ""));
                              String permission = await PermissionService().checkPermissionString(Permission.values[index]);
                              showToast(permissionName, permission);
                            },
                            selected: false,
                          );
                        }
                        )
                    )
                  ),
                ],
              )
          );
        }
    );
  }

}