/// Cifras del Capítulo 3 (lo común, en juego.dart). Los `id` se guardan en
/// el celular. PRUEBA (tanda A): 3 etapas para probar las mecánicas nuevas;
/// en la tanda B, el capítulo de verdad.
library;

import '../logic/chapter.dart';
import '../logic/daily_mission.dart';
import '../logic/music.dart';
import 'juego.dart';
import 'textos.dart' as t;

// ── Mapa de las caminatas (placeholder hasta el dibujo de Iván) ──
const _playa = MapPoint(0.5, 0.9);
const _cuevas = MapPoint(0.5, 0.35);
const _volcan = MapPoint(0.5, 0.5);
const _mar = MapPoint(0.5, 0.98); // Donde se hundió el bote (no es etapa).

/// Lo común que sale en todas las etapas: lo que piden los escarabajos.
const _ramitasYHojas = RandomSpawn(
  items: ['ramita', 'hoja'],
  every: 100,
  oneIn: 3,
);

const _murales = ['mural_1', 'mural_2', 'mural_3', 'mural_4', 'mural_5'];

/// Cada mural necesita una antorcha encendida antes (no se gasta).
const _conAntorcha = Condition(
  needs: [Requirement('antorcha')],
  waiting: t.muralEspera,
);

const chapter3 = Chapter(
  id: 'cap3',
  texto: t.capitulo3,
  walkingBackground: 'assets/backgrounds/mapa_isla_negra.webp',
  mapAspectRatio: 756 / 1344,
  startPoint: _mar,
  islandBackground: 'assets/backgrounds/cap3_isla_negra.webp',
  walkingCharacter: 'caperucita_espalda',
  currencyImage: 'assets/items/caracola.webp',
  coinsPerMiss: missCoins,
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
  // Sin tienda de la etapa: en la Isla Negra no hay Lobo.
  barter: Barter(
    texto: t.truequeEscarabajo,
    character: 'escarabajo',
    fromStage: 1,
    every: 100,
    oneIn: 30,
    // Nunca más de lo que se junta en unos 3.000 pasos (test).
    costs: [
      BarterCost(
        oneInFrom: 40,
        cost: [Requirement('ramita', 4), Requirement('hoja', 3)],
      ),
      BarterCost(
        oneInFrom: 0,
        cost: [Requirement('ramita', 2), Requirement('hoja', 2)],
      ),
    ],
  ),
  revealStage: 2,
  clues: [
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
      stage: 'aprender_a_volar',
      image: 'assets/characters/mututu.webp',
      after: t.pistaQuienEs,
    ),
  ],
  characters: [
    Character(id: 'caperucita', name: t.sofia, animation: 'caperucita_animada'),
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
    ItemType(id: 'antorcha', texto: t.antorcha),
    ItemType(id: 'mural_1', texto: t.mural),
    ItemType(id: 'mural_2', texto: t.mural),
    ItemType(id: 'mural_3', texto: t.mural),
    ItemType(id: 'mural_4', texto: t.mural),
    ItemType(id: 'mural_5', texto: t.mural),
    ItemType(id: 'pluma_vieja', texto: t.plumaVieja),
    ItemType(id: 'dibujo_barco', texto: t.dibujoBarco),
    // Etapa 3.
    ItemType(id: 'practica_abrir_alas', texto: t.practicaAbrirAlas),
    ItemType(id: 'practica_saltito', texto: t.practicaSaltito),
    ItemType(id: 'practica_despegar', texto: t.practicaDespegar),
    ItemType(id: 'ala_limpia', texto: t.alaLimpia),
    ItemType(id: 'animo', texto: t.animo),
    ItemType(id: 'pluma_en_su_lugar', texto: t.plumaEnSuLugar),
  ],
  stages: [
    Stage(
      id: 'naufragos',
      texto: t.naufragos,
      dialogue: t.dialogoNaufragos,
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
      requirements: [Requirement('resto_bote', 6)],
      spawns: [
        RandomSpawn(items: ['resto_bote'], every: 100, oneIn: 15),
        _ramitasYHojas,
      ],
      reward: Reward(id: 'campamento', name: t.recompensaCampamento),
    ),
    Stage(
      id: 'cuevas_murales',
      texto: t.cuevasMurales,
      dialogue: t.dialogoCuevas,
      music: MusicTrack.misterio,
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
          id: 'mision_sofia_antorchas',
          texto: t.misionSofiaAntorchas,
          character: 'caperucita',
        ),
        MissionTemplate(
          id: 'mision_sofia_cuaderno',
          texto: t.misionSofiaCuaderno,
          character: 'caperucita',
        ),
      ],
      mapPoint: _cuevas,
      introCharacter: 'escarabajo',
      completeCharacter: 'caperucita',
      background: 'assets/backgrounds/cap3_stage_4.webp',
      travelSteps: 1000,
      requirements: [
        Requirement('antorcha', 4),
        Requirement('mural_1'),
        Requirement('mural_2'),
        Requirement('mural_3'),
        Requirement('mural_4'),
        Requirement('mural_5'),
        // Se juntan acá y se usan en la etapa siguiente.
        Requirement('pluma_vieja', 3),
      ],
      spawns: [
        RandomSpawn(items: ['antorcha'], every: 100, oneIn: 40),
        FixedSpawn(
          items: _murales,
          every: 1500,
          conditions: {
            'mural_1': _conAntorcha,
            'mural_2': _conAntorcha,
            'mural_3': _conAntorcha,
            'mural_4': _conAntorcha,
            'mural_5': _conAntorcha,
          },
        ),
        RandomSpawn(items: ['pluma_vieja'], every: 100, oneIn: 25),
        OnceSpawn(item: 'dibujo_barco', at: 3000),
        _ramitasYHojas,
      ],
      exchanges: [
        Exchange(
          inputs: ['ramita'],
          count: 6,
          outputs: ['antorcha'],
          message: t.canjeAntorcha,
        ),
      ],
      reward: Reward(id: 'murales', name: t.recompensaMurales),
    ),
    Stage(
      id: 'aprender_a_volar',
      texto: t.aprenderAVolar,
      dialogue: t.dialogoVolar,
      music: MusicTrack.vuelo,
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
      mapPoint: _volcan,
      introCharacter: 'mututu',
      completeCharacter: 'mututu_volando',
      background: 'assets/backgrounds/cap3_stage_8.webp',
      travelSteps: 1000,
      requirements: [
        Requirement('practica_abrir_alas'),
        Requirement('practica_saltito'),
        Requirement('practica_despegar'),
        Requirement('ala_limpia', 3),
        Requirement('animo'),
        Requirement('pluma_en_su_lugar', 3),
      ],
      spawns: [
        FixedSpawn(
          items: [
            'practica_abrir_alas',
            'practica_saltito',
            'practica_despegar',
          ],
          every: 1500,
          conditions: {
            'practica_saltito': Condition(
              needs: [Requirement('ala_limpia', 2)],
              waiting: t.practicaSaltitoEspera,
            ),
            'practica_despegar': Condition(
              needs: [Requirement('animo')],
              waiting: t.practicaDespegarEspera,
            ),
          },
        ),
        RandomSpawn(items: ['ala_limpia'], every: 100, oneIn: 30),
        RandomSpawn(items: ['animo'], every: 100, oneIn: 60),
        // Cada una gasta una pluma vieja de la etapa anterior.
        FixedSpawn(
          items: ['pluma_en_su_lugar'],
          every: 1200,
          conditions: {
            'pluma_en_su_lugar': Condition(
              uses: [Requirement('pluma_vieja')],
              waiting: t.plumaEnSuLugarEspera,
            ),
          },
        ),
        _ramitasYHojas,
      ],
      reward: Reward(id: 'alas_listas', name: t.recompensaAlasListas),
    ),
  ],
);
