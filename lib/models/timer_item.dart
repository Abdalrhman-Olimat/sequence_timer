/// Timer model representing a single timer in a group
class TimerItem {
  final int? id;
  final String name;
  final int durationInSeconds;
  final int groupId;

  TimerItem({
    this.id,
    required this.name,
    required this.durationInSeconds,
    required this.groupId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'duration_in_seconds': durationInSeconds,
      'group_id': groupId,
    };
  }

  factory TimerItem.fromMap(Map<String, dynamic> map) {
    return TimerItem(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      durationInSeconds: map['duration_in_seconds']?.toInt() ?? 0,
      groupId: map['group_id']?.toInt() ?? 0,
    );
  }

  TimerItem copyWith({
    int? id,
    String? name,
    int? durationInSeconds,
    int? groupId,
  }) {
    return TimerItem(
      id: id ?? this.id,
      name: name ?? this.name,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      groupId: groupId ?? this.groupId,
    );
  }

  /// Returns duration formatted as MM:SS
  String get formattedDuration {
    final minutes = durationInSeconds ~/ 60;
    final seconds = durationInSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
