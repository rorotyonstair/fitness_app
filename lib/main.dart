import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/workout_provider.dart';
import 'screens/exercise_detail_screen.dart';
import 'screens/history_screen.dart';
import 'screens/consistency_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/login_screen.dart';
import 'models/exercise.dart';
import 'screens/session_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WorkoutProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const FitnessApp(),
    ),
  );
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFC2185B),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.isLoggedIn ? const MainShell() : const LoginScreen();
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    HomeScreen(),
    ConsistencyScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.fitness_center), label: 'Latihan'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart), label: 'Konsistensi'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(
              icon: Icon(Icons.settings), label: 'Pengaturan'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = ['Semua', 'Kekuatan', 'Core', 'Kardio'];
  String _category = 'Semua';

  void _openSession(String title, List<Exercise> list) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SessionScreen(title: title, exercises: list),
      ),
    );
  }

  Widget _sessionCard(String title, List<Exercise> list) {
    final scheme = Theme.of(context).colorScheme;
    final total = list.fold<int>(0, (s, e) => s + e.durationSec) +
        15 * (list.length - 1);
    final minutes = (total / 60).round();

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primary,
          child: Icon(Icons.play_arrow, color: scheme.onPrimary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${list.length} latihan berurutan • sekitar $minutes menit'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openSession(title, list),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorkoutProvider>();
    final scheme = Theme.of(context).colorScheme;
    final all = p.exercises;
    final quick = all
        .where((e) =>
            const ['Push Up', 'Squat', 'Plank', 'Jumping Jack'].contains(e.name))
        .toList();
    final shown =
        _category == 'Semua' ? all : all.where((e) => e.category == _category).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Fitness App')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Stat(
                      icon: Icons.local_fire_department,
                      value: '${p.streak}',
                      label: 'Hari streak'),
                  _Stat(
                      icon: Icons.bolt,
                      value: p.totalKcal.toStringAsFixed(0),
                      label: 'Total kkal'),
                  _Stat(
                      icon: Icons.fitness_center,
                      value: '${p.history.length}',
                      label: 'Latihan'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _sessionCard('Sesi Cepat', quick),
          _sessionCard('Sesi Lengkap', all),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _categories
                .map((c) => ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          ...shown.map(
            (e) => Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.fitness_center)),
                title: Text(e.name),
                subtitle: Text(
                  '${e.description}\n${e.durationSec} detik • ${e.kcalFor(p.weightKg).toStringAsFixed(1)} kkal',
                ),
                isThreeLine: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExerciseDetailScreen(exercise: e),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}