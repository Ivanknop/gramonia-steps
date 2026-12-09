/// Cifras comunes a todos los capítulos: monedas, tienda, música y debug.
/// Las de cada capítulo van en su chapterN.dart. Más en docs/codigo.md.
library;

import '../logic/cosmetics.dart';
import '../logic/daily_mission.dart';
import '../logic/music.dart';
import '../logic/shop.dart';
import '../logic/wallet.dart';
import 'textos.dart' as t;

/// Pasos que suma el botón de debug.
const int debugStepBonus = 1000;

/// El otro botón de debug, para llegar rápido a otro capítulo.
const int debugBigStepBonus = 10000;

/// Tope de pasos por día desde la última lectura del sensor. Una lectura con
/// más que eso no se suma: queda como base nueva (ver docs/codigo.md).
const int maxStepsPerDay = 30000;

/// Margen de la medianoche: la primera lectura del día antes de esta hora
/// cuenta para ayer. La misión del día cambia a esta hora (docs/codigo.md).
const lateStepsGrace = Duration(minutes: 30);

/// Archivo de cada tema (loops de tool/make_loops.py).
const musicAssets = {
  MusicTrack.intro: 'assets/music/intro.ogg',
  MusicTrack.aventura: 'assets/music/aventura.ogg',
  MusicTrack.tension: 'assets/music/tension.ogg',
  MusicTrack.misterio: 'assets/music/misterio.ogg',
  MusicTrack.vuelo: 'assets/music/vuelo.ogg',
  MusicTrack.finale: 'assets/music/final.ogg',
};

/// Temas que todavía pueden no estar: sin su archivo, suena "aventura".
const optionalMusic = {MusicTrack.misterio, MusicTrack.vuelo};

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
  // Menos de 6 (piezas del acertijo, cosas de la mochila).
  PriceTier(moreThan: 0, price: 1500),
]);

/// En la tienda, el botón "Comprar N" compra tantos de una vez. Aparece si
/// faltan al menos esos.
const shopBulkCount = 10;

// ── Tienda estética ("Para Sofía") ──────────────────────────────────────
// No ayuda a avanzar. Los id se guardan en el celular. Reglas y precios en
// docs/diseno.md ("Tienda estética").

const capePrice = 1500;
const songPrice = 1500;
const lookPrice = 3000;

/// Dibujos de Sofía con caperuza: tienen una versión por color,
/// `<id>_<sufijo>.webp`, que arma tool/caperuzas.py (misma lista, SOFIA).
const capeCharacters = {
  'caperucita',
  'caperucita_animada',
  'caperucita_espalda',
  'sofia_caminando',
  'sofia_preocupada',
  'sofia_frente',
  'sofia_caminando_frente',
  'barco_navega', // Sofía en el barco (capítulo 2).
};

/// Colores de caperuza. Todos se pueden comprar desde el principio (1.3.1).
const capeColors = [
  CapeColor(
    id: 'caperuza_lila',
    name: t.caperuzaLila,
    price: 0,
    suffix: '',
    swatch: 0xFFB39DDB,
  ),
  CapeColor(
    id: 'caperuza_roja',
    name: t.caperuzaRoja,
    price: capePrice,
    suffix: 'roja',
    swatch: 0xFFD32F2F,
  ),
  CapeColor(
    id: 'caperuza_naranja',
    name: t.caperuzaNaranja,
    price: capePrice,
    suffix: 'naranja',
    swatch: 0xFFF57C00,
  ),
  CapeColor(
    id: 'caperuza_amarilla',
    name: t.caperuzaAmarilla,
    price: capePrice,
    suffix: 'amarilla',
    swatch: 0xFFFBC02D,
  ),
  CapeColor(
    id: 'caperuza_verde',
    name: t.caperuzaVerde,
    price: capePrice,
    suffix: 'verde',
    swatch: 0xFF43A047,
  ),
  CapeColor(
    id: 'caperuza_celeste',
    name: t.caperuzaCeleste,
    price: capePrice,
    suffix: 'celeste',
    swatch: 0xFF4FC3F7,
  ),
  CapeColor(
    id: 'caperuza_azul',
    name: t.caperuzaAzul,
    price: capePrice,
    suffix: 'azul',
    swatch: 0xFF3949AB,
  ),
];

