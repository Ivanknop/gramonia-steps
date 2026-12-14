/// Estructura de un capítulo: tipos de objeto, etapas y reglas de aparición.
/// Los valores concretos están en `lib/data/`.
library;

import 'daily_mission.dart';
import 'music.dart';
import 'story.dart';
import 'wallet.dart';

/// Nombre de la moneda del capítulo (piedritas, caracolas). Es la misma
/// billetera en todos: cambia solo cómo se llama.
class TextoMoneda {
  const TextoMoneda({required this.singular, required this.plural});

  /// "piedrita".
  final String singular;

  /// "piedritas".
  final String plural;

  /// "Piedritas" (títulos).
  String get titulo => plural[0].toUpperCase() + plural.substring(1);
}

/// Textos de un objeto (se escriben en lib/data/textos.dart).
class TextoObjeto {
  const TextoObjeto({
    required this.nombre,
    required this.conArticulo,
    required this.mensaje,
  });

  final String nombre;

  /// Para "¡Encontraste `conArticulo`!".
  final String conArticulo;

  /// Lo que dice el cartel al encontrarlo.
  final String mensaje;
}

/// Textos de una etapa (se escriben en lib/data/textos.dart).
class TextoEtapa {
  const TextoEtapa({
    required this.nombre,
    required this.lugar,
    this.articulo = '',
    this.camino = '',
    this.llegada,
    required this.tarjeta,
    required this.alTerminar,
  });

  final String nombre;

  /// Lugar al que se llega (`Caminando hasta <lugar>`).
  final String lugar;

  /// Artículo del lugar ("el", "la" o nada), para "Llegaste al Muelle".
  final String articulo;

  /// Texto durante el tramo de caminata (si la etapa tiene).
  final String camino;

  /// Título de la pantalla de llegada (y de la notificación), si no es
  /// "Llegaste a …": por ejemplo, cuando el tramo termina antes de
  /// llegar de verdad.
  final String? llegada;

  /// Recordatorio de qué hay que juntar, en la tarjeta de la etapa.
  final String tarjeta;

  /// Texto de la ventana de fin de etapa.
  final String alTerminar;
}

/// Textos de un capítulo (se escriben en lib/data/textos.dart).
class TextoCapitulo {
  const TextoCapitulo({
    required this.numero,
    required this.titulo,
    this.intro = const [],
    required this.cierre,
    required this.terminado,
    this.tienda = '',
    this.tiendaCerrada = '',
    this.tiendaDichos = const [],
    this.tiendaEstetica = const [],
    this.pistas,
    required this.moneda,
    this.viaje = 'Caminando hasta',
    this.nombreJuego,
  });

  /// El título grande de la portada en este capítulo ("Navegando por
  /// Gramonia"). Null: el de siempre.
  final String? nombreJuego;

  /// Cómo se llama la moneda en este capítulo.
  final TextoMoneda moneda;

  /// "Capítulo 1" (en la bolsa y en la pantalla de título).
  final String numero;

  /// "La pluma del Rocanón".
  final String titulo;

  /// "Capítulo 1: La pluma del Rocanón".
  String get nombre => '$numero: $titulo';

  /// Diálogo de la introducción (se ve una sola vez, al empezar).
  final List<Linea> intro;

  /// Líneas del cierre, antes de "Continuará...".
  final List<String> cierre;

  /// Título de la tarjeta del final ("¡El barco zarpó!").
  final String terminado;

  /// Nombre de la tienda ("Tienda del Lobo").
  final String tienda;

  /// Lo que dice quien atiende la tienda con el capítulo terminado.
  final String tiendaCerrada;

  /// Lo que dice quien atiende la tienda al tocarlo (uno por vez).
  final List<String> tiendaDichos;

  /// Lo que dice al vender algo de "Para Sofía" (uno al azar). `{objeto}`
  /// es lo que se compró.
  final List<String> tiendaEstetica;

  /// Cómo se viaja en los tramos: "Caminando hasta" o, en el mar,
  /// "Navegando hasta".
  final String viaje;

  /// Título de la página de pistas de la Bolsa, si el capítulo tiene.
  final String? pistas;
}

/// Textos de una parada en un tramo (se escriben en lib/data/textos.dart).
class TextoParada {
  const TextoParada({required this.lugar, required this.texto});

  /// "Isla Verde".
  final String lugar;

  /// Lo que se cuenta al pasar.
  final String texto;
}

