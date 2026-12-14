import 'package:rpg/data/capitulos.dart';
import 'package:rpg/data/chapter2.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/cosmetics.dart';
import 'package:rpg/logic/game_save.dart';
import 'package:rpg/logic/wallet.dart';
import 'package:test/test.dart';

void main() {
  const shop = CosmeticShop(cosmeticCatalog, capitulos);
  const song = ShopSong(
    id: 'cancion_prueba',
    name: 'Prueba',
    price: songPrice,
    asset: 'assets/musica/tienda/prueba.ogg',
  );
  const withSong = CosmeticShop([...cosmeticCatalog, song], capitulos);

  GameSave rich([int coins = 9000]) =>
      const GameSave.initial('cap1').copyWith(wallet: Wallet(coins: coins));

  /// En el capítulo 2, en la etapa [stageId] con [steps] pasos.
  GameSave inCap2(String stageId, int steps, {Set<String> stops = const {}}) {
    final i = chapter2.stages.indexWhere((s) => s.id == stageId);
    return rich().startChapter(
      'cap2',
      ChapterProgress(
        stageIndex: i,
        stepsInStage: steps,
        inventory: const {},
        sinceLast: const {},
        stopsSeen: stops,
      ),
    );
  }

  Set<String> capes(GameSave g) => {
    for (final c in shop.visible(g, const {}).whereType<CapeColor>()) c.suffix,
  };

  test('al empezar: la caperuza lila, la estética clásica y nada más', () {
    final g = rich();
    expect(shop.cape(g).id, 'caperuza_lila');
    expect(shop.cape(g).suffix, '');
    expect(shop.look(g).id, 'estetica_clasica');
    expect(shop.song(g), isNull);
    expect(capes(g), hasLength(7)); // Todos los colores, desde el principio.
    expect(shop.visible(g, const {}).whereType<Look>().map((l) => l.id), [
      'estetica_clasica',
      'estetica_navidad',
      'estetica_halloween',
    ]);
  });

  test('todos los colores se venden desde el principio (1.3.1)', () {
    const all = {'', 'roja', 'naranja', 'amarilla', 'verde', 'celeste', 'azul'};
    expect(capes(rich()), all);
    expect(capes(inCap2('isla_azul', 10000)), all);
    final g = shop.buy(rich(), 'caperuza_azul', const {})!;
    expect(shop.cape(g).suffix, 'azul');
  });

  group('algo que aparece más adelante (Unlock)', () {
    const late = CapeColor(
      id: 'caperuza_prueba',
      name: 'Prueba',
      price: capePrice,
      unlock: ArrivedUnlock('cap2', 'isla_naranja'),
      suffix: 'prueba',
      swatch: 0,
    );
    const atStop = CapeColor(
      id: 'caperuza_parada',
      name: 'Parada',
      price: capePrice,
      unlock: StopUnlock('cap2', 'isla_verde'),
      suffix: 'parada',
      swatch: 0,
    );
    const lateShop = CosmeticShop([
      ...cosmeticCatalog,
      late,
      atStop,
    ], capitulos);
    bool sees(GameSave g, Cosmetic c) =>
        lateShop.visible(g, const {}).contains(c);

    test('al llegar a la etapa', () {
      expect(sees(rich(), late), isFalse);
      expect(sees(inCap2('isla_naranja', 9999), late), isFalse);
      expect(sees(inCap2('isla_naranja', 10000), late), isTrue);
      expect(sees(inCap2('isla_azul', 0), late), isTrue);
      expect(lateShop.buy(rich(), late.id, const {}), isNull);
    });

    test('al pasar por la parada', () {
      expect(sees(inCap2('isla_celeste', 19999), atStop), isFalse);
      expect(sees(inCap2('isla_celeste', 20000), atStop), isTrue);
    });
  });

  test('con las canciones y estéticas cerradas, solo las caperuzas', () {
    const capesOnly = CosmeticShop(
      [...cosmeticCatalog, song],
      capitulos,
      extrasOpen: false,
    );
    final visible = capesOnly.visible(rich(), {song.asset});
    expect(visible.whereType<CapeColor>(), hasLength(7));
    expect(visible.whereType<Look>(), isEmpty);
    expect(visible.whereType<ShopSong>(), isEmpty);
    expect(capesOnly.buy(rich(), 'estetica_navidad', const {}), isNull);
    expect(capesOnly.buy(rich(), song.id, {song.asset}), isNull);
    expect(capesOnly.buy(rich(), 'caperuza_roja', const {}), isNotNull);
    // La estética de siempre sigue andando.
    expect(capesOnly.look(rich()).id, 'estetica_clasica');
  });

  test('comprar: se pagan las monedas, queda para siempre y se usa', () {
    final g = shop.buy(inCap2('mapa_arcoiris', 0), 'caperuza_roja', const {})!;
    expect(g.wallet.coins, 9000 - capePrice);
    expect(g.cosmetics.owned, {'caperuza_roja'});
    expect(shop.cape(g).suffix, 'roja');
    // Volver a la lila (gratis) y otra vez a la roja, sin pagar.
    final lila = shop.select(g, 'caperuza_lila')!;
    expect(shop.cape(lila).suffix, '');
    final again = shop.select(lila, 'caperuza_roja')!;
    expect(again.wallet.coins, 9000 - capePrice);
    expect(shop.buy(again, 'caperuza_roja', const {}), isNull);
  });

  test('no se puede comprar sin monedas ni usar lo que no se compró', () {
    expect(shop.buy(rich(capePrice - 1), 'caperuza_roja', const {}), isNull);
    expect(shop.select(rich(), 'caperuza_roja'), isNull);
    expect(shop.buy(rich(lookPrice - 1), 'estetica_navidad', const {}), isNull);
    final g = shop.buy(rich(lookPrice), 'estetica_navidad', const {})!;
    expect(g.wallet.coins, 0);
    expect(shop.look(g).decoration, LookDecoration.snow);
  });

  test('una canción solo se ofrece si su archivo está en la app', () {
    expect(withSong.visible(rich(), const {}), isNot(contains(song)));
    final assets = {song.asset};
    expect(withSong.visible(rich(), assets), contains(song));
    final g = withSong.buy(rich(), song.id, assets)!;
    expect(withSong.song(g), song);
    expect(withSong.song(withSong.defaultSong(g)), isNull);
  });

  test('se guarda y se vuelve a leer', () {
    final g = shop.buy(rich(), 'estetica_halloween', const {})!;
    final read = GameSave.decode(
      g.encode(),
      campaign: capitulos,
      welcomeBonus: welcomeBonus,
    );
    expect(read.cosmetics, g.cosmetics);
    expect(shop.look(read).id, 'estetica_halloween');
  });

  test(
    'una partida sin tienda estética (versión 8 de antes) arranca de cero',
    () {
      const v8 =
          '{"version":8,'
          '"steps":{"lastReading":1000,"totalSteps":5000,"todaySteps":200,'
          '"todayDate":"2026-12-02","lastReadingAt":"2026-12-02T10:00:00.000"},'
          '"chapterId":"cap1",'
          '"chapters":{"cap1":{"stageIndex":1,"stepsInStage":300,'
          '"inventory":{"flor_amarilla":15},"sinceLast":{},'
          '"found":{"flor_amarilla":15},"unseen":0,"entered":true}},'
          '"player":{"name":"Regi","introsSeen":["cap1"],"gender":"chica",'
          '"notificationsAsked":true},'
          '"wallet":{"coins":300,"dailyBonusDate":"2026-12-02",'
          '"welcomeBonusPaid":true,"notices":[]}}';
      final g = GameSave.decode(
        v8,
        campaign: capitulos,
        welcomeBonus: welcomeBonus,
      );
      expect(g.cosmetics, CosmeticState.initial);
      expect(g.chapter.stageIndex, 1);
      expect(g.wallet.coins, 300);
    },
  );

  test('si lo elegido ya no existe, se usa lo de siempre', () {
    final g = rich().copyWith(
      cosmetics: const CosmeticState(cape: 'caperuza_dorada', look: 'nada'),
    );
    expect(shop.cape(g).id, 'caperuza_lila');
    expect(shop.look(g).id, 'estetica_clasica');
  });
}
