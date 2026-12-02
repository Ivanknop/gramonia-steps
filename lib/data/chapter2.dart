/// Cifras del Capítulo 2: Hacia la Isla Negra. Para ajustar el juego,
/// cambiar acá (lo común a todos los capítulos está en juego.dart).
/// Los `id` se guardan en el celular: no cambiarlos sin migrar la partida.
///
/// Por ahora tiene solo la primera etapa: el resto llega en la tanda B
/// (docs/diseno.md).
library;

import '../logic/chapter.dart';
import 'juego.dart';
import 'textos.dart' as t;

// ── Mapa de las caminatas ──
// Cada lugar en mapa_cap2.webp, como fracción del dibujo (x: 0 izquierda,
// 1 derecha; y: 0 arriba, 1 abajo). Provisorios hasta que esté el dibujo.

const _islaRoja = MapPoint(0.5, 0.8);

const chapter2 = Chapter(
  id: 'cap2',
  texto: t.capitulo2,
  walkingBackground: 'assets/backgrounds/mapa_cap2.webp',
  // Ancho / alto del dibujo del mapa (como el del capítulo 1).
  mapAspectRatio: 768 / 1376,
  // El barco en el mar, rumbo a la Isla Negra (introducción y cierre).
  islandBackground: 'assets/backgrounds/cap2_isla_negra.webp',
  walkingCharacter: 'caperucita_espalda',
  // El Lobo-Caballito de Mar atiende la tienda en el mar.
  shopkeeper: 'lobo_caballito',
  shopBackground: 'assets/backgrounds/tienda_mar.webp',
  coinsPerMiss: missCoins,
  characters: [
    // Sofía saluda en los diálogos.
    Character(id: 'caperucita', name: t.sofia, animation: 'caperucita_animada'),
    // Sofía caminando, en los tramos de caminata.
    Character(
      id: 'caperucita_espalda',
      name: t.sofia,
      animation: 'sofia_caminando',
    ),
    Character(id: 'delfin', name: t.delfin),
    Character(id: 'lobo_caballito', name: t.loboCaballito),
  ],
  items: [
    // Etapa 1.
    ItemType(id: 'pez', texto: t.pez),
  ],
  stages: [
    Stage(
      id: 'hacia_isla_roja',
      mapPoint: _islaRoja,
      texto: t.haciaIslaRoja,
      dialogue: t.dialogoDelfin,
      introCharacter: 'delfin',
      completeCharacter: 'delfin',
      background: 'assets/backgrounds/cap2_stage_1.webp',
      requirements: [Requirement('pez', 20)],
      spawns: [
        RandomSpawn(items: ['pez'], every: 100, oneIn: 4),
      ],
      reward: Reward(id: 'delfin_amigo', name: t.recompensaDelfin),
    ),
  ],
);
