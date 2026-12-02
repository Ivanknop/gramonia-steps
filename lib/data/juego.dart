/// Cifras comunes a todos los capítulos: monedas, tienda, música y debug.
/// Las de cada capítulo van en su chapterN.dart. Más en docs/codigo.md.
library;

import '../logic/music.dart';
import '../logic/shop.dart';
import '../logic/wallet.dart';

/// Pasos que suma el botón de debug.
const int debugStepBonus = 1000;

/// El otro botón de debug, para llegar rápido a otro capítulo.
const int debugBigStepBonus = 10000;

/// Tope de pasos por día desde la última lectura del sensor. Una lectura con
/// más que eso no se suma: queda como base nueva (ver docs/codigo.md).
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
  // Menos de 6 (piezas del acertijo, cosas de la mochila).
  PriceTier(moreThan: 0, price: 1200),
]);

/// En la tienda, el botón "Comprar N" compra tantos de una vez. Aparece si
/// faltan al menos esos.
const shopBulkCount = 10;
