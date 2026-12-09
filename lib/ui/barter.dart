import 'package:material_ui/material_ui.dart';

import '../data/textos.dart' as t;
import '../logic/chapter.dart';
import '../logic/chapter_engine.dart';
import '../logic/chapter_progress.dart';
import 'widgets.dart';

/// El escarabajo que espera: su dibujo en la arena, lo que pide y "Cambiar".
class BarterCard extends StatelessWidget {
  const BarterCard({
    super.key,
    required this.engine,
    required this.barter,
    required this.offer,
    required this.progress,
    required this.onAccept,
  });

  final ChapterEngine engine;
  final Barter barter;
  final BarterOffer offer;
  final ChapterProgress progress;
  final Future<bool> Function() onAccept;

  @override
  Widget build(BuildContext context) {
    final chapter = engine.chapter;
    final item = chapter.item(offer.item);
    final price = t.precioTrueque([
      for (final e in offer.cost.entries) (e.value, chapter.item(e.key).texto),
    ]);
    final text = Theme.of(context).textTheme;
    return Panel(
      key: const ValueKey('barter-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GameImage.of(chapter.character(barter.character), size: 72),
                const SizedBox(width: 12),
                // El dibujo en la arena: el objeto, en sepia.
                ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF8D6E63),
                    BlendMode.modulate,
                  ),
                  child: GameImage(item.image, size: 72),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              barter.texto.oferta
                  .replaceAll('{objeto}', item.foundName)
                  .replaceAll('{precio}', price),
              style: text.bodyMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                for (final e in offer.cost.entries)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GameImage(chapter.item(e.key).image, size: 32),
                      const SizedBox(width: 4),
                      Text(
                        t.Strings.countOf(progress.count(e.key), e.value),
                        style: text.titleMedium,
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const ValueKey('barter-accept'),
              onPressed: engine.canAcceptBarter(progress) ? onAccept : null,
              child: Text(barter.texto.aceptar),
            ),
          ],
        ),
      ),
    );
  }
}
