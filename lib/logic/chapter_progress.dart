/// Un escarabajo que espera: ofrece [item] a cambio de [cost] (id →
/// cantidad). Apareció el día [date] (`aaaa-mm-dd`) y se va a medianoche.
class BarterOffer {
  const BarterOffer({
    required this.item,
    required this.cost,
    required this.date,
  });

  final String item;
  final Map<String, int> cost;
  final String date;

  Map<String, Object?> toJson() => {'item': item, 'cost': cost, 'date': date};

  static BarterOffer fromJson(Map<String, dynamic> json) => BarterOffer(
    item: json['item'] as String,
    cost: Map.unmodifiable(
      (json['cost'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v as int),
      ),
    ),
    date: json['date'] as String,
  );

  @override
  bool operator ==(Object other) =>
      other is BarterOffer &&
      other.item == item &&
      other.date == date &&
      _sameMap(other.cost, cost);

  @override
  int get hashCode => Object.hash(
    item,
    date,
    Object.hashAllUnordered(cost.entries.map((e) => '${e.key}=${e.value}')),
  );

  @override
  String toString() => 'BarterOffer($item por $cost, $date)';
}

/// Progreso guardado dentro de un capítulo.
class ChapterProgress {
  const ChapterProgress({
    required this.stageIndex,
    required this.stepsInStage,
    required this.inventory,
    required this.sinceLast,
    this.found = const {},
    this.unseen = 0,
    this.entered = true,
    this.stopsSeen = const {},
    this.barter,
  });

  const ChapterProgress.initial()
    : stageIndex = 0,
      stepsInStage = 0,
      inventory = const {},
      sinceLast = const {},
      found = const {},
      unseen = 0,
      entered = true,
      stopsSeen = const {},
      barter = null;

  /// Etapa actual (0 = la primera). Si es igual a la cantidad de etapas,
  /// el capítulo está terminado.
  final int stageIndex;

  /// Pasos dentro de la etapa actual, contando el tramo de "llegar".
  final int stepsInStage;

  /// Cuántos objetos de cada tipo hay (por id).
  final Map<String, int> inventory;

  /// Para la garantía de mala suerte: pasos desde la última vez que salió
  /// cada aparición al azar de la etapa actual (por [Spawn.key]).
  final Map<String, int> sinceLast;

  /// Cuántos de cada objeto se consiguieron en todo el capítulo (los canjes
  /// descuentan del inventario, pero no de acá). Para la bolsa.
  final Map<String, int> found;

  /// Objetos nuevos que todavía no se vieron en la bolsa.
  final int unseen;

  /// Si ya se tocó "Entrar" en la pantalla de llegada de la etapa actual.
  /// Vuelve a falso al pasar a otra etapa.
  final bool entered;

  /// Paradas de los tramos (por [Stop.id]) que ya se vieron.
  final Set<String> stopsSeen;

  /// El escarabajo que espera con su trueque, o null.
  final BarterOffer? barter;

  int count(String itemId) => inventory[itemId] ?? 0;

  bool has(String itemId) => count(itemId) > 0;

  int foundCount(String itemId) => found[itemId] ?? 0;

  /// La misma partida, con [count] etapas nuevas agregadas antes.
  ChapterProgress shiftStages(int count) => ChapterProgress(
    stageIndex: stageIndex + count,
    stepsInStage: stepsInStage,
    inventory: inventory,
    sinceLast: sinceLast,
    found: found,
    unseen: unseen,
    entered: entered,
    stopsSeen: stopsSeen,
    barter: barter,
  );

  /// La misma partida, con otros pasos dentro de la etapa.
  ChapterProgress withStepsInStage(int steps) => ChapterProgress(
    stageIndex: stageIndex,
    stepsInStage: steps,
    inventory: inventory,
    sinceLast: sinceLast,
    found: found,
    unseen: unseen,
    entered: entered,
    stopsSeen: stopsSeen,
    barter: barter,
  );

  /// La misma partida, con un [itemId] más (por ejemplo, comprado en la
  /// tienda). Cuenta para la bolsa, pero no como nuevo: ya se vio al
  /// comprarlo.
  ChapterProgress withItem(String itemId) => ChapterProgress(
    stageIndex: stageIndex,
    stepsInStage: stepsInStage,
    inventory: Map.unmodifiable({...inventory, itemId: count(itemId) + 1}),
    sinceLast: sinceLast,
    found: Map.unmodifiable({...found, itemId: foundCount(itemId) + 1}),
    unseen: unseen,
    entered: entered,
    stopsSeen: stopsSeen,
    barter: barter,
  );

