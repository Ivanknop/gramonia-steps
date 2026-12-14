// Capítulo 3 en pantalla: sin Lobo, escarabajos y pistas.
import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart' hide StepState;
import 'package:rpg/data/chapter3.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/data/textos.dart' as t;
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/wallet.dart';
import 'package:rpg/ui/bag.dart';
import 'package:rpg/ui/home_screen.dart';
import 'package:rpg/ui/my_steps_screen.dart';
import 'package:rpg/ui/shop_screen.dart';
import 'package:rpg/ui/step_controller.dart';

import '../fakes/fake_random.dart';
import '../fakes/fakes.dart';
import '../fakes/widgets.dart';

void main() {
  late FakeStorage storage;
  late FakeClock clock;

  const offer = BarterOffer(
    item: 'antorcha',
    cost: {'ramita': 2, 'hoja': 2},
    date: '2026-12-10',
  );

  /// En las cuevas del capítulo 3, ya adentro, con [inventory].
  void atCaves({Map<String, int> inventory = const {}, BarterOffer? barter}) {
    storage.saved = storage.saved.startChapter(
      chapter3.id,
      ChapterProgress(
        stageIndex: 3,
        stepsInStage: 3000,
        inventory: inventory,
        found: inventory,
        sinceLast: const {},
        barter: barter,
      ),
    );
  }

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 10, 10));
    storage = FakeStorage();
    storage.saved = storage.saved.copyWith(
      playerName: 'Regi',
      genero: Genero.chica,
      notificationsAsked: true,
      wallet: const Wallet(
        coins: 6000,
        dailyBonusDate: '2026-12-10',
        welcomeBonusPaid: true,
      ),
    );
  });

  Future<StepController> make() async {
    final c = StepController(
      sensor: FakeSensor(),
      storage: storage,
      clock: clock,
      random: FixedRandom(1),
      saveDelay: Duration.zero,
      dailyBonus: CoinRange.none,
      missions: null,
      capesOpen: capeShopOpen,
      extrasOpen: forSofiaExtrasOpen,
    );
    await c.start();
    return c;
  }

  Future<StepController> showHome(WidgetTester tester) async {
    tall(tester);
    final c = await make();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(controller: c, showDebug: false)),
    );
    await tester.pump();
    return c;
  }

  testWidgets('sin Lobo: no hay tienda, y "Para Sofía" se abre desde Mis '
      'pasos', (tester) async {
    atCaves();
    await showHome(tester);
    expect(find.byKey(const ValueKey('shop-card')), findsNothing);

    final c = await make();
    addTearDown(c.dispose);
    await tester.pumpWidget(MaterialApp(home: MyStepsScreen(controller: c)));
    await tester.pumpAndSettle();
    final open = find.byKey(const ValueKey('open-for-sofia'));
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.byType(ShopScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('shop-tabs')), findsNothing);
    expect(find.text(t.paraSofiaSinTienda), findsOneWidget);
    final verde = capeColors.firstWhere((x) => x.suffix == 'verde');
    expect(find.text(verde.name), findsOneWidget);
    final buy = find.descendant(
      of: find.byKey(ValueKey('cosmetic-${verde.id}')),
      matching: find.text(t.Strings.shopPrice(capePrice)),
    );
    await tester.ensureVisible(buy);
    await tester.tap(buy);
    await tester.pumpAndSettle();
    expect(c.capeSuffix, 'verde');
    expect(c.coins, 6000 - capePrice);
  });

  testWidgets('el escarabajo espera en su tarjeta y se acepta el trueque', (
    tester,
  ) async {
    atCaves(inventory: {'ramita': 3, 'hoja': 2}, barter: offer);
    final c = await showHome(tester);
    expect(find.byKey(const ValueKey('barter-card')), findsOneWidget);
    expect(find.textContaining('2 ramitas y 2 hojas'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('barter-accept')));
    await tester.pump();
    expect(c.game.chapter.count('antorcha'), 1);
    expect(c.game.chapter.count('ramita'), 1);
    expect(c.game.chapter.barter, isNull);
    await tester.pump();
    expect(find.byKey(const ValueKey('barter-card')), findsNothing);
  });

  testWidgets('en las cuevas, la tienda de los escarabajos cambia fuego: con '
      'el palo, una antorcha', (tester) async {
    atCaves(inventory: {'palo_antorcha': 1, 'ramita': 3, 'hoja': 2});
    final c = await showHome(tester);
    expect(find.byKey(const ValueKey('beetle-shop')), findsOneWidget);
    expect(find.text(t.tiendaFuego), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('beetle-buy')));
    await tester.pump();
    expect(c.game.chapter.count('antorcha'), 1);
    expect(c.game.chapter.count('fuego'), 0);
    expect(c.game.chapter.count('palo_antorcha'), 0);
    expect(c.game.chapter.count('ramita'), 0);
  });

  testWidgets('la práctica que espera dice cuánto ánimo hace falta', (
    tester,
  ) async {
    storage.saved = storage.saved.startChapter(
      chapter3.id,
      const ChapterProgress(
        stageIndex: 7,
        stepsInStage: 2 * 2700,
        inventory: {
          'practica_miedo_volar': 1,
          'animo': 1,
          'pluma_en_su_lugar': 2,
        },
        found: {'practica_miedo_volar': 1, 'animo': 1, 'pluma_en_su_lugar': 2},
        sinceLast: {},
      ),
    );
    await showHome(tester);
    expect(
      find.text(
        '${t.practicaAbrirAlasEspera}\n'
        '${t.Strings.neededCount(t.animo.nombre, 2)}',
      ),
      findsOneWidget,
    );
    expect(t.Strings.neededCount(t.animo.nombre, 2), 'Ánimo necesario: 2');
  });

  testWidgets('sin lo que pide, el botón no se puede tocar', (tester) async {
    atCaves(inventory: {'ramita': 1}, barter: offer);
    await showHome(tester);
    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('barter-accept')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a medianoche se va, con su aviso', (tester) async {
    atCaves(barter: offer);
    final c = await showHome(tester);
    expect(find.byKey(const ValueKey('barter-card')), findsOneWidget);
    clock.time = DateTime(2026, 12, 11, 0, 5);
    c.refreshDay();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(c.game.chapter.barter, isNull);
    expect(find.text(chapter3.barter!.texto.seVa), findsOneWidget);
  });

  testWidgets('al abrir otro día, el escarabajo de ayer ya no está', (
    tester,
  ) async {
    atCaves(barter: offer);
    clock.time = DateTime(2026, 12, 12, 9);
    final c = await make();
    addTearDown(c.dispose);
    expect(c.game.chapter.barter, isNull);
  });

  testWidgets('la Bolsa muestra las pistas: lo que supone Sofía', (
    tester,
  ) async {
    atCaves(inventory: {'dibujo_barco': 1});
    tall(tester);
    final c = await make();
    addTearDown(c.dispose);
    await tester.pumpWidget(MaterialApp(home: BagScreen(controller: c)));
    await tester.pumpAndSettle();
    expect(find.text(t.capitulo3.pistas!), findsOneWidget);
    // Destrabadas: la pluma negra y las huellas (etapas terminadas) y el
    // barco. Las otras 5, todavía no.
    expect(find.text(t.pistaBarcoAntes), findsOneWidget);
    expect(find.text(t.pistaPlumaNegraAntes), findsOneWidget);
    expect(find.text(t.pistaHuellasAntes), findsOneWidget);
    expect(find.text(t.pistaBarcoDespues), findsNothing);
    expect(find.text(t.pistaBloqueada), findsNWidgets(5));
  });
}
