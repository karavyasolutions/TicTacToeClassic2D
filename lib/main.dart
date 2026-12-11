import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app_router.dart';
import 'services/ad_service.dart';
import 'services/app_services.dart';
import 'services/preferences_service.dart';
import 'services/sound_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Start the ads SDK in the background; it must not delay app start.
  unawaited(AdService.instance.init());

  final prefsService = await PreferencesService.getInstance();
  final soundService = SoundService(
    soundEnabled: prefsService.soundEnabled,
    musicEnabled: prefsService.musicEnabled,
    vibrationEnabled: prefsService.vibrationEnabled,
  );
  runApp(
    TicTacToeApp(preferencesService: prefsService, soundService: soundService),
  );
}

class TicTacToeApp extends StatelessWidget {
  final PreferencesService preferencesService;
  final SoundService soundService;

  const TicTacToeApp({
    super.key,
    required this.preferencesService,
    required this.soundService,
  });

  @override
  Widget build(BuildContext context) {
    return AppServices(
      preferencesService: preferencesService,
      soundService: soundService,
      child: MaterialApp(
        title: 'Tic Tac Toe Classic 2D',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.themeData,
        initialRoute: AppRouter.splash,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
