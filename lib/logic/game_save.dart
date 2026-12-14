import 'dart:convert';
import 'dart:math';

import 'package:gramonia_core/logica.dart';

import 'campaign.dart';
import 'chapter_engine.dart';
import 'chapter_progress.dart';
import 'cosmetics.dart';
import 'daily_mission.dart';
import 'step_state.dart';
import 'wallet.dart';

/// Toda la partida guardada: pasos, progreso de cada capítulo y monedas. Si
/// cambia lo que se guarda, subir [version] y convertir en [decode], con test.
class GameSave {
  const GameSave({
    required this.steps,
    required this.chapterId,
    required this.chapter,
    this.otherChapters = const {},
    this.introsSeen = const {},
    this.playerName,
    this.wallet = Wallet.initial,
    this.genero,
    this.notificationsAsked = false,
    this.cosmetics = CosmeticState.initial,
    this.mission = MissionState.initial,
  });

  /// Partida nueva, en el capítulo [chapterId] (el primero).
  const GameSave.initial(this.chapterId)
    : steps = const StepState.initial(),
      chapter = const ChapterProgress.initial(),
      otherChapters = const {},
      introsSeen = const {},
      playerName = null,
      wallet = Wallet.initial,
      genero = null,
      notificationsAsked = false,
      cosmetics = CosmeticState.initial,
      mission = MissionState.initial;

  /// Versión del formato guardado (no es la de la app). Qué cambió en cada
  /// una: docs/codigo.md. Al subirla, sumar una partida guardada de la nueva
  /// en test/fixtures/partidas/.
  static const int version = 10;

  /// Ya no existe como objeto (versión 7): pasa a la billetera.
  static const _goldCoin = 'moneda_oro';

  /// Versión en la que llegaron las monedas. Las partidas de antes reciben
  /// el bono de bienvenida.
  static const int _coinsSince = 6;

  /// Desde esta versión se guarda un progreso por capítulo (`chapters` y
  /// `chapterId`). Toda versión igual o mayor los lee: subir [version] nunca
  /// borra el capítulo en el que se estaba.
  static const int _chaptersSince = 8;

  /// Etapas que se agregaron al principio del capítulo en la versión 4.
  static const int _stagesAddedInV4 = 1;

  /// Etapas que en la versión 4 no tenían tramo de caminata y en la 5 sí.
  static const _travelAddedInV5 = {'nido_rocanron', 'laberinto_hormigas'};

  /// Pasos de toda la partida (también los que no cuentan para ningún
  /// capítulo).
  final StepState steps;

  /// Capítulo actual (`cap1`, `cap2`…).
  final String chapterId;

  /// Progreso del capítulo actual.
  final ChapterProgress chapter;

  /// Progreso de los otros capítulos empezados (los anteriores, terminados).
  final Map<String, ChapterProgress> otherChapters;

  /// Capítulos cuya introducción ya se vio.
  final Set<String> introsSeen;

  /// Nombre de quien juega (lo pregunta Sofía). Nulo hasta que lo escribe.
  final String? playerName;

  /// Si ya se vio la introducción del capítulo actual.
  bool get introSeen => introsSeen.contains(chapterId);

  /// Progreso de un capítulo, o null si todavía no se empezó.
  ChapterProgress? progressOf(String id) =>
      id == chapterId ? chapter : otherChapters[id];

  /// Empieza el capítulo [id] con [progress]: el actual queda guardado.
  GameSave startChapter(String id, ChapterProgress progress) => GameSave(
    steps: steps,
    chapterId: id,
    chapter: progress,
    otherChapters: Map.unmodifiable(
      {...otherChapters, chapterId: chapter}..remove(id),
    ),
    introsSeen: introsSeen,
    playerName: playerName,
    wallet: wallet,
    genero: genero,
    notificationsAsked: notificationsAsked,
    cosmetics: cosmetics,
    mission: mission,
  );

  /// Monedas y bonos cobrados.
  final Wallet wallet;

  /// Chico, chica o "prefiero no decir". Nulo si todavía no se preguntó
  /// (partidas de antes de la 1.2.0: se pregunta una vez al abrir).
  final Genero? genero;

  /// Si Sofía ya preguntó si avisar en el celular (una sola vez).
  final bool notificationsAsked;

  /// Tienda estética: lo comprado y lo que se usa.
  final CosmeticState cosmetics;

  /// Misión del día y racha.
  final MissionState mission;

