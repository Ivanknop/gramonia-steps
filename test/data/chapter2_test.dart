import 'dart:math';

import 'package:rpg/data/chapter1.dart';
import 'package:rpg/data/chapter2.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/data/textos.dart' as t;
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/shop.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/music.dart';
import 'package:rpg/logic/story.dart';
import 'package:test/test.dart';

import '../fakes/fake_random.dart';

void main() {
  const engine = ChapterEngine(chapter2);

  test('la moneda: piedritas en tierra, caracolas en el mar', () {
    expect(chapter1.texto.moneda.plural, 'piedritas');
    expect(chapter2.texto.moneda.plural, 'caracolas');
    expect(chapter2.texto.moneda.titulo, 'Caracolas');
    expect(chapter1.currencyImage, 'assets/items/piedrita.webp');
    expect(chapter2.currencyImage, 'assets/items/caracola.webp');
    expect(t.Strings.coins(t.caracolas, 1), '1 caracola');
    expect(t.Strings.coins(t.piedritas, 1500), '1.500 piedritas');
  });

  test('el capítulo 2 tiene portada propia; el 1, el mapa', () {
    expect(chapter2.cover, 'assets/backgrounds/portada_cap2.webp');
    expect(chapter1.cover, isNull);
  });

  test('en los tramos del mar se ve el barco navegando', () {
    final sofia = chapter2.character(chapter2.walkingCharacter);
    expect(sofia.id, 'barco_navega');
    // Los diálogos reconocen a Sofía por el nombre del que navega.
    expect(sofia.name, chapter2.character('caperucita').name);
  });

  test('8 etapas, una por isla, de la Roja a la Isla Negra', () {
    expect(chapter2.id, 'cap2');
    expect(chapter2.stages.map((s) => s.id), [
      'hacia_isla_roja',
      'mapa_arcoiris',
      'isla_naranja',
      'isla_amarilla',
      'isla_celeste',
      'isla_azul',
      'isla_violeta',
      'ultima_travesia',
    ]);
    expect(chapter2.stages.map((s) => s.reward.id), [
      'delfin_amigo',
      'mapa_islas',
      'tuneles_iluminados',
      'noche_descanso',
      'escape_duendecillos',
      'paseo_selva',
      'bote_escondido',
      'isla_negra_vista',
    ]);
  });

  test('los ids de etapas, objetos, personajes y paradas no se repiten', () {
    for (final ids in [
      chapter2.stages.map((s) => s.id),
      chapter2.items.map((i) => i.id),
      chapter2.characters.map((c) => c.id),
      chapter2.stages.map((s) => s.reward.id),
      [
        for (final s in chapter2.stages)
          for (final stop in s.stops) stop.id,
      ],
    ]) {
      expect(ids.toSet(), hasLength(ids.length));
    }
  });

  test('en el mar se navega; atiende el Lobo-Caballito', () {
    expect(chapter2.texto.viaje, 'Navegando hasta');
    expect(chapter2.shopkeeper, 'lobo_caballito');
    expect(chapter2.texto.tiendaDichos, isNotEmpty);
  });

  test('música: aventura en las etapas 1 a 6, tensión en la 7 y la 8', () {
    expect(chapter2.stages.map((s) => s.music), [
      ...List.filled(6, MusicTrack.aventura),
      MusicTrack.tension,
      MusicTrack.tension,
    ]);
  });

  group('el delfín', () {
    final c = chapter2.companion!;
    final naranja = chapter2.stages.indexWhere((s) => s.id == 'isla_naranja');
    final celeste = chapter2.stages.indexWhere((s) => s.id == 'isla_celeste');

    ChapterProgress at(int stage, int steps, [int peces = 0]) =>
        ChapterProgress(
          stageIndex: stage,
          stepsInStage: steps,
          inventory: {'pez': peces},
          sinceLast: const {},
          entered: true,
        );

    test('acompaña después de ayudarlo: desde la etapa 2', () {
      expect(c.character, 'delfin');
      expect(c.item, 'pez');
      expect(engine.companionIn(at(0, 0)), isNull);
      expect(engine.companionIn(at(1, 0)), same(c));
      expect(engine.companionIn(at(chapter2.stages.length, 0)), isNull);
    });

    test('en el mar junta peces; antes de ayudarlo, no', () {
      // Con suerte total sale uno cada 100 pasos.
      final sea = engine.advance(at(naranja, 0), 1000, FixedRandom(0));
      expect(sea.progress.count('pez'), 10);
      expect(sea.coins, 0);
      final first = engine.advance(engine.start(), 1000, FixedRandom(0));
      expect(first.progress.count('pez'), 0);
    });

    test('si no sale el pez, caracolas (como en las etapas)', () {
      // Sin suerte: 10 tiradas fallidas, antes de la garantía (1.200).
      final sea = engine.advance(at(naranja, 0), 1000, FixedRandom(1));
      expect(sea.progress.count('pez'), 0);
      expect(sea.coins, greaterThanOrEqualTo(10 * missCoins.min));
      // Antes de ayudar al delfín, en el tramo no sale nada.
      final first = engine.advance(engine.start(), 1000, FixedRandom(1));
      expect(first.coins, 0);
    });

    test('en las islas no salen peces', () {
      final travel = chapter2.stages[naranja].travelSteps;
      final island = engine.advance(
        at(naranja, travel, 5),
        2000,
        FixedRandom(1),
      );
      expect(island.progress.count('pez'), 5);
    });

    test('con 20 peces, en el mar, adelanta 1.000 pasos', () {
      expect(engine.canFeed(at(naranja, 100, 19)), isFalse);
      final p = at(naranja, 100, 23);
      expect(engine.canFeed(p), isTrue);
      final fed = engine.feed(p);
      expect(fed.progress.stepsInStage, 1100);
      expect(fed.progress.count('pez'), 3);
      expect(fed.events, isEmpty);
    });

    test('en una isla no se lo puede alimentar', () {
      final travel = chapter2.stages[naranja].travelSteps;
      final p = at(naranja, travel, 40);
      expect(engine.canFeed(p), isFalse);
      expect(engine.feed(p).progress, same(p));
    });

    test('cerca de la isla llega, sin pasar a la etapa; y pasa paradas', () {
      final travel = chapter2.stages[naranja].travelSteps;
      final near = engine.feed(at(naranja, travel - 300, 20));
      expect(near.progress.stepsInStage, travel);
      expect(near.events.single, isA<Arrived>());
      final verde = chapter2.stages[celeste].stops.single.at;
      final stop = engine.feed(at(celeste, verde - 500, 20));
      expect(stop.events.single, isA<StopReached>());
    });

    test('la tienda vende peces en el mar, a 300', () {
      const shop = Shop(engine, shopPrices);
      final p = at(naranja, 100, 15);
      expect(shop.closedReason(p), isNull);
      final offer = shop.offers(p).single;
      expect(offer.item.id, 'pez');
      expect(offer.price, c.price);
      expect(offer.missing, 5);
      final bought = shop.buy(p, 1000, 'pez', FixedRandom(1))!;
      expect(bought.progress.count('pez'), 16);
      expect(bought.price, 300);
      // Antes de ayudar al delfín, viajando, la tienda está cerrada.
      expect(shop.closedReason(at(0, 100)), ShopClosed.traveling);
    });
  });

  test('la Isla Verde es una parada a mitad del tramo a la Isla Celeste', () {
    final stage = chapter2.stages.firstWhere((s) => s.id == 'isla_celeste');
    final stop = stage.stops.single;
    expect(stop.id, 'isla_verde');
    expect(stop.at, 20000);
    expect(stage.travelSteps, 40000);
    expect(stop.texto.lugar, 'Isla Verde');
    for (final s in chapter2.stages) {
      for (final st in s.stops) {
        expect(st.at, inExclusiveRange(0, s.travelSteps), reason: st.id);
      }
    }
  });

  test('todo cambio de lugar es un tramo, y cada etapa tiene su diálogo', () {
    final stages = chapter2.stages;
    for (var i = 1; i < stages.length; i++) {
      if (stages[i].place != stages[i - 1].place) {
        expect(stages[i].hasTravel, isTrue, reason: stages[i].id);
      }
    }
    for (final stage in stages) {
      expect(stage.hasDialogue, isTrue, reason: stage.id);
    }
  });

  for (final stage in chapter2.stages) {
    group(stage.name, () {
      test('lo que pide existe y tiene una forma de aparecer', () {
        for (final id in [
          for (final r in stage.requirements) r.item,
          for (final s in stage.spawns) ...s.items,
          for (final e in stage.exchanges) ...[...e.inputs, ...e.outputs],
        ]) {
          expect(() => chapter2.item(id), returnsNormally, reason: id);
        }
        for (final r in stage.requirements) {
          final appears =
              stage.spawns.any((s) => s.items.contains(r.item)) ||
              stage.exchanges.any((e) => e.outputs.contains(r.item));
          expect(appears, isTrue, reason: r.item);
        }
        for (final s in stage.spawns) {
          final required = s.items.where(stage.isRequired).length;
          expect(required == 0 || required == s.items.length, isTrue);
        }
        for (final e in stage.exchanges) {
          expect(e.outputs.every(stage.isRequired), isTrue);
        }
      });

      test('sus personajes existen', () {
        expect(() => chapter2.character(stage.introCharacter), returnsNormally);
        expect(
          () => chapter2.character(stage.completeCharacter),
          returnsNormally,
        );
        for (final line in stage.dialogue) {
          if (line.esJugador || line.esNarracion) continue;
          expect(
            chapter2.characters.map((c) => c.id),
            contains(line.quien),
            reason: line.texto,
          );
        }
      });
    });
  }

  test('todos los objetos aparecen en alguna etapa y sirven para algo', () {
    for (final item in chapter2.items) {
      expect(chapter2.stageWhereFound(item.id), isNotNull, reason: item.id);
      expect(chapter2.usesOf(item.id), isNotEmpty, reason: item.id);
    }
  });

  test('los textos con género tienen sus tres variantes bien escritas', () {
    final all = [
      ...chapter2.texto.intro.map((l) => l.texto),
      for (final s in chapter2.stages) ...[
        ...s.dialogue.map((l) => l.texto),
        s.intro,
        s.completeMessage,
        if (s.hasTravel) s.travelText,
        for (final stop in s.stops) stop.texto.texto,
        for (final e in s.exchanges) e.message,
      ],
      for (final i in chapter2.items) ...[i.name, i.message, i.foundName],
      ...chapter2.texto.cierre,
      ...chapter2.texto.tiendaDichos,
      chapter2.texto.tiendaCerrada,
    ];
    const marcas = {'{nombre}', '{objeto}'};
    for (final texto in all) {
      expect(texto.trim(), isNotEmpty);
      for (final genero in [...Genero.values, null]) {
        final listo = conGenero(texto, genero);
        final quedan = RegExp(r'\{[^}]*\}').allMatches(listo).map((m) => m[0]);
        expect(marcas, containsAll(quedan), reason: texto);
      }
    }
    // Los textos sin nombre de quien juega (las ventanas) no lo usan.
    for (final s in chapter2.stages) {
      expect(s.completeMessage, isNot(contains('{')), reason: s.id);
    }
    expect(t.capitulo2.titulo, 'Hacia la Isla Negra');
  });

  test('con suerte total (todo sale) termina y da cada recompensa', () {
    final r = engine.advanceAll(engine.start(), 1000000, FixedRandom(0));
    expect(engine.isFinished(r.progress), isTrue);
    expect(
      r.events.whereType<StageCompleted>().map((e) => e.stage.id),
      chapter2.stages.map((s) => s.id),
    );
    expect(r.events.whereType<StopReached>().single.stop.id, 'isla_verde');
  });

  test('con mala suerte total, la garantía y los canjes lo terminan', () {
    final r = engine.advanceAll(engine.start(), 1000000, FixedRandom(999999));
    expect(engine.isFinished(r.progress), isTrue);
  });

  test('los peces de la primera etapa se entregan al delfín', () {
    var p = engine.start();
    // El tramo hasta la Isla Roja y, con todo a favor, 20 peces en 2.000
    // pasos.
    p = engine.advance(p, 3000, FixedRandom(0)).progress;
    p = engine.enter(p);
    p = engine.advance(p, 2000, FixedRandom(0)).progress;
    expect(p.stageIndex, 1);
    expect(p.count('pez'), 0);
    expect(p.foundCount('pez'), 20); // En la bolsa siguen.
    expect(p.count('regalo_capelobos'), 0);
  });

  test('balance: alimentando al delfín apenas se puede, 300 partidas '
      'promedian unos 188.000 pasos, casi todas entre 172.000 y 202.000', () {
    final random = Random(2026);
    final totals = <int>[];
    var fed = 0;
    for (var game = 0; game < 300; game++) {
      var p = engine.start();
      var steps = 0;
      while (!engine.isFinished(p)) {
        p = engine.enter(engine.advance(p, 50, random).progress);
        while (engine.canFeed(p)) {
          p = engine.feed(p).progress;
          fed++;
        }
        steps += 50;
      }
      totals.add(steps);
    }
    final average = totals.reduce((a, b) => a + b) / totals.length;
    expect(average, inInclusiveRange(180000, 195000));
    final inside = totals.where((s) => s >= 172000 && s <= 202000).length;
    expect(inside / totals.length, greaterThanOrEqualTo(0.75));
    // Unas 10 veces por partida.
    expect(fed / totals.length, inInclusiveRange(8, 12));
  });

  test('en la tormenta la tienda no abre, ni para los peces', () {
    const shop = Shop(engine, shopPrices);
    final last = chapter2.stages.length - 1;
    expect(chapter2.stages[last].id, 'ultima_travesia');
    for (final steps in [100, chapter2.stages[last].travelSteps]) {
      final p = ChapterProgress(
        stageIndex: last,
        stepsInStage: steps,
        inventory: const {'pez': 5},
        sinceLast: const {},
      );
      expect(shop.closedReason(p), ShopClosed.stage);
      expect(shop.offers(p), isEmpty);
    }
  });

  test('la tienda del mar vende lo que pide cada etapa', () {
    const shop = Shop(engine, shopPrices);
    for (final (i, stage) in chapter2.stages.indexed) {
      if (stage.shopClosed != null) continue; // La tormenta: test de arriba.
      // Ya llegados y adentro de la etapa, sin nada juntado.
      final p = ChapterProgress(
        stageIndex: i,
        stepsInStage: stage.travelSteps,
        inventory: const {},
        sinceLast: const {},
      );
      expect(shop.closedReason(p), isNull, reason: stage.id);
      final sold = shop.offers(p).map((o) => o.item.id).toSet();
      expect(sold, {
        for (final r in stage.requirements) r.item,
        // Desde que acompaña, los peces del delfín.
        if (i >= 1) 'pez',
      }, reason: stage.id);
      // Y comprando todo, la etapa se completa.
      var q = p;
      var coins = 1000000;
      while (q.stageIndex == i) {
        final offer = shop.offers(q).first;
        final bought = shop.buy(q, coins, offer.item.id, FixedRandom(1))!;
        coins -= bought.price;
        q = bought.progress;
      }
      expect(q.stageIndex, i + 1, reason: stage.id);
    }
  });

  test('tramos de navegación entre isla e isla', () {
    expect(
      {for (final s in chapter2.stages) s.id: s.travelSteps},
      {
        'hacia_isla_roja': 3000,
        'mapa_arcoiris': 0,
        // Al doble desde que el delfín ayuda a navegar.
        'isla_naranja': 10000,
        'isla_amarilla': 14000,
        'isla_celeste': 40000,
        'isla_azul': 10000,
        'isla_violeta': 14000,
        'ultima_travesia': 4000,
      },
    );
  });

  test('hacia la Isla Celeste, la cruz pasa por la Isla Verde', () {
    final i = chapter2.stages.indexWhere((s) => s.id == 'isla_celeste');
    final amarilla = chapter2.stages[i - 1].mapPoint!;
    final celeste = chapter2.stages[i].mapPoint!;
    final verde = chapter2.stages[i].stops.single.mapPoint!;
    MapPoint at(int steps) => engine.mapPosition(
      ChapterProgress(
        stageIndex: i,
        stepsInStage: steps,
        inventory: const {},
        sinceLast: const {},
      ),
    )!;
    expect(at(0), amarilla);
    expect(at(10000), amarilla.lerp(verde, 0.5));
    expect(at(20000), verde);
    expect(at(30000), verde.lerp(celeste, 0.5));
    expect(at(40000), celeste);
  });

  test('en el primer tramo, la cruz sale del Muelle', () {
    final start = engine.mapPosition(engine.start())!;
    expect(start, chapter2.startPoint);
    final half = engine.mapPosition(
      engine.advance(engine.start(), 1500, FixedRandom(1)).progress,
    )!;
    expect(
      half,
      chapter2.startPoint!.lerp(chapter2.stages.first.mapPoint!, 0.5),
    );
  });
}
