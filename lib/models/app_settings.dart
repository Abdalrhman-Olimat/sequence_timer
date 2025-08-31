import 'package:flutter/foundation.dart';

/// Enum for notification sound types
enum NotificationSoundType {
  beep('Beep', 'Classic beep sound'),
  chime('Chime', 'Soft chime sound'),
  bell('Bell', 'Traditional bell'),
  click('Click', 'Simple click sound'),
  none('None', 'No sound (vibration only)');

  const NotificationSoundType(this.displayName, this.description);
  final String displayName;
  final String description;
}

/// Enum for theme preferences
enum ThemePreference {
  system('System', 'Follow system theme'),
  light('Light', 'Always use light theme'),
  dark('Dark', 'Always use dark theme');

  const ThemePreference(this.displayName, this.description);
  final String displayName;
  final String description;
}

/// App settings model
class AppSettings extends ChangeNotifier {
  // Sound Settings
  NotificationSoundType _notificationSound = NotificationSoundType.beep;
  double _soundVolume = 1.0;
  bool _enableSound = true;
  bool _enableVibration = true;
  int _repeatCount = 3; // How many times to repeat the notification sound

  // Timer Settings
  int _defaultTimerDuration = 300; // 5 minutes in seconds
  bool _autoLoopEnabled = false;
  bool _showMilliseconds = false;
  bool _keepScreenOn = true;

  // UI Settings
  ThemePreference _themePreference = ThemePreference.system;
  bool _showTimerNames = true;
  bool _showProgressPercentage = false;

  // App Settings
  String _appVersion = '1.0.0';
  
  // Getters
  NotificationSoundType get notificationSound => _notificationSound;
  double get soundVolume => _soundVolume;
  bool get enableSound => _enableSound;
  bool get enableVibration => _enableVibration;
  int get repeatCount => _repeatCount;
  
  int get defaultTimerDuration => _defaultTimerDuration;
  bool get autoLoopEnabled => _autoLoopEnabled;
  bool get showMilliseconds => _showMilliseconds;
  bool get keepScreenOn => _keepScreenOn;
  
  ThemePreference get themePreference => _themePreference;
  bool get showTimerNames => _showTimerNames;
  bool get showProgressPercentage => _showProgressPercentage;
  
  String get appVersion => _appVersion;

  // Setters with notification
  set notificationSound(NotificationSoundType value) {
    _notificationSound = value;
    notifyListeners();
  }

  set soundVolume(double value) {
    _soundVolume = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  set enableSound(bool value) {
    _enableSound = value;
    notifyListeners();
  }

  set enableVibration(bool value) {
    _enableVibration = value;
    notifyListeners();
  }

  set repeatCount(int value) {
    _repeatCount = value.clamp(1, 10);
    notifyListeners();
  }

  set defaultTimerDuration(int value) {
    _defaultTimerDuration = value.clamp(1, 3600); // 1 second to 1 hour
    notifyListeners();
  }

  set autoLoopEnabled(bool value) {
    _autoLoopEnabled = value;
    notifyListeners();
  }

  set showMilliseconds(bool value) {
    _showMilliseconds = value;
    notifyListeners();
  }

  set keepScreenOn(bool value) {
    _keepScreenOn = value;
    notifyListeners();
  }

  set themePreference(ThemePreference value) {
    _themePreference = value;
    notifyListeners();
  }

  set showTimerNames(bool value) {
    _showTimerNames = value;
    notifyListeners();
  }

  set showProgressPercentage(bool value) {
    _showProgressPercentage = value;
    notifyListeners();
  }

  /// Format default timer duration as MM:SS
  String get formattedDefaultDuration {
    final minutes = _defaultTimerDuration ~/ 60;
    final seconds = _defaultTimerDuration % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Reset all settings to defaults
  void resetToDefaults() {
    _notificationSound = NotificationSoundType.beep;
    _soundVolume = 1.0;
    _enableSound = true;
    _enableVibration = true;
    _repeatCount = 3;
    
    _defaultTimerDuration = 300;
    _autoLoopEnabled = false;
    _showMilliseconds = false;
    _keepScreenOn = true;
    
    _themePreference = ThemePreference.system;
    _showTimerNames = true;
    _showProgressPercentage = false;
    
    notifyListeners();
  }

  /// Convert to JSON for persistence
  Map<String, dynamic> toJson() {
    return {
      'notificationSound': _notificationSound.name,
      'soundVolume': _soundVolume,
      'enableSound': _enableSound,
      'enableVibration': _enableVibration,
      'repeatCount': _repeatCount,
      'defaultTimerDuration': _defaultTimerDuration,
      'autoLoopEnabled': _autoLoopEnabled,
      'showMilliseconds': _showMilliseconds,
      'keepScreenOn': _keepScreenOn,
      'themePreference': _themePreference.name,
      'showTimerNames': _showTimerNames,
      'showProgressPercentage': _showProgressPercentage,
    };
  }

  /// Load from JSON
  void fromJson(Map<String, dynamic> json) {
    _notificationSound = NotificationSoundType.values.firstWhere(
      (e) => e.name == json['notificationSound'],
      orElse: () => NotificationSoundType.beep,
    );
    _soundVolume = (json['soundVolume'] as num?)?.toDouble() ?? 1.0;
    _enableSound = json['enableSound'] as bool? ?? true;
    _enableVibration = json['enableVibration'] as bool? ?? true;
    _repeatCount = json['repeatCount'] as int? ?? 3;
    
    _defaultTimerDuration = json['defaultTimerDuration'] as int? ?? 300;
    _autoLoopEnabled = json['autoLoopEnabled'] as bool? ?? false;
    _showMilliseconds = json['showMilliseconds'] as bool? ?? false;
    _keepScreenOn = json['keepScreenOn'] as bool? ?? true;
    
    _themePreference = ThemePreference.values.firstWhere(
      (e) => e.name == json['themePreference'],
      orElse: () => ThemePreference.system,
    );
    _showTimerNames = json['showTimerNames'] as bool? ?? true;
    _showProgressPercentage = json['showProgressPercentage'] as bool? ?? false;
    
    notifyListeners();
  }
}
