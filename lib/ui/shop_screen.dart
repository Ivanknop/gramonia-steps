import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/juego.dart' show shopBulkCount;
import '../data/textos.dart' as t;
import '../data/textos.dart' show Strings;
import '../logic/chapter_engine.dart';
import '../logic/shop.dart';
import '../logic/story.dart';
import 'coins.dart';
import 'step_controller.dart';
import 'widgets.dart';

/// Tienda del Lobo: se compran los objetos que faltan en la etapa actual.
/// El Lobo comenta cada cosa que pasa.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.controller, this.random});

  final StepController controller;

  /// Para elegir qué dice el Lobo (en los tests, con semilla fija).
  final Random? random;

  static Future<void> open(BuildContext context, StepController controller) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ShopScreen(controller: controller),
        ),
      );

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late final Random _random = widget.random ?? Random();
  late String _line = _greeting();
  var _saying = 0;
  var _buying = false;

  StepController get _controller => widget.controller;

  String _pick(List<String> lines) => lines[_random.nextInt(lines.length)];

  /// Lo primero que dice: por qué está cerrada, o que puede vender.
  String _greeting() =>
      _closedLine(_controller.shop.closedReason(_controller.game.chapter)) ??
      t.loboVende;

  String? _closedLine(ShopClosed? reason) => switch (reason) {
    null => null,
    ShopClosed.traveling => t.loboViajando,
    ShopClosed.notEntered => t.loboSinEntrar,
    ShopClosed.chapterDone => _controller.engine.chapter.texto.tiendaCerrada,
  };

  /// Tocar a quien atiende: dice otra cosa.
  void _chat() => setState(() {
    final lines = _controller.engine.chapter.texto.tiendaDichos;
    _line = lines[_saying % lines.length];
    _saying++;
  });

  Future<void> _buy(Offer offer, [int count = 1]) async {
    if (_buying) return;
    final coins = _controller.coins;
    final total = offer.price * count;
    if (coins < total) {
      setState(
        () => _line = t.loboSinMonedas.replaceAll(
          '{faltan}',
          Strings.formatNumber(total - coins),
        ),
      );
      return;
    }
    _buying = true;
    final purchase = await _controller.buy(offer.item.id, count: count);
    _buying = false;
    if (!mounted || purchase == null) return;
    final completed = purchase.events.any((e) => e is StageCompleted);
    setState(
      () => _line = completed
          ? t.loboEtapaCompleta
          : count > 1
          ? t.loboCompraVarias.replaceAll('{cantidad}', '$count')
          : _pick(t.loboCompra).replaceAll('{objeto}', offer.item.foundName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_controller.engine.chapter.texto.tienda),
        backgroundColor: Theme.of(context).colorScheme.surface
            .withValues(alpha: 0.85),
        actions: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: CoinChip(coins: _controller.coins),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _controller.engine.chapter.shopBackground,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          SafeArea(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                final chapter = _controller.game.chapter;
                final engine = _controller.engine;
                final stage = engine.currentStage(chapter);
                final offers = _controller.shop.offers(chapter);
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _LoboSays(
                      name: engine.chapter
                          .character(engine.chapter.shopkeeper)
                          .name,
                      line: paraQuienJuega(
                        _line,
                        _controller.playerName ?? '',
                        _controller.genero,
                      ),
                      onTap: _chat,
                      lobo: GameImage.of(
                        engine.chapter.character(engine.chapter.shopkeeper),
                        size: 170,
                      ),
                    ),
                    if (offers.isNotEmpty && stage != null) ...[
                      const SizedBox(height: 12),
                      Panel(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                              child: Text(
                                '${Strings.shopForSale}: ${stage.name}',
                                style: text.titleMedium,
                              ),
                            ),
                            for (final offer in offers)
                              ListTile(
                                key: ValueKey('offer-${offer.item.id}'),
                                leading: GameImage(offer.item.image, size: 48),
                                title: Text(offer.item.name),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(Strings.shopMissing(offer.missing)),
                                    if (offer.missing >= shopBulkCount)
                                      OutlinedButton.icon(
                                        key: ValueKey(
                                          'buy-many-${offer.item.id}',
                                        ),
                                        onPressed: () =>
                                            _buy(offer, shopBulkCount),
                                        icon: const Icon(
                                          Icons.monetization_on,
                                          color: coinColor,
                                        ),
                                        label: Text(
                                          Strings.shopBuyMany(
                                            shopBulkCount,
                                            offer.price * shopBulkCount,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                isThreeLine: offer.missing >= shopBulkCount,
                                trailing: FilledButton.icon(
                                  onPressed: () => _buy(offer),
                                  style: _controller.coins < offer.price
                                      ? FilledButton.styleFrom(
                                          backgroundColor: Colors.grey,
                                        )
                                      : null,
                                  icon: const Icon(
                                    Icons.monetization_on,
                                    color: coinColor,
                                  ),
                                  label: Text(Strings.shopPrice(offer.price)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Panel(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        Strings.coinsHowTo,
                        textAlign: TextAlign.center,
                        style: text.bodySmall,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// El Lobo con su globo de diálogo. Se lo toca para charlar.
class _LoboSays extends StatelessWidget {
  const _LoboSays({
    required this.name,
    required this.line,
    required this.onTap,
    required this.lobo,
  });

  /// Quién atiende (el Lobo o el Lobo-Caballito).
  final String name;
  final String line;
  final VoidCallback onTap;
  final Widget lobo;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.outline, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: text.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      line,
                      key: ValueKey(line),
                      style: text.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          lobo,
          Text(
            Strings.shopTapToChat,
            style: text.labelMedium?.copyWith(
              color: Colors.white,
              shadows: const [Shadow(blurRadius: 6, color: Colors.black)],
            ),
          ),
        ],
      ),
    );
  }
}
