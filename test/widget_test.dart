// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_app/models/exercise.dart';

void main() {
  test('Perhitungan kalori sesuai berat badan', () {
    const e = Exercise(
      name: 'Test',
      description: 'Tes',
      durationSec: 60,
      kcalPerMinute: 10,
      steps: ['Langkah 1'],
    );

    expect(e.kcalFor(70), 10);
    expect(e.kcalFor(35), 5);
  });
}
