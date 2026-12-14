import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // El tema es el de gramonia_core (con sus tests). Acá, lo propio del
  // juego: las tipografías están en la app y declaradas.
  test('las fuentes están en la app (sin internet) y declaradas', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('google_fonts')));
    for (final path in [
      'canon/assets/fuentes/LuckiestGuy/LuckiestGuy-Regular.ttf',
      'canon/assets/fuentes/LuckiestGuy/LICENSE.txt',
      'canon/assets/fuentes/Nunito/static/Nunito-Regular.ttf',
      'canon/assets/fuentes/Nunito/static/Nunito-Italic.ttf',
      'canon/assets/fuentes/Nunito/static/Nunito-Bold.ttf',
      'canon/assets/fuentes/Nunito/static/Nunito-ExtraBold.ttf',
      'canon/assets/fuentes/Nunito/OFL.txt',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(pubspec, contains(path), reason: path);
    }
  });
}
