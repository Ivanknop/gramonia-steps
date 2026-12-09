import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/capitulos.dart';
import '../data/juego.dart';
import '../logic/campaign.dart';
import '../logic/chapter.dart';
import '../logic/chapter_engine.dart';
import '../logic/clock.dart';
import '../logic/cosmetics.dart';
import '../logic/daily_mission.dart';
import '../logic/mission_catalog.dart';
import '../logic/game_save.dart';
import '../logic/shop.dart';
import '../logic/story.dart';
import '../logic/wallet.dart';
import '../logic/step_history.dart';
import '../logic/step_state.dart';
import '../logic/step_tracker.dart';
import '../services/step_sensor.dart';
import '../services/game_storage.dart';
import '../services/step_history_storage.dart';

enum StepStatus {
  loading,
  needsPermission,
  permissionBlocked,
  noSensor,
  tracking,
}

/// Eventos de un avance, con el capítulo donde pasaron (puede no ser el
/// actual: al terminar un capítulo, la partida ya pasó al siguiente).
class ChapterEvents {
  const ChapterEvents(this.chapter, this.events);
  final Chapter chapter;
  final List<ChapterEvent> events;
}

/// Une el sensor, la lógica de pasos y el guardado. La pantalla lo escucha.
class StepController extends ChangeNotifier {
  StepController({
    required this.sensor,
    required this.storage,
    StepHistoryStorage? historyStorage,
    this.clock = const SystemClock(),
    this.tracker = const StepTracker(),
    this.campaign = capitulos,
    Random? random,
    this.saveDelay = const Duration(seconds: 1),
    this.dayCheckInterval = const Duration(minutes: 1),
    this.dailyBonus = dailyBonusCoins,
    this.prices = shopPrices,
    this.catalog = cosmeticCatalog,
    this.capesOpen = capeShopOpen,
    this.extrasOpen = forSofiaExtrasOpen,
    this.loadAssets,
    this.missions = const MissionEngine(missionRules),
    MissionCatalog? missionCatalog,
  }) : missionCatalog =
           missionCatalog ??
           MissionCatalog(
             campaign,
             general: generalMissions,
             generalBig: generalBigMissions,
           ),
       random = random ?? Random(),
       historyStorage = historyStorage ?? MemoryStepHistoryStorage(),
       _game = GameSave.initial(campaign.first.id);

  final StepSensor sensor;
  final GameStorage storage;

  /// Pasos de cada día, para "Mis pasos".
  final StepHistoryStorage historyStorage;
  final Clock clock;
  final StepTracker tracker;

  /// Todos los capítulos.
  final Campaign campaign;

  /// Reglas del capítulo actual.
  ChapterEngine get engine => campaign.engine(_game.chapterId);

  /// Azar para la aparición de objetos (en los tests, con semilla fija).
  final Random random;

  /// Monedas del bono del día.
  final CoinRange dailyBonus;

  final ShopPrices prices;

  /// La tienda del capítulo actual.
  Shop get shop => Shop(engine, prices);

  /// Misión del día y racha. Si es nula (algunos tests), no hay misiones.
  final MissionEngine? missions;

  /// La misión de hoy (null si todavía no hay, o sin misiones).
  DailyMission? get mission {
    final m = _game.mission.today;
    return m != null && m.date == dateKey(clock.now()) ? m : null;
  }

  /// Días seguidos con la misión cumplida.
  int get streak => _game.mission.streak;

  /// Las misiones posibles de cada etapa y capítulo.
  final MissionCatalog missionCatalog;

  /// Quién pide ayuda en la misión de hoy y para qué (null sin misión o
  /// sin plantillas).
  MissionTemplate? get missionTemplate =>
      missionCatalog.template(mission?.template);

  /// El dibujo de quien pide ayuda (null si no tiene).
  Character? get missionCharacter => missionCatalog.character(missionTemplate);

  /// La tarjeta de la misión de hoy todavía no se vio: se abre sola.
  bool get missionCardPending => mission?.seen == false;

  /// Se vio la tarjeta de la misión de hoy: no se abre sola otra vez.
  void markMissionSeen() {
    final m = mission;
    if (_disposed || m == null || m.seen) return;
    _game = _game.copyWith(
      mission: MissionState(today: m.markSeen(), streak: _game.mission.streak),
    );
    notifyListeners();
    _scheduleSave();
  }

  final _missionsDone = StreamController<MissionReward>.broadcast();

  /// Cada misión cumplida (para la notificación del celular).
  Stream<MissionReward> get missionsDone => _missionsDone.stream;

