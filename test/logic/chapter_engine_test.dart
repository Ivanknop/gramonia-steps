import 'dart:math';

import 'package:rpg/data/chapter1.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:test/test.dart';

import '../fakes/fake_random.dart';

ItemType _item(String id) => ItemType(
  id: id,
  texto: TextoObjeto(nombre: id, conArticulo: id, mensaje: 'msg $id'),
);

const _texto = TextoEtapa(
  nombre: 'Etapa',
  lugar: 'lugar',
  camino: 't',
  tarjeta: 'i',
  alTerminar: 'c',
);

/// Capítulo chico para probar cada mecánica por separado.
const testTexto = TextoCapitulo(
  numero: 'Capítulo de prueba',
  titulo: 'Prueba',
  cierre: [],
  terminado: 'Fin',
  tienda: 'Tienda',
  tiendaCerrada: 'Cerrado',
  tiendaDichos: ['Hola'],
  tiendaEstetica: ['{objeto}.'],
  moneda: TextoMoneda(singular: 'moneda', plural: 'monedas'),
);

final testChapter = Chapter(
  id: 'prueba',
  texto: testTexto,
  mapAspectRatio: 1,
  shopkeeper: 'nena',
  shopBackground: 'test',
  currencyImage: 'test',
  walkingBackground: 'test',
  islandBackground: 'test',
  walkingCharacter: 'nena',
  characters: const [Character(id: 'nena', name: 'Nena')],
  items: [
    for (final id in [
      'flor',
      'fuego',
      'agua',
      'pieza1',
      'pieza2',
      'gema',
      'oro1',
      'oro2',
    ])
      _item(id),
  ],
  stages: const [
    // 0: al azar, 3 flores, cada 10 pasos, 1 en 5 (garantía a los 150).
    Stage(
      id: 'azar',
      texto: _texto,
      requirements: [Requirement('flor', 3)],
      spawns: [
        RandomSpawn(items: ['flor'], every: 10, oneIn: 5),
      ],
      reward: Reward(id: 'r', name: 'r'),
      background: 'test',
      introCharacter: 'nena',
      completeCharacter: 'nena',
    ),
    // 1: fijos en orden, cada 100.
    Stage(
      id: 'fijo',
      texto: _texto,
      requirements: [Requirement('pieza1'), Requirement('pieza2')],
      spawns: [
        FixedSpawn(items: ['pieza1', 'pieza2'], every: 100),
      ],
      reward: Reward(id: 'r', name: 'r'),
      background: 'test',
      introCharacter: 'nena',
      completeCharacter: 'nena',
    ),
    // 2: llegar 50, fuego muy raro, agua común; 3 aguas → 1 fuego.
    Stage(
      id: 'canje',
      texto: _texto,
      travelSteps: 50,
      requirements: [Requirement('fuego', 2)],
      spawns: [
        RandomSpawn(items: ['fuego'], every: 10, oneIn: 1000),
        FixedSpawn(items: ['agua'], every: 10),
      ],
      exchanges: [
        Exchange(inputs: ['agua'], count: 3, outputs: ['fuego'], message: 'm'),
      ],
      reward: Reward(id: 'r', name: 'r'),
      background: 'test',
      introCharacter: 'nena',
      completeCharacter: 'nena',
    ),
    // 3: canje que da el primero que falte de varios.
    Stage(
      id: 'compra',
      texto: _texto,
      requirements: [Requirement('oro1'), Requirement('oro2')],
      spawns: [
        FixedSpawn(items: ['gema'], every: 10),
      ],
      exchanges: [
        Exchange(
          inputs: ['gema'],
          count: 2,
          outputs: ['oro1', 'oro2'],
          message: '{objeto}',
        ),
      ],
      reward: Reward(id: 'r', name: 'r'),
      background: 'test',
      introCharacter: 'nena',
      completeCharacter: 'nena',
    ),
  ],
);

