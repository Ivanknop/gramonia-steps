import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../data/version.dart';
import '../logic/chapter.dart';
import 'map_marker.dart';

/// Portada: el mapa de la isla, el título y el botón para empezar.
class TitleScreen extends StatelessWidget {
  const TitleScreen({
    super.key,
    required this.background,
    required this.mapAspectRatio,
    required this.started,
    required this.onStart,
    this.onCredits,
    this.marker,
    this.chapter,
  });

  /// El mapa del capítulo actual, o su portada.
  final String background;

  /// Debajo del título, el capítulo ("Capítulo 2: Hacia la Isla Negra").
  /// Null: no se muestra (el capítulo 1).
  final TextoCapitulo? chapter;

  /// Ancho / alto del mapa, para ubicar la cruz.
  final double mapAspectRatio;

  /// Si ya se empezó a jugar ("Seguir caminando" en vez de "Empezar").
  final bool started;
  final VoidCallback onStart;
  final VoidCallback? onCredits;

  /// Dónde está Sofía en el mapa (una cruz). Null: sin cruz.
  final MapPoint? marker;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            background,
            fit: BoxFit.cover,
            // Sin el dibujo (todavía no está), el fondo oscuro.
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          if (marker case final point?)
            MapMarker(point: point, aspectRatio: mapAspectRatio),
          // Oscurece arriba y abajo para que se lean el título y el botón.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black54, Colors.transparent, Colors.black54],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
              child: Column(
                children: [
                  GameLogo(text: chapter?.nombreJuego ?? Strings.titleLogo),
                  const SizedBox(height: 12),
                  Text(
                    Strings.titleSubtitle,
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                      shadows: GameLogo.shadows,
                    ),
                  ),
                  if (chapter case final c?) ...[
                    const SizedBox(height: 24),
                    OutlinedText(
                      c.nombre,
                      key: const ValueKey('title-chapter'),
                      style: text.headlineSmall!.copyWith(color: Colors.white),
                    ),
                  ],
                  const Spacer(),
                  FilledButton(
                    onPressed: onStart,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(240, 64),
                      textStyle: text.titleLarge,
                    ),
                    child: Text(
                      started ? Strings.resumeButton : Strings.startButton,
                    ),
                  ),
                  if (onCredits != null) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: onCredits,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(Strings.creditsButton),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    Strings.versionLabel(appVersion),
                    key: const ValueKey('app-version'),
                    style: text.bodySmall?.copyWith(
                      color: Colors.white70,
                      shadows: GameLogo.shadows,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El título como logo: Luckiest Guy grande, con contorno y sombra.
class GameLogo extends StatelessWidget {
  const GameLogo({super.key, required this.text, this.small = false});

  final String text;

  /// Más chico (por ejemplo, en los créditos).
  final bool small;

  /// Sombra para los textos chicos sobre el mapa.
  static const shadows = OutlinedText.shadows;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return OutlinedText(
      text,
      strokeWidth: small ? 6 : 8,
      style: (small ? textTheme.headlineMedium! : textTheme.displayMedium!)
          .copyWith(color: const Color(0xFFFFE08A), height: 1.1),
    );
  }
}
