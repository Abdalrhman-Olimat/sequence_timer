import 'timer_item.dart';

/// Timer group model representing a collection of timers that run sequentially
class TimerGroup {
  final int? id;
  final String name;
  final List<TimerItem> timers;

  TimerGroup({
    this.id,
    required this.name,
    this.timers = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory TimerGroup.fromMap(Map<String, dynamic> map) {
    return TimerGroup(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
    );
  }

  TimerGroup copyWith({
    int? id,
    String? name,
    List<TimerItem>? timers,
  }) {
    return TimerGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      timers: timers ?? this.timers,
    );
  }

  /// Returns total duration of all timers in the group
  int get totalDuration {
    return timers.fold(0, (sum, timer) => sum + timer.durationInSeconds);
  }

  /// Returns formatted total duration as HH:MM:SS or MM:SS
  String get formattedTotalDuration {
    final totalSeconds = totalDuration;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}
