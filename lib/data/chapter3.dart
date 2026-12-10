/// Cifras del Capítulo 3 (lo común, en juego.dart). Los `id` se guardan en
/// el celular: no cambiarlos sin migrar la partida. Más en docs/diseno.md.
library;

import '../logic/chapter.dart';
import '../logic/daily_mission.dart';
import '../logic/music.dart';
import 'juego.dart';
import 'textos.dart' as t;

// ── Mapa de las caminatas (placeholder hasta el dibujo de Iván) ──
// Cada lugar en mapa_isla_negra.webp, como fracción del dibujo.
const _mar = MapPoint(0.5, 0.97); // Donde se hundió el bote (no es etapa).
const _playa = MapPoint(0.36, 0.68); // Sur.
const _muelle = MapPoint(0.75, 0.71); // Sureste.
const _bosque = MapPoint(0.2, 0.46); // Oeste.
const _cuevas = MapPoint(0.55, 0.32); // Norte, al pie del volcán.
const _volcan = MapPoint(0.45, 0.56); // Centro: la subida.
const _nido = MapPoint(0.5, 0.45); // El cráter.

/// Lo común de todas las etapas: lo que piden los escarabajos.
/// Al fallar no dan caracolas (si no, el capítulo daba el doble que el 2).
const _ramitas = RandomSpawn(
  items: ['ramita'],
  every: 100,
  oneIn: 6,
  coinsOnMiss: false,
);
const _hojas = RandomSpawn(
  items: ['hoja'],
  every: 100,
  oneIn: 6,
  coinsOnMiss: false,
);

/// Lo que piden los escarabajos de la tienda. Nunca más de lo que se junta
/// en unos 3.000 pasos (test).
const _precioTienda = [Requirement('ramita', 3), Requirement('hoja', 2)];
const _precioTiendaRaro = [Requirement('ramita', 4), Requirement('hoja', 3)];

const _murales = ['mural_1', 'mural_2', 'mural_3', 'mural_4', 'mural_5'];
const _rincones = [
  'rincon_faro',
  'rincon_grua',
  'rincon_bodega',
  'rincon_escollera',
];
const _practicas = [
  'practica_miedo_volar',
  'practica_abrir_alas',
  'practica_aletear',
  'practica_planear',
  'practica_viento',
  'practica_noche',
  'practica_vuelta_isla',
];

/// Ánimos que pide cada práctica antes de salir (no se gastan: se juntan).
/// No salen caminando: se cambian en la tienda de los escarabajos.
const _animos = 7;

