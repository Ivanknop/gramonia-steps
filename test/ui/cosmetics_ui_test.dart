import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide StepState;
import 'package:rpg/app.dart';
import 'package:rpg/data/chapter1.dart';
import 'package:rpg/data/chapter2.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/data/textos.dart' as t;
import 'package:rpg/data/textos.dart' show Strings;
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/cosmetics.dart';
import 'package:rpg/logic/music.dart';
import 'package:rpg/logic/story.dart';
import 'package:rpg/logic/wallet.dart';
import 'package:rpg/ui/look_overlay.dart';
import 'package:rpg/ui/music_controller.dart';
import 'package:rpg/ui/my_steps_screen.dart';
import 'package:rpg/ui/shop_screen.dart';
import 'package:rpg/ui/step_controller.dart';
import 'package:rpg/ui/widgets.dart';

import '../fakes/fake_random.dart';
import '../fakes/fakes.dart';

void main() {
  late FakeStorage storage;

  const song = ShopSong(
    id: 'cancion_prueba',
    name: 'Canción de prueba',
    price: songPrice,
    asset: 'assets/music/tienda/prueba.ogg',
  );

  /// Pantalla alta, para que entre toda la tienda.
  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> tapBuy(WidgetTester tester, String id, int price) async {
    final button = find.descendant(
      of: find.byKey(ValueKey('cosmetic-$id')),
      matching: find.text(Strings.shopPrice(price)),
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    await tester.pump();
  }

  setUp(() {
    storage = FakeStorage();
    storage.saved = storage.saved.copyWith(
      playerName: 'Regi',
      introSeen: true,
      genero: Genero.chica,
      notificationsAsked: true,
      wallet: const Wallet(
        coins: 6000,
        dailyBonusDate: '2026-12-02',
        welcomeBonusPaid: true,
      ),
    );
  });

  /// En el capítulo 2, ya en la Isla Roja (la caperuza roja aparece).
  void atIslaRoja() {
    storage.saved = storage.saved.startChapter(
      chapter2.id,
      const ChapterProgress(
        stageIndex: 1,
        stepsInStage: 0,
        inventory: {},
        sinceLast: {},
      ),
    );
  }

  Future<StepController> make({
    List<Cosmetic>? catalog,
    bool start = true,
    bool capes = true,
    bool extras = true,
  }) async {
    final c = StepController(
      sensor: FakeSensor(),
      storage: storage,
      clock: FakeClock(DateTime(2026, 12, 2, 10)),
      random: FixedRandom(0),
      saveDelay: Duration.zero,
      catalog: catalog ?? cosmeticCatalog,
      capesOpen: capes,
      extrasOpen: extras,
      loadAssets: () async => {song.asset},
    );
    if (start) await c.start();
    return c;
  }

  Future<StepController> showShop(WidgetTester tester) async {
    tall(tester);
    final c = await make();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ShopScreen(controller: c, random: FixedRandom(0)),
      ),
    );
    await tester.tap(find.text(t.tiendaParaSofia));
    await tester.pumpAndSettle();
    return c;
  }

  testWidgets('cerrada del todo, no se ve ni en la tienda ni en Mis pasos', (
    tester,
  ) async {
    tall(tester);
    atIslaRoja();
    final c = await make(capes: false, extras: false);
    addTearDown(c.dispose);
    await c.buyCosmetic('caperuza_roja'); // No se puede: está cerrada.
    expect(c.capeSuffix, '');
    await tester.pumpWidget(
      MaterialApp(
        home: ShopScreen(controller: c, random: FixedRandom(0)),
      ),
    );
    expect(find.byKey(const ValueKey('shop-tabs')), findsNothing);
    expect(find.text(t.tiendaParaSofia), findsNothing);
    await tester.pumpWidget(MaterialApp(home: MyStepsScreen(controller: c)));
    expect(find.text(t.misPasosParaSofia), findsNothing);
  });

  testWidgets('como en la 1.3.1: solo las caperuzas, todas desde el '
      'principio', (tester) async {
    expect(capeShopOpen, isTrue);
    expect(forSofiaExtrasOpen, isFalse);
    tall(tester);
    final c = await make(capes: capeShopOpen, extras: forSofiaExtrasOpen);
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ShopScreen(controller: c, random: FixedRandom(0)),
      ),
    );
    await tester.tap(find.text(t.tiendaParaSofia));
    await tester.pumpAndSettle();
    // En el capítulo 1, todos los colores; nada de estéticas ni canciones.
    for (final cape in capeColors) {
      expect(find.text(cape.name), findsOneWidget, reason: cape.id);
    }
    expect(find.text(t.tiendaCaperuzasPronto), findsNothing);
    expect(find.text(t.tiendaEsteticas), findsNothing);
    expect(find.text(t.esteticaNavidad), findsNothing);
    expect(find.text(t.tiendaCanciones), findsNothing);
    await tapBuy(tester, 'caperuza_verde', capePrice);
    expect(c.capeSuffix, 'verde');
    // En "Mis pasos": elegir la caperuza, pero no la música ni la estética.
    await tester.pumpWidget(MaterialApp(home: MyStepsScreen(controller: c)));
    await tester.pumpAndSettle();
    expect(find.text(t.misPasosParaSofia), findsOneWidget);
    expect(find.text(t.misPasosCaperuza), findsOneWidget);
    expect(find.text(t.misPasosCancion), findsNothing);
    expect(find.text(t.misPasosEstetica), findsNothing);
  });

  testWidgets('"Para la etapa" sigue igual; "Para Sofía", lo estético', (
    tester,
  ) async {
    final c = await make();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ShopScreen(controller: c, random: FixedRandom(0)),
      ),
    );
    expect(find.byKey(const ValueKey('shop-tabs')), findsOneWidget);
    expect(
      find.text(Strings.coinsHowTo(c.engine.chapter.texto.moneda)),
      findsOneWidget,
    );
    await tester.tap(find.text(t.tiendaParaSofia));
    await tester.pumpAndSettle();
    expect(find.text(t.tiendaEsteticaAviso), findsOneWidget);
    // Lila en uso; las otras caperuzas, a la venta desde el principio.
    expect(find.text(t.caperuzaLila), findsOneWidget);
    expect(find.text(t.caperuzaRoja), findsOneWidget);
    expect(find.text(t.tiendaCaperuzasPronto), findsNothing);
    expect(find.text(t.esteticaNavidad), findsOneWidget);
  });

  testWidgets('al comprar, el Lobo lo comenta y se usa enseguida', (
    tester,
  ) async {
    final c = await showShop(tester);
    await tapBuy(tester, 'estetica_navidad', lookPrice);
    expect(c.coins, 6000 - lookPrice);
    expect(c.look.id, 'estetica_navidad');
    expect(storage.saved.cosmetics.owned, {'estetica_navidad'});
    expect(
      find.textContaining(t.loboEstetica.first.split('{objeto}').last),
      findsOneWidget,
    );
  });

  testWidgets('en el capítulo 2: la caperuza roja, con el Lobo-Caballito', (
    tester,
  ) async {
    atIslaRoja();
    final c = await showShop(tester);
    expect(
      find.text(chapter2.character('lobo_caballito').name),
      findsOneWidget,
    );
    expect(find.text(t.caperuzaRoja), findsOneWidget);
    await tapBuy(tester, 'caperuza_roja', capePrice);
    expect(c.capeSuffix, 'roja');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('cosmetic-caperuza_roja')),
        matching: find.text(t.tiendaEnUso),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Se ve desde lejos en el mar'), findsOneWidget);
  });

  testWidgets('sin monedas, avisa cuántas faltan', (tester) async {
    storage.saved = storage.saved.copyWith(
      wallet: const Wallet(coins: 200, dailyBonusDate: '2026-12-02'),
    );
    final c = await showShop(tester);
    await tapBuy(tester, 'estetica_halloween', lookPrice);
    expect(c.coins, 200);
    expect(
      find.textContaining(Strings.formatNumber(lookPrice - 200)),
      findsOneWidget,
    );
  });

  testWidgets('la canción de prueba se ofrece si su archivo está', (
    tester,
  ) async {
    final c = await make(catalog: [...cosmeticCatalog, song]);
    addTearDown(c.dispose);
    expect(c.cosmeticShop.visible(c.game, c.assets), contains(song));
    expect(await c.buyCosmetic(song.id), isTrue);
    expect(c.songAsset, song.asset);
  });

  testWidgets('en "Mis pasos" se elige entre lo comprado', (tester) async {
    tall(tester);
    atIslaRoja();
    // Otra canción (con el mismo archivo, que es el que hay en la prueba).
    const song2 = ShopSong(
      id: 'cancion_prueba_2',
      name: 'Otra canción de prueba',
      price: songPrice,
      asset: 'assets/music/tienda/prueba.ogg',
    );
    final c = await make(catalog: [...cosmeticCatalog, song, song2]);
    addTearDown(c.dispose);
    await tester.pumpWidget(MaterialApp(home: MyStepsScreen(controller: c)));
    // Sin nada comprado, no hay nada para elegir.
    expect(find.text(t.misPasosParaSofia), findsNothing);
    await c.buyCosmetic('caperuza_roja');
    await c.buyCosmetic(song.id);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('choose-caperuza_lila')));
    await tester.pump();
    expect(c.capeSuffix, '');
    // La música: una fila con la que suena; al tocarla, la tarjeta.
    final row = find.byKey(const ValueKey('choose-song'));
    expect(
      find.descendant(of: row, matching: find.text(song.name)),
      findsOneWidget,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('choose-aventura')), findsOneWidget);
    expect(find.byKey(ValueKey('choose-${song2.id}')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('choose-aventura')));
    await tester.pumpAndSettle();
    // Elegida, la tarjeta se cierra.
    expect(find.byKey(const ValueKey('choose-aventura')), findsNothing);
    expect(c.songAsset, isNull);
    expect(
      find.descendant(of: row, matching: find.text(t.cancionAventura)),
      findsOneWidget,
    );
    // Al comprar otra, se suma a la lista.
    await c.buyCosmetic(song2.id);
    await c.buyCosmetic('caperuza_roja');
    await tester.pump();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('choose-${song2.id}')), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('choose-${song.id}')));
    await tester.pumpAndSettle();
    expect(c.game.cosmetics.song, song.id);
  });

  testWidgets('con otro color, los dibujos de Sofía usan su versión', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CapeScope(
          suffix: 'roja',
          characters: capeCharacters,
          child: Row(
            children: [
              GameImage.of(chapter1.character('caperucita'), size: 80),
              GameImage.of(chapter1.character('papa'), size: 80),
              GameImage.of(
                chapter1.character('caperucita_sin_caperuza'),
                size: 80,
              ),
            ],
          ),
        ),
      ),
    );
    final names = tester
        .widgetList<Image>(find.byType(Image))
        .map((i) => (i.image as AssetImage).assetName)
        .toList();
    expect(names, [
      'assets/characters/caperucita_animada_roja.webp',
      'assets/characters/papa.webp',
      'assets/characters/caperucita_sin_caperuza.webp',
    ]);
  });

  testWidgets('si falta el dibujo de un color, se ve el lila', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CapeScope(
          suffix: 'dorada',
          characters: capeCharacters,
          child: GameImage.character(
            chapter1.character('sofia_preocupada').image,
            size: 80,
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Durations.long2));
    await tester.pump();
    final names = tester
        .widgetList<Image>(find.byType(Image))
        .map((i) => (i.image as AssetImage).assetName);
    expect(names, contains('assets/characters/sofia_preocupada.webp'));
    expect(find.byKey(const ValueKey('missing-art')), findsNothing);
  });

  testWidgets('la estética cambia los colores y suma su adorno', (
    tester,
  ) async {
    // La app lo arranca y lo cierra.
    final c = await make(start: false);
    await tester.pumpWidget(GramoniaApp(controller: c));
    await tester.pump();
    await tester.pump();
    expect(find.byType(LookOverlay), findsNothing);
    final before = Theme.of(tester.element(find.byType(Scaffold).first))
        .colorScheme
        .primary;
    await c.buyCosmetic('estetica_halloween');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('look-bats')), findsOneWidget);
    final after = Theme.of(tester.element(find.byType(Scaffold).first))
        .colorScheme
        .primary;
    expect(after, isNot(before));
    // Volver a la clásica saca el adorno.
    c.useCosmetic('estetica_clasica');
    await tester.pump();
    expect(find.byType(LookOverlay), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test(
    'la canción elegida reemplaza a "aventura", no a la de tensión',
    () async {
      final player = FakeMusicPlayer();
      final c = await make(catalog: [...cosmeticCatalog, song]);
      final music = MusicController(
        player: player,
        steps: c,
        silentMode: FakeSilentMode(),
        prefs: FakeMusicPrefs(),
      );
      await music.start();
      music.setScene(MusicScene.game);
      await pumpEventQueue();
      expect(player.calls.last, 'play:${musicAssets[MusicTrack.aventura]}');
      await c.buyCosmetic(song.id);
      await pumpEventQueue();
      expect(player.calls.last, 'play:${song.asset}');
      expect(music.playing, MusicTrack.aventura);
      c.useDefaultSong();
      await pumpEventQueue();
      expect(player.calls.last, 'play:${musicAssets[MusicTrack.aventura]}');
      music.dispose();
      c.dispose();
    },
  );
}
