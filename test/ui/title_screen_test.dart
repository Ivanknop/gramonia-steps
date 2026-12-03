import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpg/data/chapter1.dart';
import 'package:rpg/data/chapter2.dart';
import 'package:rpg/data/textos.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/ui/theme.dart';
import 'package:rpg/ui/title_screen.dart';

void main() {
  Future<void> show(WidgetTester tester, MapPoint? marker) => tester.pumpWidget(
    MaterialApp(
      home: TitleScreen(
        background: chapter1.walkingBackground,
        mapAspectRatio: chapter1.mapAspectRatio,
        started: marker != null,
        onStart: () {},
        marker: marker,
      ),
    ),
  );

  final cross = find.byKey(const ValueKey('map-marker'));

  testWidgets('la portada marca con una cruz dónde está Sofía', (tester) async {
    await show(tester, const MapPoint(0.5, 0.5));
    expect(cross, findsOneWidget);
  });

  testWidgets('antes de empezar, sin cruz', (tester) async {
    await show(tester, null);
    expect(cross, findsNothing);
  });

  testWidgets('en el capítulo 1, sin nombre de capítulo', (tester) async {
    await show(tester, null);
    expect(find.byKey(const ValueKey('title-chapter')), findsNothing);
    expect(
      tester.widget<GameLogo>(find.byType(GameLogo)).text,
      Strings.titleLogo,
    );
  });

  testWidgets('con portada propia (capítulo 2), el nombre del capítulo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TitleScreen(
          background: chapter2.cover!,
          mapAspectRatio: chapter2.mapAspectRatio,
          started: true,
          onStart: () {},
          chapter: chapter2.texto,
        ),
      ),
    );
    expect(
      tester
          .widget<OutlinedText>(find.byKey(const ValueKey('title-chapter')))
          .text,
      'Capítulo 2: Hacia la Isla Negra',
    );
    // En el mar, el juego se llama distinto.
    expect(
      tester.widget<GameLogo>(find.byType(GameLogo)).text,
      'Navegando por Gramonia',
    );
    expect(cross, findsNothing);
  });
}
