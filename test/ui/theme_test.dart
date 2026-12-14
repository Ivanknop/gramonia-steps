import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // El tema es el de gramonia_core (con sus tests). Acá, lo propio del
  // juego: las tipografías están en la app y declaradas.
  test('las fuentes están en la app (sin internet) y declaradas', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('google_fonts')));
    for (final path in [
      'assets/fonts/LuckiestGuy/LuckiestGuy-Regular.ttf',
      'assets/fonts/LuckiestGuy/LICENSE.txt',
      'assets/fonts/Nunito/static/Nunito-Regular.ttf',
      'assets/fonts/Nunito/static/Nunito-Italic.ttf',
      'assets/fonts/Nunito/static/Nunito-Bold.ttf',
      'assets/fonts/Nunito/static/Nunito-ExtraBold.ttf',
      'assets/fonts/Nunito/OFL.txt',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(pubspec, contains(path), reason: path);
    }
  });
}