/// Una parada dentro del tramo de "llegar" de una etapa: al pasar por
/// [at] pasos, se ve su dibujo y un texto corto. No frena los pasos ni pide
/// nada, y no es una etapa.
class Stop {
  const Stop({
    required this.id,
    required this.at,
    required this.texto,
    this.mapPoint,
  });

  /// Se guarda en el celular (que ya se vio): no cambiarlo sin migrar.
  final String id;

  /// Pasos del tramo en los que se pasa por la parada.
  final int at;
  final TextoParada texto;

  /// Dónde queda en el mapa: la cruz pasa por acá. Null: en línea recta.
  final MapPoint? mapPoint;

  /// Dibujo del lugar.
  String get image => 'assets/lugares/$id.webp';
}

/// Un tipo de objeto que se puede tener en el inventario.
class ItemType {
  const ItemType({
    required this.id,
    required this.texto,
    this.notify = true,
    this._image,
  });

  /// Se guarda en el celular: no cambiarlo sin migrar la partida.
  final String id;
  final TextoObjeto texto;

  String get name => texto.nombre;

  /// Nombre con artículo, para "¡Encontraste `foundName`!".
  String get foundName => texto.conArticulo;

  final String? _image;

  /// Dibujo (ruta del asset). Por defecto, `assets/objetos/<id>.webp`.
  String get image => _image ?? 'assets/objetos/$id.webp';

  /// Texto del aviso al conseguirlo.
  String get message => texto.mensaje;

  /// Si es falso, no hay aviso propio (objetos muy frecuentes, como gemas).
  final bool notify;
}

/// Lo que se gana al terminar una etapa. No se guarda en el celular: se
/// deduce de la etapa en la que va la partida.
class Reward {
  const Reward({required this.id, required this.name, this._image});

  final String id;
  final String name;
  final String? _image;

  /// Dibujo (ruta del asset). Por defecto, `assets/objetos/<id>.webp`.
  String get image => _image ?? 'assets/objetos/$id.webp';
}

/// Dibujos que salen del canon (`canon/assets/personajes/`), sin copia en el
/// juego. Los propios (y las caperuzas de colores) están en `assets/personajes/`.
/// Cada uno se declara en el pubspec (test/data/canon_characters_test.dart).
const canonCharacters = {
  'barco_navega',
  'caperucita',
  'caperucita_animada',
  'caperucita_espalda',
  'caperucita_sin_caperuza',
  'dragones',
  'hada_madrina',
  'hada_madrina_animada',
  'hormigas',
  'lobo',
  'lobo_animado',
  'papa',
  'rocanon',
  'rocanon_animado',
  'sofia_caminando',
  'sofia_caminando_frente',
  'sofia_frente',
  'sofia_preocupada',
};

const canonCharactersFolder = 'canon/assets/personajes/';
const charactersFolder = 'assets/personajes/';

/// Ruta del dibujo [id]: del canon o del juego.
String characterImage(String id) =>
    '${canonCharacters.contains(id) ? canonCharactersFolder : charactersFolder}$id.webp';

/// El id de un dibujo de personaje (del canon o del juego), o null si
/// [asset] no es uno.
String? characterIdOf(String asset) {
  if (!asset.endsWith('.webp')) return null;
  for (final folder in [canonCharactersFolder, charactersFolder]) {
    if (asset.startsWith(folder)) {
      return asset.substring(folder.length, asset.length - '.webp'.length);
    }
  }
  return null;
}

/// Un personaje que aparece junto a los textos de la historia.
class Character {
  const Character({
    required this.id,
    required this.name,
    this.animation,
    this._image,
  });

  final String id;
  final String name;
  final String? _image;

  /// Nombre del dibujo animado (sale de un GIF de arte/personajes/). Se usa
  /// en los diálogos y, el del personaje que camina, en la caminata. Si no
  /// hay, se ve el dibujo quieto.
  final String? animation;

  /// Dibujo (ruta del asset). Por defecto, el de [characterImage].
  String get image => _image ?? characterImage(id);

  String? get animatedImage =>
      animation == null ? null : characterImage(animation!);
}

/// Cómo aparece un objeto mientras se camina: el primero que falte de la
/// etapa o, si son comunes, uno al azar (ver docs/codigo.md).
sealed class Spawn {
  const Spawn({required this.items, required this.every});

  final List<String> items;

  /// Cada cuántos pasos se tira (o sale, si es fijo).
  final int every;

  /// Identifica a la aparición dentro de la etapa (para la garantía).
  String get key => items.first;
}

