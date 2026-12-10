import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'preferences_service.dart';
import 'sound_service.dart';

class AppServices extends InheritedWidget {
  final PreferencesService preferencesService;
  final SoundService soundService;
  final ThemeNotifier themeNotifier;

  /// Snapshot of the selected theme. When it changes, every widget that
  /// called [maybeOf]/[of] rebuilds (e.g. the Settings checkmark, gradients).
  final String themeKey;

  const AppServices({
    super.key,
    required this.preferencesService,
    required this.soundService,
    required this.themeNotifier,
    required this.themeKey,
    required super.child,
  });

  static AppServices of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<AppServices>();
    assert(result != null, 'No AppServices found in BuildContext context');
    return result!;
  }

  static AppServices? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppServices>();
  }

  /// Lookup without registering a dependency. Safe to call from initState.
  static AppServices? read(BuildContext context) {
    return context
            .getElementForInheritedWidgetOfExactType<AppServices>()
            ?.widget
        as AppServices?;
  }

  @override
  bool updateShouldNotify(AppServices oldWidget) {
    return preferencesService != oldWidget.preferencesService ||
        soundService != oldWidget.soundService ||
        themeNotifier != oldWidget.themeNotifier ||
        themeKey != oldWidget.themeKey;
  }
}
