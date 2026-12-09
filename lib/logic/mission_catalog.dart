import 'campaign.dart';
import 'chapter.dart';
import 'daily_mission.dart';
import 'game_save.dart';

/// Todas las plantillas de misiones: las de cada etapa y las especiales de
/// cada capítulo, y las generales (con el último capítulo terminado).
class MissionCatalog {
  const MissionCatalog(
    this.campaign, {
    this.general = const [],
    this.generalBig = const [],
  });

  final Campaign campaign;
  final List<MissionTemplate> general;
  final List<MissionTemplate> generalBig;

  /// Las misiones posibles donde va Sofía: las de la etapa actual (también
  /// en su tramo de caminata o navegación) o, sin etapa, las generales.
  MissionPool poolFor(GameSave game) {
    final engine = campaign.engine(game.chapterId);
    final stage = engine.currentStage(game.chapter);
    if (stage == null) return MissionPool(general, generalBig);
    return MissionPool(stage.missions, engine.chapter.bigMissions);
  }

  /// Todas, en orden: las de cada etapa, las especiales y las generales.
  Iterable<MissionTemplate> get all sync* {
    for (final c in campaign.chapters) {
      for (final s in c.stages) {
        yield* s.missions;
      }
      yield* c.bigMissions;
    }
    yield* general;
    yield* generalBig;
  }

  /// La plantilla [id], o null si no existe. Un `id` viejo se lee con su
  /// nombre nuevo ([Chapter.renamedMissions]).
  MissionTemplate? template(String? id) {
    if (id == null) return null;
    for (final c in campaign.chapters) {
      id = c.renamedMissions[id] ?? id;
    }
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// El dibujo de quien pide ayuda, de cualquier capítulo, o null. Se
  /// busca entre los personajes y, si no está, entre los objetos (los
  /// animales de la Isla Azul ya están dibujados como objetos).
  Character? character(MissionTemplate? t) {
    final id = t?.character;
    if (id == null) return null;
    for (final c in campaign.chapters) {
      for (final ch in c.characters) {
        if (ch.id == id) return ch;
      }
    }
    for (final c in campaign.chapters) {
      for (final item in c.items) {
        if (item.id == id) {
          return Character(id: id, name: item.name, image: item.image);
        }
      }
    }
    return null;
  }
}
