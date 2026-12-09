// Simula partidas de un capítulo con el motor real (docs/codigo.md).
// Uso: dart run tool/simulate.dart [capN] [--misiones] [partidas] [semilla]
// "Comprando todo" también acepta los trueques.

// ignore_for_file: avoid_print

import 'dart:math';

import 'package:rpg/data/capitulos.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/daily_mission.dart';
import 'package:rpg/logic/shop.dart';

/// Pasos por día de referencia (docs/diseno.md).
var stepsPerDay = 4500;

/// Pasos por día con las misiones (se cumplen todas).
const missionStepsPerDay = 8000;

/// Si se suman las misiones del día (--misiones).
var withMissions = false;
const missions = MissionEngine(missionRules);

// Todas las tiradas y tramos son múltiplos de 50: avanzar de a 50 es exacto.
const tick = 50;

late final Chapter chapter;
late final ChapterEngine engine;
late final Shop shop;

class Result {
  final perStage = [for (final _ in chapter.stages) <int>[]];
  final totals = <int>[];
  final coinsEarned = <int>[];
  final coinsSpent = <int>[];
  final bought = <int>[];
  final fed = <int>[];
  final traded = <int>[];
}

void play(Random random, Result out, {required bool buy}) {
  ChapterProgress p = engine.start();
  var total = 0;
  var inStage = 0;
  var coins = 0;
  var earned = 0;
  var spent = 0;
  var bought = 0;
  var fed = 0;
  var traded = 0;
  var mission = MissionState.initial;
  var day = DateTime(2027);
  var dayStart = 0;
  String key(DateTime d) =>
      '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

  void record(int before) {
    if (p.stageIndex != before) {
      out.perStage[before].add(inStage - p.stepsInStage);
      inStage = p.stepsInStage;
    }
  }

  while (!engine.isFinished(p)) {
    // Bono del día: al empezar cada día de caminata.
    if (total % stepsPerDay < tick) {
      final daily = dailyBonusCoins.roll(random);
      coins += daily;
      earned += daily;
      if (withMissions) {
        if (total > 0) day = day.add(const Duration(days: 1));
        dayStart = total;
        mission = missions.refresh(mission, key(day));
      }
    }
    if (withMissions) {
      final (next, reward) = missions.check(
        mission,
        key(day),
        total - dayStart,
      );
      mission = next;
      if (reward != null) {
        coins += reward.coins;
        earned += reward.coins;
      }
    }
    final before = p.stageIndex;
    // El escarabajo se va a medianoche (cada stepsPerDay pasos).
    final today = 'd${total ~/ stepsPerDay}';
    p = engine.expireBarter(p, today).progress;
    final advance = engine.advance(p, tick, random, today: today);
    p = advance.progress;
    coins += advance.coins;
    earned += advance.coins;
    total += tick;
    inStage += tick;
    record(before);

    // Al llegar a una etapa se entra enseguida (en el juego, al tocar
    // "Entrar").
    p = engine.enter(p);
    while (true) {
      // La comida de quien acompaña se compra solo en el mar (donde sirve).
      final food = engine.companionIn(p)?.item;
      final offer = buy
          ? shop
                .offers(p)
                .where((o) => o.item.id != food || engine.isTraveling(p))
                .firstOrNull
          : shop.nextGood(p);
      if (offer == null || coins < offer.price) break;
      final stage = p.stageIndex;
      final purchase = shop.buy(p, coins, offer.item.id, random)!;
      p = engine.enter(purchase.progress);
      coins -= purchase.price;
      spent += purchase.price;
      bought++;
      record(stage);
    }
    // Se acepta el trueque apenas alcanza.
    while (buy && engine.canAcceptBarter(p)) {
      final stage = p.stageIndex;
      p = engine.enter(engine.acceptBarter(p, random).progress);
      traded++;
      record(stage);
    }
    // Tienda de los escarabajos: sin usarla, solo lo que no sale de otra
    // forma (el fuego de las antorchas).
    while (engine.canBuyFromBeetles(p) && (buy || onlyFromBeetles(p))) {
      final stage = p.stageIndex;
      p = engine.enter(engine.buyFromBeetles(p, random).progress);
      traded++;
      record(stage);
    }
    // Se alimenta a quien acompaña apenas se puede.
    while (engine.canFeed(p)) {
      final stage = p.stageIndex;
      p = engine.feed(p).progress;
      fed++;
      record(stage);
    }
  }
  out.totals.add(total);
  out.coinsEarned.add(earned);
  out.coinsSpent.add(spent);
  out.bought.add(bought);
  out.fed.add(fed);
  out.traded.add(traded);
}

/// Lo que vende la tienda de los escarabajos y no sale caminando.
bool onlyFromBeetles(ChapterProgress p) {
  final stage = engine.currentStage(p);
  final id = stage?.beetleShop?.item;
  return id != null && !stage!.spawns.any((s) => s.items.contains(id));
}

String fmt(num n) {
  final s = n.round().toString();
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write('.');
    out.write(s[i]);
  }
  return out.toString();
}

