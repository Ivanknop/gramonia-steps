import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../logic/chapter.dart';

/// Cruz roja sobre el mapa del fondo, en [point] (fracción del dibujo). El
/// fondo se dibuja con BoxFit.cover: se recorta igual que él para que la
/// cruz caiga en el lugar justo.
class MapMarker extends StatelessWidget {
  const MapMarker({super.key, required this.point, required this.aspectRatio});

  final MapPoint point;

  /// Ancho / alto del dibujo del mapa.
  final double aspectRatio;

  static const size = 36.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth, height = box.maxHeight;
        // Como BoxFit.cover centrado: llena la pantalla y sobra de un lado.
        final coverWidth = max(width, height * aspectRatio);
        final coverHeight = coverWidth / aspectRatio;
        final x = (width - coverWidth) / 2 + point.x * coverWidth;
        final y = (height - coverHeight) / 2 + point.y * coverHeight;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              left: x - size / 2,
              top: y - size / 2,
              child: const IgnorePointer(
                child: CustomPaint(
                  key: ValueKey('map-marker'),
                  size: Size.square(size),
                  painter: _CrossPainter(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Una ✕ roja con borde blanco, como en los mapas del tesoro.
class _CrossPainter extends CustomPainter {
  const _CrossPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.width * 0.18;
    final a = Offset(inset, inset),
        b = Offset(size.width - inset, size.height - inset);
    final c = Offset(size.width - inset, inset),
        d = Offset(inset, size.height - inset);
    for (final (color, stroke) in [
      (Colors.white, size.width * 0.28),
      (const Color(0xFFC62828), size.width * 0.16),
    ]) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawLine(a, b, paint)
        ..drawLine(c, d, paint);
    }
  }

  @override
  bool shouldRepaint(_CrossPainter oldDelegate) => false;
}
