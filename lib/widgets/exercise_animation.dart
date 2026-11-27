import 'dart:math' as math;
import 'package:flutter/material.dart';

class Pose {
  final bool side;
  final Offset head, neck, hip;
  final Offset elbowA, handA, elbowB, handB;
  final Offset kneeA, footA, kneeB, footB;

  Pose({
    required this.side,
    required this.head,
    required this.neck,
    required this.hip,
    required this.elbowA,
    required this.handA,
    required this.elbowB,
    required this.handB,
    required this.kneeA,
    required this.footA,
    required this.kneeB,
    required this.footB,
  });

  // Pose tampak samping: anggota badan sisi B digeser sedikit (efek kedalaman)
  factory Pose.side({
    required Offset head,
    required Offset neck,
    required Offset hip,
    required Offset elbow,
    required Offset hand,
    required Offset knee,
    required Offset foot,
  }) {
    const d = Offset(-6, 0);
    return Pose(
      side: true,
      head: head,
      neck: neck,
      hip: hip,
      elbowA: elbow,
      handA: hand,
      elbowB: elbow + d,
      handB: hand + d,
      kneeA: knee,
      footA: foot,
      kneeB: knee + d,
      footB: foot + d,
    );
  }

  static Pose lerp(Pose a, Pose b, double t) {
    Offset l(Offset x, Offset y) => Offset.lerp(x, y, t)!;
    return Pose(
      side: a.side,
      head: l(a.head, b.head),
      neck: l(a.neck, b.neck),
      hip: l(a.hip, b.hip),
      elbowA: l(a.elbowA, b.elbowA),
      handA: l(a.handA, b.handA),
      elbowB: l(a.elbowB, b.elbowB),
      handB: l(a.handB, b.handB),
      kneeA: l(a.kneeA, b.kneeA),
      footA: l(a.footA, b.footA),
      kneeB: l(a.kneeB, b.kneeB),
      footB: l(a.footB, b.footB),
    );
  }
}

// ---------- Data pose per latihan (kanvas 240 x 160, lantai di y = 142) ----------

final _pushUpUp = Pose.side(
  head: const Offset(186, 82),
  neck: const Offset(165, 92),
  hip: const Offset(105, 112),
  elbow: const Offset(166, 116),
  hand: const Offset(167, 139),
  knee: const Offset(72, 126),
  foot: const Offset(40, 138),
);
final _pushUpDown = Pose.side(
  head: const Offset(186, 122),
  neck: const Offset(165, 126),
  hip: const Offset(105, 134),
  elbow: const Offset(146, 128),
  hand: const Offset(167, 139),
  knee: const Offset(72, 136),
  foot: const Offset(40, 138),
);

final _squatUp = Pose.side(
  head: const Offset(120, 26),
  neck: const Offset(120, 42),
  hip: const Offset(120, 78),
  elbow: const Offset(126, 60),
  hand: const Offset(140, 56),
  knee: const Offset(124, 108),
  foot: const Offset(122, 138),
);
final _squatDown = Pose.side(
  head: const Offset(131, 64),
  neck: const Offset(122, 78),
  hip: const Offset(100, 108),
  elbow: const Offset(140, 80),
  hand: const Offset(160, 78),
  knee: const Offset(128, 106),
  foot: const Offset(122, 138),
);

final _plankA = Pose.side(
  head: const Offset(184, 106),
  neck: const Offset(163, 112),
  hip: const Offset(108, 120),
  elbow: const Offset(160, 138),
  hand: const Offset(184, 139),
  knee: const Offset(75, 130),
  foot: const Offset(42, 138),
);
final _plankB = Pose.side(
  head: const Offset(184, 106),
  neck: const Offset(163, 112),
  hip: const Offset(108, 127),
  elbow: const Offset(160, 138),
  hand: const Offset(184, 139),
  knee: const Offset(75, 133),
  foot: const Offset(42, 138),
);

final _jackClosed = Pose(
  side: false,
  head: const Offset(120, 26),
  neck: const Offset(120, 42),
  hip: const Offset(120, 84),
  elbowA: const Offset(106, 62),
  handA: const Offset(102, 84),
  elbowB: const Offset(134, 62),
  handB: const Offset(138, 84),
  kneeA: const Offset(113, 112),
  footA: const Offset(113, 140),
  kneeB: const Offset(127, 112),
  footB: const Offset(127, 140),
);
final _jackOpen = Pose(
  side: false,
  head: const Offset(120, 26),
  neck: const Offset(120, 42),
  hip: const Offset(120, 84),
  elbowA: const Offset(100, 32),
  handA: const Offset(92, 10),
  elbowB: const Offset(140, 32),
  handB: const Offset(148, 10),
  kneeA: const Offset(100, 112),
  footA: const Offset(84, 140),
  kneeB: const Offset(140, 112),
  footB: const Offset(156, 140),
);

// ---------- Widget ----------

class ExerciseAnimation extends StatefulWidget {
  final String exerciseName;
  const ExerciseAnimation({super.key, required this.exerciseName});

  @override
  State<ExerciseAnimation> createState() => _ExerciseAnimationState();
}

class _ExerciseAnimationState extends State<ExerciseAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Pose _from;
  late final Pose _to;

  @override
  void initState() {
    super.initState();
    switch (widget.exerciseName) {
      case 'Push Up':
        _from = _pushUpUp;
        _to = _pushUpDown;
        break;
      case 'Squat':
      case 'Lunges':
      case 'Burpee':
        _from = _squatUp;
        _to = _squatDown;
        break;
      case 'Plank':
      case 'Mountain Climber':
        _from = _plankA;
        _to = _plankB;
        break;
      default:
        _from = _jackClosed;
        _to = _jackOpen;
    }
    final ms = widget.exerciseName == 'Plank' ? 2000 : 1100;
    _c = AnimationController(vsync: this, duration: Duration(milliseconds: ms))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_c.value);
        return CustomPaint(
          size: Size.infinite,
          painter: _FigurePainter(
            pose: Pose.lerp(_from, _to, t),
            color: scheme.primary,
            backColor: Color.lerp(scheme.primary, Colors.white, 0.5)!,
            groundColor: scheme.outlineVariant,
          ),
        );
      },
    );
  }
}

class _FigurePainter extends CustomPainter {
  final Pose pose;
  final Color color;
  final Color backColor;
  final Color groundColor;

  _FigurePainter({
    required this.pose,
    required this.color,
    required this.backColor,
    required this.groundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 240, size.height / 160);
    final dx = (size.width - 240 * s) / 2;
    final dy = (size.height - 160 * s) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(s);

    final ground = Paint()
      ..color = groundColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(10, 143), const Offset(230, 143), ground);

    Paint line(Color c) => Paint()
      ..color = c
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final back = line(pose.side ? backColor : color);
    final front = line(color);

    void limb(Offset a, Offset b, Offset c, Paint p) {
      canvas.drawLine(a, b, p);
      canvas.drawLine(b, c, p);
    }

    limb(pose.neck, pose.elbowB, pose.handB, back);
    limb(pose.hip, pose.kneeB, pose.footB, back);
    canvas.drawLine(pose.neck, pose.hip, front);
    limb(pose.hip, pose.kneeA, pose.footA, front);
    limb(pose.neck, pose.elbowA, pose.handA, front);
    canvas.drawCircle(pose.head, 11, Paint()..color = color);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FigurePainter old) => true;
}