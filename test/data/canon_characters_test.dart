import 'dart:io';

import 'package:rpg/data/capitulos.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:test/test.dart';

/// Los personajes del canon salen de `canon/assets/personajes/` (sin copia en
/// `assets/characters/`) y se declaran uno por uno en el pubspec, para que el
/// APK lleve solo los que usa el juego.
void main() {
  final usados = {
    for (final chapter in capitulos.chapters)
      for (final c in chapter.characters) ...[c.image, ?c.animatedImage],
  }.where((p) => p.startsWith(canonCharactersFolder)).toSet();
  final declarados = {
    ...RegExp(r'canon/assets/personajes/\w+\.webp')
        .allMatches(File('pubspec.yaml').readAsStringSync())
        .map((m) => m[0]!),
  };

  test('cada personaje del canon que usa el juego existe y está declarado', () {
    expect(usados, isNotEmpty);
    for (final d in usados) {
      expect(File(d).existsSync(), isTrue, reason: d);
      expect(declarados, contains(d));
    }
  });

  test('el pubspec declara solo los del canon que se usan', () {
    expect(declarados, {for (final id in canonCharacters) characterImage(id)});
    expect(declarados.difference(usados), isEmpty);
  });

  test('ningún personaje del canon tiene copia en assets/characters/', () {
    for (final id in canonCharacters) {
      expect(
        File('$charactersFolder$id.webp').existsSync(),
        isFalse,
        reason: id,
      );
    }
  });
}
