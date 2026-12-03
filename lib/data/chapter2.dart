/// Cifras del Capítulo 2: Hacia la Isla Negra (8 etapas, una por isla, con
/// un tramo de navegación entre isla e isla). Para ajustar el juego,
/// cambiar acá (lo común a todos los capítulos está en juego.dart).
/// Los `id` se guardan en el celular: no cambiarlos sin migrar la partida.
/// En este capítulo los pasos empujan el barco (docs/diseno.md).
library;

import '../logic/chapter.dart';
import '../logic/music.dart';
import 'juego.dart';
import 'textos.dart' as t;

// ── Mapa de las caminatas ──
// Cada lugar en mapa_cap2.webp, como fracción del dibujo (x: 0 izquierda,
// 1 derecha; y: 0 arriba, 1 abajo). Provisorios hasta que esté el dibujo:
// el Muelle abajo y la Isla Negra arriba.

const _muelle = MapPoint(0.5, 0.95); // Punto de partida (no es etapa).
const _islaRoja = MapPoint(0.25, 0.82);
const _islaNaranja = MapPoint(0.7, 0.72);
const _islaAmarilla = MapPoint(0.3, 0.62);
const _islaCeleste = MapPoint(0.3, 0.42);
const _islaAzul = MapPoint(0.72, 0.36);
const _islaVioleta = MapPoint(0.3, 0.24);
const _islaNegra = MapPoint(0.55, 0.08);

const _rincones = [
  'rincon_playa',
  'rincon_cueva',
  'rincon_volcan',
  'rincon_palmeras',
  'rincon_mirador',
];
const _animales = [
  'mono_azul',
  'tucan_azul',
  'rana_azul',
  'jaguar_azul',
  'mariposa_azul',
  'tortuga_azul',
];

