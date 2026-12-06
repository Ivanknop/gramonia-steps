/// Misión del día ("Caminá N pasos hoy") y racha. Las cifras están en
/// lib/data/juego.dart; cómo funciona, en docs/codigo.md.
library;

import 'dart:math';

import 'clock.dart';

/// Cifras de las misiones.
class MissionRules {
  const MissionRules({
    required this.minSteps,
    required this.maxSteps,
    required this.stepSize,
    required this.minCoins,
    required this.maxCoins,
    required this.bigEvery,
    required this.bigSteps,
    required this.bigCoins,
    this.catchUpDays = 7,
  });

  /// Las misiones comunes piden entre [minSteps] y [maxSteps], de a
  /// [stepSize].
  final int minSteps;
  final int maxSteps;
  final int stepSize;

  /// Premio de una común: de [minCoins] (la más corta) a [maxCoins] (la más
  /// larga), en proporción.
  final int minCoins;
  final int maxCoins;

  /// Cada [bigEvery] días seguidos, la misión es de [bigSteps] y da
  /// [bigCoins].
  final int bigEvery;
  final int bigSteps;
  final int bigCoins;

  /// Al abrir, cuántos días hacia atrás se revisan con el historial (los que
  /// no se abrió el juego). Más atrás, la racha vuelve a 0.
  final int catchUpDays;

  int coinsFor(int steps) {
    if (maxSteps == minSteps) return maxCoins;
    final t = (steps - minSteps) / (maxSteps - minSteps);
    return (minCoins + (maxCoins - minCoins) * t).round();
  }
}

/// Textos de una misión: quién pide ayuda ("El Oso"), el pedido ("Ayudá al
/// Oso a juntar néctar") y el agradecimiento al cumplirla. Pueden llevar
/// `{chico|chica|neutro}`.
class TextoMision {
  const TextoMision(this.quien, this.pedido, this.gracias);
  final String quien;
  final String pedido;
  final String gracias;
}

/// Una misión posible: quién pide ayuda y para qué.
class MissionTemplate {
  const MissionTemplate({
    required this.id,
    required this.texto,
    this.character,
  });

  /// Se guarda en el celular: no cambiarlo (si se borra, se elige otra).
  final String id;
  final TextoMision texto;

  /// `id` del dibujo de quien pide ayuda: un `Character` de algún capítulo
  /// o, si no hay, un objeto (`ItemType`). Null si no tiene.
  final String? character;
}

/// Las misiones posibles de un momento del juego: las comunes y las
/// especiales (cada 7 días seguidos).
class MissionPool {
  const MissionPool(this.normal, this.big);

  /// Sin plantillas (algunos tests): las misiones no tienen texto propio.
  static const none = MissionPool([], []);

  final List<MissionTemplate> normal;
  final List<MissionTemplate> big;
}

/// La misión de un día.
class DailyMission {
  const DailyMission({
    required this.date,
    required this.steps,
    required this.coins,
    this.big = false,
    this.done = false,
    this.template,
    this.seen = false,
  });

  /// Día (fecha local, "2026-12-02").
  final String date;
  final int steps;
  final int coins;

  /// La de cada 7 días seguidos.
  final bool big;
  final bool done;

  /// Quién pide ayuda y para qué ([MissionTemplate.id]). Null en las
  /// partidas de antes de la versión 9 (se elige una al abrir).
  final String? template;

  /// Ya se vio la tarjeta con el detalle (se abre sola una vez).
  final bool seen;

  DailyMission completed() => _copy(done: true);

  DailyMission markSeen() => _copy(seen: true);

  DailyMission withTemplate(String? template) => _copy(template: template);

  DailyMission _copy({bool? done, String? template, bool? seen}) =>
      DailyMission(
        date: date,
        steps: steps,
        coins: coins,
        big: big,
        done: done ?? this.done,
        template: template ?? this.template,
        seen: seen ?? this.seen,
      );

