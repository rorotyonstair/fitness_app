import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/exercise.dart';
import '../providers/workout_provider.dart';
import '../widgets/exercise_animation.dart';

class SessionScreen extends StatefulWidget {
  final String title;
  final List<Exercise> exercises;

  const SessionScreen({
    super.key,
    required this.title,
    required this.exercises,
  });

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  static const int restSec = 15;

  Timer? _timer;
  int _index = 0;
  bool _isRest = false;
  bool _running = false;
  bool _started = false;
  bool _finished = false;
  int _completed = 0;
  double _kcal = 0;
  late int _remaining;

  List<Exercise> get _list => widget.exercises;

  @override
  void initState() {
    super.initState();
    _remaining = _list[0].durationSec;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _running = true;
      _started = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _tick() {
    if (_remaining <= 1) {
      if (!_isRest) _logCurrent();
      _nextPhase();
    } else {
      setState(() => _remaining--);
    }
  }

  void _logCurrent() {
    final e = _list[_index];
    final p = context.read<WorkoutProvider>();
    _kcal += e.kcalFor(p.weightKg);
    _completed++;
    p.addLog(e);
  }

  void _skip() {
    // melewati latihan tidak dicatat ke riwayat
    _nextPhase();
  }

  void _nextPhase() {
    HapticFeedback.mediumImpact();
    setState(() {
      if (!_isRest) {
        if (_index == _list.length - 1) {
          _timer?.cancel();
          _running = false;
          _finished = true;
          return;
        }
        _isRest = true;
        _remaining = restSec;
      } else {
        _isRest = false;
        _index++;
        _remaining = _list[_index].durationSec;
      }
    });
  }

  String _format(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final d = (s % 60).toString().padLeft(2, '0');
    return '$m:$d';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_started || _finished,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Hentikan sesi?'),
            content: const Text(
              'Latihan yang sudah selesai tetap tersimpan di riwayat.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Lanjut'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Hentikan'),
              ),
            ],
          ),
        );
        if (ok == true && mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: _finished ? _buildSummary(context) : _buildSession(context),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, size: 90, color: scheme.primary),
            const SizedBox(height: 12),
            const Text(
              'Sesi selesai!',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('$_completed dari ${_list.length} latihan diselesaikan'),
            const SizedBox(height: 4),
            Text('${_kcal.toStringAsFixed(1)} kkal terbakar'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSession(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = _isRest ? _list[_index + 1] : _list[_index];
    final number = _index + (_isRest ? 2 : 1);
    final progress = (_index + (_isRest ? 1 : 0)) / _list.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: progress, minHeight: 8),
          ),
          const SizedBox(height: 8),
          Text('Latihan $number dari ${_list.length}'),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                Text(
                  _isRest ? 'ISTIRAHAT, BERIKUTNYA' : 'LATIHAN',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _isRest ? scheme.tertiary : scheme.primary,
                  ),
                ),
                Text(
                  shown.name,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold),
                ),
                Text(
                  _format(_remaining),
                  style: const TextStyle(
                      fontSize: 72, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Card(
            child: SizedBox(
              width: double.infinity,
              height: 190,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ExerciseAnimation(
                  key: ValueKey('${shown.name}-$_index-$_isRest'),
                  exerciseName: shown.name,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _running ? _pause : _start,
                icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                label: Text(
                  _running ? 'Jeda' : (_started ? 'Lanjut' : 'Mulai Sesi'),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _started ? _skip : null,
                icon: const Icon(Icons.skip_next),
                label: const Text('Lewati'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Panduan Gerakan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...List.generate(
            shown.steps.length,
            (i) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 14,
                child: Text('${i + 1}', style: const TextStyle(fontSize: 12)),
              ),
              title: Text(shown.steps[i]),
            ),
          ),
        ],
      ),
    );
  }
}