  /// [chapter] es el progreso del capítulo actual. Con [introSeen] en
  /// verdadero, la introducción del capítulo actual queda vista.
  GameSave copyWith({
    StepState? steps,
    ChapterProgress? chapter,
    String? playerName,
    bool? introSeen,
    Wallet? wallet,
    Genero? genero,
    bool? notificationsAsked,
    CosmeticState? cosmetics,
    MissionState? mission,
  }) => GameSave(
    steps: steps ?? this.steps,
    chapterId: chapterId,
    chapter: chapter ?? this.chapter,
    otherChapters: otherChapters,
    introsSeen: switch (introSeen) {
      true => Set.unmodifiable({...introsSeen, chapterId}),
      false => Set.unmodifiable({...introsSeen}..remove(chapterId)),
      null => introsSeen,
    },
    playerName: playerName ?? this.playerName,
    wallet: wallet ?? this.wallet,
    genero: genero ?? this.genero,
    notificationsAsked: notificationsAsked ?? this.notificationsAsked,
    cosmetics: cosmetics ?? this.cosmetics,
    mission: mission ?? this.mission,
  );

  String encode() => jsonEncode({
    'version': version,
    'steps': steps.toJson(),
    'chapterId': chapterId,
    'chapters': {
      for (final e in otherChapters.entries) e.key: e.value.toJson(),
      chapterId: chapter.toJson(),
    },
    'player': {
      'name': playerName,
      'introsSeen': introsSeen.toList(),
      'gender': genero?.name,
      'notificationsAsked': notificationsAsked,
    },
    'wallet': wallet.toJson(),
    'cosmetics': cosmetics.toJson(),
    'mission': mission.toJson(),
  });

  /// Lee la partida: [source] (actual o versión 2) y [legacySource] (versión
  /// 1). Nunca pierde lo caminado (ver docs/codigo.md).
  static GameSave decode(
    String? source, {
    String? legacySource,
    required Campaign campaign,
    required WelcomeBonus welcomeBonus,
    Random? random,
  }) {
    // Las partidas de antes de la versión 8 son todas del primer capítulo.
    final first = campaign.first.id;
    final engine = campaign.engine(first);
    StepState? steps;
    var chapterId = first;
    ChapterProgress? chapter;
    final others = <String, ChapterProgress>{};
    String? playerName;
    final introsSeen = <String>{};
    Genero? genero;
    var notificationsAsked = false;
    Wallet? wallet;
    CosmeticState? cosmetics;
    MissionState? mission;
    // Hay una partida de una versión anterior (y no es una instalación nueva).
    var isOld = legacySource != null && legacySource.isNotEmpty;

    final json = _tryDecodeMap(source);
    if (json != null) {
      final savedVersion = json['version'];
      isOld = savedVersion is! int || savedVersion < _coinsSince;
      if (!isOld) {
        wallet = _tryParse(() => Wallet.fromJson(_map(json['wallet'])));
      }
      steps = _tryParse(() => StepState.fromJson(_map(json['steps'])));
      // Las partidas de antes no tienen nombre: Sofía lo pregunta.
      final player = _tryParse(() => _map(json['player']));
      playerName = _tryParse<String?>(() => player?['name'] as String?);
      // Hasta la versión 7, solo la introducción del primer capítulo.
      if (_tryParse<bool?>(() => player?['introSeen'] as bool?) ?? false) {
        introsSeen.add(first);
      }
      introsSeen.addAll(
        _tryParse(
              () => (player?['introsSeen'] as List).cast<String>().where(
                campaign.contains,
              ),
            ) ??
            const [],
      );
      genero = _tryParse(
        () => Genero.values.byName(player?['gender'] as String),
      );
      notificationsAsked =
          _tryParse<bool?>(() => player?['notificationsAsked'] as bool?) ??
          false;
      // Opcional: las partidas de antes de la tienda estética no lo tienen.
      cosmetics = _tryParse(
        () => CosmeticState.fromJson(_map(json['cosmetics'])),
      );
      // También opcional: las de antes de las misiones arrancan sin racha.
      mission = _tryParse(() => MissionState.fromJson(_map(json['mission'])));
      if (savedVersion is int && savedVersion >= _chaptersSince) {
        // Desde la versión 8: un progreso por capítulo.
        final saved = _tryParse(() => _map(json['chapters'])) ?? const {};
        for (final e in saved.entries) {
          if (!campaign.contains(e.key)) continue;
          final p = _tryParse(() => ChapterProgress.fromJson(_map(e.value)));
          if (p != null) others[e.key] = p;
        }
        final id = _tryParse(() => json['chapterId'] as String);
        if (id != null && campaign.contains(id)) chapterId = id;
        chapter =
            others.remove(chapterId) ??
            // Sin el progreso del primer capítulo, se rearma con los pasos.
            (chapterId == first ? null : campaign.engine(chapterId).start());
      }
      final saved = switch (json['version']) {
        3 ||
        4 ||
        5 ||
        6 ||
        7 => _tryParse(() => ChapterProgress.fromJson(_map(json['chapter']))),
        _ => null,
      };
      chapter ??= switch ((json['version'], saved)) {
        (_, null) => null,
        (5 || 6 || 7, final p?) => p,
        (4, final p?) => _addTravelV5(p, engine),
        // La partida ya había empezado: el paseo por el jardín cuenta como
        // hecho y sigue en la misma etapa que tenía.
        (_, final p?) => _addTravelV5(p.shiftStages(_stagesAddedInV4), engine),
      };
    }

    steps ??= StepState.decode(legacySource);
    chapter ??= engine
        .advanceAll(
          const ChapterProgress.initial(),
          steps.totalSteps,
          random ?? Random(),
        )
        .progress;

    wallet ??= Wallet.initial;
    // Sin pasos no hay nada que agradecer (por ejemplo, una partida rota).
    if (isOld && steps.totalSteps > 0) {
      wallet = wallet.payWelcome(steps.totalSteps, welcomeBonus);
    }

    // Versión 7: las monedas de oro pasan a la billetera, 1 a 1.
    final gold = chapter.count(_goldCoin);
    if (gold > 0 || chapter.foundCount(_goldCoin) > 0) {
      wallet = wallet.add(gold);
      chapter = chapter.without(_goldCoin);
    }

    // Si el capítulo había terminado (por ejemplo, el barco ya zarpó en
    // una versión de un solo capítulo), empieza el siguiente desde 0: los
    // pasos de antes quedan en el total, pero no cuentan para él.
    return campaign.moveOn(
      GameSave(
        steps: steps,
        chapterId: chapterId,
        chapter: chapter,
        otherChapters: Map.unmodifiable(others),
        introsSeen: Set.unmodifiable(introsSeen),
        playerName: playerName,
        wallet: wallet,
        genero: genero,
        notificationsAsked: notificationsAsked,
        cosmetics: cosmetics ?? CosmeticState.initial,
        mission: mission ?? MissionState.initial,
      ),
    );
  }

