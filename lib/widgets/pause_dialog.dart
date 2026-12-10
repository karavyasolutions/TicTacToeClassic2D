import 'package:flutter/material.dart';

import '../services/app_services.dart';

enum PauseDialogAction { resume, restartMatch, quit }

/// Modal Pause Dialog overlay for pausing gameplay, toggling audio & vibration,
/// restarting match, or quitting to home menu with confirmation.
class PauseDialog extends StatefulWidget {
  const PauseDialog({super.key});

  static Future<PauseDialogAction?> show(BuildContext context) {
    return showDialog<PauseDialogAction>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PauseDialog(),
    );
  }

  @override
  State<PauseDialog> createState() => _PauseDialogState();
}

class _PauseDialogState extends State<PauseDialog> {
  late bool _soundEnabled;
  late bool _vibrationEnabled;

  @override
  void initState() {
    super.initState();
    final services = AppServices.read(context);
    _soundEnabled = services?.soundService.soundEnabled ?? true;
    _vibrationEnabled = services?.soundService.vibrationEnabled ?? true;
  }

  void _toggleSound() {
    final services = AppServices.maybeOf(context);
    if (services == null) return;
    setState(() {
      _soundEnabled = !_soundEnabled;
      services.soundService.soundEnabled = _soundEnabled;
      services.preferencesService.setSoundEnabled(_soundEnabled);
    });
    if (_soundEnabled) {
      services.soundService.playTapSound();
    }
  }

  void _toggleVibration() {
    final services = AppServices.maybeOf(context);
    if (services == null) return;
    setState(() {
      _vibrationEnabled = !_vibrationEnabled;
      services.soundService.vibrationEnabled = _vibrationEnabled;
      services.preferencesService.setVibrationEnabled(_vibrationEnabled);
    });
    if (_vibrationEnabled) {
      services.soundService.vibrateMove();
    }
  }

  Future<void> _confirmQuit() async {
    final services = AppServices.maybeOf(context);
    services?.soundService.playTapSound();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (confirmContext) => AlertDialog(
        title: const Text('Quit Match? 🏠'),
        content: const Text(
          'Are you sure you want to quit? Current match progress will be lost.',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () {
              services?.soundService.playTapSound();
              Navigator.pop(confirmContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              services?.soundService.playTapSound();
              Navigator.pop(confirmContext, true);
            },
            child: const Text('Quit'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Navigator.pop(context, PauseDialogAction.quit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final services = AppServices.maybeOf(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.pause_circle_filled_rounded,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Text(
                  'Game Paused',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Sound & Vibration Toggles
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _soundEnabled
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Sound Effects',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _soundEnabled,
                        onChanged: (_) => _toggleSound(),
                      ),
                    ],
                  ),
                  const Divider(height: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _vibrationEnabled
                                ? Icons.vibration_rounded
                                : Icons.mobile_off_rounded,
                            color: theme.colorScheme.secondary,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Vibration / Haptics',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _vibrationEnabled,
                        onChanged: (_) => _toggleVibration(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow_rounded, size: 28),
                label: const Text(
                  'Resume Game',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  services?.soundService.playTapSound();
                  Navigator.pop(context, PauseDialogAction.resume);
                },
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  side: BorderSide(color: theme.colorScheme.primary, width: 2),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 24),
                label: const Text(
                  'Restart Match',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  services?.soundService.playTapSound();
                  Navigator.pop(context, PauseDialogAction.restartMatch);
                },
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                icon: const Icon(Icons.home_rounded, size: 24),
                label: const Text(
                  'Quit to Home Menu',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: _confirmQuit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
