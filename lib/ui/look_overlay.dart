import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../logic/cosmetics.dart';

/// Adorno de la estética, encima de todo: nieve que cae o murciélagos que
/// vuelan. No se puede tocar (los toques pasan a lo de abajo).
class LookOverlay extends StatefulWidget {
  const LookOverlay({super.key, required this.decoration});

  final LookDecoration decoration;

  /// Cuánto tarda una vuelta completa de la animación.
  static const period = Duration(seconds: 14);

  @override
  State<LookOverlay> createState() => _LookOverlayState();
}

class _LookOverlayState extends State<LookOverlay>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: LookOverlay.period,
  )..repeat();

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.decoration == LookDecoration.none) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: ValueKey('look-${widget.decoration.name}'),
          size: Size.infinite,
          painter: switch (widget.decoration) {
            LookDecoration.snow => _SnowPainter(_time),
            LookDecoration.bats => _BatsPainter(_time),
            LookDecoration.none => null,
          },
        ),
      ),
    );
  }
}

/// Copos que caen despacio, cada uno con su lugar y su velocidad.
class _SnowPainter extends CustomPainter {
  _SnowPainter(this.time) : super(repaint: time);

  final Animation<double> time;
  static final _flakes = _seeds(40, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    for (final (x, phase, speed, r) in _flakes) {
      final t = (time.value * speed + phase) % 1.0;
      final dx = sin((t + phase) * 2 * pi) * 12;
      canvas.drawCircle(
        Offset(x * size.width + dx, t * (size.height + 20) - 10),
        2 + r * 3,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SnowPainter oldDelegate) => false;
}

/// Murciélagos chiquitos que cruzan la pantalla aleteando.
class _BatsPainter extends CustomPainter {
  _BatsPainter(this.time) : super(repaint: time);

  final Animation<double> time;
  static final _bats = _seeds(7, 2);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xCC2B1B3D);
    for (final (y, phase, speed, r) in _bats) {
      final t = (time.value * speed + phase) % 1.0;
      final center = Offset(
        t * (size.width + 60) - 30,
        y * size.height * 0.7 + sin(t * 4 * pi) * 18,
      );
      final scale = 10 + r * 8;
      final flap = sin((time.value * 40 + phase * 10) * pi) * 0.5 + 0.5;
      _bat(canvas, center, scale, flap, paint);
    }
  }

  void _bat(Canvas canvas, Offset c, double s, double flap, Paint paint) {
    final wingY = c.dy - s * (0.2 + 0.5 * flap);
    final path = Path()
      ..moveTo(c.dx, c.dy)
      ..quadraticBezierTo(c.dx - s * 0.6, wingY, c.dx - s * 1.3, c.dy - s * 0.1)
      ..quadraticBezierTo(c.dx - s * 0.7, c.dy + s * 0.1, c.dx, c.dy + s * 0.3)
      ..quadraticBezierTo(
        c.dx + s * 0.7,
        c.dy + s * 0.1,
        c.dx + s * 1.3,
        c.dy - s * 0.1,
      )
      ..quadraticBezierTo(c.dx + s * 0.6, wingY, c.dx, c.dy)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(c.translate(0, s * 0.1), s * 0.22, paint);
  }

  @override
  bool shouldRepaint(_BatsPainter oldDelegate) => false;
}

/// Lugar, fase, velocidad y tamaño fijos para cada partícula.
List<(double, double, double, double)> _seeds(int n, int seed) {
  final random = Random(seed);
  return [
    for (var i = 0; i < n; i++)
      (
        random.nextDouble(),
        random.nextDouble(),
        1 + random.nextInt(2).toDouble(),
        random.nextDouble(),
      ),
  ];
}