  /// Renueva la misión si empezó otro día (antes revisa con el historial
  /// los días sin abrir) y, si los pasos del día alcanzan, la da por
  /// cumplida y cobra el premio. Devuelve si cambió algo.
  bool _checkMission() {
    final engine = missions;
    if (engine == null || _disposed) return false;
    // El día de las misiones cambia después del margen de la medianoche,
    // para esperar los pasos de ayer que llegan con atraso.
    final day = dateKey(clock.now().subtract(tracker.lateGrace));
    int stepsOn(String date) => _history.days[date] ?? 0;
    final pool = missionCatalog.poolFor(_game);
    final (caught, past) = engine.catchUp(
      _game.mission,
      day,
      stepsOn,
      pool: pool,
    );
    var fresh = engine.refresh(caught, day, pool: pool);
    // Partidas de antes de la versión 9: la misión no tiene plantilla (o ya
    // no existe): sale una de donde va Sofía.
    final today = fresh.today;
    if (today != null && missionCatalog.template(today.template) == null) {
      fresh = MissionState(
        today: engine.withTemplateFrom(today, pool),
        streak: fresh.streak,
      );
    }
    final (next, reward) = engine.check(fresh, day, stepsOn(day));
    if (next == _game.mission) return false;
    var wallet = _game.wallet;
    if (past != null) {
      wallet = wallet.reward(
        past.onlyYesterday
            ? CoinNoticeKind.missionYesterday
            : CoinNoticeKind.pastMissions,
        past.coins,
        template: past.template,
      );
    }
    if (reward != null) {
      wallet = wallet.reward(
        reward.big ? CoinNoticeKind.bigMission : CoinNoticeKind.mission,
        reward.coins,
        template: reward.template,
      );
      _missionsDone.add(reward);
    }
    _game = _game.copyWith(mission: next, wallet: wallet);
    return true;
  }

  /// Lo de la tienda "Para Sofía".
  final List<Cosmetic> catalog;

  /// Si se venden las caperuzas ([capeShopOpen]); y las canciones y
  /// estéticas ([forSofiaExtrasOpen]).
  final bool capesOpen;
  final bool extrasOpen;

  /// Si se ve la pestaña "Para Sofía" (y su sección en "Mis pasos").
  bool get forSofiaOpen => capesOpen || extrasOpen;

  CosmeticShop get cosmeticShop => CosmeticShop(
    catalog,
    campaign,
    capesOpen: capesOpen,
    extrasOpen: extrasOpen,
  );

  /// Lee la lista de archivos de la app (para saber qué canciones hay). Si
  /// es nula (tests), no hay ninguno.
  final Future<Set<String>> Function()? loadAssets;

  Set<String> _assets = const {};

  /// Archivos que trae la app.
  Set<String> get assets => _assets;

  /// Sufijo de los dibujos de Sofía según el color de la caperuza ('' =
  /// lila).
  String get capeSuffix => cosmeticShop.cape(_game).suffix;

  /// La canción elegida para las etapas tranquilas, o null (aventura).
  String? get songAsset => switch (cosmeticShop.song(_game)) {
    final s? when _assets.contains(s.asset) => s.asset,
    _ => null,
  };

  /// La estética en uso.
  Look get look => cosmeticShop.look(_game);

  /// Compra algo de "Para Sofía" y lo empieza a usar. Devuelve si se pudo.
  Future<bool> buyCosmetic(String id) async {
    if (_disposed) return false;
    final next = cosmeticShop.buy(_game, id, _assets);
    if (next == null) return false;
    _game = next;
    notifyListeners();
    await _flush(); // Las monedas se guardan enseguida.
    return true;
  }

  /// Empieza a usar algo ya comprado (o gratis).
  void useCosmetic(String id) {
    if (_disposed) return;
    final next = cosmeticShop.select(_game, id);
    if (next == null || next == _game) return;
    _game = next;
    notifyListeners();
    _scheduleSave();
  }

  /// Vuelve a la música de siempre en las etapas tranquilas.
  void useDefaultSong() {
    if (_disposed || _game.cosmetics.song == null) return;
    _game = cosmeticShop.defaultSong(_game);
    notifyListeners();
    _scheduleSave();
  }

  /// Como mucho se guarda una vez por [saveDelay], para no escribir en cada paso.
  final Duration saveDelay;
  final Duration dayCheckInterval;

  GameSave _game;
  GameSave get game => _game;
  StepState get state => _game.steps;

  /// Monedas que hay para gastar.
  int get coins => _game.wallet.coins;