/// Canciones para las etapas tranquilas (en vez de "aventura"), en
/// assets/music/tienda/. Si el archivo no está, no se ofrece. Cómo sumar
/// una: assets/music/tienda/LEEME.txt.
const shopSongs = <ShopSong>[
  ShopSong(
    id: 'cancion_campo_de_flores',
    name: t.cancionCampoDeFlores,
    price: songPrice,
    asset: 'assets/music/tienda/campo_de_flores.ogg',
  ),
  ShopSong(
    id: 'cancion_mar_en_calma',
    name: t.cancionMarEnCalma,
    price: songPrice,
    asset: 'assets/music/tienda/mar_en_calma.ogg',
  ),
  ShopSong(
    id: 'cancion_nana_de_las_estrellas',
    name: t.cancionNanaDeLasEstrellas,
    price: songPrice,
    asset: 'assets/music/tienda/nana_de_las_estrellas.ogg',
  ),
  ShopSong(
    id: 'cancion_paso_valiente',
    name: t.cancionPasoValiente,
    price: songPrice,
    asset: 'assets/music/tienda/paso_valiente.ogg',
  ),
  ShopSong(
    id: 'cancion_atardecer_en_el_muelle',
    name: t.cancionAtardecerEnElMuelle,
    price: songPrice,
    asset: 'assets/music/tienda/atardecer_en_el_muelle.ogg',
  ),
];

/// Estéticas: colores de la app y un adorno encima. Una sola a la vez.
const looks = [
  Look(
    id: 'estetica_clasica',
    name: t.esteticaClasica,
    price: 0,
    seed: 0xFF009688,
  ),
  Look(
    id: 'estetica_navidad',
    name: t.esteticaNavidad,
    price: lookPrice,
    seed: 0xFFC62828,
    decoration: LookDecoration.snow,
  ),
  Look(
    id: 'estetica_halloween',
    name: t.esteticaHalloween,
    price: lookPrice,
    seed: 0xFFEF6C00,
    decoration: LookDecoration.bats,
  ),
];

/// Todo lo de la tienda estética, en el orden en que se muestra.
const cosmeticCatalog = <Cosmetic>[...capeColors, ...shopSongs, ...looks];

/// Si se venden las caperuzas de colores en la pestaña "Para Sofía" de la
/// tienda (y se eligen en "Mis pasos"). Abiertas desde la 1.3.1.
const capeShopOpen = true;

/// Si se venden también las canciones y las estéticas. Cerradas por ahora
/// (Iván, 3 dic 2026).
const forSofiaExtrasOpen = false;

// ── Misión del día y racha ──────────────────────────────────────────────
// Premios provisorios: ver la simulación en docs/diseno.md.

const missionRules = MissionRules(
  // "Caminá N pasos hoy": entre 2.000 y 4.000, de a 500.
  minSteps: 2000,
  maxSteps: 4000,
  stepSize: 500,
  // Premio: de 30 (2.000 pasos) a 60 monedas (4.000 pasos).
  minCoins: 30,
  maxCoins: 60,
  // Cada 7 días seguidos (7, 14, 21…), la especial: 6.000 pasos, 200 monedas.
  bigEvery: 7,
  bigSteps: 6000,
  bigCoins: 200,
);

/// Misiones del día con el último capítulo terminado (las de cada etapa
/// están en su chapterN.dart). Los id se guardan en el celular.
const generalMissions = [
  MissionTemplate(
    id: 'mision_general_abuelita',
    texto: t.misionGeneralAbuelita,
  ),
  MissionTemplate(
    id: 'mision_general_papa',
    texto: t.misionGeneralPapa,
    character: 'papa',
  ),
  MissionTemplate(
    id: 'mision_general_rocanon',
    texto: t.misionGeneralRocanon,
    character: 'rocanon',
  ),
  MissionTemplate(
    id: 'mision_general_hormigas',
    texto: t.misionGeneralHormigas,
    character: 'hormigas',
  ),
  MissionTemplate(
    id: 'mision_general_dragones',
    texto: t.misionGeneralDragones,
    character: 'dragones',
  ),
];

/// Las especiales, con el último capítulo terminado.
const generalBigMissions = [
  MissionTemplate(
    id: 'mision_general_especial_arbol',
    texto: t.misionGeneralEspecialArbol,
    character: 'rocanon',
  ),
  MissionTemplate(
    id: 'mision_general_especial_islas',
    texto: t.misionGeneralEspecialIslas,
    character: 'delfin',
  ),
];
