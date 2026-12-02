/// Tienda estética ("Para Sofía"): colores de caperuza, canciones y
/// estéticas. No ayudan a avanzar: solo cambian cómo se ve o se oye. Los
/// datos están en lib/data/juego.dart.
library;

import 'campaign.dart';
import 'game_save.dart';

/// Cuándo aparece algo en la tienda.
sealed class Unlock {
  const Unlock();

  bool isMet(GameSave game, Campaign campaign);
}

/// Siempre a la venta.
class AlwaysUnlocked extends Unlock {
  const AlwaysUnlocked();

  @override
  bool isMet(GameSave game, Campaign campaign) => true;
}

/// Al terminar la etapa [stageId] del capítulo [chapterId].
class StageDoneUnlock extends Unlock {
  const StageDoneUnlock(this.chapterId, this.stageId);
  final String chapterId;
  final String stageId;

  @override
  bool isMet(GameSave game, Campaign campaign) {
    final p = game.progressOf(chapterId);
    if (p == null) return false;
    final i = campaign
        .chapter(chapterId)
        .stages
        .indexWhere((s) => s.id == stageId);
    return p.stageIndex > i;
  }
}

/// Al llegar al lugar de la etapa [stageId] (terminó su tramo).
class ArrivedUnlock extends Unlock {
  const ArrivedUnlock(this.chapterId, this.stageId);
  final String chapterId;
  final String stageId;

  @override
  bool isMet(GameSave game, Campaign campaign) {
    final p = game.progressOf(chapterId);
    if (p == null) return false;
    final engine = campaign.engine(chapterId);
    final i = engine.chapter.stages.indexWhere((s) => s.id == stageId);
    return p.stageIndex > i || (p.stageIndex == i && !engine.isTraveling(p));
  }
}

/// Al pasar por la parada [stopId] del capítulo [chapterId].
class StopUnlock extends Unlock {
  const StopUnlock(this.chapterId, this.stopId);
  final String chapterId;
  final String stopId;

  @override
  bool isMet(GameSave game, Campaign campaign) {
    final p = game.progressOf(chapterId);
    return p != null && campaign.engine(chapterId).stopReached(p, stopId);
  }
}

/// Algo de la tienda estética.
sealed class Cosmetic {
  const Cosmetic({
    required this.id,
    required this.name,
    required this.price,
    this.unlock = const AlwaysUnlocked(),
  });

  /// Se guarda en el celular: no cambiarlo sin migrar la partida.
  final String id;
  final String name;

  /// 0: gratis (lo de siempre).
  final int price;
  final Unlock unlock;

  bool get isFree => price == 0;
}

/// Color de la caperuza de Sofía.
class CapeColor extends Cosmetic {
  const CapeColor({
    required super.id,
    required super.name,
    required super.price,
    super.unlock,
    required this.suffix,
    required this.swatch,
  });

  /// Sufijo de los dibujos (`caperucita_roja.webp`). Vacío: el lila de
  /// siempre (los dibujos sin sufijo).
  final String suffix;

  /// Color para mostrar en la tienda (ARGB).
  final int swatch;
}

/// Canción para las etapas tranquilas (en vez de "aventura").
class ShopSong extends Cosmetic {
  const ShopSong({
    required super.id,
    required super.name,
    required super.price,
    super.unlock,
    required this.asset,
  });

  /// Archivo (en assets/music/tienda/). Si no está en la app, no se ofrece.
  final String asset;
}

/// Adorno que se ve encima de todo.
enum LookDecoration { none, snow, bats }

/// Estética: colores de la app y un adorno.
class Look extends Cosmetic {
  const Look({
    required super.id,
    required super.name,
    required super.price,
    super.unlock,
    required this.seed,
    this.decoration = LookDecoration.none,
  });

  /// Color base del tema (ARGB).
  final int seed;
  final LookDecoration decoration;
}

/// Lo comprado y lo elegido. Lo gratis (lila, aventura, clásica) no hace
/// falta comprarlo.
class CosmeticState {
  const CosmeticState({this.owned = const {}, this.cape, this.song, this.look});

  static const initial = CosmeticState();

  final Set<String> owned;