  /// Avisos de monedas que todavía no se mostraron.
  List<CoinNotice> get coinNotices => _game.wallet.notices;

  StepHistory _history = StepHistory();

  /// Pasos de cada día (incluido hoy).
  StepHistory get history => _history;

  /// Días del historial que cambiaron y todavía no se guardaron.
  final _unsavedDays = <String>{};

  final _events = StreamController<ChapterEvents>.broadcast();

  /// Objetos conseguidos y etapas terminadas, agrupados por cada avance.
  Stream<ChapterEvents> get events => _events.stream;

  bool _loaded = false;

  /// Ya se leyó la partida guardada.
  bool get loaded => _loaded;

  /// Ya se empezó a jugar (para "Seguir caminando" en la portada).
  bool get hasStarted => _game.playerName != null || _game.steps.totalSteps > 0;

  /// Nombre de quien juega, o null si todavía no lo escribió.
  String? get playerName => _game.playerName;

  /// Guarda el nombre que se escribió en la presentación.
  void setPlayerName(String name) {
    if (_disposed) return;
    _game = _game.copyWith(playerName: name);
    notifyListeners();
    _scheduleSave();
  }

  /// Chico, chica o "prefiero no decir"; null si todavía no se preguntó.
  Genero? get genero => _game.genero;

  void setGenero(Genero genero) {
    if (_disposed) return;
    _game = _game.copyWith(genero: genero);
    notifyListeners();
    _scheduleSave();
  }

  /// Si Sofía ya preguntó lo de los avisos en el celular.
  bool get notificationsAsked => _game.notificationsAsked;

  /// Ya se preguntó lo de los avisos: no se vuelve a preguntar.
  void markNotificationsAsked() {
    if (_disposed || _game.notificationsAsked) return;
    _game = _game.copyWith(notificationsAsked: true);
    notifyListeners();
    _scheduleSave();
  }

  /// Ya se vio la introducción del capítulo actual: no se vuelve a mostrar.
  void markIntroSeen() {
    if (_disposed || _game.introSeen) return;
    _game = _game.copyWith(introSeen: true);
    notifyListeners();
    _scheduleSave();
  }

  StepStatus _status = StepStatus.loading;
  StepStatus get status => _status;

  StreamSubscription<int>? _subscription;
  Timer? _saveTimer;
  Timer? _dayTimer;
  bool _disposed = false;

  Future<void> start() async {
    final loaded = await storage.load();
    final days = await _loadHistory();
    _assets = await _loadAssets();
    if (_disposed) return;
    _game = loaded;
    _loaded = true;
    _history = StepHistory(days);
    // Lo que ya estaba guardado del día (por ejemplo, de antes de que
    // existiera el historial) pasa al historial.
    _record(loaded.steps);
    _update(tracker.refreshDay(loaded.steps, clock.now()));
    _claimDailyBonus();
    _expireBarter();
    _checkMission();
    notifyListeners();
    await _flush();
    _dayTimer = Timer.periodic(dayCheckInterval, (_) => refreshDay());
    await _applyPermission(await sensor.requestPermission());
  }

