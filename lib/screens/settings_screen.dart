import 'package:flutter/material.dart';

import '../services/app_services.dart';
import '../widgets/branded_logo_widget.dart';
import '../widgets/neon_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _showResetConfirmationDialog() async {
    final services = AppServices.maybeOf(context);
    services?.soundService.playTapSound();
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(children: [Text('⚠️ '), Text('Reset Statistics?')]),
        content: const Text(
          'Are you sure you want to clear all recorded wins, losses, and draws? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset All'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await services?.preferencesService.resetStats();
      services?.soundService.playVictorySound();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Statistics reset successfully! 🔄'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServices.maybeOf(context);
    final prefs = services?.preferencesService;
    final sound = services?.soundService;

    final theme = Theme.of(context);

    final soundOn = prefs?.soundEnabled ?? true;
    final musicOn = prefs?.musicEnabled ?? true;
    final vibrationOn = prefs?.vibrationEnabled ?? true;

    return NeonBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Row(
            children: [
              BrandedLogoWidget(size: 28),
              SizedBox(width: 12),
              Text('Settings ⚙️'),
            ],
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () {
              sound?.playTapSound();
              Navigator.pop(context);
            },
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Audio & Feedback Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🔊 Audio & Vibration',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Sound Switch
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Sound Effects',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Play sound effects during gameplay',
                        ),
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.15,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            soundOn
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        value: soundOn,
                        onChanged: (val) async {
                          sound?.playTapSound();
                          await prefs?.setSoundEnabled(val);
                          sound?.soundEnabled = val;
                          setState(() {});
                        },
                      ),

                      const Divider(height: 24),

                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Game Music',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Play soft arcade music during matches',
                        ),
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withValues(
                              alpha: 0.15,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            musicOn
                                ? Icons.music_note_rounded
                                : Icons.music_off_rounded,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        value: musicOn,
                        onChanged: (val) async {
                          sound?.playTapSound();
                          await prefs?.setMusicEnabled(val);
                          if (sound != null) {
                            sound.musicEnabled = val;
                            if (!val) sound.stopGameMusic();
                          }
                          setState(() {});
                        },
                      ),

                      const Divider(height: 24),

                      // Vibration Switch
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Haptic Vibration',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text('Vibrate phone on tap & win'),
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withValues(
                              alpha: 0.15,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            vibrationOn
                                ? Icons.vibration_rounded
                                : Icons.phone_android_rounded,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        value: vibrationOn,
                        onChanged: (val) async {
                          sound?.playTapSound();
                          await prefs?.setVibrationEnabled(val);
                          sound?.vibrationEnabled = val;
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Reset Data Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🗑️ Reset Saved Data',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Clear win/loss history and start fresh with brand new records.',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _showResetConfirmationDialog,
                          icon: Icon(
                            Icons.delete_forever_rounded,
                            color: theme.colorScheme.secondary,
                          ),
                          label: Text(
                            'Reset Statistics',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: theme.colorScheme.secondary,
                              width: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Privacy Policy & Disclaimer Card
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.privacy_tip_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  title: const Text(
                    'Privacy Policy & Disclaimer',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Read terms, disclaimers and privacy info',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                  ),
                  onTap: () {
                    sound?.playTapSound();
                    Navigator.pushNamed(context, '/privacy_policy');
                  },
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
