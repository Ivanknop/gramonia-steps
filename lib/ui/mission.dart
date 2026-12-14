import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logic/chapter.dart';
import '../logic/daily_mission.dart';
import 'coins.dart';
import 'widgets.dart';

/// Datos de la misión de hoy que muestran el recuadro y la tarjeta.
class MissionView {
  const MissionView({
    required this.mission,
    required this.todaySteps,
    required this.streak,
    required this.bigEvery,
    required this.moneda,
    this.template,
    this.character,
    this.genero,
  });

  final DailyMission mission;
  final int todaySteps;
  final int streak;
  final int bigEvery;

  /// Cómo se llama la moneda del capítulo (para el premio).
  final TextoMoneda moneda;

  /// Quién pide ayuda y para qué, y su dibujo (si tiene).
  final MissionTemplate? template;
  final Character? character;
  final Genero? genero;

  String get title =>
      mission.big ? Strings.bigMissionTitle : Strings.missionTitle;

  /// "Ayudá al Oso a juntar néctar: caminá 3.000 pasos." (o, sin
  /// plantilla, "Caminá 3.000 pasos hoy").
  String get goal => switch (template) {
    final t? => conGenero(
      Strings.missionGoalFor(t.texto.pedido, mission.steps),
      genero,
    ),
    null => Strings.missionGoal(mission.steps),
  };

  String? get quien => switch (template) {
    final t? => conGenero(t.texto.quien, genero),
    null => null,
  };

  double get progress => (todaySteps / mission.steps).clamp(0, 1).toDouble();

  /// Días que faltan para la próxima misión especial (contando desde hoy).
  int get daysToBig {
    final today = mission.done ? streak : streak + 1;
    return (today ~/ bigEvery + 1) * bigEvery - today;
  }
}

/// El recuadro de la misión en la pantalla principal: el título, el
/// objetivo y quién la pidió. Al tocarlo se abre la tarjeta.
class MissionCard extends StatelessWidget {
  const MissionCard({super.key, required this.view, required this.onTap});

  final MissionView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final mission = view.mission;
    return Semantics(
      button: true,
      label: Strings.missionOpenDetail,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Panel(
          key: const ValueKey('mission-card'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      mission.big ? Icons.celebration : Icons.flag,
                      color: colors.tertiary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(view.title, style: text.titleMedium)),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  mission.done
                      ? Strings.missionDoneShort
                      : Strings.missionGoal(mission.steps),
                  style: text.bodyLarge,
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: view.progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                if (view.quien case final quien?) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (view.character case final c?) ...[
                        GameImage.character(c.image, size: 40),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          Strings.missionAskedBy(quien),
                          style: text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// La tarjeta con todo: quién pide ayuda y para qué, el avance, el premio y
/// la racha. Se abre sola la primera vez del día y al tocar el recuadro.
class MissionDetailOverlay extends StatelessWidget {
  const MissionDetailOverlay({
    super.key,
    required this.view,
    required this.onDone,
  });

  final MissionView view;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mission = view.mission;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onDone,
      child: ColoredBox(
        color: Colors.black54,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  NoticeCloseButton(onPressed: onDone),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {}, // Tocar la tarjeta no la cierra.
                    child: Panel(
                      key: const ValueKey('mission-detail'),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            view.title,
                            textAlign: TextAlign.center,
                            style: text.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          if (view.character case final c?)
                            GameImage.character(c.image, size: 140)
                          else
                            Icon(
                              mission.big
                                  ? Icons.celebration
                                  : Icons.directions_walk,
                              color: coinColor,
                              size: 96,
                            ),
                          if (view.quien case final quien?) ...[
                            const SizedBox(height: 4),
                            Text(quien, style: text.titleMedium),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            view.goal,
                            key: const ValueKey('mission-goal'),
                            textAlign: TextAlign.center,
                            style: text.headlineSmall,
                          ),
                          const SizedBox(height: 16),
                          LinearProgressIndicator(
                            value: view.progress,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            mission.done
                                ? Strings.missionDone(
                                    view.moneda,
                                    mission.coins,
                                  )
                                : '${Strings.missionProgress(view.todaySteps, mission.steps)} · '
                                      '${Strings.missionPrize(view.moneda, mission.coins)}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                color: Colors.deepOrange,
                              ),
                              Text(
                                Strings.streak(view.streak),
                                style: text.labelLarge,
                              ),
                            ],
                          ),
                          if (!mission.big)
                            Text(
                              Strings.streakToBig(view.daysToBig),
                              textAlign: TextAlign.center,
                              style: text.bodySmall,
                            ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: onDone,
                            child: Text(
                              mission.done
                                  ? Strings.coinNoticeButton
                                  : Strings.missionDetailButton,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
