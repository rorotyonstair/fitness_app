import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../models/exercise.dart';
import '../models/workout_log.dart';

class WorkoutProvider extends ChangeNotifier {
  WorkoutProvider() {
    loadHistory();
    loadWeight();
  }

  final List<Exercise> _exercises = const [
    Exercise(
      name: 'Push Up',
      category: 'Kekuatan',
      description: 'Latihan dada, bahu, dan triceps.',
      durationSec: 60,
      met: 8.0,
      steps: [
        'Mulai dari posisi plank tinggi, tangan sejajar bahu.',
        'Luruskan badan dari kepala sampai tumit, kencangkan perut.',
        'Turunkan dada hingga hampir menyentuh lantai.',
        'Dorong tubuh kembali ke atas sambil mengembuskan napas.',
      ],
    ),
    Exercise(
      name: 'Squat',
      category: 'Kekuatan',
      description: 'Latihan paha dan bokong.',
      durationSec: 60,
      met: 5.0,
      steps: [
        'Berdiri dengan kaki selebar bahu.',
        'Dorong pinggul ke belakang seperti hendak duduk.',
        'Turunkan tubuh hingga paha sejajar lantai, punggung lurus.',
        'Dorong lewat tumit untuk kembali berdiri.',
      ],
    ),
    Exercise(
      name: 'Lunges',
      category: 'Kekuatan',
      description: 'Latihan paha, bokong, dan keseimbangan.',
      durationSec: 60,
      met: 4.0,
      steps: [
        'Berdiri tegak, kaki selebar pinggul.',
        'Melangkah ke depan dengan satu kaki.',
        'Turunkan tubuh hingga kedua lutut membentuk sudut sekitar 90 derajat.',
        'Dorong kembali ke posisi awal, lalu ganti kaki.',
      ],
    ),
    Exercise(
      name: 'Plank',
      category: 'Core',
      description: 'Latihan otot inti (core).',
      durationSec: 45,
      met: 3.8,
      steps: [
        'Tumpu tubuh pada lengan bawah, siku di bawah bahu.',
        'Luruskan badan dari kepala sampai tumit.',
        'Kencangkan perut dan bokong, jangan biarkan pinggang turun.',
        'Tahan posisi sambil bernapas normal.',
      ],
    ),
    Exercise(
      name: 'Mountain Climber',
      category: 'Core',
      description: 'Latihan core dan kardio dari posisi plank.',
      durationSec: 45,
      met: 8.0,
      steps: [
        'Mulai dari posisi plank tinggi.',
        'Tarik satu lutut ke arah dada.',
        'Ganti kaki dengan cepat seperti berlari di tempat.',
        'Jaga punggung tetap lurus dan pinggul stabil.',
      ],
    ),
    Exercise(
      name: 'Jumping Jack',
      category: 'Kardio',
      description: 'Kardio seluruh tubuh.',
      durationSec: 60,
      met: 8.0,
      steps: [
        'Berdiri tegak, kaki rapat, tangan di samping badan.',
        'Lompat sambil membuka kaki dan angkat tangan ke atas kepala.',
        'Lompat kembali ke posisi awal.',
        'Ulangi dengan ritme stabil dan mendarat dengan lembut.',
      ],
    ),
    Exercise(
      name: 'High Knees',
      category: 'Kardio',
      description: 'Lari di tempat dengan lutut tinggi.',
      durationSec: 45,
      met: 8.0,
      steps: [
        'Berdiri tegak dengan kaki selebar pinggul.',
        'Angkat satu lutut setinggi pinggul.',
        'Ganti kaki dengan cepat sambil mengayunkan tangan.',
        'Mendarat di ujung kaki dan jaga tubuh tetap tegak.',
      ],
    ),
    Exercise(
      name: 'Burpee',
      category: 'Kardio',
      description: 'Gerakan gabungan untuk seluruh tubuh.',
      durationSec: 45,
      met: 8.0,
      steps: [
        'Berdiri tegak, lalu turun ke posisi jongkok.',
        'Lompatkan kedua kaki ke belakang hingga posisi plank.',
        'Lompatkan kaki kembali ke posisi jongkok.',
        'Melompat ke atas dengan tangan terangkat.',
      ],
    ),
  ];

  List<WorkoutLog> _history = [];
  double _weightKg = 60;

  List<Exercise> get exercises => List.unmodifiable(_exercises);
  List<WorkoutLog> get history => List.unmodifiable(_history);
  double get weightKg => _weightKg;

  double get totalKcal => _history.fold(0, (sum, l) => sum + l.kcal);

  Future<void> loadHistory() async {
    try {
      _history = await DbHelper.instance.getLogs();
    } catch (e) {
      debugPrint('DB error: $e');
    }
    notifyListeners();
  }

  Future<void> addLog(Exercise e) async {
    try {
      await DbHelper.instance.insertLog(
        WorkoutLog(
          exerciseName: e.name,
          durationSec: e.durationSec,
          kcal: e.kcalFor(_weightKg),
          date: DateTime.now(),
        ),
      );
      await loadHistory();
    } catch (err) {
      debugPrint('DB error: $err');
    }
  }

  Future<void> deleteLog(int id) async {
    try {
      await DbHelper.instance.deleteLog(id);
      await loadHistory();
    } catch (err) {
      debugPrint('DB error: $err');
    }
  }

  Future<void> loadWeight() async {
    final prefs = await SharedPreferences.getInstance();
    _weightKg = prefs.getDouble('weight_kg') ?? 60;
    _weeklyTarget = prefs.getInt('weekly_target') ?? 4;
    notifyListeners();
  }

  Future<void> setWeight(double kg) async {
    _weightKg = kg;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('weight_kg', kg);
    notifyListeners();
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // Jumlah latihan per hari, 7 hari terakhir (indeks 6 = hari ini)
  List<int> get weeklyCounts {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return _history.where((l) => _sameDay(l.date, day)).length;
    });
  }

  // Hari berturut-turut yang ada latihan
  int get streak {
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!_history.any((l) => _sameDay(l.date, day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (_history.any((l) => _sameDay(l.date, day))) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
    int _weeklyTarget = 4;
  int get weeklyTarget => _weeklyTarget;

  Future<void> setWeeklyTarget(int n) async {
    _weeklyTarget = n.clamp(1, 7);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('weekly_target', _weeklyTarget);
    notifyListeners();
  }

  // Jumlah hari berbeda yang ada latihan sejak hari Senin minggu ini
  int get thisWeekDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: now.weekday - 1));
    final days = <DateTime>{};
    for (final l in _history) {
      final d = DateTime(l.date.year, l.date.month, l.date.day);
      if (!d.isBefore(monday)) days.add(d);
    }
    return days.length;
  }
}