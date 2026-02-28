class TimerItem {
  String id;
  String name;
  Duration duration;
  String colorHex;

  TimerItem({
    required this.id,
    required this.name,
    required this.duration,
    this.colorHex = 'FF4CAF50',
  });

  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
    }
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'durationSeconds': duration.inSeconds,
        'colorHex': colorHex,
      };

  factory TimerItem.fromJson(Map<String, dynamic> json) => TimerItem(
        id: json['id'] as String,
        name: json['name'] as String,
        duration: Duration(seconds: json['durationSeconds'] as int),
        colorHex: json['colorHex'] as String? ?? 'FF4CAF50',
      );

  TimerItem copyWith({
    String? id,
    String? name,
    Duration? duration,
    String? colorHex,
  }) {
    return TimerItem(
      id: id ?? this.id,
      name: name ?? this.name,
      duration: duration ?? this.duration,
      colorHex: colorHex ?? this.colorHex,
    );
  }
}