  /// Si la partida estaba en una etapa que ganó su tramo de caminata, ese
  /// tramo ya se caminó: se suma a los pasos de la etapa (así sigue juntando
  /// objetos donde estaba).
  static ChapterProgress _addTravelV5(ChapterProgress p, ChapterEngine engine) {
    final stage = engine.currentStage(p);
    if (stage == null || !_travelAddedInV5.contains(stage.id)) return p;
    return p.withStepsInStage(p.stepsInStage + stage.travelSteps);
  }

  @override
  bool operator ==(Object other) =>
      other is GameSave &&
      other.steps == steps &&
      other.chapterId == chapterId &&
      other.chapter == chapter &&
      _sameChapters(other.otherChapters, otherChapters) &&
      other.introsSeen.length == introsSeen.length &&
      other.introsSeen.containsAll(introsSeen) &&
      other.playerName == playerName &&
      other.wallet == wallet &&
      other.genero == genero &&
      other.notificationsAsked == notificationsAsked &&
      other.cosmetics == cosmetics &&
      other.mission == mission;

  @override
  int get hashCode => Object.hash(
    steps,
    chapterId,
    chapter,
    Object.hashAllUnordered(otherChapters.keys),
    Object.hashAllUnordered(introsSeen),
    playerName,
    wallet,
    genero,
    notificationsAsked,
    cosmetics,
    mission,
  );

  @override
  String toString() =>
      'GameSave($steps, $chapterId: $chapter, otros: $otherChapters, '
      'player: $playerName, intros: $introsSeen, '
      '$wallet, $genero, avisos: $notificationsAsked, $cosmetics, $mission)';
}

bool _sameChapters(
  Map<String, ChapterProgress> a,
  Map<String, ChapterProgress> b,
) => a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

Map<String, dynamic>? _tryDecodeMap(String? source) {
  if (source == null || source.isEmpty) return null;
  try {
    return jsonDecode(source) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
}

Map<String, dynamic> _map(Object? value) => value as Map<String, dynamic>;

T? _tryParse<T>(T Function() parse) {
  try {
    return parse();
  } catch (_) {
    return null;
  }
}
