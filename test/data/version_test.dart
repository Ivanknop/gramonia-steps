import 'dart:io';

import 'package:rpg/data/version.dart';
import 'package:test/test.dart';

void main() {
  test('la versión de la portada es la de pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*([0-9.]+)\+',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull, reason: 'pubspec.yaml no tiene "version:"');
    expect(
      appVersion,
      match!.group(1),
      reason: 'Cambiá appVersion en lib/data/version.dart',
    );
  });
}
