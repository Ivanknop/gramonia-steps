/// Cifras del Capítulo 1 (lo común, en juego.dart). Los `id` se guardan en
/// el celular: no cambiarlos sin migrar la partida. Más en docs/codigo.md.
library;

import '../logic/chapter.dart';
import '../logic/daily_mission.dart';
import '../logic/music.dart';
import 'juego.dart';
import 'textos.dart' as t;

/// Bienes del barco: se compran con el botón de la etapa (y en la tienda),
/// a este precio cada uno.
const goodsPrice = 20;

// ── Mapa de las caminatas ──
// Cada lugar en walking.webp, como fracción del dibujo (x: 0 izquierda,
// 1 derecha; y: 0 arriba, 1 abajo).

const _campoCaperucitas = MapPoint(0.85, 0.53); // Las casitas lilas.
const _arbolMagico = MapPoint(0.51, 0.47); // Las raíces del Árbol.
const _bosqueMagico = MapPoint(0.25, 0.53); // El laberinto de agua.
const _muelle = MapPoint(0.62, 0.83); // Los barcos.
const _montanaDragon = MapPoint(0.72, 0.18); // La cumbre nevada.
const _ciudad = MapPoint(0.53, 0.75); // El pueblo amurallado.

const _ofrendas = ['piedra_fuego', 'agua_cascada', 'escama', 'flor_nubes'];
const _bienes = ['madera', 'clavos', 'cuerdas', 'bandera', 'ancla'];