  Map<String, Object?> toJson() => {
    'date': date,
    'steps': steps,
    'coins': coins,
    'big': big,
    'done': done,
    if (template != null) 'template': template,
    if (seen) 'seen': true,
  };

  static DailyMission fromJson(Map<String, dynamic> json) => DailyMission(
    date: json['date'] as String,
    steps: json['steps'] as int,
    coins: json['coins'] as int,
    big: json['big'] as bool? ?? false,
    done: json['done'] as bool? ?? false,
    template: json['template'] as String?,
    seen: json['seen'] as bool? ?? false,
  );

  @override
  bool operator ==(Object other) =>
      other is DailyMission &&
      other.date == date &&
      other.steps == steps &&
      other.coins == coins &&
      other.big == big &&
      other.done == done &&
      other.template == template &&
      other.seen == seen;

  @override
  int get hashCode =>
      Object.hash(date, steps, coins, big, done, template, seen);

  @override
  String toString() =>
      'DailyMission($date, $steps pasos, $coins monedas'
      '${big ? ', especial' : ''}${done ? ', cumplida' : ''}'
      '${template == null ? '' : ', $template'})';
}

/// La misión de hoy y la racha (días seguidos con la misión cumplida).
class MissionState {
  const MissionState({this.today, this.streak = 0});

  static const initial = MissionState();

  final DailyMission? today;
  final int streak;

  Map<String, Object?> toJson() => {'today': today?.toJson(), 'streak': streak};

  static MissionState fromJson(Map<String, dynamic> json) => MissionState(
    today: json['today'] == null
        ? null
        : DailyMission.fromJson(json['today'] as Map<String, dynamic>),
    streak: json['streak'] as int,
  );

  @override
  bool operator ==(Object other) =>
      other is MissionState && other.today == today && other.streak == streak;

  @override
  int get hashCode => Object.hash(today, streak);

  @override
  String toString() => 'MissionState($today, racha: $streak)';
}

/// Se cumplió la misión: [coins] monedas, y si era la especial.
class MissionReward {
  const MissionReward(this.coins, {required this.big, this.template});
  final int coins;
  final bool big;

  /// Quién pidió ayuda (para su agradecimiento).
  final String? template;
}

/// Misiones de días pasados que se cumplieron sin abrir el juego (todas
/// juntas, en un solo aviso).
class PastMissions {
  const PastMissions(this.coins, {required this.onlyYesterday, this.template});
  final int coins;

  /// La plantilla de la última cumplida (para su agradecimiento).
  final String? template;

  /// Fue una sola, la de ayer.
  final bool onlyYesterday;
}

/// Reglas de las misiones.
class MissionEngine {
  const MissionEngine(this.rules, {this.randomFor = seededByDate});

  final MissionRules rules;

  /// El azar de cada día. Por defecto, con la fecha como semilla: abrir y
  /// cerrar la app no cambia la misión.
  final Random Function(String date) randomFor;

  static Random seededByDate(String date) =>
      Random(int.parse(date.replaceAll('-', '')));

  /// Al empezar un día nuevo ([date]), su misión, de [pool]. Si el día
  /// anterior no se cumplió, la racha vuelve a 0 (antes, [catchUp] revisa
  /// los días sin abrir). Si la fecha es la misma o anterior (el reloj se
  /// atrasó), no cambia nada.
  MissionState refresh(
    MissionState s,
    String date, {
    MissionPool pool = MissionPool.none,
  }) {
    final today = s.today;
    if (today != null && date.compareTo(today.date) <= 0) return s;
    final keeps =
        today != null && today.done && today.date == addDays(date, -1);
    final streak = keeps ? s.streak : 0;
    return MissionState(
      today: missionFor(date, streak, pool: pool, previous: today?.template),
      streak: streak,
    );
  }

