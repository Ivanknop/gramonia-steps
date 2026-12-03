import 'package:rpg/data/chapter1.dart';
import 'package:rpg/data/chapter2.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/notification_summary.dart';
import 'package:test/test.dart';

void main() {
  final lila = chapter1.item('flor_lila');
  final agua = chapter1.item('semilla_agua');
  final gema = chapter1.item('gema');
  final casa = chapter1.stages[1];
  final nido = chapter1.stages[2];
  final puerto = chapter1.stages[4];

  test('un objeto: "¡Encontraste…!" y suena', () {
    final s = NotificationSummary()..add(chapter1, [ItemFound(casa, lila)]);
    final n = s.build();
    expect(n.title, '¡Encontraste una flor lila!');
    expect(n.lines, ['Flor lila']);
    expect(n.alert, isTrue);
  });

  test('muchos objetos de golpe: una sola notificación con la cuenta', () {
    final s = NotificationSummary()
      ..add(chapter1, [for (var i = 0; i < 7; i++) ItemFound(casa, lila)])
      ..add(chapter1, [ItemFound(nido, agua), ItemFound(nido, agua)]);
    final n = s.build();
    expect(n.title, '¡Encontraste 9 objetos!');
    expect(n.lines, ['Flor lila ×7', 'Semilla de agua ×2']);
  });

  test('un canje cuenta lo que se consiguió, como un objeto', () {
    final violeta = chapter2.stages.firstWhere((s) => s.id == 'isla_violeta');
    final canje = violeta.exchanges.single;
    final perla = chapter2.item('perla_calma');
    final s = NotificationSummary()
      ..add(chapter2, [ExchangeMade(violeta, canje, perla)]);
    final n = s.build();
    expect(n.title, '¡Encontraste ${perla.foundName}!');
    expect(n.lines, [perla.name]);
  });

  test('pasar por una parada del tramo queda en la notificación', () {
    final celeste = chapter2.stages.firstWhere((s) => s.id == 'isla_celeste');
    final verde = celeste.stops.single;
    final s = NotificationSummary()
      ..add(chapter2, [StopReached(celeste, verde)]);
    final n = s.build();
    expect(n.title, 'Pasaste por la Isla Verde');
    expect(n.lines, ['Pasaste por la Isla Verde']);
  });

  test('las gemas no avisan', () {
    final s = NotificationSummary()..add(chapter1, [ItemFound(casa, gema)]);
    expect(s.isEmpty, isTrue);
  });

  test('al pasar de etapa, el título es la etapa', () {
    final s = NotificationSummary()
      ..add(chapter1, [ItemFound(casa, lila), StageCompleted(casa)]);
    final n = s.build();
    expect(n.title, '¡Etapa completada: ${casa.name}!');
    expect(n.lines, ['¡Etapa completada: ${casa.name}!', 'Flor lila']);
  });

  test('varias etapas y una llegada', () {
    final s = NotificationSummary()
      ..add(chapter1, [
        StageCompleted(casa),
        StageCompleted(nido),
        Arrived(puerto),
      ]);
    final n = s.build();
    expect(n.title, '¡Completaste 2 etapas!');
    expect(n.lines.last, 'Llegaste al Muelle');
  });

  test('al actualizarla, solo suena si hay una etapa nueva', () {
    final s = NotificationSummary()..add(chapter1, [ItemFound(casa, lila)]);
    expect(s.build().alert, isTrue);
    s.add(chapter1, [ItemFound(casa, lila)]);
    final more = s.build();
    expect(more.alert, isFalse);
    expect(more.lines, ['Flor lila ×2']);
    s.add(chapter1, [StageCompleted(casa)]);
    expect(s.build().alert, isTrue);
  });

  test('al abrir el juego se empieza de cero', () {
    final s = NotificationSummary()..add(chapter1, [ItemFound(casa, lila)]);
    s.build();
    s.clear();
    expect(s.isEmpty, isTrue);
    s.add(chapter1, [ItemFound(casa, lila)]);
    expect(s.build().alert, isTrue);
  });

  test('el final dice el título de su capítulo', () {
    final last = chapter2.stages.last;
    final s = NotificationSummary()
      ..add(chapter2, [StageCompleted(last), ChapterCompleted(last)]);
    final n = s.build();
    expect(n.title, chapter2.texto.terminado);
    expect(n.lines, contains(chapter2.texto.terminado));
  });
}