/// Cada [every] pasos se tira un número del 1 al [oneIn]; si sale 1, aparece.
/// Si pasan 3 × [oneIn] × [every] pasos sin que salga, sale seguro.
class RandomSpawn extends Spawn {
  const RandomSpawn({
    required super.items,
    required super.every,
    required this.oneIn,
    this.coinsOnMiss = true,
  });

  final int oneIn;

  /// Si al fallar la tirada da monedas (las ramitas y hojas, no).
  final bool coinsOnMiss;

  /// Pasos sin aparecer después de los cuales sale seguro.
  int get guaranteeSteps => 3 * oneIn * every;
}

/// Sale uno cada [every] pasos, sin azar. Con [conditions], un objeto
/// espera hasta tener lo que pide; los que siguen salen después, en orden.
class FixedSpawn extends Spawn {
  const FixedSpawn({
    required super.items,
    required super.every,
    this.conditions = const {},
  });

  /// Lo que pide cada objeto (por id) antes de salir.
  final Map<String, Condition> conditions;
}

/// Lo que pide un objeto fijo antes de salir: tener [needs] y gastar [uses].
/// Mientras falte, se ve [waiting] en la tarjeta de la etapa.
class Condition {
  const Condition({
    this.needs = const [],
    this.uses = const [],
    required this.waiting,
  });

  final List<Requirement> needs;
  final List<Requirement> uses;
  final String waiting;

  bool isMet(Map<String, int> inventory) =>
      [...needs, ...uses].every((r) => (inventory[r.item] ?? 0) >= r.count);
}

/// Sale una sola vez, a los [at] pasos de la etapa (sin contar el tramo).
/// Si la etapa termina antes, sale al terminarla. Es un objeto que la etapa
/// no pide (un dibujo de escarabajo para las pistas).
class OnceSpawn extends Spawn {
  const OnceSpawn({required this.item, required int at})
    : super(items: const [], every: at);

  final String item;

  int get at => every;

  @override
  List<String> get items => [item];
}

/// Cada [every] pasos, 1 en [oneIn] de sumar [coins] monedas. No es un
/// objeto: no va a la bolsa ni tiene garantía.
class CoinSpawn extends Spawn {
  const CoinSpawn({required super.every, required this.oneIn, this.coins = 1})
    : super(items: const []);

  final int oneIn;
  final int coins;

  @override
  String get key => 'monedas';
}

/// Los objetos de [outputs] se compran con monedas de la billetera, [price]
/// cada uno, con un botón en la etapa (no es automático). Se compra el
/// primero que falte.
class CoinPurchase {
  const CoinPurchase({
    required this.price,
    required this.outputs,
    required this.message,
  });

  final int price;
  final List<String> outputs;

  /// Texto del cartel. `{objeto}` se reemplaza por lo que se compró.
  final String message;
}

/// La tienda de los escarabajos de una etapa: cambia [item] por [cost]
/// (ramitas y hojas) mientras haga falta. [line] es lo que se cuenta.
class BeetleShopItem {
  const BeetleShopItem({
    required this.item,
    required this.cost,
    required this.line,
    this.lastOnes,
  });

  final String item;
  final List<Requirement> cost;
  final String line;

  /// Si está, solo ayuda con los últimos que faltan (para el balance).
  final int? lastOnes;
}

/// Lo único que vende la Tienda del Lobo en una etapa, en vez de lo que pide:
/// [item] a [price] monedas cada uno.
class ShopItem {
  const ShopItem(this.item, {required this.price});

  final String item;
  final int price;
}

/// Quien acompaña desde la etapa [fromStage] (el delfín). En los tramos
/// junta [spawn]; con [feedCount], "Alimentar" adelanta [boostSteps] pasos.
/// En la tienda, a [price].
class Companion {
  const Companion({
    required this.character,
    required this.fromStage,
    required this.spawn,
    required this.feedCount,
    required this.boostSteps,
    required this.price,
    required this.line,
    required this.feedLabel,
    required this.fedMessage,
  });

  /// Personaje (por id).
  final String character;

  /// Índice de la primera etapa en la que acompaña.
  final int fromStage;

  /// Lo que sale en los tramos (un solo objeto).
  final RandomSpawn spawn;
  final int feedCount;
  final int boostSteps;
  final int price;

  /// Textos (de textos.dart), con {peces} y {pasos}: lo que se ve en el
  /// tramo, el botón y el aviso al alimentarlo.
  final String line;
  final String feedLabel;
  final String fedMessage;

  String get item => spawn.items.single;
}