  /// La misma partida, sin rastros de un objeto que ya no existe (ni en el
  /// inventario, ni en la bolsa, ni en la garantía).
  ChapterProgress without(String itemId) => ChapterProgress(
    stageIndex: stageIndex,
    stepsInStage: stepsInStage,
    inventory: Map.unmodifiable({...inventory}..remove(itemId)),
    sinceLast: Map.unmodifiable({...sinceLast}..remove(itemId)),
    found: Map.unmodifiable({...found}..remove(itemId)),
    unseen: unseen,
    entered: entered,
    stopsSeen: stopsSeen,
    barter: barter,
  );

  ChapterProgress copyWith({
    int? unseen,
    bool? entered,
    Set<String>? stopsSeen,
  }) => ChapterProgress(
    stageIndex: stageIndex,
    stepsInStage: stepsInStage,
    inventory: inventory,
    sinceLast: sinceLast,
    found: found,
    unseen: unseen ?? this.unseen,
    entered: entered ?? this.entered,
    stopsSeen: stopsSeen ?? this.stopsSeen,
    barter: barter,
  );

  /// La misma partida, con otro escarabajo esperando (o ninguno).
  ChapterProgress withBarter(BarterOffer? offer) => ChapterProgress(
    stageIndex: stageIndex,
    stepsInStage: stepsInStage,
    inventory: inventory,
    sinceLast: sinceLast,
    found: found,
    unseen: unseen,
    entered: entered,
    stopsSeen: stopsSeen,
    barter: offer,
  );

  Map<String, Object?> toJson() => {
    'stageIndex': stageIndex,
    'stepsInStage': stepsInStage,
    'inventory': inventory,
    'sinceLast': sinceLast,
    'found': found,
    'unseen': unseen,
    'entered': entered,
    if (stopsSeen.isNotEmpty) 'stopsSeen': stopsSeen.toList(),
    if (barter != null) 'barter': barter!.toJson(),
  };

  /// Lanza una excepción si el JSON no tiene la forma esperada. Acepta las
  /// partidas de antes de la bolsa y de la llegada (ver docs/codigo.md).
  static ChapterProgress fromJson(Map<String, dynamic> json) {
    Map<String, int> ints(Object? value) => Map.unmodifiable(
      (value as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int)),
    );
    final inventory = ints(json['inventory']);
    return ChapterProgress(
      stageIndex: json['stageIndex'] as int,
      stepsInStage: json['stepsInStage'] as int,
      inventory: inventory,
      sinceLast: ints(json['sinceLast']),
      found: json['found'] == null ? inventory : ints(json['found']),
      unseen: json['unseen'] as int? ?? 0,
      entered: json['entered'] as bool? ?? true,
      stopsSeen: Set.unmodifiable(
        (json['stopsSeen'] as List?)?.cast<String>() ?? const <String>[],
      ),
      // Desde la versión 10. Si está roto, el escarabajo se fue.
      barter: switch (json['barter']) {
        final Map<String, dynamic> b => _tryBarter(b),
        _ => null,
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ChapterProgress &&
      other.stageIndex == stageIndex &&
      other.stepsInStage == stepsInStage &&
      _sameMap(other.inventory, inventory) &&
      _sameMap(other.sinceLast, sinceLast) &&
      _sameMap(other.found, found) &&
      other.unseen == unseen &&
      other.entered == entered &&
      other.stopsSeen.length == stopsSeen.length &&
      other.stopsSeen.containsAll(stopsSeen) &&
      other.barter == barter;

  @override
  int get hashCode => Object.hash(
    stageIndex,
    stepsInStage,
    Object.hashAllUnordered(
      inventory.entries.map((e) => '${e.key}=${e.value}'),
    ),
    Object.hashAllUnordered(
      sinceLast.entries.map((e) => '${e.key}=${e.value}'),
    ),
    Object.hashAllUnordered(found.entries.map((e) => '${e.key}=${e.value}')),
    unseen,
    entered,
    Object.hashAllUnordered(stopsSeen),
    barter,
  );

  @override
  String toString() =>
      'ChapterProgress(stage: $stageIndex, steps: $stepsInStage, '
      'inventory: $inventory, sinceLast: $sinceLast, found: $found, '
      'unseen: $unseen, entered: $entered, stops: $stopsSeen, barter: $barter)';
}

bool _sameMap(Map<String, int> a, Map<String, int> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}

BarterOffer? _tryBarter(Map<String, dynamic> json) {
  try {
    return BarterOffer.fromJson(json);
  } catch (_) {
    return null;
  }
}
