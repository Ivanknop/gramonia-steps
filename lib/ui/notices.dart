import '../logic/chapter.dart';
import '../logic/chapter_engine.dart';
import '../data/textos.dart';
import '../logic/wallet.dart';

/// Algo para mostrar en grande, uno después del otro.
sealed class Moment {
  const Moment();
}

/// Cartel "¡Encontraste…!" que después vuela a la bolsa.
class FoundMoment extends Moment {
  const FoundMoment(this.item, this.count, this.message, {this.bought = false});
  final ItemType item;
  final int count;

  /// El texto del objeto, o el del canje si salió de un canje.
  final String message;

  /// Se compró con monedas (el botón del barco): "¡Compraste…!".
  final bool bought;

  String get title => bought
      ? Strings.bought(item.foundName)
      : count == 1
      ? Strings.found(item.foundName)
      : Strings.foundMany(item.name, count);
}

/// Ventana de fin de etapa, con el personaje y la recompensa.
class StageMoment extends Moment {
  const StageMoment(this.chapter, this.stage);
  final Chapter chapter;
  final Stage stage;
}

/// Pantalla de llegada al final de un tramo de caminata, con "Entrar".
class ArrivalMoment extends Moment {
  const ArrivalMoment(this.stage);
  final Stage stage;
}

/// Diálogo al entrar a una etapa (tipo historieta).
class DialogueMoment extends Moment {
  const DialogueMoment(this.chapter, this.stage);
  final Chapter chapter;
  final Stage stage;
}

/// Se pasó por una parada del tramo: su dibujo y un texto corto.
class StopMoment extends Moment {
  const StopMoment(this.stage, this.stop);
  final Stage stage;
  final Stop stop;
}

/// Un aviso corto con dibujo: el escarabajo que llega o se va, una pista.
class NoteMoment extends Moment {
  const NoteMoment(this.title, this.image, this.text);
  final String title;
  final String? image;
  final String text;
}

/// Cierre del capítulo: "Continuará...".
class EndingMoment extends Moment {
  const EndingMoment(this.chapter);
  final Chapter chapter;
}

/// Empieza un capítulo nuevo: su pantalla de título y su introducción.
class ChapterIntroMoment extends Moment {
  const ChapterIntroMoment(this.chapter);
  final Chapter chapter;
}

/// La tarjeta de la misión del día (sola, la primera vez; o al tocar el
/// recuadro).
class MissionMoment extends Moment {
  const MissionMoment();
}

/// Aviso de monedas recibidas (bono del día o de bienvenida).
class CoinMoment extends Moment {
  const CoinMoment(this.notice);
  final CoinNotice notice;
}

/// Como mucho se muestran estos carteles de objetos por cada avance (por
/// ejemplo, al abrir la app después de caminar mucho). El resto va directo
/// a la bolsa.
const maxFoundMoments = 3;

/// Arma los momentos de un grupo de eventos, en el orden en que pasaron.
/// Junta objetos iguales (×N) y prioriza los de la etapa (docs/codigo.md).
List<Moment> momentsFor(Chapter chapter, List<ChapterEvent> events) {
  // Carteles agrupados por etapa y objeto, en orden de aparición.
  final groups = <(Stage, String), _Group>{};
  final order = <Object>[]; // _Group o StageMoment.
  for (final event in events) {
    switch (event) {
      case ItemFound(:final stage, :final item) when item.notify:
        _add(groups, order, stage, item, item.message);
      case ExchangeMade(:final stage, :final exchange, :final item):
        final message = exchange.message.replaceAll('{objeto}', item.name);
        _add(groups, order, stage, item, message);
      case StageCompleted(:final stage):
        order.add(StageMoment(chapter, stage));
        // La etapa siguiente no tiene tramo pero sí diálogo: va enseguida.
        // (Si tiene tramo, el diálogo viene después de "Entrar".)
        final i = chapter.stages.indexOf(stage) + 1;
        if (i < chapter.stages.length) {
          final next = chapter.stages[i];
          if (!next.hasTravel && next.hasDialogue) {
            order.add(DialogueMoment(chapter, next));
          }
        }
      case StopReached(:final stage, :final stop):
        order.add(StopMoment(stage, stop));
      case Arrived(:final stage):
        order.add(ArrivalMoment(stage));
      case ChapterCompleted():
        order.add(EndingMoment(chapter));
      case BarterAppeared(:final offer):
        final barter = chapter.barter!;
        order.add(
          NoteMoment(
            barter.texto.nombre,
            chapter.item(offer.item).image,
            barter.texto.aparece,
          ),
        );
      case BarterLeft():
        final barter = chapter.barter!;
        order.add(
          NoteMoment(
            barter.texto.nombre,
            chapter.character(barter.character).image,
            barter.texto.seVa,
          ),
        );
      case BarterMade(:final stage, :final item):
        final message = chapter.barter!.texto.gracias.replaceAll(
          '{objeto}',
          item.foundName,
        );
        _add(groups, order, stage, item, message);
      case ClueUnlocked(:final clue, :final text):
        order.add(NoteMoment(Strings.newClue, clue.image, text));
      case ItemFound():
        break;
    }
  }

  final all = order.whereType<_Group>().toList();
  final shown = <_Group>{
    ...all.where((g) => g.stage.isRequired(g.item.id)),
    ...all,
  }.take(maxFoundMoments).toSet();

  return [
    for (final entry in order)
      switch (entry) {
        final _Group g when shown.contains(g) => FoundMoment(
          g.item,
          g.count,
          g.message,
        ),
        final Moment m => m,
        _ => null,
      },
  ].nonNulls.toList();
}

void _add(
  Map<(Stage, String), _Group> groups,
  List<Object> order,
  Stage stage,
  ItemType item,
  String message,
) {
  final group = groups[(stage, item.id)];
  if (group == null) {
    final created = _Group(stage, item, message);
    groups[(stage, item.id)] = created;
    order.add(created);
  } else {
    group.count++;
    // Si llegó por un canje, el texto del canje cuenta más la historia.
    if (message != item.message) group.message = message;
  }
}

class _Group {
  _Group(this.stage, this.item, this.message);
  final Stage stage;
  final ItemType item;
  String message;
  int count = 1;
}