/// Textos del trueque (se escriben en lib/data/textos.dart).
class TextoTrueque {
  const TextoTrueque({
    required this.nombre,
    required this.aparece,
    required this.oferta,
    required this.aceptar,
    required this.gracias,
    required this.seVa,
    this.tienda = '',
  });

  /// "Escarabajo".
  final String nombre;

  /// Aviso al aparecer.
  final String aparece;

  /// En la tarjeta: `{objeto}` y `{precio}`.
  final String oferta;

  /// Botón para aceptar.
  final String aceptar;

  /// Aviso al aceptar: `{objeto}`.
  final String gracias;

  /// Aviso cuando se va sin trueque.
  final String seVa;

  /// Título de la tienda de los escarabajos.
  final String tienda;
}

/// Cuánto pide el escarabajo por un objeto que sale 1 en [oneInFrom] o más
/// raro (los escalones van del más raro al más común).
class BarterCost {
  const BarterCost({required this.oneInFrom, required this.cost});

  final int oneInFrom;
  final List<Requirement> cost;
}

/// Trueque: desde la etapa [fromStage] aparece [character] (cada [every]
/// pasos, 1 en [oneIn]) y cambia lo que le falta a la etapa por [costs].
class Barter {
  const Barter({
    required this.texto,
    required this.character,
    required this.fromStage,
    required this.every,
    required this.oneIn,
    required this.costs,
  });

  final TextoTrueque texto;
  final String character;
  final int fromStage;
  final int every;
  final int oneIn;
  final List<BarterCost> costs;

  /// Para la garantía, en [ChapterProgress.sinceLast].
  static const key = 'trueque';

  int get guaranteeSteps => 3 * oneIn * every;

  /// Lo que pide por un objeto que sale 1 en [oneInOfItem].
  List<Requirement> costFor(int oneInOfItem) => costs
      .firstWhere((c) => oneInOfItem >= c.oneInFrom, orElse: () => costs.last)
      .cost;
}

/// Una pista de "Lo que sabemos de…": se destraba al conseguir [item] o al
/// terminar la etapa [stage]. Antes de la revelación se ve [before] (si no
/// hay, todavía no se ve) y después, [after].
class Clue {
  const Clue({
    required this.id,
    this.item,
    this.stage,
    this.image,
    this.before,
    required this.after,
  });

  final String id;
  final String? item;
  final String? stage;
  final String? image;
  final String? before;
  final String after;
}

/// Al juntar [count] objetos de [inputs], se cambian solos por el primero que
/// falte de [outputs].
class Exchange {
  const Exchange({
    required this.inputs,
    required this.count,
    required this.outputs,
    required this.message,
    this.each = false,
  });

  final List<String> inputs;
  final int count;
  final List<String> outputs;

  /// Receta: pide [count] de cada uno de [inputs] (palo y fuego), no
  /// [count] entre todos.
  final bool each;

  /// Cuántos hay para el canje (en las recetas, el que menos hay).
  int have(Map<String, int> inventory) => each
      ? inputs.map((id) => inventory[id] ?? 0).reduce((a, b) => a < b ? a : b)
      : inputs.fold(0, (sum, id) => sum + (inventory[id] ?? 0));

  /// Texto del aviso. `{objeto}` se reemplaza por el objeto que se recibe.
  final String message;
}

/// Un punto del mapa de las caminatas, como fracción del dibujo: [x] de 0
/// (borde izquierdo) a 1 (derecho), [y] de 0 (arriba) a 1 (abajo).
class MapPoint {
  const MapPoint(this.x, this.y);

  final double x;
  final double y;

  /// El punto que está a [t] (de 0 a 1) del camino entre este y [other].
  MapPoint lerp(MapPoint other, double t) =>
      MapPoint(x + (other.x - x) * t, y + (other.y - y) * t);

  @override
  bool operator ==(Object other) =>
      other is MapPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'MapPoint($x, $y)';
}

/// Un objeto que pide la etapa, y cuántos.
class Requirement {
  const Requirement(this.item, [this.count = 1]);

  final String item;
  final int count;
}

class Stage {
  const Stage({
    required this.id,
    required this.texto,
    this.dialogue = const [],
    this.music = MusicTrack.aventura,
    this.travelSteps = 0,
    this.stops = const [],
    this.handsOver = false,
    required this.requirements,
    required this.spawns,
    this.exchanges = const [],
    this.coinPurchase,
    this.shopItem,
    this.shopClosed,
    this.beetleShop,
    required this.reward,
    required this.background,
    required this.introCharacter,
    required this.completeCharacter,
    this.mapPoint,
    this.missions = const [],
    this.walkingCharacter,
  });

