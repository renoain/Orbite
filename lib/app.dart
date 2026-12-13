import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:orbite/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/home/presentation/pages/cosmic_explore.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/solar_system/presentation/pages/home_page.dart';
import 'features/solar_system/presentation/pages/planet_list_page.dart';
import 'features/solar_system/presentation/pages/planet_compare_page.dart';
import 'features/solar_system/presentation/pages/solar_system_page.dart';
import 'features/moon_phases/presentation/pages/moon_phases_page.dart';
import 'features/seasons/presentation/pages/seasons_page.dart';
import 'features/eclipse/presentation/pages/eclipse_page.dart';
import 'features/constellation/presentation/pages/constellation_page.dart';
import 'features/planet_focus/presentation/pages/planet_focus_page.dart';
import 'features/planet_detail/presentation/pages/planet_detail_page.dart';
import 'features/quiz/presentation/pages/quiz_page.dart';
import 'app_localizations.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  Locale _locale = const Locale('id', '');

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('locale_language') ?? 'id';
    setState(() => _locale = Locale(lang, ''));
  }

  Future<void> _saveLocale() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale_language', _locale.languageCode);
  }

  @override
  void initState() {
    super.initState();
    _loadLocale();
  }

  @override
  Widget build(BuildContext context) {
    // Use a delayed title to ensure localization is initialized
    // We use a deferred binding to wait for the localization to be set up
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // This ensures the localization is built before we use it
    });

    // Use a simple default title that will work immediately
    // The localization will be applied through the app's localization system
    return MaterialApp(
      title: 'Orbite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      localizationsDelegates: [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.getSupportedLocales(),
      locale: _locale,
      initialRoute: '/onboarding',
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '/onboarding';

    Widget page;
    switch (name) {
      case '/onboarding':
        page = const OnboardingPage();
        break;
      case '/home':
        page = const HomePage();
        break;
      case '/login':
        page = const LoginPage();
        break;
      case '/register':
        page = const RegisterPage();
        break;
      case '/explore':
        page = const CosmicExplore();
        break;
      case '/planets':
        page = const PlanetListPage();
        break;
      case '/compare':
        page = const PlanetComparePage();
        break;
      case '/solar-system':
        page = const SolarSystemPage();
        break;
      case '/moon-phases':
        page = const MoonPhasesPage();
        break;
      case '/seasons':
        page = const SeasonsPage();
        break;
      case '/eclipse':
        page = const EclipsePage();
        break;
      case '/constellations':
        page = const ConstellationPage();
        break;
      case '/focus':
      case '/planet-focus':
        page = PlanetFocusPage(
          planetName: settings.arguments as String? ?? 'Planet',
        );
        break;
      case '/detail':
        page = PlanetDetailPage(
          planetName: settings.arguments as String? ?? 'Planet',
        );
        break;
      case '/quiz':
        page = QuizPage(planetName: settings.arguments as String? ?? 'Planet');
        break;
      case '/settings':
        page = SettingsPage(locale: _locale, onLocaleChanged: (Locale locale) {
          setState(() => _locale = locale);
          _saveLocale();
        });
        break;
      default:
        page = const OnboardingPage();
    }
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, _, _) => page,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final slide = Tween<Offset>(
          begin: const Offset(0.05, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: SlideTransition(
            position: animation.drive(slide),
            child: child,
          ),
        );
      },
    );
  }
}