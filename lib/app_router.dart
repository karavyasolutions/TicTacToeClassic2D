import 'package:flutter/material.dart';

import 'domain/game_mode.dart';
import 'domain/match_config.dart';
import 'screens/game_setup_screen.dart';
import 'screens/gameplay_screen.dart';
import 'screens/home_screen.dart';
import 'screens/how_to_play_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/statistics_screen.dart';

class AppRouter {
  static const String splash = '/splash';
  static const String home = '/home';
  static const String setup = '/setup';
  static const String stats = '/stats';
  static const String howToPlay = '/how_to_play';
  static const String settings = '/settings';
  static const String privacyPolicy = '/privacy_policy';
  static const String game = '/game';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return _buildPageRoute(const SplashScreen(), routeSettings);

      case home:
        return _buildPageRoute(const HomeScreen(), routeSettings);

      case setup:
        final initialMode = routeSettings.arguments is GameMode
            ? routeSettings.arguments as GameMode
            : GameMode.vsComputer;
        return _buildPageRoute(
          GameSetupScreen(initialMode: initialMode),
          routeSettings,
        );

      case stats:
        return _buildPageRoute(const StatisticsScreen(), routeSettings);

      case howToPlay:
        return _buildPageRoute(const HowToPlayScreen(), routeSettings);

      case settings:
        return _buildPageRoute(const SettingsScreen(), routeSettings);

      case privacyPolicy:
        return _buildPageRoute(const PrivacyPolicyScreen(), routeSettings);

      case game:
        final matchConfig = routeSettings.arguments is MatchConfig
            ? routeSettings.arguments as MatchConfig
            : null;
        return _buildPageRoute(
          GameplayScreen(matchConfig: matchConfig),
          routeSettings,
        );

      default:
        return _buildPageRoute(const SplashScreen(), routeSettings);
    }
  }

  static PageRouteBuilder _buildPageRoute(
    Widget screen,
    RouteSettings routeSettings,
  ) {
    return PageRouteBuilder(
      settings: routeSettings,
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.05, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;

        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}