  /// Se guarda en el celular: no cambiarlo sin migrar la partida.
  final String id;
  final TextoEtapa texto;

  String get name => texto.nombre;

  /// Ilustración de fondo (ruta del asset).
  final String background;

  /// Lugar al que se llega en esta etapa (`Caminando hasta <lugar>`).
  String get place => texto.lugar;

  /// Artículo del lugar ("el", "la" o nada), para "Llegaste al Muelle".
  String get placeArticle => texto.articulo;

  /// Imagen de la pantalla de llegada (puede ser animada). Si no existe, se
  /// usa [background].
  String get arrivalImage => 'assets/lugares/$id.webp';

  /// Diálogo al entrar a la etapa (después de llegar). Puede no haber.
  final List<Linea> dialogue;

  /// Misiones del día posibles mientras se va a esta etapa o se está en
  /// ella: quién pide ayuda cerca y para qué.
  final List<MissionTemplate> missions;

  bool get hasDialogue => dialogue.isNotEmpty;

  /// Música de la etapa, también durante su tramo de caminata.
  final MusicTrack music;

  /// Al terminar la etapa anterior hay que "entrar" a esta: con la pantalla
  /// de llegada (si hay tramo) y el diálogo (si hay).
  bool get hasEntrance => hasTravel || hasDialogue;

  /// Recordatorio de qué juntar (en la tarjeta de la etapa).
  String get intro => texto.tarjeta;

  /// Tramo de viaje al principio de la etapa: no aparece ningún objeto.
  final int travelSteps;

  /// Quién se ve en el tramo de esta etapa, si no es el de siempre
  /// ([Chapter.walkingCharacter]): por ejemplo, Sofía de frente.
  final String? walkingCharacter;

  /// Paradas dentro del tramo de viaje, en orden.
  final List<Stop> stops;

  /// Si al completar la etapa se entregan los objetos que pide (los peces
  /// al delfín): salen del inventario, pero siguen en la bolsa.
  final bool handsOver;
  String get travelText => texto.camino;

  final List<Requirement> requirements;
  final List<Spawn> spawns;
  final List<Exchange> exchanges;

  /// Bienes que se compran con monedas, con su botón (el barco).
  final CoinPurchase? coinPurchase;

  /// Si está, la tienda vende solo esto en la etapa (las gemas del canje).
  final ShopItem? shopItem;

  /// Lo que cambian los escarabajos en esta etapa, o null.
  final BeetleShopItem? beetleShop;

  /// Si está, la tienda no vende nada en esta etapa, ni siquiera en su
  /// tramo ni la comida de quien acompaña (la tormenta). Es lo que dice
  /// quien atiende.
  final String? shopClosed;
  final Reward reward;
  String get completeMessage => texto.alTerminar;

  /// Personajes (por id) junto a la intro y en la ventana de fin de etapa.
  final String introCharacter;
  final String completeCharacter;

  bool get hasTravel => travelSteps > 0;

  /// Dónde queda [place] en el mapa de las caminatas (para la cruz que
  /// muestra por dónde va Sofía). Sin punto, no hay cruz.
  final MapPoint? mapPoint;

  bool isRequired(String itemId) => requirements.any((r) => r.item == itemId);

  int requiredCount(String itemId) {
    for (final r in requirements) {
      if (r.item == itemId) return r.count;
    }
    return 0;
  }
}

class Chapter {
  const Chapter({
    required this.id,
    required this.texto,
    required this.items,
    required this.stages,
    required this.walkingBackground,
    required this.mapAspectRatio,
    required this.islandBackground,
    required this.characters,
    required this.walkingCharacter,
    this.shopkeeper,
    this.shopBackground,
    required this.currencyImage,
    this.coinsPerMiss = CoinRange.none,
    this.startPoint,
    this.cover,
    this.companion,
    this.bigMissions = const [],
    this.renamedMissions = const {},
    this.barter,
    this.clues = const [],
    this.revealStage,
  });

  /// Trueque con escarabajos (en vez de la tienda de la etapa), o null.
  final Barter? barter;

  /// Pistas de la Bolsa ([TextoCapitulo.pistas]), en orden.
  final List<Clue> clues;

  /// Índice de la etapa desde la que (al entrar) las pistas dicen la verdad.
  final int? revealStage;

  /// Se guarda en el celular (`cap1`, `cap2`…): no cambiarlo sin migrar la
  /// partida.
  final String id;
  final TextoCapitulo texto;

