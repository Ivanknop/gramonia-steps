/// Misión del día ("Caminá N pasos hoy") y racha. Las cifras están en
/// lib/data/juego.dart; las reglas, en docs/diseno.md.
library;

import 'dart:math';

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

  int coinsFor(int steps) {
    if (maxSteps == minSteps) return maxCoins;
    final t = (steps - minSteps) / (maxSteps - minSteps);
    return (minCoins + (maxCoins - minCoins) * t).round();
  }
}

/// La misión de un día.
class DailyMission {
  const DailyMission({
    required this.date,
    required this.steps,
    required this.coins,
    this.big = false,
    this.done = false,
  });

  /// Día (fecha local, "2026-12-02").
  final String date;
  final int steps;
  final int coins;

  /// La de cada 7 días seguidos.
  final bool big;
  final bool done;

  DailyMission completed() => DailyMission(
    date: date,
    steps: steps,
    coins: coins,
    big: big,
    done: true,
  );

  Map<String, Object?> toJson() => {
    'date': date,
    'steps': steps,
    'coins': coins,
    'big': big,
    'done': done,
  };

  static DailyMission fromJson(Map<String, dynamic> json) => DailyMission(
    date: json['date'] as String,
    steps: json['steps'] as int,
    coins: json['coins'] as int,
    big: json['big'] as bool? ?? false,
    done: json['done'] as bool? ?? false,
  );

  @override
  bool operator ==(Object other) =>
      other is DailyMission &&
      other.date == date &&
      other.steps == steps &&
      other.coins == coins &&
      other.big == big &&
      other.done == done;

  @override
  int get hashCode => Object.hash(date, steps, coins, big, done);

  @override
  String toString() =>
      'DailyMission($date, $steps pasos, $coins monedas'
      '${big ? ', especial' : ''}${done ? ', cumplida' : ''})';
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
  const MissionReward(this.coins, {required this.big});
  final int coins;
  final bool big;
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

  /// Al empezar un día nuevo ([date]), su misión. Si el día anterior no se
  /// cumplió (o no se abrió la app), la racha vuelve a 0. Si la fecha es la
  /// misma o anterior (el reloj se atrasó), no cambia nada.
  MissionState refresh(MissionState s, String date) {
    final today = s.today;
    if (today != null && date.compareTo(today.date) <= 0) return s;
    final keeps = today != null && today.done && today.date == _dayBefore(date);
    final streak = keeps ? s.streak : 0;
    final big = (streak + 1) % rules.bigEvery == 0;
    final int steps;
    if (big) {
      steps = rules.bigSteps;
    } else {
      final options = (rules.maxSteps - rules.minSteps) ~/ rules.stepSize + 1;
      steps =
          rules.minSteps + randomFor(date).nextInt(options) * rules.stepSize;
    }
    return MissionState(
      today: DailyMission(
        date: date,
        steps: steps,
        coins: big ? rules.bigCoins : rules.coinsFor(steps),
        big: big,
      ),
      streak: streak,
    );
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
      MissionReward(today.coins, big: today.big),
    );
  }

  /// "2026-12-02" → "2026-12-01".
  static String _dayBefore(String date) {
    final d = DateTime.parse(date).subtract(const Duration(hours: 12));
    final day = DateTime(d.year, d.month, d.day);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${day.year}-${two(day.month)}-${two(day.day)}';
  }
}
