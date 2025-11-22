class Session {
  final DateTime startTime;
  final DateTime endTime;
  final Map<String, int> exerciseTotals;
  final Duration duration;

  Session({
    required this.startTime,
    required this.endTime,
    required this.exerciseTotals,
    required this.duration,
  });

  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    return "${hours}h ${minutes}m ${seconds}s";
  }

  String get formattedDate {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${months[startTime.month - 1]} ${startTime.day}, ${startTime.year}";
  }

  String get formattedTime {
    final hour = startTime.hour > 12 ? startTime.hour - 12 : startTime.hour;
    final period = startTime.hour >= 12 ? 'PM' : 'AM';
    return "${hour}:${startTime.minute.toString().padLeft(2, '0')} $period";
  }

  Map<String, dynamic> toJson() => {
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'exerciseTotals': exerciseTotals,
    'duration': duration.inSeconds,
  };

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      exerciseTotals: Map<String, int>.from(json['exerciseTotals']),
      duration: Duration(seconds: json['duration']),
    );
  }
}