  String get name => texto.nombre;

  /// Monedas en cada tirada al azar en la que no sale el objeto (mientras
  /// a la etapa le falte algo).
  final CoinRange coinsPerMiss;
  final List<ItemType> items;
  final List<Stage> stages;
  final List<Character> characters;

  /// Dibujo de la moneda del capítulo (piedrita, caracola).
  final String currencyImage;

  /// Personaje (por id) que atiende la tienda, y su fondo. Sin él, no hay
  /// tienda de la etapa (solo "Para Sofía", desde "Mis pasos").
  final String? shopkeeper;
  final String? shopBackground;

  bool get hasShop => shopkeeper != null;

  /// Ancho / alto del dibujo del mapa, para ubicar la cruz.
  final double mapAspectRatio;

  /// De dónde sale Sofía en el mapa, si la primera etapa tiene tramo (el
  /// Muelle, en el capítulo 2).
  final MapPoint? startPoint;

  /// Fondo de los tramos de caminata (el mapa).
  final String walkingBackground;

  /// Fondo de la introducción y del cierre del capítulo.
  final String islandBackground;

  /// Portada propia del capítulo: se ve en la portada del juego (con el
  /// nombre del capítulo) y en el cartel del título, al empezarlo. Null:
  /// la portada es el mapa, con la cruz (capítulo 1).
  final String? cover;

  /// Quien acompaña en los tramos y ayuda a viajar más rápido, o null.
  final Companion? companion;

  /// Misiones especiales (cada 7 días seguidos) del capítulo.
  final List<MissionTemplate> bigMissions;

  /// Plantillas de misión que cambiaron de `id` (viejo → nuevo). Las
  /// partidas guardan el `id` viejo: se lee con este. Las que ya no existen
  /// no van acá (sale otra de la etapa actual).
  final Map<String, String> renamedMissions;

  /// Personaje (por id) que se ve mientras se camina hasta un lugar.
  final String walkingCharacter;

  /// Quién se ve en el tramo hasta [stage]: el suyo o el de siempre.
  String walkerFor(Stage stage) => stage.walkingCharacter ?? walkingCharacter;

  Character character(String id) => characters.firstWhere(
    (c) => c.id == id,
    orElse: () => throw ArgumentError('Personaje desconocido: $id'),
  );

  /// Etapa (índice) donde aparece el objeto, o null si no aparece en
  /// ninguna.
  int? stageWhereFound(String itemId) {
    for (var i = 0; i < stages.length; i++) {
      final stage = stages[i];
      if (stage.spawns.any((s) => s.items.contains(itemId)) ||
          stage.exchanges.any((e) => e.outputs.contains(itemId)) ||
          stage.beetleShop?.item == itemId) {
        return i;
      }
    }
    return null;
  }

  /// Para qué sirve un objeto (en la bolsa).
  List<ItemUse> usesOf(String itemId) => [
    for (final stage in stages) ...[
      if (stage.isRequired(itemId))
        NeededFor(stage, stage.requiredCount(itemId)),
      for (final exchange in stage.exchanges)
        if (exchange.inputs.contains(itemId)) TradedIn(stage, exchange),
      if (stage.spawns.whereType<FixedSpawn>().any(
        (s) => s.conditions.values.any(
          (c) => [...c.needs, ...c.uses].any((r) => r.item == itemId),
        ),
      ))
        UsedIn(stage),
    ],
  ];

  /// Si [itemId] se usa en una etapa después de [stageIndex] (se guarda
  /// para después, como las plumas viejas).
  bool savedForLater(String itemId, int stageIndex) =>
      usesOf(itemId).any((u) => stages.indexOf(u.stage) > stageIndex);

  ItemType item(String id) => items.firstWhere(
    (i) => i.id == id,
    orElse: () => throw ArgumentError('Objeto desconocido: $id'),
  );
}

/// Para qué sirve un objeto.
sealed class ItemUse {
  const ItemUse(this.stage);
  final Stage stage;
}

/// La etapa pide [count] de este objeto.
class NeededFor extends ItemUse {
  const NeededFor(super.stage, this.count);
  final int count;
}

/// Lo pide un objeto fijo de la etapa antes de salir (una práctica).
class UsedIn extends ItemUse {
  const UsedIn(super.stage);
}

/// Se junta para un canje de la etapa.
class TradedIn extends ItemUse {
  const TradedIn(super.stage, this.exchange);
  final Exchange exchange;
}
