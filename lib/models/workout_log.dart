class WorkoutLog {
  final int? id;
  final String exerciseName;
  final int durationSec;
  final double kcal;
  final DateTime date;

  WorkoutLog({
    this.id,
    required this.exerciseName,
    required this.durationSec,
    required this.kcal,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'exercise_name': exerciseName,
        'duration_sec': durationSec,
        'kcal': kcal,
        'date': date.toIso8601String(),
      };

  factory WorkoutLog.fromMap(Map<String, dynamic> m) => WorkoutLog(
        id: m['id'] as int?,
        exerciseName: m['exercise_name'] as String,
        durationSec: m['duration_sec'] as int,
        kcal: (m['kcal'] as num).toDouble(),
        date: DateTime.parse(m['date'] as String),
      );
}