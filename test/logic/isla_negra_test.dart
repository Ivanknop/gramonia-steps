// Mecánicas del capítulo 3: escarabajos, dibujos que salen una vez, fijos
// con condición y pistas. Con un capítulo chico armado para probar.
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/shop.dart';
import 'package:test/test.dart';

import '../fakes/fake_random.dart';

const _o = TextoObjeto(nombre: 'x', conArticulo: 'x', mensaje: 'x');
const _e = TextoEtapa(nombre: 'e', lugar: 'l', tarjeta: 't', alTerminar: 'a');

Stage _stage(
  String id,
  List<Requirement> requirements,
  List<Spawn> spawns, {
  int travel = 0,
}) => Stage(
  id: id,
  texto: _e,
  travelSteps: travel,
  requirements: requirements,
  spawns: spawns,
  reward: Reward(id: 'r_$id', name: id),
  background: '',
  introCharacter: 'nena',
  completeCharacter: 'nena',
);

const _comunes = RandomSpawn(items: ['ramita', 'hoja'], every: 100, oneIn: 2);

final chapter = Chapter(
  id: 'prueba',
  texto: const TextoCapitulo(
    numero: '3',
    titulo: 'Prueba',
    cierre: [],
    terminado: 'fin',
    moneda: TextoMoneda(singular: 'c', plural: 'cs'),
  ),
  walkingBackground: '',
  mapAspectRatio: 1,
  islandBackground: '',
  walkingCharacter: 'nena',
  currencyImage: '',
  characters: const [Character(id: 'nena', name: 'Nena')],
  barter: const Barter(
    texto: TextoTrueque(
      nombre: 'Escarabajo',
      aparece: 'aparece',
      oferta: '{objeto} por {precio}',
      aceptar: 'Cambiar',
      gracias: 'gracias',
      seVa: 'se va',
    ),
    character: 'nena',
    fromStage: 1,
    every: 100,
    oneIn: 30,
    costs: [
      BarterCost(
        oneInFrom: 40,
        cost: [Requirement('ramita', 3), Requirement('hoja', 2)],
      ),
      BarterCost(
        oneInFrom: 0,
        cost: [Requirement('ramita', 1), Requirement('hoja', 1)],
      ),
    ],
  ),
  revealStage: 2,
  clues: const [
    Clue(id: 'c_dibujo', item: 'dibujo', before: 'antes', after: 'después'),
    Clue(id: 'c_dos', stage: 'dos', after: 'la verdad'),
  ],
  items: [
    for (final id in [
      'ramita',
      'hoja',
      'a',
      'b',
      'x',
      'f1',
      'f2',
      'f3',
      'dibujo',
      'p',
    ])
      ItemType(id: id, texto: _o),
  ],
  stages: [
    _stage(
      'uno',
      const [Requirement('a', 2)],
      const [
        RandomSpawn(items: ['a'], every: 100, oneIn: 10),
        OnceSpawn(item: 'dibujo', at: 500),
        _comunes,
      ],
    ),
    _stage(
      'dos',
      const [
        Requirement('b'),
        Requirement('x', 2),
        Requirement('f1'),
        Requirement('f2'),
        Requirement('f3'),
      ],
      const [
        RandomSpawn(items: ['b'], every: 100, oneIn: 50),
        RandomSpawn(items: ['x'], every: 100, oneIn: 10),
        FixedSpawn(
          items: ['f1', 'f2', 'f3'],
          every: 1000,
          conditions: {
            'f2': Condition(needs: [Requirement('b')], waiting: 'espera b'),
          },
        ),
        _comunes,
      ],
      travel: 1000,
    ),
    _stage(
      'tres',
      const [Requirement('p', 2)],
      const [
        FixedSpawn(
          items: ['p'],
          every: 300,
          conditions: {
            'p': Condition(uses: [Requirement('x')], waiting: 'sin x'),
          },
        ),
        _comunes,
      ],
    ),
  ],
);

final engine = ChapterEngine(chapter);

