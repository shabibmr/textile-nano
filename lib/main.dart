import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'features/settings/presentation/bloc/language_cubit.dart';
import 'features/settings/presentation/bloc/theme_cubit.dart';
import 'features/settings/presentation/bloc/theme_state.dart';
import 'core/config/firebase_initializer.dart';
import 'core/di/app_providers.dart';
import 'core/themes/app_theme.dart';
import 'core/routes/router.dart';
import 'features/review/review_overlay.dart';
import 'features/review/review_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await FirebaseInitializer.initialize();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      sharedPreferences: prefs,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => LanguageCubit(prefs)),
          BlocProvider(create: (context) => ThemeCubit(prefs)),
        ],
        child: BlocBuilder<LanguageCubit, LanguageState>(
          builder: (context, languageState) {
            return BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, themeState) {
                return MaterialApp.router(
                  title: 'algoTailor',
                  debugShowCheckedModeBanner: false,
                  locale: languageState.locale,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,

                  // Routing
                  routerConfig: router,

                  // Review comments, only with REVIEW_MODE=true
                  builder: reviewBuilder(
                    enabled: reviewModeEnabled,
                    navigatorKey: rootNavigatorKey,
                    repository: FirestoreReviewRepository(),
                    prefs: prefs,
                  ),

                  // Theme
                  theme: AppTheme.lightTheme(),
                  darkTheme: AppTheme.darkTheme(),
                  themeMode: themeState.themeMode,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
