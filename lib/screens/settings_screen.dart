import 'package:flutter/material.dart';

import '../services/app_services.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _showResetConfirmationDialog() async {
    final services = AppServices.maybeOf(context);
    services?.soundService.playTapSound();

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
              backgroundColor: Colors.redAccent,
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
    final themeNotifier = services?.themeNotifier;

    final themeKey = themeNotifier?.currentThemeKey ?? AppTheme.bubblegum;
    final gradient = AppTheme.getBackgroundGradient(themeKey);

    final soundOn = prefs?.soundEnabled ?? true;
    final vibrationOn = prefs?.vibrationEnabled ?? true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings ⚙️'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            sound?.playTapSound();
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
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
                            color: Colors.blue.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            soundOn
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: Colors.blue,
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
                            color: Colors.purple.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            vibrationOn
                                ? Icons.vibration_rounded
                                : Icons.phone_android_rounded,
                            color: Colors.purple,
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

              // Theme Selector Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🎨 Choose Theme',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _ThemeCard(
                              name: 'Bubblegum',
                              emoji: '🍬',
                              themeKey: AppTheme.bubblegum,
                              color1: AppTheme.bubblegumPrimary,
                              color2: AppTheme.bubblegumSecondary,
                              isSelected: themeKey == AppTheme.bubblegum,
                              onTap: () {
                                sound?.playTapSound();
                                themeNotifier?.setTheme(AppTheme.bubblegum);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ThemeCard(
                              name: 'Cosmic',
                              emoji: '🚀',
                              themeKey: AppTheme.cosmic,
                              color1: AppTheme.cosmicPrimary,
                              color2: AppTheme.cosmicSecondary,
                              isSelected: themeKey == AppTheme.cosmic,
                              onTap: () {
                                sound?.playTapSound();
                                themeNotifier?.setTheme(AppTheme.cosmic);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ThemeCard(
                              name: 'Jungle',
                              emoji: '🌿',
                              themeKey: AppTheme.jungle,
                              color1: AppTheme.junglePrimary,
                              color2: AppTheme.jungleSecondary,
                              isSelected: themeKey == AppTheme.jungle,
                              onTap: () {
                                sound?.playTapSound();
                                themeNotifier?.setTheme(AppTheme.jungle);
                              },
                            ),
                          ),
                        ],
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
                          icon: const Icon(
                            Icons.delete_forever_rounded,
                            color: Colors.redAccent,
                          ),
                          label: const Text(
                            'Reset Statistics',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Colors.redAccent,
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
                      color: Colors.green.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.privacy_tip_rounded,
                      color: Colors.green,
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

class _ThemeCard extends StatelessWidget {
  final String name;
  final String emoji;
  final String themeKey;
  final Color color1;
  final Color color2;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.name,
    required this.emoji,
    required this.themeKey,
    required this.color1,
    required this.color2,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color1, color2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: isSelected ? 3.5 : 0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? color1.withValues(alpha: 0.5)
                  : Colors.black.withValues(alpha: 0.1),
              blurRadius: isSelected ? 12 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: 4),
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 18,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
