/// Cifras del Capítulo 1. Para ajustar el juego, cambiar acá.
///
/// - Los textos están en lib/data/textos.dart.
/// - Las reglas están en docs/diseno.md. Si se cambian números, repetir la
///   simulación: `dart run tool/simulate.dart`.
/// - Los `id` se guardan en el celular: no cambiarlos sin migrar la partida.
/// - test/data/chapter1_test.dart verifica que todo lo que pide cada etapa
///   tenga una forma de aparecer y que no falte ningún texto.
library;

import '../logic/chapter.dart';
import '../logic/music.dart';
import '../logic/shop.dart';
import '../logic/wallet.dart';
import 'textos.dart' as t;

/// Pasos que suma el botón de debug.
const int debugStepBonus = 1000;

/// Tope de pasos por día transcurrido desde la última lectura del sensor.
/// Si una lectura trae más que eso de golpe, se considera absurda: no se suma
/// y solo se toma como base nueva. Como depende del tiempo, no se pierden
/// pasos reales si la app no se abre por varios días.
const int maxStepsPerDay = 30000;

/// Archivo de cada tema (loops de tool/make_loops.py).
const musicAssets = {
  MusicTrack.intro: 'assets/music/intro.ogg',
  MusicTrack.aventura: 'assets/music/aventura.ogg',
  MusicTrack.tension: 'assets/music/tension.ogg',
  MusicTrack.finale: 'assets/music/final.ogg',
};

/// Volumen de la música (1 = el volumen multimedia del celular).
const double musicVolume = 0.5;

/// Fundido al cambiar de tema.
const musicFade = Duration(milliseconds: 1500);

// ── Monedas y Tienda del Lobo ───────────────────────────────────────────
// Al cambiar estos números, repetir la simulación (también calcula cuánto
// se ahorra quien compra todo lo que puede).

/// Monedas en cada tirada al azar en la que no sale el objeto, mientras a la
/// etapa le falte algo.
const missCoins = CoinRange(6, 25);

/// Bono del día: la primera vez que se abre la app en el día.
const dailyBonusCoins = CoinRange(35, 78);

/// Bono de bienvenida a la 1.2.0 (solo partidas de antes, una vez): 20
/// monedas por cada 500 pasos ya caminados, redondeado hacia abajo.
const welcomeBonus = WelcomeBonus(coins: 20, everySteps: 500);

/// Precios de la Tienda del Lobo, según cuántos de ese objeto pide la etapa.
const shopPrices = ShopPrices([
  // 10 o más (las flores: 15 amarillas, 10 lilas).
  PriceTier(moreThan: 9, price: 300),
  // De 6 a 9.
  PriceTier(moreThan: 5, price: 600),
  // Menos de 6 (piezas del acertijo, ofrendas, bienes del barco).
  PriceTier(moreThan: 0, price: 1200),
]);

/// Bienes del barco: se compran con el botón de la etapa (y en la tienda),
/// a este precio cada uno.
const goodsPrice = 20;

/// Quién atiende la tienda y dónde.
const shopkeeper = 'lobo';
const shopBackground = 'assets/backgrounds/tienda.webp';

// ── Mapa de las caminatas ───────────────────────────────────────────────
// Dónde queda cada lugar en assets/backgrounds/walking.webp, como fracción
// del dibujo (x: 0 izquierda, 1 derecha; y: 0 arriba, 1 abajo). Mientras se
// camina, una cruz va de un lugar al otro según los pasos del tramo.

/// Ancho / alto del dibujo del mapa (768 × 1376), para ubicar la cruz.
const mapAspectRatio = 768 / 1376;

const _campoCaperucitas = MapPoint(0.85, 0.53); // Las casitas lilas.
const _arbolMagico = MapPoint(0.51, 0.47); // Las raíces del Árbol.
const _bosqueMagico = MapPoint(0.25, 0.53); // El laberinto de agua.
const _muelle = MapPoint(0.62, 0.83); // Los barcos.
const _montanaDragon = MapPoint(0.72, 0.18); // La cumbre nevada.
const _ciudad = MapPoint(0.53, 0.75); // El pueblo amurallado.

const _ofrendas = ['piedra_fuego', 'agua_cascada', 'escama', 'flor_nubes'];
const _bienes = ['madera', 'clavos', 'cuerdas', 'bandera', 'ancla'];