const chapter2 = Chapter(
  id: 'cap2',
  texto: t.capitulo2,
  walkingBackground: 'assets/backgrounds/mapa_cap2.webp',
  // Ancho / alto del dibujo del mapa (como el del capítulo 1).
  mapAspectRatio: 768 / 1376,
  startPoint: _muelle,
  // El barco en el mar, con la Isla Negra a lo lejos (intro y cierre).
  islandBackground: 'assets/backgrounds/cap2_isla_negra.webp',
  // Portada del capítulo (la del juego y la del título).
  cover: 'assets/backgrounds/portada_cap2.webp',
  // En los tramos, Sofía en el barco (los pasos lo empujan).
  walkingCharacter: 'sofia_barco',
  // El Lobo-Caballito de Mar atiende la tienda en el mar.
  shopkeeper: 'lobo_caballito',
  currencyImage: 'assets/items/caracola.webp',
  shopBackground: 'assets/backgrounds/tienda_mar.webp',
  coinsPerMiss: missCoins,
  // Después de ayudarlo, el delfín acompaña al barco. En los tramos junta
  // peces (1 en 4 cada 100 pasos); con 20, "Alimentar" adelanta 1.000 pasos
  // del tramo. En la tienda, 300 cada pez.
  companion: Companion(
    character: 'delfin',
    fromStage: 1,
    spawn: RandomSpawn(items: ['pez'], every: 100, oneIn: 4),
    feedCount: 20,
    boostSteps: 1000,
    price: 300,
    line: t.delfinAcompana,
    feedLabel: t.delfinAlimentar,
    fedMessage: t.delfinEmpuja,
  ),
  characters: [
    // Sofía saluda en los diálogos.
    Character(id: 'caperucita', name: t.sofia, animation: 'caperucita_animada'),
    Character(id: 'sofia_preocupada', name: t.sofia),
    // Sofía en el barco, en los tramos de navegación. Si el dibujo es un
    // GIF, sumar `animation: 'sofia_barco'`. Con caperuza: sumarlo también a
    // capeCharacters (juego.dart) y a SOFIA (tool/caperuzas.py).
    Character(id: 'sofia_barco', name: t.sofia),
    Character(id: 'delfin', name: t.delfin),
    Character(id: 'capelobos', name: t.capelobos),
    Character(id: 'enanos_naranjas', name: t.enanosNaranjas),
    Character(id: 'esqueletos_amarillos', name: t.esqueletosAmarillos),
    Character(id: 'duendecillos', name: t.duendecillos),
    Character(id: 'sirenahadas', name: t.sirenahadas),
    Character(id: 'princesa_sirenahada', name: t.princesaSirenahada),
    // Atiende la tienda.
    Character(id: 'lobo_caballito', name: t.loboCaballito),
  ],
  items: [
    // Etapa 1 (y común en la 2, para el canje).
    ItemType(id: 'pez', texto: t.pez),
    // Etapa 2.
    ItemType(id: 'regalo_capelobos', texto: t.regaloCapelobos),
    ItemType(id: 'rincon_playa', texto: t.rinconPlaya),
    ItemType(id: 'rincon_cueva', texto: t.rinconCueva),
    ItemType(id: 'rincon_volcan', texto: t.rinconVolcan),
    ItemType(id: 'rincon_palmeras', texto: t.rinconPalmeras),
    ItemType(id: 'rincon_mirador', texto: t.rinconMirador),
    // Etapa 3.
    ItemType(id: 'hongo_luminoso', texto: t.hongoLuminoso),
    // Etapa 4.
    ItemType(id: 'huesito', texto: t.huesito),
    // Etapa 5.
    ItemType(id: 'nota_cancion', texto: t.notaCancion),
    // Etapa 6.
    ItemType(id: 'mono_azul', texto: t.monoAzul),
    ItemType(id: 'tucan_azul', texto: t.tucanAzul),
    ItemType(id: 'rana_azul', texto: t.ranaAzul),
    ItemType(id: 'jaguar_azul', texto: t.jaguarAzul),
    ItemType(id: 'mariposa_azul', texto: t.mariposaAzul),
    ItemType(id: 'tortuga_azul', texto: t.tortugaAzul),
    // Etapa 7.
    ItemType(id: 'concha_violeta', texto: t.conchaVioleta),
    ItemType(id: 'perla_calma', texto: t.perlaCalma),
    // Etapa 8.
    ItemType(id: 'ola', texto: t.ola),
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
      // Del Muelle a la Isla Roja (todavía sin el delfín).
      travelSteps: 3000,
      requirements: [Requirement('pez', 20)],
      spawns: [
        RandomSpawn(items: ['pez'], every: 100, oneIn: 7),
      ],
      // Los peces de la etapa son para el delfín: se los come.
      handsOver: true,
      reward: Reward(id: 'delfin_amigo', name: t.recompensaDelfin),
    ),
    Stage(
      id: 'mapa_arcoiris',
      mapPoint: _islaRoja,
      texto: t.mapaArcoiris,
      dialogue: t.dialogoCapelobos,
      introCharacter: 'capelobos',
      completeCharacter: 'capelobos',
      background: 'assets/backgrounds/cap2_stage_2.webp',
      requirements: [
        Requirement('regalo_capelobos', 3),
        Requirement('rincon_playa'),
        Requirement('rincon_cueva'),
        Requirement('rincon_volcan'),
        Requirement('rincon_palmeras'),
        Requirement('rincon_mirador'),
      ],
      spawns: [
        RandomSpawn(items: ['regalo_capelobos'], every: 100, oneIn: 40),
        FixedSpawn(items: _rincones, every: 3200),
      ],
      reward: Reward(id: 'mapa_islas', name: t.recompensaMapa),
    ),
    Stage(
      id: 'isla_naranja',
      mapPoint: _islaNaranja,
      texto: t.islaNaranja,
      dialogue: t.dialogoEnanos,
      introCharacter: 'enanos_naranjas',
      completeCharacter: 'enanos_naranjas',
      background: 'assets/backgrounds/cap2_stage_3.webp',
      travelSteps: 10000,
      requirements: [Requirement('hongo_luminoso', 3)],
      spawns: [
        RandomSpawn(items: ['hongo_luminoso'], every: 100, oneIn: 40),
      ],
      reward: Reward(id: 'tuneles_iluminados', name: t.recompensaTuneles),
    ),
    Stage(
      id: 'isla_amarilla',
      mapPoint: _islaAmarilla,
      texto: t.islaAmarilla,
      dialogue: t.dialogoEsqueletos,
      introCharacter: 'esqueletos_amarillos',
      completeCharacter: 'esqueletos_amarillos',
      background: 'assets/backgrounds/cap2_stage_4.webp',
      travelSteps: 14000,
      requirements: [Requirement('huesito', 3)],
      spawns: [
        RandomSpawn(items: ['huesito'], every: 100, oneIn: 40),
      ],
      reward: Reward(id: 'noche_descanso', name: t.recompensaDescanso),
    ),
    Stage(
      id: 'isla_celeste',
      mapPoint: _islaCeleste,
      texto: t.islaCeleste,
      dialogue: t.dialogoDuendecillos,
      introCharacter: 'duendecillos',
      completeCharacter: 'duendecillos',
      background: 'assets/backgrounds/cap2_stage_5.webp',
      // Amarilla → Verde (20.000) y Verde → Celeste (20.000).
      travelSteps: 40000,
      stops: [Stop(id: 'isla_verde', at: 20000, texto: t.paradaIslaVerde)],
      requirements: [Requirement('nota_cancion', 5)],
      spawns: [
        RandomSpawn(items: ['nota_cancion'], every: 100, oneIn: 25),
      ],
      reward: Reward(id: 'escape_duendecillos', name: t.recompensaEscape),
    ),
    Stage(
      id: 'isla_azul',
      mapPoint: _islaAzul,
      texto: t.islaAzul,
      dialogue: t.dialogoSelva,
      introCharacter: 'caperucita',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap2_stage_6.webp',
      travelSteps: 10000,
      requirements: [
        Requirement('mono_azul'),
        Requirement('tucan_azul'),
        Requirement('rana_azul'),
        Requirement('jaguar_azul'),
        Requirement('mariposa_azul'),
        Requirement('tortuga_azul'),
      ],
      spawns: [FixedSpawn(items: _animales, every: 2000)],
      reward: Reward(id: 'paseo_selva', name: t.recompensaSelva),
    ),
    Stage(
      id: 'isla_violeta',
      mapPoint: _islaVioleta,
      texto: t.islaVioleta,
      dialogue: t.dialogoSirenahadas,
      music: MusicTrack.tension,
      introCharacter: 'sirenahadas',
      completeCharacter: 'princesa_sirenahada',
      background: 'assets/backgrounds/cap2_stage_7.webp',
      travelSteps: 14000,
      requirements: [Requirement('perla_calma', 3)],
      spawns: [
        RandomSpawn(items: ['perla_calma'], every: 100, oneIn: 150),
        RandomSpawn(items: ['concha_violeta'], every: 50, oneIn: 6),
      ],
      exchanges: [
        Exchange(
          inputs: ['concha_violeta'],
          count: 15,
          outputs: ['perla_calma'],
          message: t.canjeConchas,
        ),
      ],
      reward: Reward(id: 'bote_escondido', name: t.recompensaBote),
    ),
    Stage(
      id: 'ultima_travesia',
      mapPoint: _islaNegra,
      texto: t.ultimaTravesia,
      dialogue: t.dialogoTormenta2,
      music: MusicTrack.tension,
      introCharacter: 'sofia_preocupada',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap2_stage_8.webp',
      travelSteps: 4000,
      requirements: [Requirement('ola', 10)],
      spawns: [
        FixedSpawn(items: ['ola'], every: 1500),
      ],
      reward: Reward(id: 'isla_negra_vista', name: t.recompensaIslaNegra),
    ),
  ],
);
