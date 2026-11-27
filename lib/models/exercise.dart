class Exercise {
  final String name;
  final String category;
  final String description;
  final int durationSec;
  final double met;
  final List<String> steps;

  const Exercise({
    required this.name,
    required this.category,
    required this.description,
    required this.durationSec,
    required this.met,
    required this.steps,
  });

  // kkal = MET x berat badan (kg) x durasi (jam)
  double kcalFor(double weightKg) => met * weightKg * durationSec / 3600;

  double get totalKcal => kcalFor(70);
}