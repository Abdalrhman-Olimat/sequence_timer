import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import '../services/audio_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<AppSettings>(
        builder: (context, settings, child) {
          return ListView(
            children: [
              _buildSoundSettings(settings),
              _buildTimerSettings(settings),
              _buildUISettings(settings),
              _buildAppSettings(settings),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSoundSettings(AppSettings settings) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.volume_up, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Sound Settings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Enable Sound Toggle
            SwitchListTile(
              title: const Text('Enable Sound'),
              subtitle: const Text('Play sounds when timers complete'),
              value: settings.enableSound,
              onChanged: (value) => settings.enableSound = value,
            ),
            
            // Notification Sound Type
            ListTile(
              title: const Text('Notification Sound'),
              subtitle: Text(settings.notificationSound.displayName),
              trailing: const Icon(Icons.arrow_forward_ios),
              enabled: settings.enableSound,
              onTap: settings.enableSound ? () => _showSoundPicker(settings) : null,
            ),
            
            // Sound Volume
            if (settings.enableSound) ...[
              const SizedBox(height: 8),
              Text(
                'Volume: ${(settings.soundVolume * 100).round()}%',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Slider(
                value: settings.soundVolume,
                min: 0.0,
                max: 1.0,
                divisions: 10,
                onChanged: (value) => settings.soundVolume = value,
              ),
            ],
            
            // Repeat Count
            if (settings.enableSound) ...[
              ListTile(
                title: const Text('Repeat Count'),
                subtitle: Text('Play sound ${settings.repeatCount} times'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: settings.repeatCount > 1 
                          ? () => settings.repeatCount = settings.repeatCount - 1
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text('${settings.repeatCount}'),
                    IconButton(
                      onPressed: settings.repeatCount < 10
                          ? () => settings.repeatCount = settings.repeatCount + 1
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ],
            
            // Vibration Toggle
            SwitchListTile(
              title: const Text('Enable Vibration'),
              subtitle: const Text('Vibrate when timers complete'),
              value: settings.enableVibration,
              onChanged: (value) => settings.enableVibration = value,
            ),
            
            // Test Sound Button
            const SizedBox(height: 8),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _testCurrentSound(settings),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Test Sound'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerSettings(AppSettings settings) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timer, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Timer Settings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Default Timer Duration
            ListTile(
              title: const Text('Default Timer Duration'),
              subtitle: Text(settings.formattedDefaultDuration),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showDurationPicker(settings),
            ),
            
            // Auto Loop
            SwitchListTile(
              title: const Text('Auto Loop'),
              subtitle: const Text('Automatically repeat timer groups'),
              value: settings.autoLoopEnabled,
              onChanged: (value) => settings.autoLoopEnabled = value,
            ),
            
            // Keep Screen On
            SwitchListTile(
              title: const Text('Keep Screen On'),
              subtitle: const Text('Prevent screen from turning off during timers'),
              value: settings.keepScreenOn,
              onChanged: (value) => settings.keepScreenOn = value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUISettings(AppSettings settings) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.palette, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Display Settings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Theme Preference
            ListTile(
              title: const Text('Theme'),
              subtitle: Text(settings.themePreference.displayName),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showThemePicker(settings),
            ),
            
            // Show Timer Names
            SwitchListTile(
              title: const Text('Show Timer Names'),
              subtitle: const Text('Display timer names in active screen'),
              value: settings.showTimerNames,
              onChanged: (value) => settings.showTimerNames = value,
            ),
            
            // Show Progress Percentage
            SwitchListTile(
              title: const Text('Show Progress Percentage'),
              subtitle: const Text('Display completion percentage'),
              value: settings.showProgressPercentage,
              onChanged: (value) => settings.showProgressPercentage = value,
            ),
            
            // Show Milliseconds
            SwitchListTile(
              title: const Text('Show Milliseconds'),
              subtitle: const Text('Display milliseconds in timer countdown'),
              value: settings.showMilliseconds,
              onChanged: (value) => settings.showMilliseconds = value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppSettings(AppSettings settings) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'App Settings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // App Version
            ListTile(
              title: const Text('App Version'),
              subtitle: Text(settings.appVersion),
              leading: const Icon(Icons.info_outline),
            ),
            
            // Reset Settings
            ListTile(
              title: const Text('Reset Settings'),
              subtitle: const Text('Reset all settings to defaults'),
              leading: const Icon(Icons.refresh),
              onTap: () => _showResetDialog(settings),
            ),
            
            // About
            ListTile(
              title: const Text('About'),
              subtitle: const Text('Learn more about Sequence Timer'),
              leading: const Icon(Icons.help_outline),
              onTap: () => _showAboutDialog(),
            ),
          ],
        ),
      ),
    );
  }

  void _showSoundPicker(AppSettings settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Notification Sound'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: NotificationSoundType.values.map((sound) {
            return RadioListTile<NotificationSoundType>(
              title: Text(sound.displayName),
              subtitle: Text(sound.description),
              value: sound,
              groupValue: settings.notificationSound,
              onChanged: (value) {
                if (value != null) {
                  settings.notificationSound = value;
                  Navigator.of(context).pop();
                  // Test the new sound
                  _testCurrentSound(settings);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showDurationPicker(AppSettings settings) {
    final minutes = settings.defaultTimerDuration ~/ 60;
    final seconds = settings.defaultTimerDuration % 60;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default Timer Duration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Set the default duration for new timers'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: minutes.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final min = int.tryParse(value) ?? 0;
                      settings.defaultTimerDuration = (min * 60) + (settings.defaultTimerDuration % 60);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    initialValue: seconds.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Seconds',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final sec = int.tryParse(value) ?? 0;
                      settings.defaultTimerDuration = (settings.defaultTimerDuration ~/ 60) * 60 + sec;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showThemePicker(AppSettings settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemePreference.values.map((theme) {
            return RadioListTile<ThemePreference>(
              title: Text(theme.displayName),
              subtitle: Text(theme.description),
              value: theme,
              groupValue: settings.themePreference,
              onChanged: (value) {
                if (value != null) {
                  settings.themePreference = value;
                  Navigator.of(context).pop();
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(AppSettings settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              settings.resetToDefaults();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings reset to defaults')),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Sequence Timer',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.timer, size: 48),
      children: [
        const Text(
          'A powerful timer app for creating sequences of timers. '
          'Perfect for workouts, cooking, studying, and productivity routines.',
        ),
        const SizedBox(height: 16),
        const Text('Features:'),
        const Text('• Create timer groups with multiple timers'),
        const Text('• Customizable sound notifications'),
        const Text('• Sequential timer execution'),
        const Text('• Persistent storage'),
        const Text('• Clean, intuitive interface'),
      ],
    );
  }

  void _testCurrentSound(AppSettings settings) {
    final audioService = AudioService();
    // We'll update the audio service to use settings
    audioService.testNotificationSound();
  }
}
