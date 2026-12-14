import 'dart:io';

import 'package:rpg/data/juego.dart';
import 'package:test/test.dart';

void main() {
  final script = File('tool/caperuzas.py').readAsStringSync();

  test('tool/caperuzas.py arma los mismos colores y dibujos que el juego', () {
    final colors = RegExp(r"^    '(\w+)': \(", multiLine: true)
        .allMatches(script.substring(script.indexOf('COLORS = {')))
        .map((m) => m[1])
        .toSet();
    expect(colors, {
      for (final c in capeColors)
        if (c.suffix.isNotEmpty) c.suffix,
    });
    final sofia = script.substring(
      script.indexOf('SOFIA = ['),
      script.indexOf(']', script.indexOf('SOFIA = [')),
    );
    expect(
      RegExp(r"'(\w+)'").allMatches(sofia).map((m) => m[1]).toSet(),
      capeCharacters,
    );
  });

  test('están los dibujos de Sofía de cada color', () {
    for (final id in capeCharacters) {
      for (final c in capeColors.where((c) => c.suffix.isNotEmpty)) {
        final path = 'assets/personajes/${id}_${c.suffix}.webp';
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });

  test('precios y estéticas', () {
    expect(capeColors.where((c) => c.isFree).single.suffix, '');
    expect(looks.where((l) => l.isFree).single.id, 'estetica_clasica');
    final ids = cosmeticCatalog.map((c) => c.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    for (final song in shopSongs) {
      expect(song.asset, startsWith('assets/musica/tienda/'));
      expect(File(song.asset).existsSync(), isTrue, reason: song.asset);
    }
  });
}