const chapter1 = Chapter(
  name: t.capitulo1,
  walkingBackground: 'assets/backgrounds/walking.webp',
  // La Isla Negra (el barco frente a la isla de Mututu).
  islandBackground: 'assets/backgrounds/isla_negra.webp',
  walkingCharacter: 'caperucita_espalda',
  coinsPerMiss: missCoins,
  characters: [
    Character(id: 'caperucita_sin_caperuza', name: t.sofia),
    // Sofía saluda en los diálogos.
    Character(id: 'caperucita', name: t.sofia, animation: 'caperucita_animada'),
    // Sofía preocupada, frente a la tormenta en el Muelle.
    Character(id: 'sofia_preocupada', name: t.sofia),
    // Sofía caminando, en los tramos de caminata.
    Character(
      id: 'caperucita_espalda',
      name: t.sofia,
      animation: 'sofia_caminando',
    ),
    Character(
      id: 'hada_madrina',
      name: t.hadaMadrina,
      animation: 'hada_madrina_animada',
    ),
    Character(id: 'rocanon', name: t.rocanon, animation: 'rocanon_animado'),
    Character(id: 'hormigas', name: t.hormigas),
    Character(id: 'dragones', name: t.dragones),
    Character(id: 'papa', name: t.papa),
    // Atiende la Tienda del Lobo.
    Character(id: 'lobo', name: t.lobo, animation: 'lobo_animado'),
  ],
  items: [
    // Etapa 1.
    ItemType(id: 'flor_amarilla', texto: t.florAmarilla),
    // Etapa 2.
    ItemType(id: 'flor_lila', texto: t.florLila),
    // Etapa 3.
    ItemType(id: 'semilla_fuego', texto: t.semillaFuego),
    ItemType(id: 'semilla_agua', texto: t.semillaAgua),
    ItemType(id: 'semilla_hielo', texto: t.semillaHielo),
    // Etapa 4.
    ItemType(id: 'pieza_hoja', texto: t.piezaHoja),
    ItemType(id: 'pieza_gota', texto: t.piezaGota),
    ItemType(id: 'pieza_piedra', texto: t.piezaPiedra),
    ItemType(id: 'pieza_sol', texto: t.piezaSol),
    ItemType(id: 'pieza_luna', texto: t.piezaLuna),
    ItemType(id: 'pieza_estrella', texto: t.piezaEstrella),
    // Etapa 5.
    ItemType(id: 'pista', texto: t.pista),
    // Etapa 6.
    ItemType(id: 'gema', texto: t.gema, notify: false),
    ItemType(id: 'piedra_fuego', texto: t.piedraFuego),
    ItemType(id: 'agua_cascada', texto: t.aguaCascada),
    ItemType(id: 'escama', texto: t.escama),
    ItemType(id: 'flor_nubes', texto: t.florNubes),
    // Etapa 7.
    ItemType(id: 'farol_luciernagas', texto: t.farol),
    ItemType(id: 'manta', texto: t.manta),
    ItemType(id: 'pan', texto: t.pan),
    ItemType(id: 'mermelada', texto: t.mermelada),
    // Etapa 8.
    ItemType(id: 'madera', texto: t.madera),
    ItemType(id: 'clavos', texto: t.clavos),
    ItemType(id: 'cuerdas', texto: t.cuerdas),
    ItemType(id: 'bandera', texto: t.bandera),
    ItemType(id: 'ancla', texto: t.ancla),
  ],
  stages: [
    Stage(
      id: 'jardin_abuelita',
      mapPoint: _campoCaperucitas,
      texto: t.jardin,
      introCharacter: 'caperucita_sin_caperuza',
      completeCharacter: 'hada_madrina',
      background: 'assets/backgrounds/stage_1.webp',
      requirements: [Requirement('flor_amarilla', 15)],
      spawns: [
        FixedSpawn(items: ['flor_amarilla'], every: 100),
      ],
      reward: Reward(id: 'ramo_flores_amarillas', name: t.recompensaJardin),
    ),
    Stage(
      id: 'casa_abuelita',
      mapPoint: _campoCaperucitas,
      texto: t.caperuza,
      dialogue: t.dialogoHada,
      introCharacter: 'caperucita_sin_caperuza',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/stage_1.webp',
      requirements: [Requirement('flor_lila', 10)],
      spawns: [
        RandomSpawn(items: ['flor_lila'], every: 50, oneIn: 10),
      ],
      reward: Reward(id: 'caperuza_aprendiz', name: t.recompensaCaperuza),
    ),
    Stage(
      // El id conserva la grafía vieja: se guarda en el celular.
      id: 'nido_rocanron',
      mapPoint: _arbolMagico,
      texto: t.nido,
      dialogue: t.dialogoRocanon,
      introCharacter: 'rocanon',
      completeCharacter: 'rocanon',
      background: 'assets/backgrounds/stage_2.webp',
      travelSteps: 3000,
      requirements: [Requirement('semilla_fuego', 3)],
      spawns: [
        RandomSpawn(items: ['semilla_fuego'], every: 200, oneIn: 100),
        RandomSpawn(
          items: ['semilla_agua', 'semilla_hielo'],
          every: 50,
          oneIn: 10,
        ),
      ],
      exchanges: [
        Exchange(
          inputs: ['semilla_agua', 'semilla_hielo'],
          count: 10,
          outputs: ['semilla_fuego'],
          message: t.canjeSemillas,
        ),
      ],
      reward: Reward(id: 'pluma_rocanon', name: t.recompensaNido),
    ),
    Stage(
      id: 'laberinto_hormigas',
      mapPoint: _bosqueMagico,
      texto: t.laberinto,
      dialogue: t.dialogoLaberinto,
      introCharacter: 'hormigas',
      completeCharacter: 'hormigas',
      background: 'assets/backgrounds/stage_3.webp',
      travelSteps: 2000,
      requirements: [
        Requirement('pieza_hoja'),
        Requirement('pieza_gota'),
        Requirement('pieza_piedra'),
        Requirement('pieza_sol'),
        Requirement('pieza_luna'),
        Requirement('pieza_estrella'),
      ],
      spawns: [
        FixedSpawn(
          items: [
            'pieza_hoja',
            'pieza_gota',
            'pieza_piedra',
            'pieza_sol',
            'pieza_luna',
            'pieza_estrella',
          ],
          every: 1000,
        ),
      ],
      reward: Reward(id: 'salida_costa', name: t.recompensaLaberinto),
    ),
    Stage(
      id: 'puerto',
      mapPoint: _muelle,
      texto: t.puerto,
      dialogue: t.dialogoTormenta,
      music: MusicTrack.tension,
      introCharacter: 'sofia_preocupada',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/stage_4.webp',
      travelSteps: 10000,
      requirements: [Requirement('pista')],
      spawns: [
        RandomSpawn(items: ['pista'], every: 50, oneIn: 100),
      ],
      reward: Reward(
        id: 'pista_dragones',
        name: t.recompensaPuerto,
        // Mismo dibujo que la pista del marinero.
        image: 'assets/items/pista.webp',
      ),
    ),
    Stage(
      id: 'montana_dragon',
      mapPoint: _montanaDragon,
      texto: t.montana,
      dialogue: t.dialogoDragones,
      music: MusicTrack.tension,
      introCharacter: 'dragones',
      completeCharacter: 'dragones',
      background: 'assets/backgrounds/stage_5.webp',
      travelSteps: 15000,
      requirements: [
        Requirement('piedra_fuego'),
        Requirement('agua_cascada'),
        Requirement('escama'),
        Requirement('flor_nubes'),
      ],
      spawns: [
        RandomSpawn(items: _ofrendas, every: 100, oneIn: 200),
        FixedSpawn(items: ['gema'], every: 50),
      ],
      exchanges: [
        Exchange(
          inputs: ['gema'],
          count: 100,
          outputs: _ofrendas,
          message: t.canjeGemas,
        ),
      ],
      reward: Reward(id: 'tormenta_calmada', name: t.recompensaMontana),
    ),
    Stage(
      id: 'casa_papa',
      mapPoint: _ciudad,
      texto: t.casaPapa,
      dialogue: t.dialogoPapa,
      introCharacter: 'papa',
      completeCharacter: 'papa',
      background: 'assets/backgrounds/stage_6.webp',
      travelSteps: 5000,
      requirements: [
        Requirement('farol_luciernagas'),
        Requirement('manta'),
        Requirement('pan'),
        Requirement('mermelada'),
      ],
      spawns: [
        FixedSpawn(
          items: ['farol_luciernagas', 'manta', 'pan', 'mermelada'],
          every: 2000,
        ),
      ],
      reward: Reward(id: 'mochila', name: t.recompensaCasaPapa),
    ),
    Stage(
      id: 'barco',
      mapPoint: _muelle,
      texto: t.barco,
      dialogue: t.dialogoBarco,
      introCharacter: 'caperucita',
      completeCharacter: 'hada_madrina',
      background: 'assets/backgrounds/stage_7.webp',
      travelSteps: 5000,
      requirements: [
        Requirement('madera'),
        Requirement('clavos'),
        Requirement('cuerdas'),
        Requirement('bandera'),
        Requirement('ancla'),
      ],
      spawns: [
        RandomSpawn(items: ['madera'], every: 100, oneIn: 100),
        RandomSpawn(items: ['clavos'], every: 100, oneIn: 100),
        RandomSpawn(items: ['cuerdas'], every: 100, oneIn: 100),
        RandomSpawn(items: ['bandera'], every: 100, oneIn: 100),
        RandomSpawn(items: ['ancla'], every: 100, oneIn: 100),
        // Donde antes salían monedas de oro: 1 moneda a la billetera.
        CoinSpawn(every: 50, oneIn: 10),
      ],
      // Botón "Comprar bien": el primero que falte, con monedas.
      coinPurchase: CoinPurchase(
        price: goodsPrice,
        outputs: _bienes,
        message: t.compraBien,
      ),
      reward: Reward(id: 'barco_zarpa', name: t.recompensaBarco),
    ),
  ],
);
