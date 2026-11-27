import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_app/models/exercise.dart';

void main() {
  test('Kalori dihitung dengan rumus MET', () {
    const e = Exercise(
      name: 'Test',
      category: 'Tes',
      description: 'Tes',
      durationSec: 3600,
      met: 8,
      steps: ['Langkah 1'],
    );

    expect(e.kcalFor(60), 480);
  });
}