/// Cifras del Capítulo 2 (lo común, en juego.dart). Los `id` se guardan en
/// el celular: no cambiarlos sin migrar la partida. Más en docs/codigo.md.
library;

import '../logic/chapter.dart';
import '../logic/daily_mission.dart';
import '../logic/music.dart';
import 'juego.dart';
import 'textos.dart' as t;

// ── Mapa de las caminatas ──
// Cada lugar en mapa_cap2.webp, como fracción del dibujo (x: 0 izquierda,
// y: 0 arriba). Medidos sobre el mapa del 3 dic 2026.

const _muelle = MapPoint(0.6, 0.92); // Punto de partida (no es etapa).
const _islaRoja = MapPoint(0.3, 0.79);
const _islaNaranja = MapPoint(0.73, 0.7);
const _islaAmarilla = MapPoint(0.3, 0.61);
const _islaVerde = MapPoint(0.72, 0.51); // Parada, no es etapa.
const _islaCeleste = MapPoint(0.28, 0.43);
const _islaAzul = MapPoint(0.73, 0.32);
const _islaVioleta = MapPoint(0.27, 0.23);
const _islaNegra = MapPoint(0.63, 0.14);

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
  bigMissions: [
    MissionTemplate(
      id: 'mision_especial_islas',
      texto: t.misionEspecialIslas,
      character: 'mapa_islas',
    ),
    MissionTemplate(
      id: 'mision_especial_delfin',
      texto: t.misionEspecialDelfin,
      character: 'delfin',
    ),
    MissionTemplate(
      id: 'mision_especial_capelobos',
      texto: t.misionEspecialCapelobos,
      character: 'capelobos',
    ),
  ],
  texto: t.capitulo2,
  // Islas Celeste y Violeta con historia nueva (9-12-2026). La misión de la
  // princesa (`mision_princesa_peine`) ya no existe.
  renamedMissions: {
    'mision_duendecillos_baile': 'mision_sirenhadas_baile',
    'mision_duendecillos_cancion': 'mision_sirenhadas_cancion',
    'mision_duendecillos_casa': 'mision_sirenhada_traviesa',
    'mision_delfin_cuidar': 'mision_delfin_fiesta',
    'mision_delfin_sirenahadas': 'mision_delfin_mancha',
    'mision_sirenahadas_conchas': 'mision_capelobos_violetas_conchas',
    'mision_sirenahadas_cancion': 'mision_esqueletos_violetas_cancion',
  },
  walkingBackground: 'assets/backgrounds/mapa_cap2.webp',
  // Ancho / alto del dibujo del mapa (como el del capítulo 1).
  mapAspectRatio: 756 / 1344,
  startPoint: _muelle,
  // El barco en el mar, con la Isla Negra a lo lejos (intro y cierre).
  islandBackground: 'assets/backgrounds/cap2_isla_negra.webp',
  // Portada del capítulo (la del juego y la del título).
  cover: 'assets/backgrounds/portada_cap2.webp',
  // En los tramos, el barco navegando (los pasos lo empujan).
  walkingCharacter: 'barco_navega',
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
    // Sofía en la proa del barco, en los tramos (ver docs/codigo.md).
    Character(id: 'barco_navega', name: t.sofia),
    Character(id: 'delfin', name: t.delfin),
    // Para la misión especial de las islas: no es un personaje, es el mapa.
    Character(
      id: 'mapa_islas',
      name: t.recompensaMapa,
      image: 'assets/items/mapa_islas.webp',
    ),
    Character(id: 'capelobos', name: t.capelobos),
    Character(id: 'enanos_naranjas', name: t.enanosNaranjas),
    Character(id: 'esqueletos_amarillos', name: t.esqueletosAmarillos),
    Character(id: 'sirenhadas', name: t.sirenhadas),
    // Isla Violeta: los secuaces de Mututu, seres de todas las islas pero
    // violetas. Los de cada isla se generan con tool/violetas.py.
    Character(id: 'secuaces_mututu', name: t.secuacesMututu),
    Character(id: 'capelobos_violetas', name: t.capelobosVioletas),
    Character(id: 'enanos_violetas', name: t.enanosVioletas),
    Character(id: 'esqueletos_violetas', name: t.esqueletosVioletas),
    Character(id: 'sirenhadas_violetas', name: t.sirenhadasVioletas),
    Character(id: 'capeloba_violeta', name: t.capelobaVioleta),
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
      missions: [
        MissionTemplate(
          id: 'mision_delfin_peces',
          texto: t.misionDelfinPeces,
          character: 'delfin',
        ),
        MissionTemplate(
          id: 'mision_sofia_barco',
          texto: t.misionSofiaEmpujar,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_capelobos_muelle',
          texto: t.misionCapelobosMuelle,
          character: 'capelobos',
        ),
        MissionTemplate(
          id: 'mision_lobo_caballito_conchas',
          texto: t.misionLoboCaballitoConchas,
          character: 'lobo_caballito',
        ),
      ],
      mapPoint: _islaRoja,
      texto: t.haciaIslaRoja,
      dialogue: t.dialogoDelfin,
      music: MusicTrack.pasoValiente,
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
      missions: [
        MissionTemplate(
          id: 'mision_capelobos_cocos',
          texto: t.misionCapelobosCocos,
          character: 'capelobos',
        ),
        MissionTemplate(
          id: 'mision_capelobos_mirador',
          texto: t.misionCapelobosMirador,
          character: 'capelobos',
        ),
        MissionTemplate(
          id: 'mision_capelobos_ecos',
          texto: t.misionCapelobosEcos,
          character: 'capelobos',
        ),
        MissionTemplate(
          id: 'mision_delfin_playa',
          texto: t.misionDelfinPlaya,
          character: 'delfin',
        ),
      ],
      mapPoint: _islaRoja,
      texto: t.mapaArcoiris,
      dialogue: t.dialogoCapelobos,
      music: MusicTrack.campoDeFlores,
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
      missions: [
        MissionTemplate(
          id: 'mision_enanos_tunel',
          texto: t.misionEnanosTunel,
          character: 'enanos_naranjas',
        ),
        MissionTemplate(
          id: 'mision_enanos_hongos',
          texto: t.misionEnanosHongos,
          character: 'enanos_naranjas',
        ),
        MissionTemplate(
          id: 'mision_enanos_zanahorias',
          texto: t.misionEnanosZanahorias,
          character: 'enanos_naranjas',
        ),
        MissionTemplate(
          id: 'mision_delfin_vuelta',
          texto: t.misionDelfinVuelta,
          character: 'delfin',
        ),
      ],
      mapPoint: _islaNaranja,
      texto: t.islaNaranja,
      dialogue: t.dialogoEnanos,
      music: MusicTrack.marEnCalma,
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
      missions: [
        MissionTemplate(
          id: 'mision_esqueletos_pelota',
          texto: t.misionEsqueletosPelota,
          character: 'esqueletos_amarillos',
        ),
        MissionTemplate(
          id: 'mision_esqueletos_camas',
          texto: t.misionEsqueletosCamas,
          character: 'esqueletos_amarillos',
        ),
        MissionTemplate(
          id: 'mision_esqueletos_fogata',
          texto: t.misionEsqueletosFogata,
          character: 'esqueletos_amarillos',
        ),
        MissionTemplate(
          id: 'mision_enanos_vecinos',
          texto: t.misionEnanosVecinos,
          character: 'enanos_naranjas',
        ),
      ],
      mapPoint: _islaAmarilla,
      texto: t.islaAmarilla,
      dialogue: t.dialogoEsqueletos,
      music: MusicTrack.pasoValiente,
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
      missions: [
        MissionTemplate(
          id: 'mision_sirenhadas_baile',
          texto: t.misionSirenhadasBaile,
          character: 'sirenhadas',
        ),
        MissionTemplate(
          id: 'mision_sirenhadas_cancion',
          texto: t.misionSirenhadasCancion,
          character: 'sirenhadas',
        ),
        MissionTemplate(
          id: 'mision_sirenhada_traviesa',
          texto: t.misionSirenhadaTraviesa,
          character: 'sirenhadas',
        ),
        MissionTemplate(
          id: 'mision_delfin_mancha',
          texto: t.misionDelfinMancha,
          character: 'delfin',
        ),
        MissionTemplate(
          id: 'mision_delfin_fiesta',
          texto: t.misionDelfinFiesta,
          character: 'delfin',
        ),
      ],
      mapPoint: _islaCeleste,
      texto: t.islaCeleste,
      dialogue: t.dialogoSirenhadas,
      music: MusicTrack.campoDeFlores,
      introCharacter: 'sirenhadas',
      completeCharacter: 'sirenhadas',
      background: 'assets/backgrounds/cap2_stage_5.webp',
      // Amarilla → Verde (20.000) y Verde → Celeste (20.000).
      travelSteps: 40000,
      stops: [
        Stop(
          id: 'isla_verde',
          at: 20000,
          texto: t.paradaIslaVerde,
          mapPoint: _islaVerde,
        ),
      ],
      requirements: [Requirement('nota_cancion', 5)],
      spawns: [
        RandomSpawn(items: ['nota_cancion'], every: 100, oneIn: 25),
      ],
      reward: Reward(id: 'fiesta_olas', name: t.recompensaFiesta),
    ),
    Stage(
      id: 'isla_azul',
      missions: [
        MissionTemplate(
          id: 'mision_monos_bananas',
          texto: t.misionMonosBananas,
          character: 'mono_azul',
        ),
        MissionTemplate(
          id: 'mision_ranas_charco',
          texto: t.misionRanasCharco,
          character: 'rana_azul',
        ),
        MissionTemplate(
          id: 'mision_tortuga_playa',
          texto: t.misionTortugaPlaya,
          character: 'tortuga_azul',
        ),
        MissionTemplate(
          id: 'mision_tucanes_frutas',
          texto: t.misionTucanesFrutas,
          character: 'tucan_azul',
        ),
        MissionTemplate(
          id: 'mision_mariposas_flores',
          texto: t.misionMariposasFlores,
          character: 'mariposa_azul',
        ),
      ],
      mapPoint: _islaAzul,
      texto: t.islaAzul,
      dialogue: t.dialogoSelva,
      music: MusicTrack.marEnCalma,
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
      missions: [
        MissionTemplate(
          id: 'mision_capelobos_violetas_conchas',
          texto: t.misionCapelobosVioletasConchas,
          character: 'capelobos_violetas',
        ),
        MissionTemplate(
          id: 'mision_esqueletos_violetas_cancion',
          texto: t.misionEsqueletosVioletasCancion,
          character: 'esqueletos_violetas',
        ),
        MissionTemplate(
          id: 'mision_enanos_violetas_hongos',
          texto: t.misionEnanosVioletasHongos,
          character: 'enanos_violetas',
        ),
        MissionTemplate(
          id: 'mision_capeloba_violeta_remo',
          texto: t.misionCapelobaVioletaRemo,
          character: 'capeloba_violeta',
        ),
      ],
      mapPoint: _islaVioleta,
      texto: t.islaVioleta,
      dialogue: t.dialogoSecuaces,
      music: MusicTrack.tension,
      introCharacter: 'secuaces_mututu',
      completeCharacter: 'capeloba_violeta',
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
      missions: [
        MissionTemplate(
          id: 'mision_sofia_remar',
          texto: t.misionSofiaRemar,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_delfin_olas',
          texto: t.misionDelfinOlas,
          character: 'delfin',
        ),
        MissionTemplate(
          id: 'mision_lobo_caballito_vigilar',
          texto: t.misionLoboCaballitoVigilar,
          character: 'lobo_caballito',
        ),
        MissionTemplate(
          id: 'mision_sofia_pluma',
          texto: t.misionSofiaPluma,
          character: 'caperucita',
        ),
      ],
      mapPoint: _islaNegra,
      texto: t.ultimaTravesia,
      dialogue: t.dialogoTormenta2,
      music: MusicTrack.tension,
      introCharacter: 'sofia_preocupada',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap2_stage_8.webp',
      travelSteps: 4000,
      // En la tormenta no se puede ir a la tienda: las olas, caminando.
      shopClosed: t.loboCaballitoTormenta,
      requirements: [Requirement('ola', 10)],
      spawns: [
        FixedSpawn(items: ['ola'], every: 1500),
      ],
      reward: Reward(id: 'isla_negra_vista', name: t.recompensaIslaNegra),
    ),
  ],
);