  /// Lo que se usa (por id). Null: lo de siempre.
  final String? cape;
  final String? song;
  final String? look;

  CosmeticState copyWith({
    Set<String>? owned,
    String? cape,
    String? song,
    String? look,
    bool clearSong = false,
  }) => CosmeticState(
    owned: owned ?? this.owned,
    cape: cape ?? this.cape,
    song: clearSong ? null : (song ?? this.song),
    look: look ?? this.look,
  );

  Map<String, Object?> toJson() => {
    'owned': owned.toList(),
    'cape': cape,
    'song': song,
    'look': look,
  };

  /// Lanza una excepción si el JSON no tiene la forma esperada.
  static CosmeticState fromJson(Map<String, dynamic> json) => CosmeticState(
    owned: Set.unmodifiable((json['owned'] as List).cast<String>()),
    cape: json['cape'] as String?,
    song: json['song'] as String?,
    look: json['look'] as String?,
  );

  @override
  bool operator ==(Object other) =>
      other is CosmeticState &&
      other.owned.length == owned.length &&
      other.owned.containsAll(owned) &&
      other.cape == cape &&
      other.song == song &&
      other.look == look;

  @override
  int get hashCode =>
      Object.hash(Object.hashAllUnordered(owned), cape, song, look);

  @override
  String toString() =>
      'CosmeticState(owned: $owned, cape: $cape, song: $song, look: $look)';
}

/// Reglas de la tienda "Para Sofía".
class CosmeticShop {
  const CosmeticShop(this.catalog, this.campaign);

  final List<Cosmetic> catalog;
  final Campaign campaign;

  Cosmetic? item(String? id) {
    for (final c in catalog) {
      if (c.id == id) return c;
    }
    return null;
  }

  bool isOwned(GameSave game, Cosmetic c) =>
      c.isFree || game.cosmetics.owned.contains(c.id);

  /// Lo que se ve en la tienda: lo destrabado y, en las canciones, solo si
  /// el archivo está en la app ([assets]).
  List<Cosmetic> visible(GameSave game, Set<String> assets) => [
    for (final c in catalog)
      if (c.unlock.isMet(game, campaign) &&
          (c is! ShopSong || assets.contains(c.asset)))
        c,
  ];

  /// Compra [id] y lo empieza a usar. Null si no se vende, ya se tiene o no
  /// alcanzan las monedas.
  GameSave? buy(GameSave game, String id, Set<String> assets) {
    final c = item(id);
    if (c == null || isOwned(game, c)) return null;
    if (!visible(game, assets).contains(c)) return null;
    if (game.wallet.coins < c.price) return null;
    final bought = game.copyWith(
      wallet: game.wallet.spend(c.price),
      cosmetics: game.cosmetics.copyWith(
        owned: Set.unmodifiable({...game.cosmetics.owned, c.id}),
      ),
    );
    return select(bought, id);
  }

  /// Empieza a usar [id] (tiene que estar comprado o ser gratis). Null si no
  /// se puede.
  GameSave? select(GameSave game, String id) {
    final c = item(id);
    if (c == null || !isOwned(game, c)) return null;
    final s = game.cosmetics;
    return game.copyWith(
      cosmetics: switch (c) {
        CapeColor() => s.copyWith(cape: c.id),
        ShopSong() => s.copyWith(song: c.id),
        Look() => s.copyWith(look: c.id),
      },
    );
  }

  /// Vuelve a la música de siempre.
  GameSave defaultSong(GameSave game) =>
      game.copyWith(cosmetics: game.cosmetics.copyWith(clearSong: true));

  /// Lo que se usa de cada tipo (o lo gratis, si lo elegido ya no existe).
  CapeColor cape(GameSave game) => _inUse<CapeColor>(game.cosmetics.cape);
  Look look(GameSave game) => _inUse<Look>(game.cosmetics.look);
  ShopSong? song(GameSave game) => switch (item(game.cosmetics.song)) {
    final ShopSong s => s,
    _ => null,
  };

  T _inUse<T extends Cosmetic>(String? id) => switch (item(id)) {
    final T c => c,
    _ => catalog.whereType<T>().firstWhere((c) => c.isFree),
  };
}