  /// Botón "Reiniciar el juego" de "Mis pasos": borra la partida y el
  /// historial y vuelve al capítulo 1. La última lectura del sensor queda
  /// como base, para que no se sumen de golpe los pasos de antes.
  Future<void> reset() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    final old = state;
    _game = GameSave.initial(campaign.first.id).copyWith(
      steps: StepState(
        lastReading: old.lastReading,
        lastReadingAt: old.lastReadingAt,
        totalSteps: 0,
        todaySteps: 0,
        todayDate: old.todayDate,
      ),
    );
    _history = StepHistory();
    _unsavedDays.clear();
    try {
      await historyStorage.clear();
    } catch (error) {
      _log('no se pudo borrar el historial: $error');
    }
    _claimDailyBonus();
    _checkMission();
    notifyListeners();
    await storage.save(_game);
  }

  /// Botón "Dar permiso" / "Abrir ajustes".
  Future<void> askPermission() async {
    if (_status == StepStatus.permissionBlocked) {
      await sensor.openSettings();
      return; // Se vuelve a revisar al volver a la app (onResume).
    }
    await _applyPermission(await sensor.requestPermission());
  }

  /// Al volver a la app: revisar el permiso y el día.
  Future<void> onResume() async {
    refreshDay();
    if (_status == StepStatus.tracking || _status == StepStatus.noSensor) {
      return;
    }
    await _applyPermission(await sensor.checkPermission());
  }

  /// Al salir de la app: guardar lo pendiente.
  Future<void> onPause() => _flush();

  void refreshDay() {
    final next = tracker.refreshDay(state, clock.now());
    if (next != state) {
      _update(next);
      _scheduleSave();
    }
    final bonus = _claimDailyBonus();
    final left = _expireBarter();
    if (_checkMission() || bonus || left) {
      notifyListeners();
      _scheduleSave();
    }
  }

  /// A medianoche, el escarabajo que esperaba se va. Devuelve si se fue.
  bool _expireBarter() {
    if (_disposed) return false;
    final left = engine.expireBarter(_game.chapter, dateKey(clock.now()));
    if (left.events.isEmpty) return false;
    _game = _game.copyWith(chapter: left.progress);
    _events.add(ChapterEvents(engine.chapter, left.events));
    return true;
  }

  /// Acepta el trueque del escarabajo. Devuelve false si no se puede (no
  /// hay escarabajo o no alcanza lo que pide).
  Future<bool> acceptBarter() async {
    if (_disposed || !engine.canAcceptBarter(_game.chapter)) return false;
    final chapter = engine.chapter;
    final traded = engine.acceptBarter(_game.chapter, random);
    _game = campaign.moveOn(_game.copyWith(chapter: traded.progress));
    _events.add(ChapterEvents(chapter, traded.events));
    _checkMission();
    notifyListeners();
    await _flush();
    return true;
  }

  /// Cambia ramitas y hojas en la tienda de los escarabajos. Devuelve false
  /// si no se puede (no venden nada ahora o no alcanza).
  Future<bool> buyFromBeetles() async {
    if (_disposed || !engine.canBuyFromBeetles(_game.chapter)) return false;
    final chapter = engine.chapter;
    final bought = engine.buyFromBeetles(_game.chapter, random);
    _game = campaign.moveOn(_game.copyWith(chapter: bought.progress));
    _events.add(ChapterEvents(chapter, bought.events));
    _checkMission();
    notifyListeners();
    await _flush();
    return true;
  }

  /// La primera vez que se abre la app en el día (fecha local), el bono.
  /// Devuelve si se cobró.
  bool _claimDailyBonus() {
    if (_disposed) return false;
    final wallet = _game.wallet.claimDaily(
      dateKey(clock.now()),
      dailyBonus,
      random,
    );
    if (identical(wallet, _game.wallet)) return false;
    _game = _game.copyWith(wallet: wallet);
    return true;
  }

  /// Ya se mostró el aviso de monedas.
  void dismissCoinNotice(CoinNotice notice) {
    if (_disposed) return;
    final wallet = _game.wallet.dismiss(notice);
    if (identical(wallet, _game.wallet)) return;
    _game = _game.copyWith(wallet: wallet);
    notifyListeners();
    _scheduleSave();
  }

  /// Compra un objeto en la Tienda del Lobo. Devuelve lo que pasó, o null si
  /// no se pudo (no se vende o no alcanzan las monedas). Si con la compra se
  /// completa la etapa, los eventos llegan como al caminar.
  Future<Purchase?> buy(String itemId, {int count = 1}) async {
    if (_disposed) return null;
    final shop = this.shop;
    final purchase = count == 1
        ? shop.buy(_game.chapter, coins, itemId, random)
        : shop.buyMany(_game.chapter, coins, itemId, count, random);
    if (purchase == null) return null;
    _game = campaign.moveOn(
      _game.copyWith(
        chapter: purchase.progress,
        wallet: _game.wallet.spend(purchase.price),
      ),
    );
    if (purchase.events.isNotEmpty) {
      _events.add(ChapterEvents(shop.engine.chapter, purchase.events));
    }
    notifyListeners();
    await _flush(); // Las monedas se guardan enseguida.
    return purchase;
  }

  /// "Alimentar" a quien acompaña (el delfín): adelanta el tramo. Devuelve
  /// false si no se puede (no viaja o le faltan peces).
  Future<bool> feedCompanion() async {
    if (_disposed || !engine.canFeed(_game.chapter)) return false;
    final fed = engine.feed(_game.chapter);
    _game = _game.copyWith(chapter: fed.progress);
    if (fed.events.isNotEmpty) {
      _events.add(ChapterEvents(engine.chapter, fed.events));
    }
    notifyListeners();
    await _flush();
    return true;
  }

  /// Al abrir la bolsa, el número de objetos nuevos vuelve a 0.
  void markBagSeen() {
    if (_disposed || _game.chapter.unseen == 0) return;
    _game = _game.copyWith(chapter: engine.markSeen(_game.chapter));
    notifyListeners();
    _scheduleSave();
  }

  /// Se cerró la ventana de una parada del tramo: no se vuelve a mostrar.
  void markStopSeen(String stopId) {
    if (_disposed) return;
    final next = engine.markStopSeen(_game.chapter, stopId);
    if (identical(next, _game.chapter)) return;
    _game = _game.copyWith(chapter: next);
    notifyListeners();
    _scheduleSave();
  }

  /// Botón "Entrar" de la pantalla de llegada.
  void enterStage() {
    if (_disposed || !engine.needsEntering(_game.chapter)) return;
    _game = _game.copyWith(chapter: engine.enter(_game.chapter));
    notifyListeners();
    _scheduleSave();
  }

  Future<void> addDebugSteps(int steps) async {
    _update(tracker.addDebugSteps(state, steps, clock.now()));
    await _flush();
  }

  Future<void> _applyPermission(SensorPermission permission) async {
    if (_disposed) return;
    switch (permission) {
      case SensorPermission.granted:
        _listen();
      case SensorPermission.denied:
        _setStatus(StepStatus.needsPermission);
      case SensorPermission.permanentlyDenied:
        _setStatus(StepStatus.permissionBlocked);
    }
  }

  void _listen() {
    if (_subscription != null) return;
    _setStatus(StepStatus.tracking);
    _subscription = sensor.readings().listen(
      _onReading,
      onError: (Object error) {
        _log('error del sensor: $error');
        _subscription?.cancel();
        _subscription = null;
        _setStatus(StepStatus.noSensor);
      },
    );
  }

  void _onReading(int reading) {
    final (state: next, :late) = tracker.read(state, reading, clock.now());
    if (late > 0) {
      // Pasos de ayer que llegaron pasada la medianoche.
      final day = dateKey(state.lastReadingAt!);
      _history.set(day, _history.stepsOn(state.lastReadingAt!) + late);
      _unsavedDays.add(day);
    }
    _log(
      'lectura=$reading total=${next.totalSteps} hoy=${next.todaySteps} '
      '(antes: lectura=${state.lastReading})',
    );
    _update(next);
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveTimer ??= Timer(saveDelay, _flush);
  }

  Future<void> _flush() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    await storage.save(_game);
    await _saveHistory();
  }

  Future<Set<String>> _loadAssets() async {
    try {
      return await loadAssets?.call() ?? const {};
    } catch (error) {
      _log('no se pudo leer la lista de archivos: $error');
      return const {};
    }
  }

  Future<Map<String, int>> _loadHistory() async {
    try {
      return await historyStorage.load();
    } catch (error) {
      // Sin historial el juego sigue andando.
      _log('no se pudo leer el historial: $error');
      return const {};
    }
  }

  Future<void> _saveHistory() async {
    if (_unsavedDays.isEmpty) return;
    final days = {for (final d in _unsavedDays) d: _history.days[d]!};
    _unsavedDays.clear();
    try {
      await historyStorage.save(days);
    } catch (error) {
      _log('no se pudo guardar el historial: $error');
      _unsavedDays.addAll(days.keys); // Se reintenta en el próximo guardado.
    }
  }

  /// Anota en el historial los pasos del día de [steps].
  void _record(StepState steps) {
    if (steps.todayDate.isEmpty) return;
    if (_history.days[steps.todayDate] == steps.todaySteps) return;
    _history.set(steps.todayDate, steps.todaySteps);
    _unsavedDays.add(steps.todayDate);
  }

  void _update(StepState next) {
    if (_disposed || next == state) return;
    // Los pasos nuevos (reales o de debug) avanzan el capítulo.
    final delta = next.totalSteps - state.totalSteps;
    _expireBarter();
    final advance = campaign.advance(
      _game,
      delta,
      random,
      today: dateKey(clock.now()),
    );
    _game = advance.game.copyWith(steps: next);
    _record(next);
    _checkMission();
    if (advance.events.isNotEmpty) {
      _log('eventos: ${advance.events.length}');
      _events.add(ChapterEvents(advance.chapter, advance.events));
    }
    notifyListeners();
  }

  void _setStatus(StepStatus next) {
    if (_disposed || next == _status) return;
    _status = next;
    notifyListeners();
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[pasos] $message');
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _dayTimer?.cancel();
    _events.close();
    _missionsDone.close();
    if (_saveTimer != null) {
      _saveTimer!.cancel();
      storage.save(_game);
    }
    _saveHistory();
    super.dispose();
  }
}
