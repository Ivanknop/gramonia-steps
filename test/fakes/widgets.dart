import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide StepState;
import 'package:rpg/data/textos.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/ui/dialogue.dart';

/// Pantalla alta, para que entre todo sin desplazar.
void tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Desde el título del capítulo, pasa toda su introducción.
Future<void> watchIntro(WidgetTester tester, Chapter chapter) async {
  await tester.tap(find.text(Strings.chapterStart));
  await tester.pumpAndSettle();
  for (var i = 1; i < chapter.texto.intro.length; i++) {
    await tester.tap(find.byType(DialogueView));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(Strings.introButton));
  await tester.pumpAndSettle();
}
