import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:rpg/data/capitulos.dart';
import 'package:rpg/data/chapter1.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/game_save.dart';
import 'package:rpg/logic/step_state.dart';
import 'package:rpg/logic/story.dart';
import 'package:rpg/logic/wallet.dart';
import 'package:test/test.dart';

void main() {
  const engine = ChapterEngine(chapter1);
  const steps = StepState(
    lastReading: 82018,
    totalSteps: 64,
    todaySteps: 64,
    todayDate: '2026-11-22',
  );

  GameSave decode(String? source, {String? legacy}) => GameSave.decode(
    source,
    legacySource: legacy,
    campaign: capitulos,
    welcomeBonus: welcomeBonus,
    random: Random(1),
  );

  test('ida y vuelta en el formato actual', () {
    const game = GameSave(
      chapterId: 'cap1',
      steps: steps,
      chapter: ChapterProgress(
        stageIndex: 1,
        stepsInStage: 300,
        inventory: {'flor_lila': 15, 'semilla_agua': 4},
        sinceLast: {'semilla_fuego': 200},
      ),
    );
    expect(decode(game.encode()), game);
  });

  test('sin nada guardado arranca de cero', () {
    expect(decode(null), const GameSave.initial('cap1'));
  });

  test(
    'partida v1 (solo pasos): conserva los pasos y los aplica al capítulo',
    () {
      final game = decode(null, legacy: steps.encode());
      expect(game.steps, steps);
      expect(game.chapter.stageIndex, 0);
      expect(game.chapter.stepsInStage, 64);
    },
  );

  test(
    'partida v2 (objetos viejos): conserva los pasos y rehace el capítulo',
    () {
      const v2Steps = StepState(
        lastReading: 90000,
        totalSteps: 30000,
        todaySteps: 1000,
        todayDate: '2026-11-22',
      );
      final v2 =
          '{"version":2,"steps":${v2Steps.encode()},'
          '"chapter":{"stageIndex":7,"stepsInStage":0,'
          '"collected":["hoja_dorada","frutillas","pieza_hoja","bandera"]}}';
      final game = decode(v2);
      expect(game.steps, v2Steps);
      // Las reglas nuevas, con 30.000 pasos, no llegan al final del capítulo.
      expect(engine.isFinished(game.chapter), isFalse);
      expect(game.chapter.stageIndex, greaterThan(0));
      expect(game.chapter.has('hoja_dorada'), isFalse);
      expect(game.chapter.count('flor_lila'), 10);
    },
  );

  test('si el capítulo guardado está roto, se rehace con los pasos', () {
    final source =
        '{"version":4,"steps":${steps.encode()},"chapter":{"stageIndex":"x"}}';
    final game = decode(source);
    expect(game.steps, steps);
    expect(game.chapter.stepsInStage, 64);
  });

  test('todo roto arranca de cero sin romperse', () {
    expect(decode('{roto', legacy: 'roto'), const GameSave.initial('cap1'));
  });

  test('partida v3: el paseo por el jardín cuenta como hecho', () {
    final v3 =
        '{"version":3,"steps":${steps.encode()},'
        '"chapter":{"stageIndex":1,"stepsInStage":300,'
        '"inventory":{"flor_lila":15,"semilla_agua":4},'
        '"sinceLast":{"semilla_fuego":200}}}';
    final game = decode(v3);
    // Sigue en el nido del Rocanón, que ahora es la etapa 3, y el tramo
    // de caminata hasta el Árbol Mágico (de la versión 5) ya está hecho.
    expect(game.chapter.stageIndex, 2);
    final nido = engine.currentStage(game.chapter)!;
    expect(nido.id, 'nido_rocanron');
    expect(game.chapter.stepsInStage, nido.travelSteps + 300);
    expect(engine.isTraveling(game.chapter), isFalse);
    expect(game.chapter.count('semilla_agua'), 4);
    expect(game.chapter.sinceLast, {'semilla_fuego': 200});
    expect(game.chapter.foundCount('flor_lila'), 15);
  });

  group('partida v4: el tramo nuevo de la etapa cuenta como caminado', () {
    String v4(int stageIndex, int stepsInStage) =>
        '{"version":4,"steps":${steps.encode()},'
        '"chapter":{"stageIndex":$stageIndex,"stepsInStage":$stepsInStage,'
        '"inventory":{"pieza_hoja":1},"sinceLast":{}}}';

    for (final id in ['nido_rocanron', 'laberinto_hormigas']) {
      test(id, () {
        final index = chapter1.stages.indexWhere((s) => s.id == id);
        final game = decode(v4(index, 1200));
        final stage = chapter1.stages[index];
        expect(game.chapter.stageIndex, index);
        expect(game.chapter.stepsInStage, stage.travelSteps + 1200);
        expect(engine.isTraveling(game.chapter), isFalse);
        expect(game.chapter.count('pieza_hoja'), 1);
      });
    }

    test('las demás etapas no cambian', () {
      for (final index in [0, 1, 4, 5, 6, 7]) {
        expect(decode(v4(index, 1200)).chapter.stepsInStage, 1200);
      }
    });

    test('en el laberinto, el próximo objeto fijo sale donde salía', () {
      final game = decode(v4(3, 1200));
      final spawn = chapter1.stages[3].spawns.single as FixedSpawn;
      // Con 1.200 pasos caminados en el laberinto, faltan 800 para la pieza.
      expect(engine.stepsToNextFixed(game.chapter, spawn), 800);
    });
  });

  test('el nombre y la introducción vista se guardan', () {
    const game = GameSave(
      chapterId: 'cap1',
      steps: steps,
      chapter: ChapterProgress.initial(),
      playerName: 'Regi',
      introsSeen: {'cap1'},
    );
    expect(decode(game.encode()), game);
  });

  test('las partidas de antes no tienen nombre ni introducción vista', () {
    const old = GameSave(
      chapterId: 'cap1',
      steps: steps,
      chapter: ChapterProgress.initial(),
    );
    final json = old.encode().replaceFirst(RegExp(r',"player":\{[^}]*\}'), '');
    expect(json, isNot(contains('player')));
    final game = decode(json);
    expect(game.playerName, isNull);
    expect(game.introSeen, isFalse);
  });

  group('de la 1.1.0 (partida versión 5) a la 1.2.0 (versión 6)', () {
    // Una partida guardada por la app 1.1.0, tal cual la escribe: en el nido
    // del Rocanón, con canjes hechos, la bolsa sin ver y el nombre puesto.
    const v110 =
        '{"version":5,'
        '"steps":{"lastReading":182345,"totalSteps":21437,"todaySteps":3412,'
        '"todayDate":"2026-11-23","lastReadingAt":"2026-11-23T18:42:07.512"},'
        '"chapter":{"stageIndex":2,"stepsInStage":7250,'
        '"inventory":{"flor_amarilla":15,"flor_lila":15,"semilla_fuego":1,'
        '"semilla_agua":3,"semilla_hielo":4},'
        '"sinceLast":{"semilla_fuego":4200,"semilla_agua":100},'
        '"found":{"flor_amarilla":15,"flor_lila":15,"semilla_fuego":1,'
        '"semilla_agua":9,"semilla_hielo":8},'
        '"unseen":3,"entered":true},'
        '"player":{"name":"Regi","introSeen":true}}';

    test('queda todo igual: pasos, etapa, objetos, bolsa y nombre', () {
      final game = decode(v110);
      expect(
        game.steps,
        StepState(
          lastReading: 182345,
          totalSteps: 21437,
          todaySteps: 3412,
          todayDate: '2026-11-23',
          lastReadingAt: DateTime.parse('2026-11-23T18:42:07.512'),
        ),
      );
      expect(
        game.chapter,
        const ChapterProgress(
          stageIndex: 2,
          stepsInStage: 7250,
          inventory: {
            'flor_amarilla': 15,
            'flor_lila': 15,
            'semilla_fuego': 1,
            'semilla_agua': 3,
            'semilla_hielo': 4,
          },
          sinceLast: {'semilla_fuego': 4200, 'semilla_agua': 100},
          found: {
            'flor_amarilla': 15,
            'flor_lila': 15,
            'semilla_fuego': 1,
            'semilla_agua': 9,
            'semilla_hielo': 8,
          },
          unseen: 3,
        ),
      );
      expect(game.playerName, 'Regi');
      expect(game.introSeen, isTrue);
      expect(engine.currentStage(game.chapter)!.id, 'nido_rocanron');
    });

    test('recibe el bono de bienvenida: 20 monedas cada 500 pasos', () {
      final wallet = decode(v110).wallet;
      // 21.437 pasos → 42 veces 500 → 840 monedas.
      expect(wallet.coins, 840);
      expect(wallet.welcomeBonusPaid, isTrue);
      expect(wallet.notices, [const CoinNotice(CoinNoticeKind.welcome, 840)]);
      // El bono del día se cobra al abrir (no en la conversión).
      expect(wallet.dailyBonusDate, isNull);
    });

    test('el bono de bienvenida no se cobra dos veces', () {
      final first = decode(v110);
      // Se guarda en la versión nueva y se vuelve a abrir.
      final again = decode(first.encode());
      expect(again, first);
      expect(again.wallet.coins, 840);
      expect(again.wallet.welcomeBonusPaid, isTrue);
      // Ya gastó, vio el aviso y caminó más: sigue sin cobrarse de nuevo.
      final later = first.copyWith(
        steps: first.steps.copyWith(totalSteps: 60000),
        wallet: first.wallet.spend(300).dismiss(first.wallet.notices.single),
      );
      var reopened = decode(later.encode());
      for (var i = 0; i < 3; i++) {
        reopened = decode(reopened.encode());
      }
      expect(reopened.wallet.coins, 540);
      expect(reopened.wallet.notices, isEmpty);
    });

    test('lo convertido se guarda en la versión actual', () {
      expect(decode(v110).encode(), contains('"version":${GameSave.version}'));
    });

    test('las partidas de versiones más viejas también lo reciben', () {
      final game = decode(null, legacy: steps.encode()); // 64 pasos (v1)
      expect(game.wallet.welcomeBonusPaid, isTrue);
      expect(game.wallet.coins, 0);
    });

    test('las partidas nuevas no reciben el bono de bienvenida', () {
      final fresh = decode(null);
      expect(fresh.wallet, Wallet.initial);
      // Una partida nueva que ya caminó mucho, guardada y vuelta a abrir.
      final walked = const GameSave.initial('cap1').copyWith(
        steps: const StepState(
          lastReading: 1,
          totalSteps: 50000,
          todaySteps: 0,
          todayDate: '2026-11-24',
        ),
      );
      expect(decode(walked.encode()).wallet.coins, 0);
    });
  });

  test('las monedas y los bonos se guardan', () {
    const game = GameSave(
      chapterId: 'cap1',
      steps: steps,
      chapter: ChapterProgress.initial(),
      wallet: Wallet(
        coins: 777,
        dailyBonusDate: '2026-11-24',
        welcomeBonusPaid: true,
        notices: [CoinNotice(CoinNoticeKind.daily, 40)],
      ),
    );
    expect(decode(game.encode()), game);
  });

  test('el género se guarda; las partidas de antes no lo tienen', () {
    for (final genero in Genero.values) {
      final game = const GameSave.initial('cap1')
          .copyWith(playerName: 'Regi', genero: genero);
      expect(decode(game.encode()).genero, genero);
    }
    expect(decode(const GameSave.initial('cap1').encode()).genero, isNull);
  });

  group('versión 7: las monedas de oro pasan a la billetera', () {
    // Una partida guardada por la 1.2.0 (versión 6), tal cual la escribe: en
    // el barco, con 13 monedas de oro, un canje hecho y monedas en la
    // billetera.
    const v6 =
        '{"version":6,'
        '"steps":{"lastReading":402311,"totalSteps":104220,"todaySteps":5120,'
        '"todayDate":"2026-12-15","lastReadingAt":"2026-12-15T19:03:44.120"},'
        '"chapter":{"stageIndex":7,"stepsInStage":9350,'
        '"inventory":{"flor_amarilla":15,"flor_lila":15,"semilla_fuego":3,'
        '"semilla_agua":2,"semilla_hielo":5,"pieza_hoja":1,"pieza_gota":1,'
        '"pieza_piedra":1,"pieza_sol":1,"pieza_luna":1,"pieza_estrella":1,'
        '"pista":1,"gema":40,"piedra_fuego":1,"agua_cascada":1,"escama":1,'
        '"flor_nubes":1,"farol_luciernagas":1,"manta":1,"pan":1,'
        '"mermelada":1,"madera":1,"clavos":1,"moneda_oro":13},'
        '"sinceLast":{"cuerdas":4300,"bandera":4300,"ancla":4300,'
        '"moneda_oro":50},'
        '"found":{"flor_amarilla":15,"flor_lila":15,"semilla_fuego":3,'
        '"semilla_agua":14,"semilla_hielo":13,"pieza_hoja":1,"pieza_gota":1,'
        '"pieza_piedra":1,"pieza_sol":1,"pieza_luna":1,"pieza_estrella":1,'
        '"pista":1,"gema":340,"piedra_fuego":1,"agua_cascada":1,"escama":1,'
        '"flor_nubes":1,"farol_luciernagas":1,"manta":1,"pan":1,'
        '"mermelada":1,"madera":1,"clavos":1,"moneda_oro":33},'
        '"unseen":2,"entered":true},'
        '"player":{"name":"Regi","introSeen":true,"gender":"chica"},'
        '"wallet":{"coins":512,"dailyBonusDate":"2026-12-15",'
        '"welcomeBonusPaid":true,"notices":[]}}';

    test('v6: 13 monedas de oro → 13 monedas más; lo demás, igual', () {
      final game = decode(v6);
      expect(game.wallet.coins, 512 + 13);
      expect(game.chapter.count('moneda_oro'), 0);
      expect(game.chapter.inventory.containsKey('moneda_oro'), isFalse);
      // La bolsa ya no las muestra.
      expect(game.chapter.found.containsKey('moneda_oro'), isFalse);
      // Lo demás no cambia.
      expect(game.chapter.stageIndex, 7);
      expect(engine.currentStage(game.chapter)!.id, 'barco');
      expect(game.chapter.stepsInStage, 9350);
      expect(game.chapter.count('madera'), 1);
      expect(game.chapter.count('clavos'), 1);
      expect(game.chapter.count('gema'), 40);
      expect(game.chapter.foundCount('gema'), 340);
      expect(game.chapter.unseen, 2);
      expect(game.chapter.sinceLast['ancla'], 4300);
      expect(game.steps.totalSteps, 104220);
      expect(game.playerName, 'Regi');
      expect(game.genero, Genero.chica);
      expect(game.wallet.dailyBonusDate, '2026-12-15');
      expect(game.wallet.welcomeBonusPaid, isTrue);
      expect(game.wallet.notices, isEmpty); // Sin bono de bienvenida.
      expect(game.notificationsAsked, isFalse); // Se pregunta al abrir.
    });

    test('v6: guardada y vuelta a abrir, no se suman otra vez', () {
      final first = decode(v6);
      final again = decode(first.encode());
      expect(again, first);
      expect(again.wallet.coins, 525);
    });

    // Una partida de la 1.1.0 (versión 5) en el barco con monedas de oro.
    const v5 =
        '{"version":5,'
        '"steps":{"lastReading":90000,"totalSteps":100050,"todaySteps":4000,'
        '"todayDate":"2026-11-23","lastReadingAt":"2026-11-23T20:00:00.000"},'
        '"chapter":{"stageIndex":7,"stepsInStage":6000,'
        '"inventory":{"madera":1,"moneda_oro":7},"sinceLast":{},'
        '"found":{"madera":1,"moneda_oro":7},"unseen":0,"entered":true},'
        '"player":{"name":"Regi","introSeen":true}}';

    test('v5 (1.1.0): bono de bienvenida más las monedas de oro', () {
      final game = decode(v5);
      // 100.050 pasos → 200 × 20 = 4.000, más 7 monedas de oro.
      expect(game.wallet.coins, 4000 + 7);
      expect(game.wallet.notices, [
        const CoinNotice(CoinNoticeKind.welcome, 4000),
      ]);
      expect(game.chapter.count('moneda_oro'), 0);
      expect(game.chapter.found.containsKey('moneda_oro'), isFalse);
      expect(game.chapter.count('madera'), 1);
      expect(game.chapter.stepsInStage, 6000);
      expect(decode(game.encode()).wallet.coins, 4007);
    });

    test('sin monedas de oro, la partida queda igual', () {
      const game = GameSave(
        chapterId: 'cap1',
        steps: steps,
        chapter: ChapterProgress(
          stageIndex: 7,
          stepsInStage: 5000,
          inventory: {'madera': 1},
          sinceLast: {},
        ),
        wallet: Wallet(coins: 40),
      );
      expect(decode(game.encode()), game);
    });

    test('la pregunta de los avisos se guarda', () {
      final game = const GameSave.initial('cap1')
          .copyWith(notificationsAsked: true);
      expect(decode(game.encode()).notificationsAsked, isTrue);
    });
  });

  group('1.2.1: ahora son 10 flores lilas (antes, 15)', () {
    // Una partida guardada por la 1.2.0 (versión 7), tal cual la escribe: en
    // la caperuza lila, con 12 flores (más de las 10 que se piden ahora).
    const v7 =
        '{"version":7,'
        '"steps":{"lastReading":51200,"totalSteps":6400,"todaySteps":2100,'
        '"todayDate":"2026-11-27","lastReadingAt":"2026-11-27T18:20:05.512"},'
        '"chapter":{"stageIndex":1,"stepsInStage":4900,'
        '"inventory":{"flor_amarilla":15,"flor_lila":12},'
        '"sinceLast":{"flor_lila":50},'
        '"found":{"flor_amarilla":15,"flor_lila":12},'
        '"unseen":3,"entered":true},'
        '"player":{"name":"Regi","introSeen":true,"gender":"chica"},'
        '"wallet":{"coins":731,"dailyBonusDate":"2026-11-27",'
        '"welcomeBonusPaid":true,"notices":[]},'
        '"notificationsAsked":true}';

    test('se abre igual: pasos, etapa, flores, monedas y nombre', () {
      final game = decode(v7);
      expect(game.steps.totalSteps, 6400);
      expect(game.chapter.stageIndex, 1);
      expect(game.chapter.stepsInStage, 4900);
      expect(game.chapter.count('flor_lila'), 12);
      expect(game.chapter.found['flor_lila'], 12);
      expect(game.wallet.coins, 731);
      expect(game.playerName, 'Regi');
      // Se guarda en la misma versión: no hace falta migrar.
      expect(decode(game.encode()), game);
    });

    test('con el próximo paso se completa la etapa; las flores quedan', () {
      final game = decode(v7);
      final r = engine.advance(game.chapter, 1, Random(1));
      expect(
        r.events.whereType<StageCompleted>().single.stage.id,
        'casa_abuelita',
      );
      expect(engine.currentStage(r.progress)!.id, 'nido_rocanron');
      expect(r.progress.count('flor_lila'), 12);
      expect(r.progress.found['flor_lila'], 12);
    });
  });

  group('versión 8: un progreso por capítulo', () {
    // Partidas guardadas por la 1.2.1 (versión 7), tal cual las escribe.
    const v7Medio =
        '{"version":7,'
        '"steps":{"lastReading":388120,"totalSteps":61250,"todaySteps":3870,'
        '"todayDate":"2026-12-01","lastReadingAt":"2026-12-01T21:14:09.330"},'
        '"chapter":{"stageIndex":5,"stepsInStage":17200,'
        '"inventory":{"flor_amarilla":15,"flor_lila":10,"semilla_fuego":3,'
        '"semilla_agua":1,"pieza_hoja":1,"pieza_gota":1,"pieza_piedra":1,'
        '"pieza_sol":1,"pieza_luna":1,"pieza_estrella":1,"pista":1,'
        '"gema":63,"escama":1},'
        '"sinceLast":{"piedra_fuego":2200},'
        '"found":{"flor_amarilla":15,"flor_lila":10,"semilla_fuego":3,'
        '"semilla_agua":6,"semilla_hielo":4,"pieza_hoja":1,"pieza_gota":1,'
        '"pieza_piedra":1,"pieza_sol":1,"pieza_luna":1,"pieza_estrella":1,'
        '"pista":1,"gema":63,"escama":1},'
        '"unseen":1,"entered":true},'
        '"player":{"name":"Regi","introSeen":true,"gender":"chica",'
        '"notificationsAsked":true},'
        '"wallet":{"coins":1840,"dailyBonusDate":"2026-12-01",'
        '"welcomeBonusPaid":true,"notices":[]}}';

    test('v7 en medio del capítulo 1: sigue igual, en el capítulo 1', () {
      final game = decode(v7Medio);
      expect(game.chapterId, 'cap1');
      expect(engine.currentStage(game.chapter)!.id, 'montana_dragon');
      expect(game.chapter.stepsInStage, 17200);
      expect(game.chapter.count('gema'), 63);
      expect(game.chapter.count('escama'), 1);
      expect(game.chapter.sinceLast, {'piedra_fuego': 2200});
      expect(game.chapter.foundCount('semilla_hielo'), 4);
      expect(game.chapter.unseen, 1);
      expect(game.otherChapters, isEmpty);
      expect(game.steps.totalSteps, 61250);
      expect(game.steps.todaySteps, 3870);
      expect(game.wallet.coins, 1840);
      expect(game.wallet.notices, isEmpty);
      expect(game.playerName, 'Regi');
      expect(game.genero, Genero.chica);
      expect(game.notificationsAsked, isTrue);
      expect(game.introSeen, isTrue);
      final saved = game.encode();
      expect(saved, contains('"version":${GameSave.version}'));
      expect(decode(saved), game);
    });

    const v7Zarpado =
        '{"version":7,'
        '"steps":{"lastReading":512004,"totalSteps":131500,"todaySteps":6020,'
        '"todayDate":"2026-12-01","lastReadingAt":"2026-12-01T19:40:51.007"},'
        '"chapter":{"stageIndex":8,"stepsInStage":0,'
        '"inventory":{"flor_amarilla":15,"flor_lila":10,"semilla_fuego":3,'
        '"semilla_hielo":2,"pieza_hoja":1,"pieza_gota":1,"pieza_piedra":1,'
        '"pieza_sol":1,"pieza_luna":1,"pieza_estrella":1,"pista":1,'
        '"gema":12,"piedra_fuego":1,"agua_cascada":1,"escama":1,'
        '"flor_nubes":1,"farol_luciernagas":1,"manta":1,"pan":1,'
        '"mermelada":1,"madera":1,"clavos":1,"cuerdas":1,"bandera":1,'
        '"ancla":1},'
        '"sinceLast":{},'
        '"found":{"flor_amarilla":15,"flor_lila":10,"semilla_fuego":3,'
        '"semilla_agua":8,"semilla_hielo":4,"pieza_hoja":1,"pieza_gota":1,'
        '"pieza_piedra":1,"pieza_sol":1,"pieza_luna":1,"pieza_estrella":1,'
        '"pista":1,"gema":412,"piedra_fuego":1,"agua_cascada":1,"escama":1,'
        '"flor_nubes":1,"farol_luciernagas":1,"manta":1,"pan":1,'
        '"mermelada":1,"madera":1,"clavos":1,"cuerdas":1,"bandera":1,'
        '"ancla":1},'
        '"unseen":0,"entered":false},'
        '"player":{"name":"Regi","introSeen":true,"gender":"chica",'
        '"notificationsAsked":true},'
        '"wallet":{"coins":2210,"dailyBonusDate":"2026-12-01",'
        '"welcomeBonusPaid":true,"notices":[]}}';

    test('v7 con el barco zarpado: empieza el capítulo 2 desde 0', () {
      final game = decode(v7Zarpado);
      expect(game.chapterId, 'cap2');
      // El capítulo 2, en su etapa 0 y con 0 pasos (falta su diálogo).
      expect(game.chapter, ChapterEngine(capitulos.chapter('cap2')).start());
      expect(game.chapter.stepsInStage, 0);
      expect(game.chapter.entered, isFalse);
      // Su introducción todavía no se vio; la del capítulo 1, sí.
      expect(game.introSeen, isFalse);
      expect(game.introsSeen, {'cap1'});
      // El capítulo 1 queda entero, para la bolsa.
      final cap1 = game.progressOf('cap1')!;
      expect(engine.isFinished(cap1), isTrue);
      expect(cap1.count('ancla'), 1);
      expect(cap1.foundCount('gema'), 412);
      expect(engine.rewardsEarned(cap1), hasLength(chapter1.stages.length));
      // Los pasos de después de zarpar quedan en el total.
      expect(game.steps.totalSteps, 131500);
      expect(game.steps.todaySteps, 6020);
      expect(game.wallet.coins, 2210);
      expect(game.playerName, 'Regi');
      expect(game.genero, Genero.chica);
      expect(game.notificationsAsked, isTrue);
      // Guardada y vuelta a abrir, igual.
      final again = decode(game.encode());
      expect(again, game);
      expect(again.progressOf('cap1'), cap1);
    });

    const v7Nueva =
        '{"version":7,'
        '"steps":{"lastReading":null,"totalSteps":0,"todaySteps":0,'
        '"todayDate":"","lastReadingAt":null},'
        '"chapter":{"stageIndex":0,"stepsInStage":0,"inventory":{},'
        '"sinceLast":{},"found":{},"unseen":0,"entered":true},'
        '"player":{"name":null,"introSeen":false,"gender":null,'
        '"notificationsAsked":false},'
        '"wallet":{"coins":0,"dailyBonusDate":null,'
        '"welcomeBonusPaid":false,"notices":[]}}';

    test('v7 recién instalada: una partida nueva del capítulo 1', () {
      final game = decode(v7Nueva);
      expect(game.chapterId, 'cap1');
      expect(game.chapter, const ChapterProgress.initial());
      expect(game.otherChapters, isEmpty);
      expect(game.introsSeen, isEmpty);
      expect(game.playerName, isNull);
      expect(game.genero, isNull);
      expect(game.steps.totalSteps, 0);
      expect(game.wallet.coins, 0);
      expect(game.wallet.notices, isEmpty);
      expect(decode(game.encode()), game);
    });

    test('se guarda el progreso de cada capítulo', () {
      final game = decode(v7Zarpado);
      final json = jsonDecode(game.encode()) as Map<String, dynamic>;
      expect(json['chapterId'], 'cap2');
      expect((json['chapters'] as Map).keys, unorderedEquals(['cap1', 'cap2']));
      expect((json['player'] as Map)['introsSeen'], ['cap1']);
    });

    test('en el capítulo 2 sin su progreso: el capítulo 2 empieza de 0', () {
      final game = decode(v7Zarpado);
      final json = jsonDecode(game.encode()) as Map<String, dynamic>;
      (json['chapters'] as Map).remove('cap2');
      final read = decode(jsonEncode(json));
      expect(read.chapterId, 'cap2');
      expect(read.chapter, capitulos.engine('cap2').start());
      // Lo del capítulo 1 queda.
      expect(read.progressOf('cap1'), game.progressOf('cap1'));
      expect(read.steps, game.steps);
    });

    test('un capítulo que no existe se ignora', () {
      final game = decode(v7Zarpado).copyWith(
        chapter: const ChapterProgress(
          stageIndex: 0,
          stepsInStage: 700,
          inventory: {'pez': 6},
          sinceLast: {},
        ),
      );
      final json = jsonDecode(game.encode()) as Map<String, dynamic>;
      (json['chapters'] as Map)['cap9'] = {'stageIndex': 'roto'};
      json['chapterId'] = 'cap9';
      final read = decode(jsonEncode(json));
      // Sin capítulo válido, el primero; terminado, sigue en el siguiente
      // donde había quedado.
      expect(read.chapterId, 'cap2');
      expect(read.chapter, game.chapter);
      expect(read.progressOf('cap1'), game.progressOf('cap1'));
    });
  });

  // Partidas reales guardadas por cada versión, desde la 8. Al subir
  // GameSave.version, sumar la nueva (vN.json, guardada por la app nueva):
  // estos tests fallan hasta que esté.
  group('partidas guardadas de cada versión (test/fixtures/partidas)', () {
    final dir = Directory('test/fixtures/partidas');
    final files = {
      for (final f in dir.listSync().whereType<File>())
        if (f.path.endsWith('.json'))
          f.uri.pathSegments.last: f.readAsStringSync(),
    };

    Map<String, dynamic> withVersion(String source, int version) =>
        (jsonDecode(source) as Map<String, dynamic>)..['version'] = version;

    test('hay una de cada versión desde la 8 hasta la actual', () {
      final versions = {
        for (final source in files.values)
          (jsonDecode(source) as Map<String, dynamic>)['version'] as int,
      };
      expect(
        versions,
        containsAll([for (var v = 8; v <= GameSave.version; v++) v]),
      );
    });

    for (final MapEntry(key: name, value: source) in files.entries) {
      test('$name se abre igual con cualquier versión más nueva', () {
        final read = decode(source);
        final saved = (jsonDecode(source) as Map)['version'] as int;
        for (final v in {
          saved + 1,
          GameSave.version,
          GameSave.version + 1,
          99,
        }) {
          if (v < saved) continue;
          expect(
            decode(jsonEncode(withVersion(source, v))),
            read,
            reason: 'v$v',
          );
        }
        // Y guardada de nuevo, tampoco cambia.
        expect(decode(read.encode()), read);
      });
    }

    test('v8 en medio del capítulo 2: no pierde nada', () {
      final game = decode(files['v8_cap2.json']!);
      expect(game.chapterId, 'cap2');
      expect(game.chapter.stageIndex, 2);
      expect(game.chapter.stepsInStage, 11250);
      expect(game.chapter.inventory, {'hongo_luminoso': 2, 'pez': 7});
      expect(game.chapter.found['pez'], 31);
      expect(game.chapter.unseen, 2);
      expect(game.progressOf('cap1')!.stageIndex, 8);
      expect(game.introsSeen, {'cap1', 'cap2'});
      expect(game.steps.totalSteps, 131870);
      expect(game.playerName, 'Regi');
      expect(game.genero, Genero.chica);
      expect(game.notificationsAsked, isTrue);
      expect(game.wallet.coins, 2345);
      expect(game.wallet.notices, hasLength(1));
      expect(game.cosmetics.owned, {'caperuza_roja'});
      expect(game.cosmetics.cape, 'caperuza_roja');
      expect(game.mission.streak, 4);
      expect(game.mission.today?.steps, 3000);
      expect(game.mission.today?.done, isTrue);
    });

    test('v9: la misión guarda quién pide ayuda; el aviso, también', () {
      final game = decode(files['v9_cap2.json']!);
      expect(game.mission.today!.template, 'mision_enanos_tunel');
      expect(game.mission.streak, 5);
      expect(game.wallet.notices.single.template, 'mision_enanos_hongos');
      expect(game.chapterId, 'cap2');
      expect(game.chapter.inventory, {'hongo_luminoso': 2, 'pez': 7});
    });

    test('v9 con el capítulo 2 terminado: empieza el 3 desde 0', () {
      final source = files['v9_cap2_terminado.json']!;
      final saved = jsonDecode(source) as Map<String, dynamic>;
      final game = decode(source);
      expect(game.chapterId, 'cap3');
      // Los pasos de después del final del 2 no cuentan para el 3.
      expect(game.chapter, capitulos.engine('cap3').start());
      // Su introducción todavía no se vio: se ve una vez al abrir.
      expect(game.introSeen, isFalse);
      expect(game.introsSeen, {'cap1', 'cap2'});
      final cap2 = game.progressOf('cap2')!;
      expect(capitulos.engine('cap2').isFinished(cap2), isTrue);
      expect(game.progressOf('cap1')!.stageIndex, 8);
      expect(game.steps.totalSteps, (saved['steps'] as Map)['totalSteps']);
      expect(game.wallet.coins, (saved['wallet'] as Map)['coins']);
      expect(game.playerName, 'Regi');
      expect(game.mission.streak, 5);
    });

    test('v9 recién instalada: el capítulo 1 desde el principio', () {
      final game = decode(files['v9_nueva.json']!);
      expect(game.chapterId, 'cap1');
      expect(game.chapter.stageIndex, 0);
      expect(game.chapter.stepsInStage, 0);
      expect(game.steps.lastReading, 48213);
      expect(game.playerName, isNull);
      expect(game.otherChapters, isEmpty);
    });

    test('v10 en el capítulo 3: el escarabajo sigue esperando', () {
      final game = decode(files['v10_cap3.json']!);
      expect(game.chapterId, 'cap3');
      expect(game.chapter.stageIndex, 2);
      expect(game.chapter.barter!.item, 'dibujo_escarabajo');
      expect(game.chapter.barter!.cost, {'ramita': 4, 'hoja': 3});
      expect(game.chapter.barter!.date, '2026-12-10');
      expect(game.chapter.count('ramita'), 57);
      expect(
        capitulos.engine('cap2').isFinished(game.progressOf('cap2')!),
        isTrue,
      );
    });

    test('v8: la misión no tiene plantilla (se elige una al abrir)', () {
      final game = decode(files['v8_cap2.json']!);
      expect(game.mission.today!.template, isNull);
    });
  });
}
