import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../widgets/exercise_animation.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  static const int restSec = 15;

  Timer? _timer;
  late int _remaining;
  bool _isRest = false;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.exercise.durationSec;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    if (_running) return;
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        if (!_isRest) {
          context.read<WorkoutProvider>().addLog(widget.exercise);
          // latihan selesai -> masuk waktu istirahat
          setState(() {
            _isRest = true;
            _remaining = restSec;
            _running = false;
          });
          _start();
        } else {
          // istirahat selesai -> kembali ke awal
          setState(() {
            _isRest = false;
            _remaining = widget.exercise.durationSec;
            _running = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sesi latihan selesai!')),
          );
        }
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _isRest = false;
      _remaining = widget.exercise.durationSec;
    });
  }

  String _format(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final d = (s % 60).toString().padLeft(2, '0');
    return '$m:$d';
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return Scaffold(
      appBar: AppBar(title: Text(e.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(e.description, textAlign: TextAlign.center),
            const SizedBox(height: 8),
                        Text(
              'Estimasi ${e.kcalFor(context.watch<WorkoutProvider>().weightKg).toStringAsFixed(1)} kkal',
            ),
            const SizedBox(height: 24),
            Text(
              _isRest ? 'ISTIRAHAT' : 'LATIHAN',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _isRest ? Colors.orange : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              _format(_remaining),
              style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _running ? _pause : _start,
                  icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                  label: Text(_running ? 'Jeda' : 'Mulai'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 32),
                        Card(
              child: SizedBox(
                width: double.infinity,
                height: 190,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: ExerciseAnimation(exerciseName: e.name),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Panduan Gerakan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(
              e.steps.length,
              (i) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 14,
                  child: Text('${i + 1}', style: const TextStyle(fontSize: 12)),
                ),
                title: Text(e.steps[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}