List<String> describe(List<ChapterEvent> events) => [
  for (final e in events)
    switch (e) {
      ItemFound(:final item) => 'objeto:${item.id}',
      ExchangeMade(:final item) => 'canje:${item.id}',
      StopReached(:final stop) => 'parada:${stop.id}',
      Arrived(:final stage) => 'llegó:${stage.id}',
      StageCompleted(:final stage) => 'etapa:${stage.id}',
      ChapterCompleted() => 'fin',
    },
];

ChapterProgress at(
  int stage, {
  int steps = 0,
  Map<String, int> inv = const {},
}) => ChapterProgress(
  stageIndex: stage,
  stepsInStage: steps,
  inventory: inv,
  sinceLast: const {},
);

void main() {
  final engine = ChapterEngine(testChapter);
  const start = ChapterProgress.initial();

  group('aparición al azar', () {
    test('se tira una vez cada K pasos', () {
      final random = FixedRandom(1); // nunca sale
      engine.advance(start, 49, random);
      expect(random.rolls, 4);
      engine.advance(start, 50, random);
      expect(random.rolls, 4 + 5);
    });

    test('si sale 1, aparece el objeto', () {
      final r = engine.advance(start, 10, FixedRandom(0));
      expect(describe(r.events), ['objeto:flor']);
      expect(r.progress.count('flor'), 1);
    });

    test('si no sale, no aparece y se cuenta para la garantía', () {
      final r = engine.advance(start, 30, FixedRandom(1));
      expect(r.events, isEmpty);
      expect(r.progress.sinceLast['flor'], 30);
    });

    test('garantía: a los 3×N×K pasos sin salir, sale seguro', () {
      // N=5, K=10: garantía a los 150 pasos.
      var r = engine.advance(start, 140, FixedRandom(1));
      expect(r.events, isEmpty);
      r = engine.advance(r.progress, 10, FixedRandom(1));
      expect(describe(r.events), ['objeto:flor']);
      expect(r.progress.sinceLast['flor'], 0);
    });

    test('la garantía vuelve a empezar después de cada aparición', () {
      final r = engine.advance(start, 300, FixedRandom(1));
      expect(r.progress.count('flor'), 2); // a los 150 y a los 300
    });

    test('con la misma semilla, el mismo resultado', () {
      final a = engine.advance(start, 500, Random(42));
      final b = engine.advance(start, 500, Random(42));
      expect(a.progress, b.progress);
      expect(describe(a.events), describe(b.events));
    });

    test('de a un paso da lo mismo que de golpe (con advanceAll)', () {
      final once = engine.advanceAll(start, 2000, Random(7));
      final random = Random(7);
      var p = start;
      final events = <ChapterEvent>[];
      for (var i = 0; i < 2000; i++) {
        final r = engine.advance(p, 1, random);
        p = r.progress;
        events.addAll(r.events);
      }
      expect(p, once.progress);
      expect(describe(events), describe(once.events));
    });
  });

  group('objetos fijos', () {
    test('salen cada M pasos, en orden', () {
      var r = engine.advance(at(1), 99, FixedRandom(0));
      expect(r.events, isEmpty);
      expect(
        engine.stepsToNextFixed(
          r.progress,
          testChapter.stages[1].spawns.single as FixedSpawn,
        ),
        1,
      );
      r = engine.advance(r.progress, 1, FixedRandom(0));
      expect(describe(r.events), ['objeto:pieza1']);
      r = engine.advance(r.progress, 100, FixedRandom(0));
      expect(describe(r.events), ['objeto:pieza2', 'etapa:fijo']);
    });
  });

  group('llegar', () {
    test('durante el viaje no aparece nada', () {
      final r = engine.advance(at(2), 49, FixedRandom(0));
      expect(r.events, isEmpty);
      expect(engine.isTraveling(r.progress), isTrue);
    });

    test('al llegar hay aviso y lo que sobra cuenta para juntar', () {
      final r = engine.advance(at(2), 70, FixedRandom(1));
      expect(describe(r.events), ['llegó:canje', 'objeto:agua', 'objeto:agua']);
      expect(engine.isTraveling(r.progress), isFalse);
    });
  });

  group('canje', () {
    test('al juntar X comunes se cambian solos por el objeto', () {
      final r = engine.advance(at(2, steps: 50), 30, FixedRandom(1));
      expect(describe(r.events), [
        'objeto:agua',
        'objeto:agua',
        'objeto:agua',
        'canje:fuego',
      ]);
      expect(r.progress.count('agua'), 0);
      expect(r.progress.count('fuego'), 1);
    });

    test('no canjea si el objeto ya no hace falta', () {
      // Ya hay 1 fuego; con otro de canje se completa la etapa.
      final r = engine.advance(
        at(2, steps: 50, inv: {'fuego': 1}),
        30,
        FixedRandom(1),
      );
      expect(describe(r.events).last, 'etapa:canje');
      expect(r.progress.stageIndex, 3);
      // Las aguas sobrantes no siguen canjeándose en la etapa siguiente.
      expect(r.progress.count('fuego'), 2);
    });

    test('con varios objetos, da el primero que falte', () {
      final r = engine.advance(at(3, inv: {'oro1': 1}), 20, FixedRandom(0));
      expect(describe(r.events), [
        'objeto:gema',
        'objeto:gema',
        'canje:oro2',
        'etapa:compra',
        'fin',
      ]);
    });

    test('un objeto de la etapa que ya no hace falta deja de aparecer', () {
      final r = engine.advance(at(2, steps: 50), 10000, FixedRandom(0));
      // El fuego sale en las 2 primeras tiradas; después termina la etapa.
      expect(r.progress.count('fuego'), 2);
      expect(r.progress.stageIndex, greaterThan(2));
    });
  });

  group('avance general', () {
    test('al completar una etapa, los pasos que sobran no pasan', () {
      final r = engine.advance(start, 30 + 200 + 5, FixedRandom(0));
      expect(describe(r.events), [
        'objeto:flor',
        'objeto:flor',
        'objeto:flor',
        'etapa:azar',
      ]);
      expect(r.progress.stageIndex, 1);
      expect(r.progress.stepsInStage, 0);
      expect(r.unused, 200 + 5);
    });

    test('advanceAll: un salto grande completa varias etapas', () {
      final r = engine.advanceAll(start, 30 + 200 + 5, FixedRandom(0));
      expect(describe(r.events), [
        'objeto:flor',
        'objeto:flor',
        'objeto:flor',
        'etapa:azar',
        'objeto:pieza1',
        'objeto:pieza2',
        'etapa:fijo',
      ]);
      expect(r.progress.stageIndex, 2);
      expect(r.progress.stepsInStage, 5);
    });

    test('al pasar de etapa se reinicia la cuenta de la garantía', () {
      final r = engine.advance(start, 100, FixedRandom(0));
      expect(r.progress.stageIndex, 1);
      expect(r.progress.sinceLast, isEmpty);
    });

    test('fin del capítulo y pasos después del fin', () {
      final done = engine.advanceAll(start, 100000, Random(1));
      expect(engine.isFinished(done.progress), isTrue);
      expect(describe(done.events).last, 'fin');
      final after = engine.advance(done.progress, 5000, Random(1));
      expect(after.events, isEmpty);
      expect(after.unused, 5000);
      expect(after.progress, done.progress);
    });

    test('0 o pasos negativos no cambian nada', () {
      final p = engine.advance(start, 25, FixedRandom(1)).progress;
      expect(engine.advance(p, 0, FixedRandom(0)).progress, p);
      expect(engine.advance(p, -5, FixedRandom(0)).progress, p);
    });

    test('estado de cada etapa: hecha, actual y bloqueada', () {
      final p = at(1);
      expect(engine.statusOf(0, p), StageStatus.done);
      expect(engine.statusOf(1, p), StageStatus.current);
      expect(engine.statusOf(2, p), StageStatus.locked);
    });
  });

  group('capítulo 1 real', () {
    const real = ChapterEngine(chapter1);

    test('con suerte total (todo sale) termina y da cada recompensa', () {
      final r = real.advanceAll(start, 1000000, FixedRandom(0));
      expect(real.isFinished(r.progress), isTrue);
      expect(
        r.events.whereType<StageCompleted>().map((e) => e.stage.id),
        chapter1.stages.map((s) => s.id),
      );
    });

    test('con mala suerte total, la garantía y los canjes lo terminan', () {
      final r = real.advanceAll(start, 1000000, FixedRandom(999999));
      expect(real.isFinished(r.progress), isTrue);
    });

    test('balance: 300 partidas promedian entre 90.000 y 120.000 pasos', () {
      final random = Random(2026);
      var total = 0;
      for (var game = 0; game < 300; game++) {
        var p = start;
        var steps = 0;
        while (!real.isFinished(p)) {
          p = real.advance(p, 500, random).progress;
          steps += 500;
        }
        total += steps;
      }
      final average = total / 300;
      expect(average, inInclusiveRange(90000, 120000));
    });
  });

  group('bolsa', () {
    test('cada objeto suma a lo conseguido y a lo nuevo sin ver', () {
      final p = engine.advance(start, 30, FixedRandom(0)).progress;
      expect(p.foundCount('flor'), 3);
      expect(p.unseen, 3);
    });

    test('los canjes descuentan del inventario pero no de lo conseguido', () {
      const p = ChapterProgress(
        stageIndex: 2,
        stepsInStage: 50,
        inventory: {},
        sinceLast: {},
      );
      final after = engine.advance(p, 30, FixedRandom(1)).progress;
      expect(after.count('agua'), 0);
      expect(after.foundCount('agua'), 3);
      expect(after.foundCount('fuego'), 1); // El del canje también cuenta.
      expect(after.unseen, 4);
    });

    test('los objetos sin aviso no suman a lo nuevo sin ver', () {
      final quiet = Chapter(
        id: 'gemas',
        texto: testTexto,
        mapAspectRatio: 1,
        shopkeeper: 'nena',
        shopBackground: 'test',
        currencyImage: 'test',
        walkingBackground: 'test',
        islandBackground: 'test',
        walkingCharacter: 'nena',
        characters: const [Character(id: 'nena', name: 'Nena')],
        items: const [
          ItemType(
            id: 'gema',
            texto: TextoObjeto(
              nombre: 'Gema',
              conArticulo: 'una gema',
              mensaje: 'm',
            ),
            notify: false,
          ),
          ItemType(
            id: 'oro',
            texto: TextoObjeto(nombre: 'Oro', conArticulo: 'oro', mensaje: 'm'),
          ),
        ],
        stages: const [
          Stage(
            id: 's',
            texto: _texto,
            requirements: [Requirement('oro')],
            spawns: [
              FixedSpawn(items: ['gema'], every: 10),
            ],
            exchanges: [
              Exchange(
                inputs: ['gema'],
                count: 5,
                outputs: ['oro'],
                message: 'm',
              ),
            ],
            reward: Reward(id: 'r', name: 'r'),
            background: 'test',
            introCharacter: 'nena',
            completeCharacter: 'nena',
          ),
        ],
      );
      final p = ChapterEngine(quiet)
          .advance(start, 50, FixedRandom(0))
          .progress;
      expect(p.foundCount('gema'), 5);
      expect(p.unseen, 1); // Solo el oro del canje.
    });

    test('al abrir la bolsa, no queda nada nuevo', () {
      final p = engine.advance(start, 30, FixedRandom(0)).progress;
      final seen = engine.markSeen(p);
      expect(seen.unseen, 0);
      expect(seen.found, p.found);
    });

    test('las recompensas son las de las etapas terminadas', () {
      expect(engine.rewardsEarned(start), isEmpty);
      final p = engine.advanceAll(start, 1000000, FixedRandom(0)).progress;
      expect(
        engine.rewardsEarned(p),
        testChapter.stages.map((s) => s.reward).toList(),
      );
    });
  });

  group('la cruz del mapa (por dónde va Sofía)', () {
    const real = ChapterEngine(chapter1);
    ChapterProgress at(String stageId, int steps) => ChapterProgress(
      stageIndex: chapter1.stages.indexWhere((s) => s.id == stageId),
      stepsInStage: steps,
      inventory: const {},
      sinceLast: const {},
    );
    MapPoint point(String stageId) =>
        chapter1.stages.firstWhere((s) => s.id == stageId).mapPoint!;

    test('todas las etapas tienen su lugar en el mapa', () {
      for (final stage in chapter1.stages) {
        final p = stage.mapPoint;
        expect(p, isNotNull, reason: stage.id);
        expect(p!.x, inInclusiveRange(0, 1), reason: stage.id);
        expect(p.y, inInclusiveRange(0, 1), reason: stage.id);
      }
    });

    test('al empezar el tramo, en el lugar de la etapa anterior', () {
      expect(real.mapPosition(at('nido_rocanron', 0)), point('casa_abuelita'));
    });

    test('a mitad del tramo, a mitad de camino', () {
      final from = point('laberinto_hormigas'), to = point('puerto');
      final half = real.mapPosition(at('puerto', 5000))!; // Tramo de 10.000.
      expect(half.x, closeTo((from.x + to.x) / 2, 1e-9));
      expect(half.y, closeTo((from.y + to.y) / 2, 1e-9));
    });

    test('al llegar y durante la etapa, en el lugar', () {
      expect(real.mapPosition(at('puerto', 10000)), point('puerto'));
      expect(real.mapPosition(at('puerto', 12345)), point('puerto'));
      expect(
        real.mapPosition(at('jardin_abuelita', 300)),
        point('jardin_abuelita'),
      );
    });

    test('después del final, en el último lugar', () {
      final done = ChapterProgress(
        stageIndex: chapter1.stages.length,
        stepsInStage: 0,
        inventory: const {},
        sinceLast: const {},
      );
      expect(real.mapPosition(done), point('barco'));
    });
  });

  group('paradas en el tramo', () {
    const stop = Stop(
      id: 'parada',
      at: 50,
      texto: TextoParada(lugar: 'Isla', texto: 'Pasamos.'),
    );
    final withStop = Chapter(
      id: 'paradas',
      texto: testTexto,
      mapAspectRatio: 1,
      shopkeeper: 'nena',
      shopBackground: 'test',
      currencyImage: 'test',
      walkingBackground: 'test',
      islandBackground: 'test',
      walkingCharacter: 'nena',
      characters: const [Character(id: 'nena', name: 'Nena')],
      items: const [
        ItemType(
          id: 'flor',
          texto: TextoObjeto(
            nombre: 'Flor',
            conArticulo: 'una flor',
            mensaje: 'm',
          ),
        ),
      ],
      stages: const [
        Stage(
          id: 'viaje',
          texto: _texto,
          travelSteps: 100,
          stops: [stop],
          requirements: [Requirement('flor')],
          spawns: [
            FixedSpawn(items: ['flor'], every: 10),
          ],
          reward: Reward(id: 'r', name: 'R'),
          background: 'test',
          introCharacter: 'nena',
          completeCharacter: 'nena',
        ),
      ],
    );
    final e = ChapterEngine(withStop);

    test('al pasar por la parada, un aviso; no frena los pasos', () {
      final r = e.advance(e.start(), 80, FixedRandom(0));
      expect(describe(r.events), ['parada:parada']);
      expect(r.progress.stepsInStage, 80);
      expect(e.pendingStops(r.progress).single.$2, stop);
    });

    test('antes de llegar a la parada, nada', () {
      final r = e.advance(e.start(), 49, FixedRandom(0));
      expect(r.events, isEmpty);
      expect(e.pendingStops(r.progress), isEmpty);
      expect(e.stopReached(r.progress, 'parada'), isFalse);
    });

    test('vista, no vuelve a estar pendiente', () {
      final p = e.advance(e.start(), 80, FixedRandom(0)).progress;
      final seen = e.markStopSeen(p, 'parada');
      expect(e.pendingStops(seen), isEmpty);
      expect(e.stopReached(seen, 'parada'), isTrue);
      expect(seen.stopsSeen, {'parada'});
      expect(ChapterProgress.fromJson(seen.toJson()), seen);
    });

    test('si la etapa terminó sin verla, sigue pendiente', () {
      final p = e.advanceAll(e.start(), 500, FixedRandom(0)).progress;
      expect(e.isFinished(p), isTrue);
      expect(e.pendingStops(p).single.$2, stop);
    });
  });
}
