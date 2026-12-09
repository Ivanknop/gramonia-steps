import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logic/chapter.dart';
import '../logic/daily_mission.dart';
import '../logic/story.dart';
import '../logic/wallet.dart';
import 'theme.dart';
import 'widgets.dart';

/// Color de las monedas.
const coinColor = Color(0xFFF2B705);

/// El dibujo de la moneda del capítulo (piedrita, caracola). Mientras no
/// esté el dibujo, el ícono de siempre.
class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, required this.chapter, this.size = 24});

  final Chapter chapter;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    chapter.currencyImage,
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) =>
        Icon(Icons.monetization_on, color: coinColor, size: size),
  );
}

/// Saldo de monedas, en una pastilla. Si tiene [onTap], es un botón.
class CoinChip extends StatelessWidget {
  const CoinChip({
    super.key,
    required this.chapter,
    required this.coins,
    this.onTap,
  });

  /// El capítulo actual: cómo se llama la moneda y su dibujo.
  final Chapter chapter;
  final int coins;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: colors.surface.withValues(alpha: 0.9),
      shape: const StadiumBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Tooltip(
          message: onTap == null
              ? chapter.texto.moneda.titulo
              : Strings.coinsTooltip(
                  chapter.texto.moneda,
                  chapter.texto.tienda,
                ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CoinIcon(chapter: chapter, size: 30),
                const SizedBox(width: 6),
                Text(
                  Strings.formatNumber(coins),
                  key: const ValueKey('coin-balance'),
                  style: text.titleLarge?.copyWith(
                    fontFamily: textFont,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Aviso de monedas recibidas (bono del día o de bienvenida). Se cierra solo
/// a los 6 segundos, con la "x", con el botón o tocando afuera.
class CoinNoticeOverlay extends StatefulWidget {
  const CoinNoticeOverlay({
    super.key,
    required this.chapter,
    required this.notice,
    required this.onDone,
    this.template,
    this.character,
    this.genero,
  });

  final Chapter chapter;
  final CoinNotice notice;

  /// En las misiones: quién pidió ayuda (agradece) y su dibujo.
  final MissionTemplate? template;
  final Character? character;
  final Genero? genero;
  final VoidCallback onDone;

  @override
  State<CoinNoticeOverlay> createState() => _CoinNoticeOverlayState();
}

class _CoinNoticeOverlayState extends State<CoinNoticeOverlay> {
  late final Timer _timer;
  var _closed = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(NoticeCloseButton.noticeDuration, _close);
  }

  void _close() {
    if (_closed) return;
    _closed = true;
    _timer.cancel();
    widget.onDone();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final notice = widget.notice;
    final welcome = notice.kind == CoinNoticeKind.welcome;
    final big = notice.kind == CoinNoticeKind.bigMission;
    final moneda = widget.chapter.texto.moneda;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _close,
      child: ColoredBox(
        color: Colors.black54,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  NoticeCloseButton(onPressed: _close),
                  const SizedBox(height: 8),
                  Panel(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (welcome && widget.chapter.shopkeeper != null)
                          GameImage.of(
                            widget.chapter.character(
                              widget.chapter.shopkeeper!,
                            ),
                            size: 140,
                          )
                        else if (widget.character case final c?)
                          GameImage.character(c.image, size: 120)
                        else if (big)
                          const Icon(
                            Icons.celebration,
                            key: ValueKey('big-mission'),
                            color: coinColor,
                            size: 110,
                          )
                        else if (notice.kind == CoinNoticeKind.mission ||
                            notice.kind == CoinNoticeKind.missionYesterday ||
                            notice.kind == CoinNoticeKind.pastMissions)
                          const Icon(
                            Icons.directions_walk,
                            color: coinColor,
                            size: 96,
                          )
                        else
                          CoinIcon(chapter: widget.chapter, size: 96),
                        const SizedBox(height: 12),
                        Text(
                          switch (notice.kind) {
                            CoinNoticeKind.welcome => Strings.welcomeBonus(
                              moneda,
                              notice.amount,
                              widget.chapter.texto.tienda,
                            ),
                            CoinNoticeKind.daily => Strings.dailyBonus(
                              moneda,
                              notice.amount,
                            ),
                            CoinNoticeKind.mission => Strings.missionReward(
                              moneda,
                              notice.amount,
                            ),
                            CoinNoticeKind.bigMission =>
                              Strings.bigMissionReward(moneda, notice.amount),
                            CoinNoticeKind.missionYesterday =>
                              Strings.missionYesterdayReward(
                                moneda,
                                notice.amount,
                              ),
                            CoinNoticeKind.pastMissions =>
                              Strings.pastMissionsReward(moneda, notice.amount),
                          },
                          textAlign: TextAlign.center,
                          style: text.headlineSmall,
                        ),
                        if (widget.template case final t?) ...[
                          const SizedBox(height: 8),
                          Text(
                            conGenero(t.texto.gracias, widget.genero),
                            key: const ValueKey('mission-thanks'),
                            textAlign: TextAlign.center,
                            style: text.bodyLarge,
                          ),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _close,
                          child: const Text(Strings.coinNoticeButton),
                        ),
                      ],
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
