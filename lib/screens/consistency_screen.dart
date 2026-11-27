import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';

class ConsistencyScreen extends StatelessWidget {
  const ConsistencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorkoutProvider>();
    final scheme = Theme.of(context).colorScheme;
    final counts = p.weeklyCounts;
    final maxCount = counts.reduce((a, b) => a > b ? a : b);
    final now = DateTime.now();
    const names = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    final days = p.thisWeekDays;
    final target = p.weeklyTarget;
    final ratio = (days / target).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('Konsistensi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_fire_department,
                  color: Colors.orange, size: 36),
              title: Text(
                '${p.streak} hari berturut-turut',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Streak latihan'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Target minggu ini',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('$days dari $target hari latihan'),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: ratio, minHeight: 10),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    days >= target
                        ? 'Target tercapai, kerja bagus!'
                        : 'Kurang ${target - days} hari lagi.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Latihan 7 hari terakhir',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (i) {
                final day = now.subtract(Duration(days: 6 - i));
                final h =
                    maxCount == 0 ? 4.0 : 4.0 + 110 * counts[i] / maxCount;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${counts[i]}'),
                    const SizedBox(height: 4),
                    Container(
                      width: 28,
                      height: h,
                      decoration: BoxDecoration(
                        color: counts[i] > 0
                            ? scheme.primary
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(names[day.weekday - 1]),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}