  /// La misión del día [date] con la racha [streak] de antes: la especial si
  /// le toca y, si no, los pasos salen de la fecha (siempre los mismos). La
  /// plantilla también sale de la fecha, sin repetir [previous] si se puede.
  DailyMission missionFor(
    String date,
    int streak, {
    MissionPool pool = MissionPool.none,
    String? previous,
  }) {
    final random = randomFor(date);
    final big = (streak + 1) % rules.bigEvery == 0;
    final int steps;
    if (big) {
      steps = rules.bigSteps;
    } else {
      final options = (rules.maxSteps - rules.minSteps) ~/ rules.stepSize + 1;
      steps = rules.minSteps + random.nextInt(options) * rules.stepSize;
    }
    return DailyMission(
      date: date,
      steps: steps,
      coins: big ? rules.bigCoins : rules.coinsFor(steps),
      big: big,
      template: pick(big ? pool.big : pool.normal, random, previous)?.id,
    );
  }

  /// Una plantilla de [options] al azar, que no sea [previous] si hay otra.
  static MissionTemplate? pick(
    List<MissionTemplate> options,
    Random random,
    String? previous,
  ) {
    final others = [
      for (final t in options)
        if (t.id != previous) t,
    ];
    final from = others.isEmpty ? options : others;
    return from.isEmpty ? null : from[random.nextInt(from.length)];
  }

  /// Una plantilla para una misión que no tiene (partidas de antes de la
  /// versión 9): sale de su fecha.
  DailyMission withTemplateFrom(DailyMission m, MissionPool pool) {
    // Con la misma racha de tipo (especial o común), el mismo azar.
    final streak = m.big ? rules.bigEvery - 1 : 0;
    return m.withTemplate(missionFor(m.date, streak, pool: pool).template);
  }

  /// Al empezar el día [date], revisa con [stepsOn] (pasos de cada día, del
  /// historial) la última misión sin cumplir y los días sin abrir el juego,
  /// como mucho [MissionRules.catchUpDays] hacia atrás. Los cumplidos suman
  /// a la racha y cobran su premio (todo junto); el primero sin cumplir la
  /// corta. Después va [refresh].
  (MissionState, PastMissions?) catchUp(
    MissionState s,
    String date,
    int Function(String date) stepsOn, {
    MissionPool pool = MissionPool.none,
  }) {
    final last = s.today;
    if (last == null || date.compareTo(last.date) <= 0) return (s, null);
    final first = last.done ? addDays(last.date, 1) : last.date;
    if (first.compareTo(addDays(date, -rules.catchUpDays)) < 0) {
      return (s, null);
    }
    var current = last;
    var streak = s.streak;
    var coins = 0;
    var count = 0;
    for (var d = first; d.compareTo(date) < 0; d = addDays(d, 1)) {
      final m = d == last.date
          ? last
          : missionFor(d, streak, pool: pool, previous: current.template);
      if (stepsOn(d) < m.steps) {
        current = m; // Sin cumplir: refresh corta la racha.
        break;
      }
      current = m.completed();
      streak++;
      coins += m.coins;
      count++;
    }
    final past = count == 0
        ? null
        : PastMissions(
            coins,
            template: current.done ? current.template : null,
            onlyYesterday:
                count == 1 && current.done && current.date == addDays(date, -1),
          );
    return (MissionState(today: current, streak: streak), past);
  }

  /// Con [todaySteps] pasos del día [date]: si se cumple la misión, la racha
  /// suma 1 y se cobra el premio (una sola vez).
  (MissionState, MissionReward?) check(
    MissionState s,
    String date,
    int todaySteps,
  ) {
    final today = s.today;
    if (today == null || today.date != date || today.done) return (s, null);
    if (todaySteps < today.steps) return (s, null);
    return (
      MissionState(today: today.completed(), streak: s.streak + 1),
      MissionReward(today.coins, big: today.big, template: today.template),
    );
  }

  /// "2026-12-02" y -1 → "2026-12-01".
  static String addDays(String date, int n) {
    final d = DateTime.parse(date);
    return dateKey(DateTime(d.year, d.month, d.day + n));
  }
}
