import 'package:material_ui/material_ui.dart';

import '../data/textos.dart' as t;
import '../logic/cosmetics.dart';
import 'widgets.dart';

import '../logic/step_history.dart';
import '../data/textos.dart';
import 'music_controller.dart';
import 'notification_controller.dart';
import 'shop_screen.dart';
import 'step_controller.dart';

enum StepPeriod { week, month, months }

/// Pestaña "Mis pasos": gráficos de barras de la semana, el mes y los meses.
class MyStepsScreen extends StatefulWidget {
  const MyStepsScreen({
    super.key,
    required this.controller,
    this.music,
    this.notifications,
    this.onReset,
  });

  final StepController controller;

  /// Después de reiniciar el juego (vuelve a la portada). Si es nulo
  /// (tests), no se ve el botón.
  final VoidCallback? onReset;

  /// Si es nulo (tests), no se ve la opción de silenciar.
  final MusicController? music;

  /// Si es nulo (tests), no se ve el interruptor de los avisos.
  final NotificationController? notifications;

  @override
  State<MyStepsScreen> createState() => _MyStepsScreenState();
}

class _MyStepsScreenState extends State<MyStepsScreen> {
  var _period = StepPeriod.week;

  /// Cuántos períodos hacia atrás se mira (0 = el actual).
  var _back = 0;

