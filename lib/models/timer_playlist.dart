import 'timer_item.dart';

class TimerPlaylist {
  String id;
  String name;
  String description;
  List<TimerItem> timers;
  String iconName;

  TimerPlaylist({
    required this.id,
    required this.name,
    this.description = '',
    List<TimerItem>? timers,
    this.iconName = 'timer',
  }) : timers = timers ?? [];

  Duration get totalDuration =>
      timers.fold(Duration.zero, (sum, t) => sum + t.duration);

  String get formattedTotalDuration {
    final hours = totalDuration.inHours;
    final minutes = totalDuration.inMinutes.remainder(60);
    final seconds = totalDuration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
    }
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'timers': timers.map((t) => t.toJson()).toList(),
        'iconName': iconName,
      };

  factory TimerPlaylist.fromJson(Map<String, dynamic> json) => TimerPlaylist(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        timers: (json['timers'] as List<dynamic>?)
                ?.map((t) => TimerItem.fromJson(t as Map<String, dynamic>))
                .toList() ??
            [],
        iconName: json['iconName'] as String? ?? 'timer',
      );

  TimerPlaylist copyWith({
    String? id,
    String? name,
    String? description,
    List<TimerItem>? timers,
    String? iconName,
  }) {
    return TimerPlaylist(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      timers: timers ?? this.timers.map((t) => t.copyWith()).toList(),
      iconName: iconName ?? this.iconName,
    );
  }
}
