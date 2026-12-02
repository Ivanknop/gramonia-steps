import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logic/chapter.dart';
import 'widgets.dart';

/// Ventana de una parada del tramo (por ejemplo, la Isla Verde): el dibujo
/// del lugar, un texto corto y "Seguir". Los pasos siguen contando igual.
class StopOverlay extends StatelessWidget {
  const StopOverlay({super.key, required this.stop, required this.onDone});

  final Stop stop;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onDone,
      child: ColoredBox(
        color: Colors.black54,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Panel(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      stop.texto.lugar,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    GameImage(stop.image, size: 220),
                    const SizedBox(height: 12),
                    Text(stop.texto.texto, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: onDone,
                      child: const Text(Strings.stopButton),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
