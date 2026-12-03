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
    asset: 'assets/music/tienda/prueba.ogg',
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
    expect(capes(g), {''});
    expect(shop.visible(g, const {}).whereType<Look>().map((l) => l.id), [
      'estetica_clasica',
      'estetica_navidad',
      'estetica_halloween',
    ]);
  });

  test('cada color aparece al llegar a la isla de su color', () {
    expect(capes(inCap2('hacia_isla_roja', 2999)), {''});
    expect(capes(inCap2('hacia_isla_roja', 3000)), {'', 'roja'});
    expect(capes(inCap2('isla_naranja', 9999)), {'', 'roja'});
    expect(capes(inCap2('isla_naranja', 10000)), {'', 'roja', 'naranja'});
    expect(capes(inCap2('isla_amarilla', 14000)), hasLength(4));
    // La verde, al pasar por la parada de la Isla Verde.
    expect(capes(inCap2('isla_celeste', 19999)), hasLength(4));
    expect(capes(inCap2('isla_celeste', 20000)), contains('verde'));
    expect(capes(inCap2('isla_celeste', 40000)), contains('celeste'));
    expect(capes(inCap2('isla_azul', 10000)), {
      '',
      'roja',
      'naranja',
      'amarilla',
      'verde',
      'celeste',
      'azul',
    });
    expect(capes(inCap2('ultima_travesia', 0)), hasLength(7));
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

  test('no se puede comprar lo que no aparece ni sin monedas', () {
    expect(shop.buy(rich(), 'caperuza_roja', const {}), isNull);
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
