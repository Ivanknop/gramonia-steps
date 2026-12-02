import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/textos.dart' as t;
import '../data/textos.dart' show Strings;
import '../data/version.dart';
import 'music_controller.dart';
import 'title_screen.dart';

/// Abre un link afuera de la app (en el navegador).
typedef LinkOpener = Future<bool> Function(Uri link);

Future<bool> _openInBrowser(Uri link) =>
    launchUrl(link, mode: LaunchMode.externalApplication);

/// Créditos: título, autores y el link al blog de los cuentos.
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({
    super.key,
    required this.background,
    this.openLink = _openInBrowser,
  });

  /// El mapa de la isla.
  final String background;

  /// Para los tests: en vez de abrir el navegador.
  final LinkOpener openLink;

  /// Abre la pantalla de créditos encima de la actual.
  /// Mientras se ven, suena el tema del final.
  static void show(
    BuildContext context,
    String background, {
    MusicController? music,
  }) {
    music?.openCredits();
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => CreditsScreen(background: background),
          ),
        )
        .whenComplete(() => music?.closeCredits());
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final link = Uri.parse(t.creditosBlog);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(Strings.creditsButton),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            background,
            fit: BoxFit.cover,
            // Sin el dibujo (todavía no está), el fondo negro.
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          const ColoredBox(color: Colors.black54),
          // Todo en una sola pantalla, sin desplazar.
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GameLogo(text: t.creditosTitulo, small: true),
                    const SizedBox(height: 4),
                    Text(
                      t.creditosSubtitulo,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Lo central: quién inventó la historia.
                    Text(
                      t.creditosHistoriaTitulo,
                      textAlign: TextAlign.center,
                      style: text.labelLarge?.copyWith(
                        color: colors.primaryContainer,
                      ),
                    ),
                    Text(
                      t.creditosHistoria,
                      textAlign: TextAlign.center,
                      style: text.titleLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => openLink(link),
                      icon: const Icon(Icons.menu_book),
                      label: const Text(t.creditosBlogBoton),
                    ),
                    const SizedBox(height: 4),
                    // El link escrito, por si no se puede abrir el navegador.
                    SelectableText(
                      t.creditosBlog,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 28),
                    // En chiquito: lo de la IA y las licencias.
                    Text(
                      t.creditosIA,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(color: Colors.white70),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white70,
                        textStyle: text.bodySmall,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => showLicensePage(
                        context: context,
                        applicationName: t.creditosTitulo,
                        applicationVersion: Strings.versionLabel(appVersion),
                      ),
                      child: const Text(t.creditosLicencias),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
