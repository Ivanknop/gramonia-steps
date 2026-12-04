import 'dart:math';

import 'package:rpg/data/chapter1.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/shop.dart';
import 'package:test/test.dart';

import '../fakes/fake_random.dart';

/// Devuelve los números en orden (recortados al rango pedido).
class ScriptRandom implements Random {
  ScriptRandom(this.values);
  final List<int> values;
  var _i = 0;

  @override
  int nextInt(int max) => min(values[_i++ % values.length], max - 1);

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}

void main() {
  const engine = ChapterEngine(chapter1);
  const shop = Shop(engine, shopPrices);

  int stageIndex(String id) => chapter1.stages.indexWhere((s) => s.id == id);

  /// En la etapa [id], ya llegados (después del tramo), con [inv].
  ChapterProgress at(String id, [Map<String, int> inv = const {}]) {
    final i = stageIndex(id);
    return ChapterProgress(
      stageIndex: i,
      stepsInStage: chapter1.stages[i].travelSteps,
      inventory: inv,
      sinceLast: const {},
    );
  }

  group('monedas al caminar', () {
    test('cada tirada al azar en la que no sale nada da monedas', () {
      // Flor lila: una tirada cada 50 pasos. Con 1, nunca sale; la moneda
      // da el mínimo + 1.
      final r = engine.advance(at('casa_abuelita'), 500, FixedRandom(1));
      expect(r.progress.count('flor_lila'), 0);
      expect(r.coins, 10 * (missCoins.min + 1));
    });

    test('con el máximo, el máximo por tirada', () {
      final r = engine.advance(at('casa_abuelita'), 50, FixedRandom(99));
      expect(r.coins, missCoins.max);
    });

    test('si sale el objeto, esa tirada no da monedas', () {
      final r = engine.advance(at('casa_abuelita'), 500, FixedRandom(0));
      expect(r.progress.count('flor_lila'), 10);
      expect(r.coins, 0);
    });

    test('los objetos fijos y el tramo de caminata no dan monedas', () {
      expect(
        engine.advance(at('jardin_abuelita'), 1000, FixedRandom(1)).coins,
        0,
      );
      final nido = ChapterProgress(
        stageIndex: stageIndex('nido_rocanron'),
        stepsInStage: 0,
        inventory: const {},
        sinceLast: const {},
      );
      expect(engine.advance(nido, 3000, FixedRandom(1)).coins, 0);
    });

    test('con la etapa completa no da más monedas', () {
      // Nido con 2 semillas de fuego: 3 tiradas fallidas dan monedas; a los
      // 200 sale la de fuego, completa la etapa y esa tirada ya no da.
      final r = engine.advance(
        at('nido_rocanron', {'semilla_fuego': 2}),
        200,
        ScriptRandom([5, 0, 5, 0, 5, 0, 0, 5, 0]),
      );
      expect(r.events.whereType<StageCompleted>(), isNotEmpty);
      expect(r.coins, 3 * missCoins.min);
    });

    test('en el barco, donde salían monedas de oro, sale 1 moneda', () {
      // A los 50 pasos solo tira la moneda (sale con 0).
      expect(engine.advance(at('barco'), 50, FixedRandom(0)).coins, 1);
      // Si no sale, no da nada (no es la tirada de un objeto).
      expect(engine.advance(at('barco'), 50, FixedRandom(9)).coins, 0);
    });

    test('ya no existen las monedas de oro como objeto', () {
      expect(chapter1.items.map((i) => i.id), isNot(contains('moneda_oro')));
      expect(chapter1.stages.last.exchanges, isEmpty);
    });

    test('después del final no hay más monedas', () {
      final done = ChapterProgress(
        stageIndex: chapter1.stages.length,
        stepsInStage: 0,
        inventory: const {},
        sinceLast: const {},
      );
      expect(engine.advance(done, 10000, FixedRandom(1)).coins, 0);
    });
  });

  group('precios', () {
    test('según cuántos pide la etapa', () {
      expect(shopPrices.priceFor(15), 300); // flores amarillas
      expect(shopPrices.priceFor(10), 300); // flores lilas
      expect(shopPrices.priceFor(9), 600);
      expect(shopPrices.priceFor(6), 600);
      expect(shopPrices.priceFor(5), 1500);
      expect(shopPrices.priceFor(3), 1500); // semillas de fuego
      expect(shopPrices.priceFor(1), 1500); // piezas, pista, ofrendas
    });
  });

  group('qué se vende', () {
    test('solo lo que pide la etapa actual y falta', () {
      final offers = shop.offers(
        at('laberinto_hormigas', {'pieza_hoja': 1, 'pieza_gota': 1}),
      );
      expect(offers.map((o) => o.item.id), [
        'pieza_piedra',
        'pieza_sol',
        'pieza_luna',
        'pieza_estrella',
      ]);
      expect(offers.every((o) => o.price == 1500 && o.missing == 1), isTrue);
    });

    // En la montaña dragón, solo gemas, con cuántas faltan para el canje.
    final unoSolo = [
      (
        etapa: 'casa_abuelita',
        tiene: 'flor_lila',
        n: 4,
        precio: 300,
        faltan: 6,
      ),
      (etapa: 'montana_dragon', tiene: 'gema', n: 30, precio: 50, faltan: 70),
    ];
    for (final c in unoSolo) {
      test('${c.etapa}: ${c.tiene} a ${c.precio}, faltan ${c.faltan}', () {
        final offer = shop.offers(at(c.etapa, {c.tiene: c.n})).single;
        expect(offer.item.id, c.tiene);
        expect(offer.price, c.precio);
        expect(offer.missing, c.faltan);
      });
    }

    test('los objetos comunes no se venden', () {
      final offers = shop.offers(at('nido_rocanron'));
      expect(offers.map((o) => o.item.id), ['semilla_fuego']);
    });

    final cerrada = [
      (
        nombre: 'en el tramo de caminata',
        progreso: ChapterProgress(
          stageIndex: stageIndex('puerto'),
          stepsInStage: 100,
          inventory: const {},
          sinceLast: const {},
        ),
        motivo: ShopClosed.traveling,
      ),
      (
        nombre: 'antes de entrar a la etapa',
        progreso: ChapterProgress(
          stageIndex: stageIndex('puerto'),
          stepsInStage: 10000,
          inventory: const {},
          sinceLast: const {},
          entered: false,
        ),
        motivo: ShopClosed.notEntered,
      ),
      (
        nombre: 'después de que zarpa el barco',
        progreso: ChapterProgress(
          stageIndex: chapter1.stages.length,
          stepsInStage: 0,
          inventory: const {},
          sinceLast: const {},
        ),
        motivo: ShopClosed.chapterDone,
      ),
    ];
    for (final c in cerrada) {
      test('${c.nombre}, cerrada y sin nada a la venta', () {
        expect(shop.closedReason(c.progreso), c.motivo);
        expect(shop.offers(c.progreso), isEmpty);
      });
    }
  });

  group('montaña dragón: el Lobo vende gemas', () {
    test('las ofrendas no se venden', () {
      expect(
        shop.buy(at('montana_dragon'), 9999, 'piedra_fuego', Random(1)),
        isNull,
      );
    });

    test('con la gema 100, el Lobo la cambia por una ofrenda', () {
      final buy = shop.buy(
        at('montana_dragon', {'gema': 99}),
        50,
        'gema',
        Random(1),
      )!;
      expect(buy.price, 50);
      expect(buy.progress.count('gema'), 0);
      expect(buy.progress.count('piedra_fuego'), 1);
      expect(buy.events.single, isA<ExchangeMade>());
    });

    test('si el canje da la última ofrenda, la etapa se completa', () {
      final buy = shop.buy(
        at('montana_dragon', {
          'gema': 99,
          'piedra_fuego': 1,
          'agua_cascada': 1,
          'escama': 1,
        }),
        50,
        'gema',
        Random(1),
      )!;
      expect(buy.events.whereType<StageCompleted>(), hasLength(1));
      expect(buy.progress.stageIndex, stageIndex('montana_dragon') + 1);
    });
  });

  group('comprar 10 de una vez', () {
    test('cuesta como 10 sueltas y suma las 10', () {
      final buy = shop.buyMany(
        at('montana_dragon', {'gema': 30}),
        500,
        'gema',
        10,
        Random(1),
      )!;
      expect(buy.price, 500);
      expect(buy.progress.count('gema'), 40);
    });

    test('si llega a 100 gemas, el Lobo hace el canje', () {
      final buy = shop.buyMany(
        at('montana_dragon', {'gema': 90}),
        500,
        'gema',
        10,
        Random(1),
      )!;
      expect(buy.progress.count('gema'), 0);
      expect(buy.progress.count('piedra_fuego'), 1);
      expect(buy.events.whereType<ExchangeMade>(), hasLength(1));
    });

    test('con las 10 flores que faltan, la etapa se completa', () {
      final buy = shop.buyMany(
        at('casa_abuelita'),
        3000,
        'flor_lila',
        10,
        Random(1),
      )!;
      expect(buy.price, 3000);
      expect(buy.events.whereType<StageCompleted>(), hasLength(1));
    });

    test('no se compra si no alcanzan o si faltan menos de 10', () {
      expect(
        shop.buyMany(at('montana_dragon'), 499, 'gema', 10, Random(1)),
        isNull,
      );
      expect(
        shop.buyMany(
          at('casa_abuelita', {'flor_lila': 1}),
          9999,
          'flor_lila',
          10,
          Random(1),
        ),
        isNull,
      );
    });
  });

  group('comprar', () {
    test('suma el objeto (también a la bolsa) y dice el precio', () {
      final p = at('casa_abuelita', {'flor_lila': 4});
      final buy = shop.buy(p, 300, 'flor_lila', Random(1))!;
      expect(buy.price, 300);
      expect(buy.progress.count('flor_lila'), 5);
      expect(buy.progress.foundCount('flor_lila'), 1);
      expect(buy.progress.unseen, 0);
      expect(buy.events, isEmpty);
    });

    test('si no alcanzan las monedas, no se compra', () {
      final p = at('casa_abuelita');
      expect(shop.buy(p, 299, 'flor_lila', Random(1)), isNull);
    });

    test('lo que no se vende no se compra', () {
      expect(
        shop.buy(at('nido_rocanron'), 9999, 'semilla_agua', Random(1)),
        isNull,
      );
      expect(
        shop.buy(at('nido_rocanron'), 9999, 'pieza_sol', Random(1)),
        isNull,
      );
    });

    test('con el último que faltaba, la etapa se completa', () {
      final p = at('casa_abuelita', {'flor_lila': 9});
      final buy = shop.buy(p, 300, 'flor_lila', Random(1))!;
      expect(
        buy.events.whereType<StageCompleted>().single.stage.id,
        'casa_abuelita',
      );
      expect(engine.currentStage(buy.progress)!.id, 'nido_rocanron');
      // La etapa siguiente empieza con su tramo de caminata.
      expect(engine.isTraveling(buy.progress), isTrue);
    });

    test('se pueden comprar piezas fuera de orden', () {
      var p = at('laberinto_hormigas');
      p = shop.buy(p, 1500, 'pieza_estrella', Random(1))!.progress;
      expect(p.count('pieza_estrella'), 1);
      // La próxima pieza fija sigue siendo la primera que falta.
      final r = engine.advance(p, 1000, FixedRandom(0));
      expect(r.progress.count('pieza_hoja'), 1);
    });
  });

  group('bienes del barco', () {
    test('cuestan lo mismo con el botón y en la tienda', () {
      final p = at('barco', {'madera': 1});
      final good = shop.nextGood(p)!;
      expect(good.item.id, 'clavos');
      expect(good.price, goodsPrice);
      expect(shop.offers(p).map((o) => o.price), everyElement(goodsPrice));
    });

    test('con el botón se compra el primero que falte', () {
      var p = at('barco');
      var coins = 5 * goodsPrice;
      for (final id in ['madera', 'clavos', 'cuerdas', 'bandera', 'ancla']) {
        final good = shop.nextGood(p)!;
        expect(good.item.id, id);
        final buy = shop.buy(p, coins, good.item.id, Random(1))!;
        coins -= buy.price;
        p = buy.progress;
      }
      expect(coins, 0);
      expect(engine.isFinished(p), isTrue);
      expect(shop.nextGood(p), isNull);
    });

    test('si no alcanza, no se compra', () {
      final p = at('barco');
      expect(shop.buy(p, goodsPrice - 1, 'madera', Random(1)), isNull);
    });

    test('en las otras etapas no hay botón', () {
      expect(shop.nextGood(at('casa_abuelita')), isNull);
    });
  });
}
