import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_clean_architecture/injector.dart' as di;
import 'package:flutter_clean_architecture/presentation/core/services/push_notification_service.dart';
import 'package:flutter_clean_architecture/presentation/core/routes/routes.dart';
import 'package:flutter_clean_architecture/presentation/core/services/deep_link_service.dart';
import 'package:flutter_clean_architecture/presentation/core/services/language_service.dart';
import 'package:flutter_clean_architecture/presentation/core/services/theme_service.dart';
import 'package:flutter_clean_architecture/presentation/core/constant/theme_service_values.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'data/data_source/local/hive_data_source.dart';
import 'injector.dart';

void main() async {

  /// ENSURE INITIALIZED
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  /// INIT HIVE LOCAL DATABASE
  await initHiveForFlutter();
  await HiveDataSource.init();

  /// INIT DEPENDENCY INJECTION
  await di.init();

  /// INIT FIREBASE
  try {
    final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
    if (!firebaseOptions.apiKey.startsWith('YOUR_FIREBASE_')) {
      await Firebase.initializeApp(options: firebaseOptions);
      PushNotificationService().init();
    } else {
      debugPrint(
        'Firebase uses placeholder config. Run `flutterfire configure` to enable Firebase features.',
      );
    }
  } catch (e) {
    debugPrint('Firebase initialization skipped: $e');
  }

  /// RUN APP
  runApp(const MainApp());

}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  MainAppState createState() => MainAppState();
}

class MainAppState extends State<MainApp> {
  final navigatorKey = GlobalKey<NavigatorState>();
  late final DeepLinkService _deepLinkService;

  @override
  void initState() {
    super.initState();
    _deepLinkService = DeepLinkService(navigatorKey: navigatorKey);
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => sl<ThemeService>(),
        ),
        ChangeNotifierProvider(
          create: (context) => sl<LanguageService>(),
        )
      ],
      child: Consumer2<ThemeService, LanguageService> (
        builder: (context, ThemeService themeService, LanguageService languageService, child) {
          return MaterialApp(
            title: 'Flutter Arch',
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            onGenerateRoute: Routes.generate,
            theme: themeService.currentThemeData(ThemeServiceValues.light),
            darkTheme: themeService.currentThemeData(ThemeServiceValues.dark),
            themeMode: themeService.currentThemeMode,
            locale: languageService.currentLanguage,
            supportedLocales: languageService.supportedLocales,
            localizationsDelegates: languageService.localizationsDelegates,
            localeResolutionCallback: languageService.localeResolutionCallback,
          );
        },
      ),
    );
  }

}