int quantile(List<int> xs, double q) {
  final sorted = [...xs]..sort();
  return sorted[(q * (sorted.length - 1)).floor()];
}

double mean(List<int> xs) => xs.reduce((a, b) => a + b) / xs.length;

String days(num steps) => (steps / stepsPerDay).toStringAsFixed(1);

void table(Result r) {
  final stages = chapter.stages;
  print('| # | Etapa | Promedio | Suerte (10%) | Mala suerte (90%) |');
  print('| --- | --- | --- | --- | --- |');
  for (var i = 0; i < stages.length; i++) {
    final xs = r.perStage[i];
    print(
      '| ${i + 1} | ${stages[i].name} | ${fmt(mean(xs))} | '
      '${fmt(quantile(xs, .1))} | ${fmt(quantile(xs, .9))} |',
    );
  }
  print(
    '| | **Capítulo completo** | **${fmt(mean(r.totals))}** | '
    '**${fmt(quantile(r.totals, .1))}** | '
    '**${fmt(quantile(r.totals, .9))}** |',
  );
  print(
    '\nMínimo: ${fmt(r.totals.reduce(min))} pasos. '
    'Máximo: ${fmt(r.totals.reduce(max))} pasos. '
    'Promedio: ${days(mean(r.totals))} días a ${fmt(stepsPerDay)} pasos.',
  );
}

void main(List<String> arguments) {
  var args = arguments;
  if (args.contains('--misiones')) {
    withMissions = true;
    stepsPerDay = missionStepsPerDay;
    args = args.where((a) => a != '--misiones').toList();
  }
  var id = capitulos.first.id;
  if (args.isNotEmpty && capitulos.contains(args.first)) {
    id = args.first;
    args = args.skip(1).toList();
  }
  chapter = capitulos.chapter(id);
  engine = ChapterEngine(chapter);
  shop = Shop(engine, shopPrices);
  final games = args.isNotEmpty ? int.parse(args[0]) : 1000;
  final seed = args.length > 1 ? int.parse(args[1]) : 2026;

  final walking = Result();
  final buying = Result();
  final random = Random(seed);
  for (var game = 0; game < games; game++) {
    play(random, walking, buy: false);
  }
  final shopRandom = Random(seed);
  for (var game = 0; game < games; game++) {
    play(shopRandom, buying, buy: true);
  }

  print('${chapter.name}. Simulación: $games partidas, semilla $seed.');
  print(
    withMissions
        ? 'Con misiones: ${fmt(stepsPerDay)} pasos por día, todas cumplidas.\n'
        : 'Sin misiones: ${fmt(stepsPerDay)} pasos por día.\n',
  );
  print('### Sin usar la tienda\n');
  table(walking);
  print(
    '\nMonedas ganadas en el capítulo (promedio): '
    '${fmt(mean(walking.coinsEarned))}.\n',
  );
  if (chapter.companion != null) {
    print(
      'Veces que se alimenta a quien acompaña (promedio): '
      '${mean(walking.fed).toStringAsFixed(1)} caminando, '
      '${mean(buying.fed).toStringAsFixed(1)} comprando todo.\n',
    );
  }

  final barter = chapter.barter != null;
  print(
    barter
        ? '### Aceptando todos los trueques y usando la tienda de los escarabajos\n'
        : '### Comprando todo lo posible en la Tienda del Lobo\n',
  );
  table(buying);
  print(
    '\nMonedas ganadas: ${fmt(mean(buying.coinsEarned))}; gastadas: '
    '${fmt(mean(buying.coinsSpent))}; objetos comprados: '
    '${mean(buying.bought).toStringAsFixed(1)} (promedio).',
  );
  if (barter) {
    print(
      'Trueques y cambios en la tienda de los escarabajos: ${mean(buying.traded).toStringAsFixed(1)} '
      '(promedio).',
    );
  }

  final cosmetics = cosmeticCatalog.fold(0, (sum, c) => sum + c.price);
  print(
    '\n**Tienda "Para Sofía":** todo cuesta ${fmt(cosmetics)} monedas. Sin '
    'tienda, en este capítulo se ganan ${fmt(mean(walking.coinsEarned))} '
    '(alcanza para todo ${(mean(walking.coinsEarned) / cosmetics).toStringAsFixed(1)} '
    'veces).',
  );

  final saved = mean(walking.totals) - mean(buying.totals);
  print(
    '\n**Ahorro de quien ${barter ? 'acepta todos los trueques' : 'compra todo'}:** '
    '${fmt(saved)} pasos '
    '(${days(saved)} días, '
    '${(100 * saved / mean(walking.totals)).toStringAsFixed(0)}% del '
    'capítulo).',
  );
  for (var i = 0; i < chapter.stages.length; i++) {
    final a = mean(walking.perStage[i]);
    final b = mean(buying.perStage[i]);
    print(
      '- ${chapter.stages[i].name}: ${fmt(a)} → ${fmt(b)} '
      '(${(100 * (a - b) / a).toStringAsFixed(0)}% menos)',
    );
  }
}
