import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'credits_screen.dart';
import '../logic/music.dart';
import 'main_screen.dart';
import 'notification_controller.dart';
import 'music_controller.dart';
import 'presentation_screen.dart';
import 'story_screens.dart';
import 'step_controller.dart';
import 'title_screen.dart';

/// Qué pantalla grande se ve.
enum FlowScreen { title, presentation, intro, game }

/// Ordena las pantallas grandes: portada → presentación (si todavía no se
/// sabe el nombre de quien juega) → introducción del capítulo actual (una
/// sola vez) → juego. Desde cualquiera se vuelve a la portada (botón
/// "Portada" o el de atrás del celular).
///
/// Una vez abierto, el juego queda debajo de la portada sin cerrarse: así no
/// se pierden los avisos que estaban en cola.
class GameFlow extends StatefulWidget {
  const GameFlow({
    super.key,
    required this.controller,
    this.music,
    this.notifications,
  });

  final StepController controller;
  final MusicController? music;
  final NotificationController? notifications;

  @override
  State<GameFlow> createState() => _GameFlowState();
}

class _GameFlowState extends State<GameFlow> {
  var _screen = FlowScreen.title;

  /// Si el juego ya se abrió (queda vivo debajo de las otras pantallas).
  var _gameOpen = false;

  void _go(FlowScreen next) {
    setState(() {
      _screen = next;
      if (next == FlowScreen.game) _gameOpen = true;
    });
    widget.music?.setScene(switch (next) {
      FlowScreen.title => MusicScene.title,
      FlowScreen.presentation => MusicScene.presentation,
      FlowScreen.intro => MusicScene.intro,
      FlowScreen.game => MusicScene.game,
    });
  }

  /// Después de la portada: lo que todavía no se vio. Si falta el nombre,
  /// el género o la pregunta de los avisos (partidas de antes), la
  /// presentación.
  void _start() {
    final controller = widget.controller;
    // Si ya activó los avisos en "Mis pasos", no hace falta preguntar.
    if (widget.notifications?.enabled ?? false) {
      controller.markNotificationsAsked();
    }
    final ask =
        controller.playerName == null ||
        controller.genero == null ||
        !controller.notificationsAsked;
    _go(ask ? FlowScreen.presentation : _afterName());
  }

  /// Se reinició el juego: el de antes se cierra (con sus avisos en cola) y
  /// se vuelve a la portada, como la primera vez.
  void _afterReset() {
    setState(() => _gameOpen = false);
    _go(FlowScreen.title);
  }

  /// Con el juego abierto, la introducción de un capítulo nuevo la muestra
  /// el juego (después del cierre del anterior).
  FlowScreen _afterName() => _gameOpen || widget.controller.game.introSeen
      ? FlowScreen.game
      : FlowScreen.intro;

  void _introDone() {
    widget.controller.markIntroSeen();
    _go(FlowScreen.game);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final chapter = controller.engine.chapter;
        final inGame = _screen == FlowScreen.game;
        final front = AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: switch (_screen) {
            FlowScreen.title => TitleScreen(
              key: const ValueKey(FlowScreen.title),
              background: chapter.cover ?? chapter.walkingBackground,
              mapAspectRatio: chapter.mapAspectRatio,
              started: controller.hasStarted,
              // Sobre el mapa, la cruz; con portada propia, el capítulo.
              marker: controller.hasStarted && chapter.cover == null
                  ? controller.engine.mapPosition(controller.game.chapter)
                  : null,
              chapter: chapter.cover == null ? null : chapter.texto,
              onStart: _start,
              onCredits: () => CreditsScreen.show(
                context,
                controller.engine.chapter.walkingBackground,
                music: widget.music,
              ),
            ),
            FlowScreen.presentation => PresentationScreen(
              key: const ValueKey(FlowScreen.presentation),
              controller: controller,
              enableNotifications: switch (widget.notifications) {
                final n? => () => n.setEnabled(true),
                null => null,
              },
              onDone: () => _go(_afterName()),
            ),
            FlowScreen.intro => IntroScreen(
              key: const ValueKey(FlowScreen.intro),
              controller: controller,
              onDone: _introDone,
            ),
            FlowScreen.game => const SizedBox.shrink(
              key: ValueKey(FlowScreen.game),
            ),
          },
        );
        return PopScope(
          // Atrás, desde cualquier pantalla: a la portada. En la portada,
          // sale de la app.
          canPop: _screen == FlowScreen.title,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _go(FlowScreen.title);
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_gameOpen)
                Offstage(
                  offstage: !inGame,
                  child: TickerMode(
                    enabled: inGame,
                    child: MainScreen(
                      controller: controller,
                      music: widget.music,
                      notifications: widget.notifications,
                      onTitle: () => _go(FlowScreen.title),
                      // Solo en la app de prueba: en la de verdad, nunca.
                      onReset: kDebugMode ? _afterReset : null,
                    ),
                  ),
                ),
              front,
            ],
          ),
        );
      },
    );
  }
}