  /// Pregunta antes de borrar todo.
  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber, size: 40),
        title: const Text(Strings.resetTitle, textAlign: TextAlign.center),
        content: const Text(Strings.resetText, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.resetCancel),
          ),
          TextButton(
            key: const ValueKey('reset-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text(Strings.resetConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await widget.controller.reset();
    widget.onReset?.call();
  }

  /// Al activarlos se pide el permiso. Si se niega, un aviso con el botón
  /// para ir a los ajustes.
  Future<void> _setNotifications(
    NotificationController notifications,
    bool on,
  ) async {
    final ok = await notifications.setEnabled(on);
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(Strings.notificationsDenied),
        action: SnackBarAction(
          label: Strings.openSettings,
          onPressed: notifications.notifier.openSettings,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.historyTitle)),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final history = widget.controller.history;
          final today = widget.controller.clock.now();
          // Cuántas semanas, meses o grupos de meses hacia atrás.
          final back = _back;
          final (title, bars, labels) = switch (_period) {
            StepPeriod.week => () {
              final end = DateTime(
                today.year,
                today.month,
                today.day - 7 * back,
              );
              final bars = history.week(end);
              return (
                back == 0
                    ? Strings.lastSevenDays
                    : Strings.dayRange(bars.first.start, bars.last.start),
                bars,
                (StepBar b) =>
                    '${Strings.weekdayShort(b.start.weekday)}\n'
                    '${b.start.day}',
              );
            }(),
            StepPeriod.month => () {
              final month = DateTime(today.year, today.month - back);
              return (
                Strings.monthTitle(month.month, month.year),
                history.monthByWeeks(month),
                (StepBar b) => Strings.weekOfMonth((b.start.day - 1) ~/ 7 + 1),
              );
            }(),
            StepPeriod.months => () {
              final last = DateTime(
                today.year,
                today.month - StepHistory.monthsShown * back,
              );
              final bars = history.months(last);
              return (
                back == 0
                    ? Strings.lastMonths(StepHistory.monthsShown)
                    : Strings.monthRange(bars.first.start, bars.last.start),
                bars,
                (StepBar b) => Strings.monthShort(b.start.month),
              );
            }(),
          };
          final canGoBack = history.hasBefore(bars.first.start);
          final total = bars.fold(0, (sum, b) => sum + b.steps);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<StepPeriod>(
                segments: const [
                  ButtonSegment(
                    value: StepPeriod.week,
                    label: Text(Strings.periodWeek),
                  ),
                  ButtonSegment(
                    value: StepPeriod.month,
                    label: Text(Strings.periodMonth),
                  ),
                  ButtonSegment(
                    value: StepPeriod.months,
                    label: Text(Strings.periodMonths),
                  ),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() {
                  _period = s.first;
                  _back = 0;
                }),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('history-back'),
                    tooltip: Strings.historyBack,
                    onPressed: canGoBack ? () => setState(() => _back++) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      style: text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('history-forward'),
                    tooltip: Strings.historyForward,
                    onPressed: _back > 0 ? () => setState(() => _back--) : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Text(
                Strings.periodTotal(total),
                style: text.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              StepBarChart(bars: bars, label: labels),
              const SizedBox(height: 24),
              Text(Strings.historySince, style: text.bodySmall),
              if (widget.controller.missions != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: Colors.deepOrange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Strings.streak(widget.controller.streak),
                      key: const ValueKey('my-steps-streak'),
                      style: text.titleMedium,
                    ),
                  ],
                ),
                if (widget.controller.mission case final m?)
                  Text(
                    m.done
                        ? Strings.missionDone(
                            widget.controller.engine.chapter.texto.moneda,
                            m.coins,
                          )
                        : Strings.missionGoal(m.steps),
                    style: text.bodyMedium,
                  ),
              ],
              // Sin Lobo (capítulo 3), "Para Sofía" se compra desde acá.
              if (widget.controller.forSofiaOpen &&
                  !widget.controller.engine.chapter.hasShop) ...[
                const Divider(height: 32),
                FilledButton.icon(
                  key: const ValueKey('open-for-sofia'),
                  onPressed: () => ShopScreen.open(context, widget.controller),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text(t.misPasosTiendaParaSofia),
                ),
              ],
              if (widget.controller.forSofiaOpen)
                _ForSofiaChoices(controller: widget.controller),
              if (widget.music case final music?) ...[
                const Divider(height: 32),
                ListenableBuilder(
                  listenable: music,
                  builder: (context, _) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.music_off),
                    title: const Text(Strings.muteMusic),
                    subtitle: const Text(Strings.muteMusicHint),
                    value: music.muted,
                    onChanged: music.setMuted,
                  ),
                ),
              ],
              if (widget.notifications case final notifications?)
                ListenableBuilder(
                  listenable: notifications,
                  builder: (context, _) => SwitchListTile(
                    key: const ValueKey('notifications-switch'),
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.notifications_active),
                    title: const Text(Strings.notificationsSwitch),
                    subtitle: const Text(Strings.notificationsHint),
                    value: notifications.enabled,
                    onChanged: (on) => _setNotifications(notifications, on),
                  ),
                ),
              if (widget.onReset != null) ...[
                const Divider(height: 32),
                Text(
                  Strings.backgroundDebug(
                    widget.controller.backgroundApplied,
                    widget.controller.lastBackgroundAt,
                  ),
                  key: const ValueKey('background-debug'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Center(
                  child: OutlinedButton.icon(
                    key: const ValueKey('reset-button'),
                    onPressed: _confirmReset,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text(Strings.resetButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Gráfico de barras simple: el número arriba, la barra y la etiqueta abajo.
/// La última barra (hoy, o el período actual) va resaltada.
class StepBarChart extends StatelessWidget {
  const StepBarChart({
    super.key,
    required this.bars,
    required this.label,
    this.height = 220,
  });

  final List<StepBar> bars;
  final String Function(StepBar) label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final top = bars.fold(0, (m, b) => b.steps > m ? b.steps : m);
    return SizedBox(
      height: height + 72,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, bar) in bars.indexed)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FittedBox(
                      child: Text(
                        Strings.formatNumber(bar.steps),
                        style: text.labelMedium,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: top == 0 ? 2 : 2 + (height - 2) * bar.steps / top,
                      decoration: BoxDecoration(
                        color: i == bars.length - 1
                            ? colors.tertiary
                            : colors.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 36,
                      child: Text(
                        label(bar),
                        textAlign: TextAlign.center,
                        style: text.labelSmall,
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

/// "Para Sofía": elegir entre lo comprado en la tienda (caperuza, música de
/// las etapas y estética). Si no hay nada para elegir, no se ve.
class _ForSofiaChoices extends StatelessWidget {
  const _ForSofiaChoices({required this.controller});

  final StepController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shop = controller.cosmeticShop;
    final game = controller.game;
    List<T> owned<T extends Cosmetic>() => [
      for (final c in shop.catalog.whereType<T>())
        if (shop.forSale(c) &&
            shop.isOwned(game, c) &&
            (c is! ShopSong || controller.assets.contains(c.asset)))
          c,
    ];
    final capes = owned<CapeColor>();
    final songs = owned<ShopSong>();
    final looks = owned<Look>();
    if (capes.length < 2 && songs.isEmpty && looks.length < 2) {
      return const SizedBox.shrink();
    }

    Widget chooser(String title, List<Widget> chips) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleSmall),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 4, children: chips),
        ],
      ),
    );

    Widget chip(
      String id,
      String label,
      bool selected,
      VoidCallback onTap, [
      Color? color,
    ]) => ChoiceChip(
      key: ValueKey('choose-$id'),
      avatar: color == null ? null : CapeSwatch(color: color, size: 18),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );

    final song = shop.song(game);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),
        Text(t.misPasosParaSofia, style: text.titleLarge),
        if (capes.length > 1)
          chooser(t.misPasosCaperuza, [
            for (final c in capes)
              chip(
                c.id,
                c.name,
                shop.cape(game).id == c.id,
                () => controller.useCosmetic(c.id),
                Color(c.swatch),
              ),
          ]),
        if (songs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Panel(
              // Para que se vea el efecto al tocar la fila.
              child: Material(
                type: MaterialType.transparency,
                child: ListTile(
                  key: const ValueKey('choose-song'),
                  leading: const Icon(Icons.music_note),
                  title: Text(t.misPasosCancion, style: text.titleSmall),
                  subtitle: Text(song?.name ?? t.cancionAventura),
                  trailing: const Icon(Icons.expand_more),
                  onTap: () => _SongPicker.show(context, controller, songs),
                ),
              ),
            ),
          ),
        if (looks.length > 1)
          chooser(t.misPasosEstetica, [
            for (final l in looks)
              chip(
                l.id,
                l.name,
                shop.look(game).id == l.id,
                () => controller.useCosmetic(l.id),
                Color(l.seed),
              ),
          ]),
      ],
    );
  }
}

/// La tarjeta para elegir la música de las etapas tranquilas: la de siempre
/// y las canciones compradas. Al tocar una, se usa y se cierra.
class _SongPicker extends StatelessWidget {
  const _SongPicker({required this.controller, required this.songs});

  final StepController controller;
  final List<ShopSong> songs;

  static Future<void> show(
    BuildContext context,
    StepController controller,
    List<ShopSong> songs,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _SongPicker(controller: controller, songs: songs),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final current = controller.cosmeticShop.song(controller.game);

    Widget option(String id, String name, bool selected, VoidCallback use) =>
        ListTile(
          key: ValueKey('choose-$id'),
          leading: Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
          ),
          title: Text(name),
          selected: selected,
          onTap: () {
            use();
            Navigator.of(context).pop();
          },
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(t.misPasosCancion, style: text.titleLarge),
            ),
            option(
              'aventura',
              t.cancionAventura,
              current == null,
              controller.useDefaultSong,
            ),
            for (final s in songs)
              option(
                s.id,
                s.name,
                current?.id == s.id,
                () => controller.useCosmetic(s.id),
              ),
          ],
        ),
      ),
    );
  }
}
