import 'dart:math';

import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/juego.dart' show shopBulkCount;
import '../data/textos.dart' as t;
import '../data/textos.dart' show Strings;
import '../logic/chapter.dart' show TextoMoneda;
import '../logic/chapter_engine.dart';
import '../logic/cosmetics.dart';
import '../logic/shop.dart';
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

  /// Pestaña: false = "Para la etapa", true = "Para Sofía". Sin tienda de
  /// la etapa (no hay Lobo), solo "Para Sofía".
  late var _forSofia = !_hasShop;

  bool get _hasShop => _controller.engine.chapter.hasShop;

  StepController get _controller => widget.controller;

  String _pick(List<String> lines) => lines[_random.nextInt(lines.length)];

  /// Lo primero que dice: por qué está cerrada, o que puede vender.
  String _greeting() => !_hasShop
      ? t.paraSofiaSinTienda
      : _closedLine(_controller.shop.closedReason(_controller.game.chapter)) ??
            t.loboVende.replaceAll('{monedas}', _moneda.plural);

  TextoMoneda get _moneda => _controller.engine.chapter.texto.moneda;

  String? _closedLine(ShopClosed? reason) => switch (reason) {
    null => null,
    ShopClosed.traveling => t.loboViajando,
    ShopClosed.noShop => t.paraSofiaSinTienda,
    ShopClosed.notEntered => t.loboSinEntrar,
    ShopClosed.chapterDone => _controller.engine.chapter.texto.tiendaCerrada,
    ShopClosed.stage =>
      _controller.engine.currentStage(_controller.game.chapter)!.shopClosed!,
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
          Strings.coins(_moneda, total - coins),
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

  /// Compra algo de "Para Sofía". Quien atiende lo comenta.
  Future<void> _buyCosmetic(Cosmetic c) async {
    if (_buying) return;
    final coins = _controller.coins;
    if (coins < c.price) {
      setState(
        () => _line = t.loboSinMonedas.replaceAll(
          '{faltan}',
          Strings.coins(_moneda, c.price - coins),
        ),
      );
      return;
    }
    _buying = true;
    final ok = await _controller.buyCosmetic(c.id);
    _buying = false;
    if (!mounted || !ok) return;
    final lines = _controller.engine.chapter.texto.tiendaEstetica;
    if (lines.isEmpty) return;
    setState(() => _line = _pick(lines).replaceAll('{objeto}', c.name));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          _hasShop
              ? _controller.engine.chapter.texto.tienda
              : t.tiendaParaSofia,
        ),
        backgroundColor: Theme.of(context).colorScheme.surface
            .withValues(alpha: 0.85),
        actions: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: CoinChip(
                chapter: _controller.engine.chapter,
                coins: _controller.coins,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_controller.engine.chapter.shopBackground case final bg?)
            Image.asset(
              bg,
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
                    if (engine.chapter.shopkeeper case final keeper?)
                      _LoboSays(
                        name: engine.chapter.character(keeper).name,
                        line: paraQuienJuega(
                          _line,
                          _controller.playerName ?? '',
                          _controller.genero,
                        ),
                        onTap: _chat,
                        lobo: GameImage.of(
                          engine.chapter.character(keeper),
                          size: 170,
                        ),
                      )
                    else
                      Panel(
                        key: const ValueKey('for-sofia-line'),
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          _line,
                          textAlign: TextAlign.center,
                          style: text.bodyMedium,
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (_controller.forSofiaOpen && _hasShop)
                      SegmentedButton<bool>(
                        key: const ValueKey('shop-tabs'),
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.surface
                              .withValues(alpha: 0.9),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: false,
                            icon: Icon(Icons.backpack),
                            label: Text(t.tiendaParaLaEtapa),
                          ),
                          ButtonSegment(
                            value: true,
                            icon: Icon(Icons.auto_awesome),
                            label: Text(t.tiendaParaSofia),
                          ),
                        ],
                        selected: {_forSofia},
                        onSelectionChanged: (s) =>
                            setState(() => _forSofia = s.single),
                      ),
                    if (_forSofia) ...[
                      const SizedBox(height: 12),
                      _ForSofia(controller: _controller, onBuy: _buyCosmetic),
                    ] else if (offers.isNotEmpty && stage != null) ...[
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
                                        icon: CoinIcon(
                                          chapter: _controller.engine.chapter,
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
                                  icon: CoinIcon(
                                    chapter: _controller.engine.chapter,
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
                        Strings.coinsHowTo(_moneda),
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

/// Pestaña "Para Sofía": caperuzas, canciones y estéticas. Lo comprado se
/// puede usar desde acá (y desde "Mis pasos").
class _ForSofia extends StatelessWidget {
  const _ForSofia({required this.controller, required this.onBuy});

  final StepController controller;
  final ValueChanged<Cosmetic> onBuy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shop = controller.cosmeticShop;
    final game = controller.game;
    final visible = shop.visible(game, controller.assets);
    final capes = visible.whereType<CapeColor>().toList();
    final songs = visible.whereType<ShopSong>().toList();
    final looks = visible.whereType<Look>().toList();
    final allCapes = shop.catalog.whereType<CapeColor>().length;

    bool inUse(Cosmetic c) => switch (c) {
      CapeColor() => shop.cape(game).id == c.id,
      ShopSong() => shop.song(game)?.id == c.id,
      Look() => shop.look(game).id == c.id,
    };

    Widget row(Cosmetic c, Widget leading) => ListTile(
      key: ValueKey('cosmetic-${c.id}'),
      leading: leading,
      title: Text(c.name),
      trailing: inUse(c)
          ? const Chip(label: Text(t.tiendaEnUso))
          : shop.isOwned(game, c)
          ? OutlinedButton(
              onPressed: () => controller.useCosmetic(c.id),
              child: const Text(t.tiendaUsar),
            )
          : FilledButton.icon(
              onPressed: () => onBuy(c),
              style: controller.coins < c.price
                  ? FilledButton.styleFrom(backgroundColor: Colors.grey)
                  : null,
              icon: CoinIcon(chapter: controller.engine.chapter),
              label: Text(Strings.shopPrice(c.price)),
            ),
    );

    Widget section(String title, List<Widget> rows, [String? note]) => Panel(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(title, style: text.titleMedium),
          ),
          ...rows,
          if (note != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(note, style: text.bodySmall),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          padding: const EdgeInsets.all(12),
          child: Text(
            t.tiendaEsteticaAviso,
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ),
        const SizedBox(height: 12),
        if (capes.isNotEmpty)
          section(t.tiendaCaperuzas, [
            for (final c in capes) row(c, CapeSwatch(color: Color(c.swatch))),
          ], capes.length < allCapes ? t.tiendaCaperuzasPronto : null),
        if (songs.isNotEmpty) ...[
          const SizedBox(height: 12),
          section(t.tiendaCanciones, [
            for (final s in songs) row(s, const Icon(Icons.music_note)),
          ]),
        ],
        if (looks.isNotEmpty) ...[
          const SizedBox(height: 12),
          section(t.tiendaEsteticas, [
            for (final l in looks) row(l, CapeSwatch(color: Color(l.seed))),
          ]),
        ],
      ],
    );
  }
}
