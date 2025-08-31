import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/timer_group.dart';
import '../models/timer_item.dart';
import 'audio_service.dart';

/// Enum for timer states
enum TimerState { stopped, running, paused }

/// Service for managing timer execution and state
class TimerService extends ChangeNotifier {
  static final TimerService _instance = TimerService._internal();
  factory TimerService() => _instance;
  TimerService._internal();

  Timer? _timer;
  TimerGroup? _currentGroup;
  int _currentTimerIndex = 0;
  int _remainingSeconds = 0;
  TimerState _state = TimerState.stopped;
  int _currentCycle = 1;

  final AudioService _audioService = AudioService();

  // Getters
  TimerGroup? get currentGroup => _currentGroup;
  TimerItem? get currentTimer => _currentGroup?.timers.isNotEmpty == true 
      ? _currentGroup!.timers[_currentTimerIndex] 
      : null;
  TimerItem? get nextTimer {
    if (_currentGroup?.timers.isNotEmpty != true) return null;
    final nextIndex = (_currentTimerIndex + 1) % _currentGroup!.timers.length;
    return _currentGroup!.timers[nextIndex];
  }
  int get remainingSeconds => _remainingSeconds;
  TimerState get state => _state;
  int get currentTimerIndex => _currentTimerIndex;
  int get currentCycle => _currentCycle;
  bool get isRunning => _state == TimerState.running;
  bool get isPaused => _state == TimerState.paused;
  bool get isStopped => _state == TimerState.stopped;

  /// Returns remaining time formatted as MM:SS
  String get formattedRemainingTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Returns progress as a value between 0.0 and 1.0
  double get progress {
    if (currentTimer == null) return 0.0;
    final totalSeconds = currentTimer!.durationInSeconds;
    if (totalSeconds == 0) return 1.0;
    return (_remainingSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  /// Starts a timer group
  void startGroup(TimerGroup group) {
    if (group.timers.isEmpty) return;

    if (kDebugMode) {
      print('🚀 STARTING NEW TIMER GROUP: ${group.name}');
      print('🚀 Group has ${group.timers.length} timers');
    }

    _currentGroup = group;
    _currentTimerIndex = 0;
    _currentCycle = 1;
    _remainingSeconds = group.timers[0].durationInSeconds;
    _state = TimerState.running;
    
    _startTimer();
    notifyListeners();
    
    if (kDebugMode) {
      print('🚀 Timer group started successfully');
    }
  }

  /// Pauses the current timer
  void pause() {
    if (_state != TimerState.running) return;
    
    _timer?.cancel();
    _timer = null;
    _state = TimerState.paused;
    notifyListeners();
  }

  /// Resumes the paused timer
  void resume() {
    if (_state != TimerState.paused) return;
    
    _state = TimerState.running;
    _startTimer();
    notifyListeners();
  }

  /// Stops the timer group completely
  void stop() {
    if (kDebugMode) {
      print('🛑 STOPPING TIMER SERVICE');
    }
    
    _timer?.cancel();
    _timer = null;
    _state = TimerState.stopped;
    _currentGroup = null;
    _currentTimerIndex = 0;
    _remainingSeconds = 0;
    _currentCycle = 1;
    notifyListeners();
    
    if (kDebugMode) {
      print('🛑 Timer service stopped completely');
    }
  }

  /// Skips to the next timer in the group
  void skipToNext() {
    if (_currentGroup?.timers.isEmpty != false) return;

    _timer?.cancel();
    _timer = null;
    _moveToNextTimer();
  }

  /// Starts the internal timer
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _onTimerComplete();
      }
    });
  }

  /// Handles timer completion
  void _onTimerComplete() {
    _timer?.cancel();
    _timer = null;
    
    if (kDebugMode) {
      print('⏰ TIMER COMPLETED - Playing notification sound');
    }
    
    // Play notification sound
    _audioService.playNotificationSound();
    
    if (kDebugMode) {
      print('⏰ Notification sound call completed, moving to next timer');
    }
    
    // Move to next timer
    _moveToNextTimer();
  }

  /// Moves to the next timer in the sequence
  void _moveToNextTimer() {
    if (_currentGroup?.timers.isEmpty != false) {
      stop();
      return;
    }

    _currentTimerIndex++;
    
    // If we've completed all timers in the group, start over
    if (_currentTimerIndex >= _currentGroup!.timers.length) {
      _currentTimerIndex = 0;
      _currentCycle++;
    }

    // Set up the next timer
    _remainingSeconds = _currentGroup!.timers[_currentTimerIndex].durationInSeconds;
    
    if (_state == TimerState.running) {
      _startTimer();
    }
    
    notifyListeners();
  }

  /// Resets to the first timer in the group
  void resetToFirst() {
    if (_currentGroup?.timers.isEmpty != false) return;

    _timer?.cancel();
    _timer = null;
    _currentTimerIndex = 0;
    _remainingSeconds = _currentGroup!.timers[0].durationInSeconds;
    _currentCycle = 1;
    
    if (_state == TimerState.running) {
      _startTimer();
    }
    
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
