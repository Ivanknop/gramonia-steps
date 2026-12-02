import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpg/data/chapter1.dart';
import 'package:rpg/logic/chapter.dart';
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
}
