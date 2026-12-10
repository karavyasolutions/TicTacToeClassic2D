import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_router.dart';
import 'services/ad_service.dart';
import 'services/app_services.dart';
import 'services/preferences_service.dart';
import 'services/sound_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Start the ads SDK in the background; it must not delay app start.
  unawaited(AdService.instance.init());

  final prefsService = await PreferencesService.getInstance();
  final soundService = SoundService(
    soundEnabled: prefsService.soundEnabled,
    vibrationEnabled: prefsService.vibrationEnabled,
  );
  final themeNotifier = ThemeNotifier(prefsService);

  runApp(
    TicTacToeApp(
      preferencesService: prefsService,
      soundService: soundService,
      themeNotifier: themeNotifier,
    ),
  );
}

class TicTacToeApp extends StatelessWidget {
  final PreferencesService preferencesService;
  final SoundService soundService;
  final ThemeNotifier themeNotifier;

  const TicTacToeApp({
    super.key,
    required this.preferencesService,
    required this.soundService,
    required this.themeNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeNotifier,
      builder: (context, _) {
        return AppServices(
          preferencesService: preferencesService,
          soundService: soundService,
          themeNotifier: themeNotifier,
          themeKey: themeNotifier.currentThemeKey,
          child: MaterialApp(
            title: 'Tic Tac Toe Classic 2D',
            debugShowCheckedModeBanner: false,
            theme: themeNotifier.themeData,
            initialRoute: AppRouter.splash,
            onGenerateRoute: AppRouter.generateRoute,
          ),
        );
      },
    );
  }
}
