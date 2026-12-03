import 'package:material_ui/material_ui.dart';

import '../data/textos.dart' show Strings;
import '../logic/chapter.dart';
import '../logic/story.dart';
import 'dialogue.dart';
import 'ending.dart';
import 'step_controller.dart';
import 'theme.dart';

/// Introducción del capítulo actual, a pantalla completa. Se ve una sola
/// vez (en el primero, Mututu despierta).
class IntroScreen extends StatelessWidget {
  const IntroScreen({
    super.key,
    required this.controller,
    required this.onDone,
  });

  final StepController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final chapter = controller.engine.chapter;
    return Scaffold(
      backgroundColor: Colors.black,
      body: ChapterIntroView(
        chapter: chapter,
        showTitle: controller.campaign.indexOf(chapter.id) > 0,
        playerName: controller.playerName ?? '',
        genero: controller.genero,
        onDone: onDone,
      ),
    );
  }
}

/// Pantalla de título del capítulo (si [showTitle]) y después su diálogo de
/// introducción.
class ChapterIntroView extends StatefulWidget {
  const ChapterIntroView({
    super.key,
    required this.chapter,
    required this.showTitle,
    required this.playerName,
    required this.genero,
    required this.onDone,
  });

  final Chapter chapter;
  final bool showTitle;
  final String playerName;
  final Genero? genero;
  final VoidCallback onDone;

  @override
  State<ChapterIntroView> createState() => _ChapterIntroViewState();
}

class _ChapterIntroViewState extends State<ChapterIntroView> {
  late var _title = widget.showTitle;

  @override
  Widget build(BuildContext context) {
    final chapter = widget.chapter;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: _title
          ? ChapterTitleCard(
              key: const ValueKey('chapter-title'),
              chapter: chapter,
              onStart: () => chapter.texto.intro.isEmpty
                  ? widget.onDone()
                  : setState(() => _title = false),
            )
          : DialogueView(
              key: const ValueKey('chapter-intro'),
              chapter: chapter,
              lines: chapter.texto.intro,
              playerName: widget.playerName,
              genero: widget.genero,
              background: chapter.islandBackground,
              doneLabel: Strings.introButton,
              onDone: widget.onDone,
            ),
    );
  }
}

/// "Capítulo 2: Hacia la Isla Negra", grande, con el botón para empezar.
class ChapterTitleCard extends StatelessWidget {
  const ChapterTitleCard({
    super.key,
    required this.chapter,
    required this.onStart,
  });

  final Chapter chapter;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        const DarkFallback(),
        Image.asset(
          chapter.cover ?? chapter.islandBackground,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const DarkFallback(),
        ),
        const ColoredBox(color: Colors.black38),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                OutlinedText(
                  chapter.texto.numero,
                  style: text.headlineMedium!.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                OutlinedText(
                  chapter.texto.titulo,
                  style: text.displaySmall!.copyWith(color: Colors.white),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: onStart,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(180, 52),
                  ),
                  child: const Text(Strings.chapterStart),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