const chapter3 = Chapter(
  id: 'cap3',
  texto: t.capitulo3,
  walkingBackground: 'assets/backgrounds/mapa_isla_negra.webp',
  mapAspectRatio: 756 / 1344,
  startPoint: _mar,
  // La Isla Negra con la tormenta encima (intro y cierre).
  islandBackground: 'assets/backgrounds/cap3_isla_negra.webp',
  cover: 'assets/backgrounds/portada_cap3.webp',
  walkingCharacter: 'caperucita_espalda',
  currencyImage: 'assets/items/caracola.webp',
  coinsPerMiss: missCoins,
  // Sin tienda del Lobo: en la Isla Negra no hay. Los escarabajos cambian
  // cosas por ramitas y hojas (trueques al azar desde la etapa 3).
  barter: Barter(
    texto: t.truequeEscarabajo,
    character: 'escarabajo',
    fromStage: 2,
    every: 100,
    oneIn: 30,
    costs: [
      BarterCost(oneInFrom: 40, cost: _precioTiendaRaro),
      BarterCost(oneInFrom: 0, cost: _precioTienda),
    ],
  ),
  // Al entrar al nido (etapa 6) se sabe quién es Mututu.
  revealStage: 5,
  clues: [
    Clue(
      id: 'pista_pluma_dibujo',
      item: 'dibujo_pluma',
      image: 'assets/items/dibujo_pluma.webp',
      before: t.pistaPlumaDibujoAntes,
      after: t.pistaPlumaDibujoDespues,
    ),
    Clue(
      id: 'pista_pluma_negra',
      stage: 'muelle_sin_barcos',
      image: 'assets/items/pluma_negra.webp',
      before: t.pistaPlumaNegraAntes,
      after: t.pistaPlumaNegraDespues,
    ),
    Clue(
      id: 'pista_huellas',
      stage: 'bosque_piedra',
      image: 'assets/items/cuaderno_huellas.webp',
      before: t.pistaHuellasAntes,
      after: t.pistaHuellasDespues,
    ),
    Clue(
      id: 'pista_cartel',
      item: 'dibujo_cartel_isla_verde',
      image: 'assets/items/dibujo_cartel_isla_verde.webp',
      before: t.pistaCartelAntes,
      after: t.pistaCartelDespues,
    ),
    Clue(
      id: 'pista_barco',
      item: 'dibujo_barco',
      image: 'assets/items/dibujo_barco.webp',
      before: t.pistaBarcoAntes,
      after: t.pistaBarcoDespues,
    ),
    Clue(
      id: 'pista_murales',
      stage: 'cuevas_murales',
      image: 'assets/items/murales.webp',
      before: t.pistaMuralesAntes,
      after: t.pistaMuralesDespues,
    ),
    Clue(
      id: 'pista_quien_es',
      stage: 'nido',
      image: 'assets/characters/mututu.webp',
      after: t.pistaQuienEs,
    ),
    Clue(
      id: 'pista_por_que_sola',
      stage: 'volver_juntas',
      image: 'assets/items/provisiones.webp',
      after: t.pistaPorQueSola,
    ),
  ],
  bigMissions: [
    MissionTemplate(
      id: 'mision_especial_isla_negra',
      texto: t.misionEspecialIslaNegra,
      character: 'caperucita',
    ),
    MissionTemplate(
      id: 'mision_especial_escarabajos',
      texto: t.misionEspecialEscarabajos,
      character: 'escarabajo',
    ),
  ],
  characters: [
    Character(id: 'caperucita', name: t.sofia, animation: 'caperucita_animada'),
    Character(id: 'sofia_preocupada', name: t.sofia),
    // Sofía caminando, en los tramos.
    Character(
      id: 'caperucita_espalda',
      name: t.sofia,
      animation: 'sofia_caminando',
    ),
    Character(id: 'delfin', name: t.delfin),
    Character(
      id: 'escarabajo',
      name: t.escarabajo,
      animation: 'escarabajo_animado',
    ),
    // La sombra de tormenta, antes de calmarse (etapa 6).
    Character(id: 'mututu_tormenta', name: t.sombraTormenta),
    Character(id: 'mututu', name: t.mututu),
    Character(id: 'mututu_volando', name: t.mututu),
  ],
  items: [
    ItemType(id: 'ramita', texto: t.ramita, notify: false),
    ItemType(id: 'hoja', texto: t.hoja, notify: false),
    // Etapa 1.
    ItemType(id: 'resto_bote', texto: t.restoBote),
    // Etapa 2.
    ItemType(id: 'rincon_faro', texto: t.rinconFaro),
    ItemType(id: 'rincon_grua', texto: t.rinconGrua),
    ItemType(id: 'rincon_bodega', texto: t.rinconBodega),
    ItemType(id: 'rincon_escollera', texto: t.rinconEscollera),
    ItemType(
      id: 'pluma_negra_gigante',
      texto: t.plumaNegraGigante,
      image: 'assets/items/pluma_negra.webp',
    ),
    ItemType(id: 'dibujo_pluma', texto: t.dibujoPluma),
    // Etapa 3.
    ItemType(id: 'huella_gigante', texto: t.huellaGigante),
    ItemType(id: 'dibujo_escarabajo', texto: t.dibujoEscarabajo),
    ItemType(id: 'dibujo_cartel_isla_verde', texto: t.dibujoCartelIslaVerde),
    // Etapa 4.
    ItemType(id: 'palo_antorcha', texto: t.paloAntorcha),
    ItemType(id: 'fuego', texto: t.fuego),
    ItemType(id: 'antorcha', texto: t.antorcha),
    ItemType(id: 'mural_1', texto: t.mural1),
    ItemType(id: 'mural_2', texto: t.mural2),
    ItemType(id: 'mural_3', texto: t.mural3),
    ItemType(id: 'mural_4', texto: t.mural4),
    ItemType(id: 'mural_5', texto: t.mural5),
    ItemType(id: 'dibujo_barco', texto: t.dibujoBarco),
    // Etapa 5.
    ItemType(id: 'repisa', texto: t.repisa),
    ItemType(id: 'refugio', texto: t.refugio),
    // Etapa 6 (y se usan en la 8).
    ItemType(id: 'pluma_vieja', texto: t.plumaVieja),
    // Etapa 7.
    ItemType(id: 'semilla_fuego', texto: t.semillaFuegoIsla),
    ItemType(id: 'coco_agua', texto: t.cocoAgua),
    // Etapa 8.
    ItemType(id: 'practica_miedo_volar', texto: t.practicaMiedoVolar),
    ItemType(id: 'practica_abrir_alas', texto: t.practicaAbrirAlas),
    ItemType(id: 'practica_aletear', texto: t.practicaAletear),
    ItemType(id: 'practica_planear', texto: t.practicaPlanear),
    ItemType(id: 'practica_viento', texto: t.practicaViento),
    ItemType(id: 'practica_noche', texto: t.practicaNoche),
    ItemType(id: 'practica_vuelta_isla', texto: t.practicaVueltaIsla),
    ItemType(id: 'ala_limpia', texto: t.alaLimpia),
    ItemType(id: 'pluma_en_su_lugar', texto: t.plumaEnSuLugar),
    ItemType(id: 'animo', texto: t.animo),
  ],
  stages: [
    Stage(
      id: 'naufragos',
      texto: t.naufragos,
      dialogue: t.dialogoNaufragos,
      music: MusicTrack.tension,
      missions: [
        MissionTemplate(
          id: 'mision_sofia_campamento',
          texto: t.misionSofiaCampamento,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_delfin_orilla',
          texto: t.misionDelfinOrilla,
          character: 'delfin',
        ),
        MissionTemplate(
          id: 'mision_sofia_fogata',
          texto: t.misionSofiaFogata,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_sofia_playa',
          texto: t.misionSofiaPlaya,
          character: 'caperucita',
        ),
      ],
      mapPoint: _playa,
      introCharacter: 'delfin',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap3_stage_1.webp',
      // El delfín los empuja hasta la orilla.
      travelSteps: 2000,
      walkingCharacter: 'delfin',
      requirements: [Requirement('resto_bote', 6)],
      spawns: [
        RandomSpawn(items: ['resto_bote'], every: 100, oneIn: 15),
        _ramitas,
        _hojas,
      ],
      reward: Reward(id: 'campamento', name: t.recompensaCampamento),
    ),
    Stage(
      id: 'muelle_sin_barcos',
      texto: t.muelleSinBarcos,
      dialogue: t.dialogoMuelle,
      music: MusicTrack.tension,
      missions: [
        MissionTemplate(
          id: 'mision_sofia_faro',
          texto: t.misionSofiaFaro,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_sofia_bodega',
          texto: t.misionSofiaBodega,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_delfin_escollera',
          texto: t.misionDelfinEscollera,
          character: 'delfin',
        ),
        MissionTemplate(
          id: 'mision_sofia_amarres',
          texto: t.misionSofiaAmarres,
          character: 'caperucita',
        ),
      ],
      mapPoint: _muelle,
      introCharacter: 'caperucita',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap3_stage_2.webp',
      requirements: [
        Requirement('rincon_faro'),
        Requirement('rincon_grua'),
        Requirement('rincon_bodega'),
        Requirement('rincon_escollera'),
        Requirement('pluma_negra_gigante'),
      ],
      spawns: [
        // Los 4 rincones y, al final, la pluma negra (13.200 pasos, como
        // cuando había 5 rincones).
        FixedSpawn(items: [..._rincones, 'pluma_negra_gigante'], every: 2640),
        // El primer escarabajo: no pide nada, dibuja una pluma.
        OnceSpawn(item: 'dibujo_pluma', at: 8800),
        _ramitas,
        _hojas,
      ],
      reward: Reward(id: 'pluma_negra', name: t.recompensaPlumaNegra),
    ),
    Stage(
      id: 'bosque_piedra',
      texto: t.bosquePiedra,
      dialogue: t.dialogoBosque,
      music: MusicTrack.tension,
      missions: [
        MissionTemplate(
          id: 'mision_escarabajos_ramitas',
          texto: t.misionEscarabajosRamitas,
          character: 'escarabajo',
        ),
        MissionTemplate(
          id: 'mision_escarabajos_hojas',
          texto: t.misionEscarabajosHojas,
          character: 'escarabajo',
        ),
        MissionTemplate(
          id: 'mision_sofia_cuaderno',
          texto: t.misionSofiaCuaderno,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_sofia_huellas',
          texto: t.misionSofiaHuellas,
          character: 'caperucita',
        ),
      ],
      mapPoint: _bosque,
      introCharacter: 'escarabajo',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap3_stage_3.webp',
      requirements: [
        Requirement('huella_gigante', 8),
        Requirement('dibujo_escarabajo', 3),
      ],
      spawns: [
        FixedSpawn(items: ['huella_gigante'], every: 1700),
        RandomSpawn(items: ['dibujo_escarabajo'], every: 100, oneIn: 40),
        OnceSpawn(item: 'dibujo_cartel_isla_verde', at: 7000),
        _ramitas,
        _hojas,
      ],
      reward: Reward(id: 'cuaderno_huellas', name: t.recompensaCuadernoHuellas),
    ),
    Stage(
      id: 'cuevas_murales',
      texto: t.cuevasMurales,
      dialogue: t.dialogoCuevas,
      music: MusicTrack.tension,
      missions: [
        MissionTemplate(
          id: 'mision_sofia_antorchas',
          texto: t.misionSofiaAntorchas,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_escarabajos_fuego',
          texto: t.misionEscarabajosFuego,
          character: 'escarabajo',
        ),
        MissionTemplate(
          id: 'mision_sofia_murales',
          texto: t.misionSofiaMurales,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_escarabajos_cueva',
          texto: t.misionEscarabajosCueva,
          character: 'escarabajo',
        ),
      ],
      mapPoint: _cuevas,
      introCharacter: 'escarabajo',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap3_stage_4.webp',
      travelSteps: 3000,
      requirements: [
        Requirement('antorcha', 4),
        Requirement('mural_1'),
        Requirement('mural_2'),
        Requirement('mural_3'),
        Requirement('mural_4'),
        Requirement('mural_5'),
      ],
      spawns: [
        RandomSpawn(items: ['palo_antorcha'], every: 100, oneIn: 30),
        // El mural N pide tener N antorchas (el 4 y el 5, 4). No se gastan.
        FixedSpawn(
          items: _murales,
          every: 2500,
          conditions: {
            'mural_1': Condition(
              needs: [Requirement('antorcha', 1)],
              waiting: t.muralEspera,
            ),
            'mural_2': Condition(
              needs: [Requirement('antorcha', 2)],
              waiting: t.muralEspera,
            ),
            'mural_3': Condition(
              needs: [Requirement('antorcha', 3)],
              waiting: t.muralEspera,
            ),
            'mural_4': Condition(
              needs: [Requirement('antorcha', 4)],
              waiting: t.muralEspera,
            ),
            'mural_5': Condition(
              needs: [Requirement('antorcha', 4)],
              waiting: t.muralEspera,
            ),
          },
        ),
        OnceSpawn(item: 'dibujo_barco', at: 5000),
        _ramitas,
        _hojas,
      ],
      // Palo + fuego de los escarabajos = antorcha.
      exchanges: [
        Exchange(
          inputs: ['palo_antorcha', 'fuego'],
          count: 1,
          each: true,
          outputs: ['antorcha'],
          message: t.recetaAntorcha,
        ),
      ],
      beetleShop: BeetleShopItem(
        item: 'fuego',
        cost: _precioTienda,
        line: t.tiendaFuego,
      ),
      reward: Reward(id: 'murales', name: t.recompensaMurales),
    ),
    Stage(
      id: 'subida_volcan',
      texto: t.subidaVolcan,
      dialogue: t.dialogoVolcan,
      music: MusicTrack.tension,
      missions: [
        MissionTemplate(
          id: 'mision_sofia_subida',
          texto: t.misionSofiaSubida,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_sofia_refugio',
          texto: t.misionSofiaRefugio,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_escarabajos_camino',
          texto: t.misionEscarabajosCamino,
          character: 'escarabajo',
        ),
        MissionTemplate(
          id: 'mision_sofia_viento',
          texto: t.misionSofiaViento,
          character: 'sofia_preocupada',
        ),
      ],
      mapPoint: _volcan,
      introCharacter: 'sofia_preocupada',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap3_stage_5.webp',
      travelSteps: 4000,
      requirements: [Requirement('repisa', 12), Requirement('refugio', 4)],
      spawns: [
        FixedSpawn(items: ['repisa'], every: 1000),
        RandomSpawn(items: ['refugio'], every: 100, oneIn: 30),
        _ramitas,
        _hojas,
      ],
      beetleShop: BeetleShopItem(
        item: 'refugio',
        cost: _precioTiendaRaro,
        line: t.tiendaRefugio,
        lastOnes: 2,
      ),
      reward: Reward(id: 'cima_volcan', name: t.recompensaCima),
    ),
    Stage(
      id: 'nido',
      texto: t.nidoMututu,
      dialogue: t.dialogoNidoMututu,
      music: MusicTrack.tension,
      missions: [
        MissionTemplate(
          id: 'mision_mututu_plumas_viejas',
          texto: t.misionMututuPlumasViejas,
          character: 'mututu',
        ),
        MissionTemplate(
          id: 'mision_mututu_nido',
          texto: t.misionMututuNido,
          character: 'mututu',
        ),
        MissionTemplate(
          id: 'mision_sofia_crater',
          texto: t.misionSofiaCrater,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_escarabajos_nido',
          texto: t.misionEscarabajosNido,
          character: 'escarabajo',
        ),
      ],
      mapPoint: _nido,
      // En el tramo todavía no se sabe quién es.
      introCharacter: 'caperucita',
      completeCharacter: 'mututu',
      background: 'assets/backgrounds/cap3_stage_6.webp',
      travelSteps: 2000,
      // Las plumas viejas no se entregan: vuelven a su lugar en la etapa 8.
      requirements: [Requirement('pluma_vieja', 9)],
      spawns: [
        RandomSpawn(items: ['pluma_vieja'], every: 100, oneIn: 13),
        _ramitas,
        _hojas,
      ],
      beetleShop: BeetleShopItem(
        item: 'pluma_vieja',
        cost: _precioTienda,
        line: t.tiendaPlumaVieja,
        lastOnes: 2,
      ),
      reward: Reward(id: 'mututu_calma', name: t.recompensaMututuCalma),
    ),
    Stage(
      id: 'volver_juntas',
      texto: t.volverJuntas,
      dialogue: t.dialogoVolverJuntas,
      music: MusicTrack.tension,
      missions: [
        MissionTemplate(
          id: 'mision_mututu_semillas',
          texto: t.misionMututuSemillas,
          character: 'mututu',
        ),
        MissionTemplate(
          id: 'mision_sofia_cocos',
          texto: t.misionSofiaCocos,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_mututu_gramonia',
          texto: t.misionMututuGramonia,
          character: 'mututu',
        ),
        MissionTemplate(
          id: 'mision_escarabajos_provisiones',
          texto: t.misionEscarabajosProvisiones,
          character: 'escarabajo',
        ),
      ],
      mapPoint: _nido,
      introCharacter: 'mututu',
      completeCharacter: 'mututu',
      background: 'assets/backgrounds/cap3_stage_7.webp',
      requirements: [
        Requirement('semilla_fuego', 8),
        Requirement('coco_agua', 5),
      ],
      spawns: [
        RandomSpawn(items: ['semilla_fuego'], every: 100, oneIn: 14),
        RandomSpawn(items: ['coco_agua'], every: 100, oneIn: 22),
        _ramitas,
        _hojas,
      ],
      beetleShop: BeetleShopItem(
        item: 'semilla_fuego',
        cost: _precioTienda,
        line: t.tiendaSemilla,
        lastOnes: 2,
      ),
      reward: Reward(id: 'provisiones', name: t.recompensaProvisiones),
    ),
    Stage(
      id: 'aprender_a_volar',
      texto: t.aprenderAVolar,
      dialogue: t.dialogoVolar,
      music: MusicTrack.tension,
      missions: [
        MissionTemplate(
          id: 'mision_mututu_practicar',
          texto: t.misionAcompanarPracticar,
          character: 'mututu',
        ),
        MissionTemplate(
          id: 'mision_mututu_alas',
          texto: t.misionMututuAlas,
          character: 'mututu',
        ),
        MissionTemplate(
          id: 'mision_mututu_plumas',
          texto: t.misionMututuPlumas,
          character: 'mututu',
        ),
        MissionTemplate(
          id: 'mision_sofia_animo',
          texto: t.misionSofiaAnimo,
          character: 'caperucita',
        ),
      ],
      // La vuelta completa a la isla se cuenta al final (no hay tramo).
      mapPoint: _nido,
      introCharacter: 'mututu',
      completeCharacter: 'mututu_volando',
      background: 'assets/backgrounds/cap3_stage_8.webp',
      requirements: [
        Requirement('practica_miedo_volar'),
        Requirement('practica_abrir_alas'),
        Requirement('practica_aletear'),
        Requirement('practica_planear'),
        Requirement('practica_viento'),
        Requirement('practica_noche'),
        Requirement('practica_vuelta_isla'),
        Requirement('ala_limpia', 6),
        Requirement('pluma_en_su_lugar', 9),
        Requirement('animo', _animos),
      ],
      spawns: [
        // Cada una gasta una pluma vieja de la etapa 6.
        FixedSpawn(
          items: ['pluma_en_su_lugar'],
          every: 2400,
          conditions: {
            'pluma_en_su_lugar': Condition(
              uses: [Requirement('pluma_vieja')],
              waiting: t.plumaEnSuLugarEspera,
            ),
          },
        ),
        // Cada práctica pide un ánimo más que la anterior.
        FixedSpawn(
          items: _practicas,
          every: 2700,
          conditions: {
            'practica_miedo_volar': Condition(
              needs: [Requirement('animo', 1)],
              waiting: t.practicaMiedoVolarEspera,
            ),
            'practica_abrir_alas': Condition(
              needs: [Requirement('animo', 2)],
              waiting: t.practicaAbrirAlasEspera,
            ),
            'practica_aletear': Condition(
              needs: [Requirement('animo', 3)],
              waiting: t.practicaAletearEspera,
            ),
            'practica_planear': Condition(
              needs: [Requirement('animo', 4), Requirement('ala_limpia', 2)],
              waiting: t.practicaPlanearEspera,
            ),
            'practica_viento': Condition(
              needs: [
                Requirement('animo', 5),
                Requirement('pluma_en_su_lugar', 5),
              ],
              waiting: t.practicaVientoEspera,
            ),
            'practica_noche': Condition(
              needs: [Requirement('animo', 6)],
              waiting: t.practicaNocheEspera,
            ),
            // Todo lo demás de la etapa (las otras prácticas salen antes).
            'practica_vuelta_isla': Condition(
              needs: [
                Requirement('animo', _animos),
                Requirement('ala_limpia', 6),
                Requirement('pluma_en_su_lugar', 9),
              ],
              waiting: t.practicaVueltaIslaEspera,
            ),
          },
        ),
        RandomSpawn(items: ['ala_limpia'], every: 100, oneIn: 30),
        _ramitas,
        _hojas,
      ],
      beetleShop: BeetleShopItem(
        item: 'animo',
        cost: _precioTienda,
        line: t.tiendaAnimo,
      ),
      reward: Reward(id: 'alas_listas', name: t.recompensaAlasListas),
    ),
  ],
);
