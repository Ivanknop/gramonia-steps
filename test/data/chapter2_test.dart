import 'dart:math';

import 'package:rpg/data/chapter2.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/data/textos.dart' as t;
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/shop.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/music.dart';
import 'package:rpg/logic/story.dart';
import 'package:test/test.dart';

import '../fakes/fake_random.dart';

void main() {
  const engine = ChapterEngine(chapter2);

  test('6 etapas, de la Isla Roja a la Isla Negra', () {
    expect(chapter2.id, 'cap2');
    expect(chapter2.stages.map((s) => s.id), [
      'hacia_isla_roja',
      'mapa_arcoiris',
      'naranja_amarilla',
      'celeste_azul',
      'isla_violeta',
      'ultima_travesia',
    ]);
    expect(chapter2.stages.map((s) => s.reward.id), [
      'delfin_amigo',
      'mapa_islas',
      'noche_descanso',
      'escape_duendecillos',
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

  test('música: aventura en las etapas 1 a 4, tensión en la 5 y la 6', () {
    expect(chapter2.stages.map((s) => s.music), [
      ...List.filled(4, MusicTrack.aventura),
      MusicTrack.tension,
      MusicTrack.tension,
    ]);
  });

  test('la Isla Verde es una parada a mitad del tramo de la etapa 4', () {
    final stage = chapter2.stages[3];
    final stop = stage.stops.single;
    expect(stop.id, 'isla_verde');
    expect(stop.at, inExclusiveRange(0, stage.travelSteps));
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

  test('los peces se entregan al delfín: no sirven para el canje', () {
    var p = engine.start();
    // Con todo a favor, 20 peces en 2.000 pasos.
    p = engine.advance(p, 2000, FixedRandom(0)).progress;
    expect(p.stageIndex, 1);
    expect(p.count('pez'), 0);
    expect(p.foundCount('pez'), 20); // En la bolsa siguen.
    expect(p.count('regalo_capelobos'), 0);
  });

  test('balance: 300 partidas promedian unos 100.000 pasos, '
      '8 de cada 10 entre 90.000 y 110.000', () {
    final random = Random(2026);
    final totals = <int>[];
    for (var game = 0; game < 300; game++) {
      var p = engine.start();
      var steps = 0;
      while (!engine.isFinished(p)) {
        p = engine.enter(engine.advance(p, 50, random).progress);
        steps += 50;
      }
      totals.add(steps);
    }
    final average = totals.reduce((a, b) => a + b) / totals.length;
    expect(average, inInclusiveRange(95000, 105000));
    final inside = totals.where((s) => s >= 90000 && s <= 110000).length;
    expect(inside / totals.length, greaterThanOrEqualTo(0.75));
  });

  test('la tienda del mar vende lo que pide cada etapa', () {
    const shop = Shop(engine, shopPrices);
    for (final (i, stage) in chapter2.stages.indexed) {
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
}
