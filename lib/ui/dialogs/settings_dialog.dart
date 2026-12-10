import 'package:flutter/material.dart';

import '../../services/preferences_service.dart';

class SettingsDialog extends StatefulWidget {
  final PreferencesService prefsService;
  final VoidCallback onSettingsChanged;

  const SettingsDialog({
    super.key,
    required this.prefsService,
    required this.onSettingsChanged,
  });

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late bool _soundEnabled;
  late bool _vibrationEnabled;
  late String _selectedTheme;

  @override
  void initState() {
    super.initState();
    _soundEnabled = widget.prefsService.soundEnabled;
    _vibrationEnabled = widget.prefsService.vibrationEnabled;
    _selectedTheme = widget.prefsService.selectedTheme;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Game Settings'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Sound Effects'),
              subtitle: const Text('Play audio feedback'),
              value: _soundEnabled,
              onChanged: (val) async {
                setState(() => _soundEnabled = val);
                await widget.prefsService.setSoundEnabled(val);
                widget.onSettingsChanged();
              },
            ),
            SwitchListTile(
              title: const Text('Vibration'),
              subtitle: const Text('Haptic feedback'),
              value: _vibrationEnabled,
              onChanged: (val) async {
                setState(() => _vibrationEnabled = val);
                await widget.prefsService.setVibrationEnabled(val);
                widget.onSettingsChanged();
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'Theme',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            RadioListTile<String>(
              title: const Text('Bubblegum (Light)'),
              value: PreferencesService.themeBubblegum,
              groupValue: _selectedTheme,
              onChanged: (val) async {
                if (val != null) {
                  setState(() => _selectedTheme = val);
                  await widget.prefsService.setSelectedTheme(val);
                  widget.onSettingsChanged();
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('Cosmic (Dark)'),
              value: PreferencesService.themeCosmic,
              groupValue: _selectedTheme,
              onChanged: (val) async {
                if (val != null) {
                  setState(() => _selectedTheme = val);
                  await widget.prefsService.setSelectedTheme(val);
                  widget.onSettingsChanged();
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('Jungle (Emerald)'),
              value: PreferencesService.themeJungle,
              groupValue: _selectedTheme,
              onChanged: (val) async {
                if (val != null) {
                  setState(() => _selectedTheme = val);
                  await widget.prefsService.setSelectedTheme(val);
                  widget.onSettingsChanged();
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