ChapterProgress at(
  int stage, {
  int steps = 0,
  Map<String, int> inv = const {},
  BarterOffer? barter,
}) => ChapterProgress(
  stageIndex: stage,
  stepsInStage: steps,
  inventory: inv,
  sinceLast: const {},
  found: inv,
  barter: barter,
);

/// Sale el escarabajo (1 en 30) y ofrece el primero que falta. De lo
/// demás, solo salen las ramitas y hojas (1 en 2).
final onlyBeetle = ByMaxRandom({30: 0, 2: 0});

const offerB = BarterOffer(
  item: 'b',
  cost: {'ramita': 3, 'hoja': 2},
  date: '2026-12-09',
);

void main() {
  group('escarabajos', () {
    test('no aparece antes de su etapa ni durante el tramo', () {
      final first = engine.advance(at(0), 400, onlyBeetle, today: 'd');
      expect(first.progress.barter, isNull);
      final traveling = engine.advance(at(1), 900, onlyBeetle, today: 'd');
      expect(traveling.progress.barter, isNull);
    });

    test('ofrece algo que falta y sale al azar, y pide según la rareza', () {
      // Falta b (1 en 50) y x (1 en 10): con 0, el primero.
      final r = engine.advance(at(1, steps: 1000), 100, onlyBeetle, today: 'd');
      expect(r.progress.barter, offerB.withDate('d'));
      expect(r.events.whereType<BarterAppeared>().single.offer.item, 'b');
      // Si solo falta x (más común), pide menos.
      final common = engine.advance(
        at(1, steps: 1000, inv: {'b': 1}),
        100,
        onlyBeetle,
        today: 'd',
      );
      expect(common.progress.barter!.item, 'x');
      expect(common.progress.barter!.cost, {'ramita': 1, 'hoja': 1});
    });

    test('nunca ofrece un fijo, y si no falta nada al azar no aparece', () {
      final r = engine.advance(
        at(1, steps: 1000, inv: {'b': 1, 'x': 2}),
        900,
        onlyBeetle,
        today: 'd',
      );
      expect(r.progress.barter, isNull);
    });

    test('hay uno solo a la vez', () {
      final r = engine.advance(
        at(1, steps: 1000, barter: offerB),
        2000,
        onlyBeetle,
        today: '2026-12-09',
      );
      expect(r.events.whereType<BarterAppeared>(), isEmpty);
      expect(r.progress.barter, offerB);
    });

    test('tiene garantía: sale seguro a los 3 × 30 × 100 pasos', () {
      final r = engine.advance(
        at(1, steps: 1000),
        9000,
        ByMaxRandom({}),
        today: 'd',
      );
      expect(r.events.whereType<BarterAppeared>(), hasLength(1));
    });

    test('aceptar paga, da el objeto (contado en la bolsa) y avisa', () {
      final p = at(
        1,
        steps: 1000,
        inv: {'ramita': 5, 'hoja': 2, 'x': 1},
        barter: offerB,
      );
      expect(engine.canAcceptBarter(p), isTrue);
      final r = engine.acceptBarter(p, ByMaxRandom({}));
      expect(r.progress.count('b'), 1);
      expect(r.progress.foundCount('b'), 1);
      expect(r.progress.count('ramita'), 2);
      expect(r.progress.count('hoja'), 0);
      expect(r.progress.barter, isNull);
      expect(r.events.whereType<BarterMade>().single.item.id, 'b');
    });

    test('sin lo que pide no se puede aceptar', () {
      final p = at(1, steps: 1000, inv: {'ramita': 5}, barter: offerB);
      expect(engine.canAcceptBarter(p), isFalse);
      expect(engine.acceptBarter(p, ByMaxRandom({})).progress, p);
    });

    test('aceptar puede terminar la etapa', () {
      final p = at(
        1,
        steps: 4000,
        inv: {'ramita': 3, 'hoja': 2, 'x': 2, 'f1': 1, 'f2': 1, 'f3': 1},
        barter: offerB,
      );
      final r = engine.acceptBarter(p, ByMaxRandom({}));
      expect(r.progress.stageIndex, 2);
      expect(r.events.whereType<StageCompleted>(), hasLength(1));
    });

    test('a medianoche borra su dibujo y se va', () {
      final p = at(1, steps: 1000, barter: offerB);
      expect(engine.expireBarter(p, '2026-12-09').progress, p);
      final next = engine.expireBarter(p, '2026-12-10');
      expect(next.progress.barter, isNull);
      expect(next.events.single, isA<BarterLeft>());
    });

    test('si el objeto sale caminando, se va en ese momento', () {
      final p = at(1, steps: 1000, barter: offerB);
      final r = engine.advance(p, 100, ByMaxRandom({50: 0}), today: 'd');
      expect(r.progress.count('b'), 1);
      expect(r.progress.barter, isNull);
      expect(r.events.whereType<BarterLeft>(), hasLength(1));
    });

    test('si la etapa termina, se va antes de pasar a la otra', () {
      // El trueque quedó viejo: ya no falta b y la etapa está completa.
      final p = at(
        1,
        steps: 4000,
        inv: {'b': 1, 'x': 2, 'f1': 1, 'f2': 1, 'f3': 1},
        barter: offerB,
      );
      final r = engine.advance(p, 0, ByMaxRandom({}), today: 'd');
      expect(r.progress.stageIndex, 2);
      expect(r.progress.barter, isNull);
      final kinds = r.events.map((e) => e.runtimeType).toList();
      expect(
        kinds.indexOf(BarterLeft),
        lessThan(kinds.indexOf(StageCompleted)),
      );
    });

    test('se guarda en la partida y se lee igual; sin él, null', () {
      final p = at(1, steps: 1000, inv: {'ramita': 2}, barter: offerB);
      expect(ChapterProgress.fromJson(p.toJson()), p);
      final old = at(1, steps: 1000).toJson()..remove('barter');
      expect(ChapterProgress.fromJson(old).barter, isNull);
      final broken = {...p.toJson(), 'barter': 'roto'};
      expect(ChapterProgress.fromJson(broken).barter, isNull);
    });
  });

  group('dibujos que salen una sola vez', () {
    test('sale a sus pasos, una sola vez', () {
      final r = engine.advance(at(0), 600, ByMaxRandom({}));
      expect(r.progress.foundCount('dibujo'), 1);
      final more = engine.advance(r.progress, 2000, ByMaxRandom({}));
      expect(more.progress.foundCount('dibujo'), 1);
    });

    test('si la etapa termina antes, sale al terminarla', () {
      // Con suerte total, a sale en 200 pasos: antes del dibujo (500).
      final r = engine.advance(at(0), 200, FixedRandom(0));
      expect(r.progress.stageIndex, 1);
      expect(r.progress.foundCount('dibujo'), 1);
      final kinds = r.events.map((e) => e.runtimeType).toList();
      expect(
        kinds.lastIndexOf(ItemFound),
        lessThan(kinds.indexOf(StageCompleted)),
      );
    });
  });

  group('fijos con condición', () {
    test(
      'espera lo que le falta, con su texto, y el siguiente no se adelanta',
      () {
        // A los 2.000 pasos: f1 salió; f2 espera b.
        final r = engine.advance(at(1, steps: 1000), 2000, ByMaxRandom({}));
        expect(r.progress.count('f1'), 1);
        expect(r.progress.count('f2'), 0);
        final (item, condition) = engine.waiting(r.progress)!;
        expect(item.id, 'f2');
        expect(condition.waiting, 'espera b');
        // A los 3.000, tampoco sale f3: espera su turno.
        final later = engine.advance(r.progress, 1000, ByMaxRandom({}));
        expect(later.progress.count('f3'), 0);
      },
    );

    test('al conseguir lo que falta salen los que esperaban, en orden', () {
      final p = engine
          .advance(at(1, steps: 1000), 3000, ByMaxRandom({}))
          .progress;
      // Sale b caminando: enseguida f2 y f3.
      final r = engine.advance(p, 100, ByMaxRandom({50: 0}));
      final found = [
        for (final e in r.events.whereType<ItemFound>()) e.item.id,
      ];
      expect(found, containsAllInOrder(['b', 'f2', 'f3']));
      expect(engine.waiting(r.progress), isNull);
    });

    test('también al recibirlo del escarabajo', () {
      final p = engine
          .advance(at(1, steps: 1000), 2000, ByMaxRandom({}))
          .progress;
      final withOffer = at(
        1,
        steps: p.stepsInStage,
        inv: {...p.inventory, 'ramita': 3, 'hoja': 2},
        barter: offerB,
      );
      final r = engine.acceptBarter(withOffer, ByMaxRandom({}));
      expect(r.progress.count('f2'), 1);
    });

    test('lo que usa se gasta; sin eso, espera', () {
      final r = engine.advance(at(2, inv: {'x': 1}), 600, ByMaxRandom({}));
      expect(r.progress.count('p'), 1);
      expect(r.progress.count('x'), 0);
      expect(engine.waiting(r.progress)!.$2.waiting, 'sin x');
    });

    test('lo que se usa en otra etapa se guarda para después', () {
      expect(chapter.savedForLater('x', 1), isTrue);
      expect(chapter.savedForLater('x', 2), isFalse);
      expect(chapter.savedForLater('b', 1), isFalse);
      expect(chapter.usesOf('x').whereType<UsedIn>().single.stage.id, 'tres');
    });
  });

  group('pistas', () {
    test(
      'la nueva pista avisa una sola vez: al conseguir lo que la destraba',
      () {
        final r = engine.advance(at(0), 600, ByMaxRandom({}));
        final clue = r.events.whereType<ClueUnlocked>().single;
        expect(clue.clue.id, 'c_dibujo');
        expect(clue.text, 'antes');
        // Otra lectura de pasos, o abrir de nuevo con la misma partida: nada.
        final again = engine.advance(r.progress, 100, ByMaxRandom({}));
        expect(again.events.whereType<ClueUnlocked>(), isEmpty);
        final reopened = engine.advance(r.progress, 0, ByMaxRandom({}));
        expect(reopened.events.whereType<ClueUnlocked>(), isEmpty);
      },
    );

    test('al terminar una etapa se destraba la suya', () {
      final p = at(
        1,
        steps: 4000,
        inv: {'b': 1, 'x': 2, 'f1': 1, 'f2': 1, 'f3': 1, 'dibujo': 1},
      );
      final r = engine.advance(p, 0, ByMaxRandom({}));
      expect(r.events.whereType<ClueUnlocked>().map((e) => e.clue.id), [
        'c_dos',
      ]);
      expect(engine.unlockedClues(r.progress).map((c) => c.id), [
        'c_dibujo',
        'c_dos',
      ]);
    });

    test(
      'antes de entrar a la etapa de la revelación, lo que supone Sofía',
      () {
        final clue = chapter.clues.first;
        final before = at(2, inv: {'dibujo': 1});
        expect(engine.clueText(before.copyWith(entered: false), clue), 'antes');
        expect(
          engine.clueText(before.copyWith(entered: true), clue),
          'después',
        );
        expect(engine.clueText(at(1, inv: {'dibujo': 1}), clue), 'antes');
        // Sin "antes", no dice nada hasta la revelación.
        expect(engine.clueText(at(1), chapter.clues.last), isNull);
      },
    );
  });

  test('sin Lobo, la tienda de la etapa no vende nada', () {
    const shop = Shop(
      ChapterEngine(
        Chapter(
          id: 'x',
          texto: TextoCapitulo(
            numero: '',
            titulo: '',
            cierre: [],
            terminado: '',
            moneda: TextoMoneda(singular: '', plural: ''),
          ),
          items: [ItemType(id: 'a', texto: _o)],
          stages: [],
          walkingBackground: '',
          mapAspectRatio: 1,
          islandBackground: '',
          characters: [],
          walkingCharacter: '',
          currencyImage: '',
        ),
      ),
      ShopPrices([PriceTier(moreThan: 0, price: 1)]),
    );
    expect(chapter.hasShop, isFalse);
    expect(shop.closedReason(at(0)), ShopClosed.noShop);
    expect(
      Shop(engine, const ShopPrices([])).offers(at(0, steps: 100)),
      isEmpty,
    );
  });
}

extension on BarterOffer {
  BarterOffer withDate(String date) =>
      BarterOffer(item: item, cost: cost, date: date);
}