const chapter1 = Chapter(
  id: 'cap1',
  bigMissions: [
    MissionTemplate(
      id: 'mision_especial_rocanon',
      texto: t.misionEspecialRocanon,
      character: 'rocanon',
    ),
    MissionTemplate(
      id: 'mision_especial_dragones',
      texto: t.misionEspecialDragones,
      character: 'dragones',
    ),
    MissionTemplate(
      id: 'mision_especial_hada',
      texto: t.misionEspecialHada,
      character: 'hada_madrina',
    ),
  ],
  texto: t.capitulo1,
  walkingBackground: 'assets/backgrounds/walking.webp',
  // Ancho / alto del dibujo del mapa (768 × 1376).
  mapAspectRatio: 768 / 1376,
  // La Isla Negra (el barco frente a la isla de Mututu).
  islandBackground: 'assets/backgrounds/isla_negra.webp',
  walkingCharacter: 'caperucita_espalda',
  // Atiende la Tienda del Lobo.
  shopkeeper: 'lobo',
  currencyImage: 'assets/items/piedrita.webp',
  shopBackground: 'assets/backgrounds/tienda.webp',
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
    // Sofía caminando de frente, en los tramos hasta el Muelle.
    Character(
      id: 'sofia_frente',
      name: t.sofia,
      animation: 'sofia_caminando_frente',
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
    // Piden ayuda en las misiones del día.
    Character(id: 'viejo_marinero', name: t.viejoMarinero),
    Character(id: 'timoteo', name: t.timoteo),
    Character(id: 'cleo', name: t.cleo),
    Character(id: 'kiribiki', name: t.kiribiki),
    Character(id: 'jirafa', name: t.jirafa),
    Character(id: 'robertita', name: t.robertita),
    Character(id: 'abuelita', name: t.abuelita),
    Character(id: 'oso', name: t.oso),
    Character(id: 'alce', name: t.alce),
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
      missions: [
        MissionTemplate(
          id: 'mision_abuelita_lana',
          texto: t.misionAbuelitaLana,
          character: 'abuelita',
        ),
        MissionTemplate(
          id: 'mision_hormigas_petalos',
          texto: t.misionHormigasPetalos,
          character: 'hormigas',
        ),
        MissionTemplate(
          id: 'mision_timoteo_ramo',
          texto: t.misionTimoteoRamo,
          character: 'timoteo',
        ),
        MissionTemplate(
          id: 'mision_cleo_ovejas',
          texto: t.misionCleoOvejas,
          character: 'cleo',
        ),
        MissionTemplate(
          id: 'mision_abuelita_regar',
          texto: t.misionAbuelitaRegar,
          character: 'abuelita',
        ),
      ],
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
      missions: [
        MissionTemplate(
          id: 'mision_abuelita_moras',
          texto: t.misionAbuelitaMoras,
          character: 'abuelita',
        ),
        MissionTemplate(
          id: 'mision_abuelita_ovillo',
          texto: t.misionAbuelitaOvillo,
          character: 'abuelita',
        ),
        MissionTemplate(
          id: 'mision_timoteo_caminar',
          texto: t.misionTimoteoCaminar,
          character: 'timoteo',
        ),
        MissionTemplate(
          id: 'mision_hada_rocio',
          texto: t.misionHadaRocio,
          character: 'hada_madrina',
        ),
        MissionTemplate(
          id: 'mision_hormigas_migas',
          texto: t.misionHormigasMigas,
          character: 'hormigas',
        ),
      ],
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
      missions: [
        MissionTemplate(
          id: 'mision_rocanon_semillas',
          texto: t.misionRocanonSemillas,
          character: 'rocanon',
        ),
        MissionTemplate(
          id: 'mision_rocanon_ramitas',
          texto: t.misionRocanonRamitas,
          character: 'rocanon',
        ),
        MissionTemplate(
          id: 'mision_hada_raices',
          texto: t.misionHadaRaices,
          character: 'hada_madrina',
        ),
        MissionTemplate(
          id: 'mision_hormigas_hojas',
          texto: t.misionHormigasHojas,
          character: 'hormigas',
        ),
        MissionTemplate(
          id: 'mision_cleo_siesta',
          texto: t.misionCleoSiesta,
          character: 'cleo',
        ),
      ],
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
      missions: [
        MissionTemplate(
          id: 'mision_hormigas_camino',
          texto: t.misionHormigasCamino,
          character: 'hormigas',
        ),
        MissionTemplate(
          id: 'mision_oso_nectar',
          texto: t.misionOsoNectar,
          character: 'oso',
        ),
        MissionTemplate(
          id: 'mision_alce_camino',
          texto: t.misionAlceCamino,
          character: 'alce',
        ),
        MissionTemplate(
          id: 'mision_jirafa_bufanda',
          texto: t.misionJirafaBufanda,
          character: 'jirafa',
        ),
        MissionTemplate(
          id: 'mision_hormigas_invierno',
          texto: t.misionHormigasInvierno,
          character: 'hormigas',
        ),
      ],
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
      // Hasta el Muelle, Sofía camina de frente.
      walkingCharacter: 'sofia_frente',
      missions: [
        MissionTemplate(
          id: 'mision_marinero_redes',
          texto: t.misionMarineroRedes,
          character: 'viejo_marinero',
        ),
        MissionTemplate(
          id: 'mision_marinero_caracoles',
          texto: t.misionMarineroCaracoles,
          character: 'viejo_marinero',
        ),
        MissionTemplate(
          id: 'mision_kiribiki_ensalada',
          texto: t.misionKiribikiEnsalada,
          character: 'kiribiki',
        ),
        MissionTemplate(
          id: 'mision_lobo_mochila',
          texto: t.misionLoboMochila,
          character: 'lobo',
        ),
      ],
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
      missions: [
        MissionTemplate(
          id: 'mision_robertita_piedra',
          texto: t.misionRobertitaPiedra,
          character: 'robertita',
        ),
        MissionTemplate(
          id: 'mision_dragones_gemas',
          texto: t.misionDragonesGemas,
          character: 'dragones',
        ),
        MissionTemplate(
          id: 'mision_robertita_volar',
          texto: t.misionRobertitaVolar,
          character: 'robertita',
        ),
        MissionTemplate(
          id: 'mision_dragones_lustrar',
          texto: t.misionDragonesLustrar,
          character: 'dragones',
        ),
      ],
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
      // El Lobo no vende ofrendas: vende gemas para el canje.
      shopItem: ShopItem('gema', price: 50),
      reward: Reward(id: 'tormenta_calmada', name: t.recompensaMontana),
    ),
    Stage(
      id: 'casa_papa',
      missions: [
        MissionTemplate(
          id: 'mision_papa_frutillas',
          texto: t.misionPapaFrutillas,
          character: 'papa',
        ),
        MissionTemplate(
          id: 'mision_papa_chocolatada',
          texto: t.misionPapaChocolatada,
          character: 'papa',
        ),
        MissionTemplate(
          id: 'mision_cleo_ciudad',
          texto: t.misionCleoCiudad,
          character: 'cleo',
        ),
        MissionTemplate(
          id: 'mision_kiribiki_queso',
          texto: t.misionKiribikiQueso,
          character: 'kiribiki',
        ),
        MissionTemplate(
          id: 'mision_oso_correo',
          texto: t.misionOsoCorreo,
          character: 'oso',
        ),
      ],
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
      // Hasta el Muelle, Sofía camina de frente.
      walkingCharacter: 'sofia_frente',
      missions: [
        MissionTemplate(
          id: 'mision_marinero_sogas',
          texto: t.misionMarineroSogas,
          character: 'viejo_marinero',
        ),
        MissionTemplate(
          id: 'mision_papa_viaje',
          texto: t.misionPapaViaje,
          character: 'papa',
        ),
        MissionTemplate(
          id: 'mision_lobo_cajas',
          texto: t.misionLoboCajas,
          character: 'lobo',
        ),
        MissionTemplate(
          id: 'mision_hada_brujula',
          texto: t.misionHadaBrujula,
          character: 'hada_madrina',
        ),
      ],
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
