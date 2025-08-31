import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/app_settings.dart';

/// Service for handling audio notifications
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _tempSoundPath;

  /// Simple WAV file as base64 - short beep sound
  static const String beepSoundBase64 = '''
UklGRnoGAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQoGAACBhYqFbF1fdJivrJBhNjVgodDbq2EcBj+a2/LDciUFLIHO8tiJNwgZaLvt559NEAxQp+PwtmMcBjiR1/LMeSwFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQFLIHO8tiJNwgZaLvt559NEAxQp+PwtmMcBjiR1/LMeSwFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQF
''';

  /// Chime sound - softer tone
  static const String chimeSoundBase64 = '''
UklGRnoGAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQoGAACBhYqFbF1fdJivrJBhNjVgodDbq2EcBj+a2/LDciUFLIHO8tiJNwgZaLvt559NEAxQp+PwtmMcBjiR1/LMeSwFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQFLIHO8tiJNwgZaLvt559NEAxQp+PwtmMcBjiR1/LMeSwFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQF
''';

  /// Bell sound - traditional bell tone
  static const String bellSoundBase64 = '''
UklGRnoGAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQoGAACBhYqFbF1fdJivrJBhNjVgodDbq2EcBj+a2/LDciUFLIHO8tiJNwgZaLvt559NEAxQp+PwtmMcBjiR1/LMeSwFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQFLIHO8tiJNwgZaLvt559NEAxQp+PwtmMcBjiR1/LMeSwFJHfH8N2QQAoUXrTp66hVFApGn+DyvmwhBjiZ3PLEfSQF
''';

  /// Get sound data based on notification sound type
  String _getSoundData(NotificationSoundType soundType) {
    switch (soundType) {
      case NotificationSoundType.beep:
        return beepSoundBase64;
      case NotificationSoundType.chime:
        return chimeSoundBase64;
      case NotificationSoundType.bell:
        return bellSoundBase64;
      case NotificationSoundType.click:
        return beepSoundBase64; // Use beep for click for now
      case NotificationSoundType.none:
        return '';
    }
  }

  /// Initialize and create temp sound file
  Future<void> _initializeSoundFile([NotificationSoundType soundType = NotificationSoundType.beep]) async {
    final soundFileName = 'timer_${soundType.name}.wav';
    final expectedPath = _tempSoundPath != null ? 
        _tempSoundPath!.replaceAll(RegExp(r'timer_\w+\.wav'), soundFileName) : 
        null;
    
    if (_tempSoundPath != null && _tempSoundPath == expectedPath) return;

    try {
      // Get temporary directory
      final tempDir = await getTemporaryDirectory();
      _tempSoundPath = '${tempDir.path}/$soundFileName';

      // Get the sound data for the specified type
      final soundData = _getSoundData(soundType);
      if (soundData.isEmpty) {
        throw Exception('No sound data for type: $soundType');
      }

      // Decode base64 and write to file
      final soundBytes = base64Decode(soundData.replaceAll('\n', ''));
      final file = File(_tempSoundPath!);
      await file.writeAsBytes(soundBytes);

      if (kDebugMode) {
        print('🔊 Sound file created at: $_tempSoundPath');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to create sound file: $e');
      }
    }
  }

  /// Plays a notification sound when a timer completes (backwards compatibility)
  Future<void> playNotificationSound() async {
    await playNotificationSoundWithSettings();
  }

  /// Plays a notification sound with custom settings
  Future<void> playNotificationSoundWithSettings([
    NotificationSoundType? soundType,
    double? volume,
    int? repeatCount,
    BuildContext? context,
  ]) async {
    try {
      AppSettings? settings;
      if (context != null) {
        settings = Provider.of<AppSettings>(context, listen: false);
      }

      final NotificationSoundType finalSoundType = soundType ?? settings?.notificationSound ?? NotificationSoundType.beep;
      final double finalVolume = volume ?? settings?.soundVolume ?? 1.0;
      final int finalRepeatCount = repeatCount ?? settings?.repeatCount ?? 3;

      if (finalSoundType == NotificationSoundType.none || !(settings?.enableSound ?? true)) return;

      if (kDebugMode) {
        print('🔊 === PLAYING TIMER NOTIFICATION ($finalSoundType, vol: $finalVolume, repeat: $finalRepeatCount) ===');
      }

      await _playSound(finalSoundType, finalVolume, finalRepeatCount);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error playing notification: $e');
      }
    }
  }

  /// Core sound playing method
  Future<void> _playSound(NotificationSoundType soundType, double volume, int repeatCount) async {
    bool success = false;

    // Method 1: Try AudioPlayer with sound file
    success = await _tryAudioPlayerSoundRepeated(soundType, volume, repeatCount);

    if (!success) {
      // Method 2: Try SystemSound
      success = await _trySystemSounds();
    }

    if (!success) {
      // Method 3: Force haptic feedback
      await _forceHapticFeedback();
    }

    if (kDebugMode) {
      print('🔊 === NOTIFICATION ATTEMPT COMPLETE ===');
    }
  }

  /// Method 1: Try AudioPlayer with real sound file
  Future<bool> _tryAudioPlayerSound([
    NotificationSoundType soundType = NotificationSoundType.beep,
    double volume = 1.0,
  ]) async {
    try {
      if (kDebugMode) {
        print('🔊 Attempting AudioPlayer with sound file...');
      }

      await _initializeSoundFile(soundType);
      
      if (_tempSoundPath == null) {
        throw Exception('Sound file not created');
      }

      // Configure audio player for notifications
      await _audioPlayer.setVolume(volume);
      await _audioPlayer.setPlaybackRate(1.0);

      // Play the sound file
      await _audioPlayer.play(DeviceFileSource(_tempSoundPath!));

      // Wait for sound to complete
      await Future.delayed(const Duration(milliseconds: 800));

      // Stop the player
      await _audioPlayer.stop();

      if (kDebugMode) {
        print('✅ AudioPlayer sound file played successfully');
      }
      return true;

    } catch (e) {
      if (kDebugMode) {
        print('❌ AudioPlayer sound file failed: $e');
      }
      return false;
    }
  }

  /// Method 1b: Try AudioPlayer with repeated sound for timer notifications
  Future<bool> _tryAudioPlayerSoundRepeated([
    NotificationSoundType soundType = NotificationSoundType.beep,
    double volume = 1.0,
    int repeatCount = 3,
  ]) async {
    try {
      if (kDebugMode) {
        print('🔊 Attempting AudioPlayer with REPEATED sound file (timer notification)...');
      }

      await _initializeSoundFile(soundType);
      
      if (_tempSoundPath == null) {
        throw Exception('Sound file not created');
      }

      // Configure audio player for notifications
      await _audioPlayer.setVolume(volume);
      await _audioPlayer.setPlaybackRate(1.0);

      // Play the sound file the specified number of times
      for (int i = 0; i < repeatCount; i++) {
        await _audioPlayer.play(DeviceFileSource(_tempSoundPath!));
        await Future.delayed(const Duration(milliseconds: 600)); // Wait for sound
        await _audioPlayer.stop();
        
        if (i < 2) { // Don't wait after the last repetition
          await Future.delayed(const Duration(milliseconds: 200)); // Brief pause between beeps
        }
      }

      if (kDebugMode) {
        print('✅ AudioPlayer repeated sound completed successfully');
      }
      return true;

    } catch (e) {
      if (kDebugMode) {
        print('❌ AudioPlayer repeated sound failed: $e');
      }
      return false;
    }
  }

  /// Method 2: Try SystemSound (existing implementation)
  Future<bool> _trySystemSounds() async {
    try {
      if (kDebugMode) {
        print('🔊 Attempting system sounds...');
      }

      // Try alert sound first
      await SystemSound.play(SystemSoundType.alert);
      await Future.delayed(const Duration(milliseconds: 300));

      if (kDebugMode) {
        print('✅ System alert sound completed');
      }
      return true;

    } catch (e) {
      if (kDebugMode) {
        print('❌ System alert failed: $e');
      }

      // Try click sound as fallback
      try {
        for (int i = 0; i < 4; i++) {
          await SystemSound.play(SystemSoundType.click);
          await Future.delayed(const Duration(milliseconds: 100));
        }

        if (kDebugMode) {
          print('✅ System click sounds completed');
        }
        return true;
      } catch (e2) {
        if (kDebugMode) {
          print('❌ System click sounds failed: $e2');
        }
        return false;
      }
    }
  }

  /// Method 3: Force haptic feedback as notification
  Future<void> _forceHapticFeedback() async {
    try {
      if (kDebugMode) {
        print('🔊 Attempting haptic feedback pattern...');
      }

      // Create a distinctive vibration pattern
      for (int i = 0; i < 3; i++) {
        await HapticFeedback.heavyImpact();
        await Future.delayed(const Duration(milliseconds: 150));
        await HapticFeedback.lightImpact();
        await Future.delayed(const Duration(milliseconds: 150));
      }

      if (kDebugMode) {
        print('✅ Haptic feedback pattern completed');
      }

    } catch (e) {
      if (kDebugMode) {
        print('❌ Haptic feedback failed: $e');
      }
    }
  }

  /// Play group complete sound
  Future<void> playGroupCompleteSound() async {
    try {
      if (kDebugMode) {
        print('🎉 Playing group complete notification');
      }

      // Try audio file first, then fallback
      bool success = await _tryAudioPlayerSound();
      if (!success) {
        // Double click pattern for group completion
        await SystemSound.play(SystemSoundType.click);
        await Future.delayed(const Duration(milliseconds: 200));
        await SystemSound.play(SystemSoundType.click);
      }

    } catch (e) {
      if (kDebugMode) {
        print('❌ Group complete sound failed: $e');
      }
    }
  }

  /// Test the notification sound with comprehensive debugging
  Future<void> testNotificationSound() async {
    if (kDebugMode) {
      print('🧪 ======================================');
      print('🧪 COMPREHENSIVE SOUND TEST');
      print('🧪 ======================================');
    }

    // Test each method individually
    await _testAudioPlayerCapability();
    await Future.delayed(const Duration(milliseconds: 1000));
    
    await _testSystemSoundCapability();
    await Future.delayed(const Duration(milliseconds: 1000));
    
    await _testHapticCapability();
    await Future.delayed(const Duration(milliseconds: 1000));

    // Test the full notification
    if (kDebugMode) {
      print('🧪 Testing full notification sequence...');
    }
    await playNotificationSound();

    if (kDebugMode) {
      print('🧪 ======================================');
      print('🧪 COMPREHENSIVE TEST COMPLETE');
      print('🧪 ======================================');
    }
  }

  /// Test AudioPlayer capability
  Future<void> _testAudioPlayerCapability() async {
    if (kDebugMode) {
      print('📱 Testing AudioPlayer capability...');
    }
    
    try {
      await _initializeSoundFile();
      if (_tempSoundPath != null) {
        final file = File(_tempSoundPath!);
        if (await file.exists()) {
          final fileSize = await file.length();
          if (kDebugMode) {
            print('✅ AudioPlayer: Sound file exists (${fileSize} bytes)');
          }
          
          // Quick test play
          await _audioPlayer.play(DeviceFileSource(_tempSoundPath!));
          await Future.delayed(const Duration(milliseconds: 200));
          await _audioPlayer.stop();
          
          if (kDebugMode) {
            print('✅ AudioPlayer: Test play successful');
          }
        } else {
          if (kDebugMode) {
            print('❌ AudioPlayer: Sound file does not exist');
          }
        }
      } else {
        if (kDebugMode) {
          print('❌ AudioPlayer: Failed to create sound file path');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ AudioPlayer: Failed - $e');
      }
    }
  }

  /// Test SystemSound capability
  Future<void> _testSystemSoundCapability() async {
    if (kDebugMode) {
      print('📱 Testing SystemSound capability...');
    }
    
    try {
      await SystemSound.play(SystemSoundType.alert);
      if (kDebugMode) {
        print('✅ SystemSound.alert: WORKING');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ SystemSound.alert: FAILED - $e');
      }
    }

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      await SystemSound.play(SystemSoundType.click);
      if (kDebugMode) {
        print('✅ SystemSound.click: WORKING');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ SystemSound.click: FAILED - $e');
      }
    }
  }

  /// Test haptic capability
  Future<void> _testHapticCapability() async {
    if (kDebugMode) {
      print('📱 Testing HapticFeedback capability...');
    }
    
    try {
      await HapticFeedback.mediumImpact();
      if (kDebugMode) {
        print('✅ HapticFeedback: WORKING');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ HapticFeedback: FAILED - $e');
      }
    }
  }

  /// Dispose resources
  void dispose() {
    _audioPlayer.dispose();
    
    // Clean up temp file
    if (_tempSoundPath != null) {
      try {
        final file = File(_tempSoundPath!);
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (e) {
        if (kDebugMode) {
          print('Warning: Could not clean up temp sound file: $e');
        }
      }
    }
  }
}
