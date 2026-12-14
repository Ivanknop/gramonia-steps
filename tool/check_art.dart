// Compara los dibujos de assets/ con los que piden los capítulos
// (lib/data/capitulos.dart).
// Uso: dart run tool/check_art.dart (más en docs/codigo.md).

// ignore_for_file: avoid_print

import 'dart:io';

import 'package:rpg/data/capitulos.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/mission_catalog.dart';

void main() {
  final wanted = <String, String>{};
  final optional = <String, String>{};
  for (final chapter in capitulos.chapters) {
    final cap = chapter.id;
    wanted.addAll({
      for (final item in chapter.items) item.image: '$cap: objeto ${item.id}',
      for (final (i, stage) in chapter.stages.indexed) ...{
        stage.reward.image:
            '$cap: recompensa de la etapa ${i + 1} (${stage.reward.id})',
        stage.background: '$cap: fondo de la etapa ${i + 1} (${stage.id})',
      },
      for (final c in chapter.characters) c.image: '$cap: personaje ${c.id}',
      for (final stage in chapter.stages)
        for (final stop in stage.stops)
          stop.image: '$cap: parada ${stop.id} (en el tramo de ${stage.id})',
      chapter.walkingBackground: '$cap: mapa de las caminatas',
      chapter.islandBackground: '$cap: fondo de la introducción y el cierre',
      ?chapter.cover: '$cap: portada',
      ?chapter.shopBackground: '$cap: fondo de la tienda',
      for (final clue in chapter.clues) ?clue.image: '$cap: pista ${clue.id}',
      chapter.currencyImage: '$cap: moneda (${chapter.texto.moneda.plural})',
    });
    optional.addAll({
      for (final c in chapter.characters)
        ?c.animatedImage:
            '$cap: animación de ${c.id} (arte/personajes/${c.animation}.gif)',
      for (final stage in chapter.stages)
        if (stage.hasTravel)
          stage.arrivalImage:
              '$cap: llegada a ${stage.place} (arte/lugares/${stage.id}.gif)',
    });
  }

  // Sofía con cada color de caperuza (tool/caperuzas.py).
  for (final id in capeCharacters) {
    for (final c in capeColors.where((c) => c.suffix.isNotEmpty)) {
      wanted['assets/characters/${id}_${c.suffix}.webp'] =
          'caperuza ${c.suffix}: $id (python3 tool/caperuzas.py)';
    }
  }

  // Misiones: quien pide ayuda tiene que tener dibujo (personaje u objeto).
  final catalog = MissionCatalog(
    capitulos,
    general: generalMissions,
    generalBig: generalBigMissions,
  );
  final noDrawing = <String, List<String>>{};
  for (final t in catalog.all) {
    if (t.character == null) {
      (noDrawing[t.texto.quien] ??= []).add(t.id);
    } else if (catalog.character(t) case final c?) {
      wanted[c.image] ??= 'misión ${t.id}';
    } else {
      wanted['assets/characters/${t.character}.webp'] =
          'misión ${t.id} (no hay personaje ni objeto ${t.character})';
    }
  }

  final present = <String>{
    for (final dir in [
      'assets/items',
      'assets/characters',
      'canon/assets/personajes',
      'assets/places',
      'assets/backgrounds',
    ])
      if (Directory(dir).existsSync())
        for (final f in Directory(dir).listSync().whereType<File>())
          f.path.replaceAll(r'\', '/'),
  };

  final missing = wanted.keys.where((path) => !present.contains(path)).toList()
    ..sort();
  final extra =
      present
          .where((p) => !wanted.containsKey(p) && !optional.containsKey(p))
          .where((p) => !p.split('/').last.startsWith('.'))
          // Del canon sobran los que usan otros juegos.
          .where((p) => !p.startsWith('canon/'))
          .toList()
        ..sort();
  final optionalMissing =
      optional.keys.where((path) => !present.contains(path)).toList()..sort();

  // Música.
  final missingMusic = [
    for (final MapEntry(key: track, value: path) in musicAssets.entries)
      if (!File(path).existsSync())
        '$path  ← tema ${track.name}',
  ];

  print('Dibujos que usa el juego: ${wanted.length}');
  print('');
  print('Faltan (${missing.length}):');
  for (final path in missing) {
    print('  - $path  ← ${wanted[path]}');
  }
  print('');
  print('Opcionales que todavía no están (${optionalMissing.length}):');
  for (final path in optionalMissing) {
    print('  - $path  ← ${optional[path]}');
  }
  print('');
  print('Misiones sin dibujo de quien pide ayuda (${noDrawing.length}):');
  for (final MapEntry(key: quien, value: ids) in noDrawing.entries) {
    print('  - $quien: ${ids.join(', ')}');
  }
  print('');
  print('Música que falta (${missingMusic.length}):');
  for (final line in missingMusic) {
    print('  - $line');
  }
  print('');
  print('Sobran (${extra.length}):');
  for (final path in extra) {
    print('  - $path');
  }

  // Dibujos en arte/ que convert_art.py no va a encontrar: sueltos en arte/
  // (no en personajes/, objetos/…) o con la extensión repetida
  // (barco.jpeg.jpeg, como a veces los guarda el navegador).
  final misplaced = [
    if (Directory('arte').existsSync())
      for (final f in Directory('arte').listSync(recursive: true))
        if (f is File)
          if (_isArt(f.path) &&
              (f.parent.path == 'arte' || _repeatedExtension(f.path)))
            f.path.replaceAll(r'\', '/'),
  ]..sort();
  print('');
  print('Fuera de lugar en arte/ (${misplaced.length}):');
  for (final path in misplaced) {
    print('  - $path');
  }
}

const _artExtensions = {'png', 'jpg', 'jpeg', 'gif', 'webp'};

bool _isArt(String path) =>
    _artExtensions.contains(path.split('.').last.toLowerCase());

/// "foto.jpeg.jpeg" o "foto.png.jpg".
bool _repeatedExtension(String path) {
  final parts = path.split('/').last.toLowerCase().split('.');
  return parts.length > 2 && _artExtensions.contains(parts[parts.length - 2]);
}
