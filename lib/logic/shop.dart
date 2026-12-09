import 'dart:math';

import 'chapter.dart';
import 'chapter_engine.dart';
import 'chapter_progress.dart';

/// Un precio según cuántos de ese objeto pide la etapa.
class PriceTier {
  const PriceTier({required this.moreThan, required this.price});

  /// Vale si la etapa pide más de esta cantidad.
  final int moreThan;
  final int price;
}

/// Precios de la tienda. Los escalones van de la cantidad más grande a la
/// más chica; vale el primero que corresponde.
class ShopPrices {
  const ShopPrices(this.tiers);

  final List<PriceTier> tiers;

  /// Precio de un objeto que la etapa pide [needed] veces.
  int priceFor(int needed) => tiers
      .firstWhere((t) => needed > t.moreThan, orElse: () => tiers.last)
      .price;
}

/// Algo que se puede comprar: un objeto que la etapa actual pide y falta (o
/// el [Stage.shopItem] de la etapa).
class Offer {
  const Offer({required this.item, required this.price, required this.missing});

  final ItemType item;
  final int price;

  /// Cuántos faltan para la etapa (o para el próximo canje).
  final int missing;
}

/// Por qué no hay nada para comprar.
enum ShopClosed {
  /// En el tramo de caminata: primero hay que llegar.
  traveling,

  /// Hay que entrar a la etapa (pantalla de llegada o diálogo).
  notEntered,

  /// El barco ya zarpó.
  chapterDone,

  /// La etapa no deja ir a la tienda ([Stage.shopClosed]).
  stage,

  /// El capítulo no tiene tienda de la etapa ([Chapter.hasShop]).
  noShop,
}

class Purchase {
  const Purchase(this.progress, this.price, this.events);

  /// El progreso con el objeto comprado (y la etapa terminada, si era el
  /// último que faltaba).
  final ChapterProgress progress;
  final int price;
  final List<ChapterEvent> events;
}

/// Tienda del Lobo: vende de a uno los objetos que pide la etapa actual y
/// faltan, o solo el [Stage.shopItem] si la etapa tiene uno. Si alguien
/// acompaña (el delfín), también su comida, aun viajando.
class Shop {
  const Shop(this.engine, this.prices);

  final ChapterEngine engine;
  final ShopPrices prices;

  ShopClosed? closedReason(ChapterProgress p) =>
      _companionOffer(p) != null ? null : _stageClosed(p);

  ShopClosed? _stageClosed(ChapterProgress p) {
    if (!engine.chapter.hasShop) return ShopClosed.noShop;
    if (engine.isFinished(p)) return ShopClosed.chapterDone;
    if (engine.currentStage(p)!.shopClosed != null) return ShopClosed.stage;
    if (engine.isTraveling(p)) return ShopClosed.traveling;
    if (engine.needsEntering(p)) return ShopClosed.notEntered;
    return null;
  }

  List<Offer> offers(ChapterProgress p) => [
    ..._stageOffers(p),
    ?_companionOffer(p),
  ];

  List<Offer> _stageOffers(ChapterProgress p) {
    if (_stageClosed(p) != null) return const [];
    final stage = engine.currentStage(p)!;
    if (stage.shopItem case final sold?) {
      return [
        Offer(
          item: engine.chapter.item(sold.item),
          price: sold.price,
          missing: _missingForExchange(stage, p, sold.item),
        ),
      ];
    }
    return [
      for (final r in stage.requirements)
        if (p.count(r.item) < r.count)
          Offer(
            item: engine.chapter.item(r.item),
            price: priceOf(stage, r),
            missing: r.count - p.count(r.item),
          ),
    ];
  }

  /// La comida de quien acompaña. "Faltan": para la próxima vez que se lo
  /// pueda alimentar.
  Offer? _companionOffer(ChapterProgress p) {
    final c = engine.companionIn(p);
    if (c == null || !engine.chapter.hasShop) return null;
    if (engine.currentStage(p)!.shopClosed != null) return null;
    // Si la etapa también lo pide, ya está entre lo de la etapa.
    if (engine.currentStage(p)!.isRequired(c.item)) return null;
    return Offer(
      item: engine.chapter.item(c.item),
      price: c.price,
      missing: max(1, c.feedCount - p.count(c.item)),
    );
  }

  /// Cuántos faltan de [item] para el próximo canje que lo usa (1 si no hay).
  int _missingForExchange(Stage stage, ChapterProgress p, String item) {
    for (final e in stage.exchanges) {
      if (!e.inputs.contains(item)) continue;
      final have = e.inputs.fold(0, (sum, id) => sum + p.count(id));
      return max(1, e.count - have);
    }
    return 1;
  }

  /// Lo que se compra con monedas en la etapa (los bienes del barco) vale
  /// lo mismo en la tienda que con el botón de la etapa.
  int priceOf(Stage stage, Requirement r) {
    final goods = stage.coinPurchase;
    if (goods != null && goods.outputs.contains(r.item)) return goods.price;
    return prices.priceFor(r.count);
  }

  /// El próximo bien que se compra con el botón de la etapa, o null si la
  /// etapa no tiene botón, ya no falta ninguno o no se puede comprar ahora
  /// (viajando o sin entrar).
  Offer? nextGood(ChapterProgress p) {
    final goods = engine.currentStage(p)?.coinPurchase;
    if (goods == null) return null;
    for (final offer in offers(p)) {
      if (goods.outputs.contains(offer.item.id)) return offer;
    }
    return null;
  }

  /// Compra un [itemId] con [coins] monedas. Devuelve null si no se vende o
  /// si no alcanzan las monedas.
  Purchase? buy(ChapterProgress p, int coins, String itemId, Random random) {
    final offer = offers(p).where((o) => o.item.id == itemId).firstOrNull;
    if (offer == null || coins < offer.price) return null;
    final traded = engine.exchange(p.withItem(itemId));
    // Con 0 pasos, el motor solo cierra la etapa si ya está completa.
    final advance = engine.advance(traded.progress, 0, random);
    return Purchase(advance.progress, offer.price, [
      ...traded.events,
      ...advance.events,
    ]);
  }

  /// Compra [count] de una vez, al precio de [count] sueltos. Devuelve null
  /// si no alcanzan las monedas o si faltan menos de [count].
  Purchase? buyMany(
    ChapterProgress p,
    int coins,
    String itemId,
    int count,
    Random random,
  ) {
    final offer = offers(p).where((o) => o.item.id == itemId).firstOrNull;
    if (offer == null || offer.missing < count) return null;
    if (coins < offer.price * count) return null;
    var progress = p;
    final events = <ChapterEvent>[];
    for (var i = 0; i < count; i++) {
      final one = buy(progress, offer.price, itemId, random)!;
      progress = one.progress;
      events.addAll(one.events);
    }
    return Purchase(progress, offer.price * count, events);
  }
}
