import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpg/data/chapter1.dart';
import 'package:rpg/data/textos.dart' as t;
import 'package:rpg/ui/credits_screen.dart';
import 'package:rpg/ui/title_screen.dart';

// La pantalla es la de gramonia_core (con sus tests). Acá, lo propio del
// juego: el logo, el fondo y que abre con los textos comunes.
void main() {
  testWidgets('abre los créditos comunes con el logo del juego', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: gameTheme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showCredits(context, chapter1.walkingBackground),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    expect(find.byType(CreditsScreen), findsOneWidget);
    expect(find.byType(GameLogo), findsOneWidget);
    expect(find.text(creditosHistoria), findsOneWidget);
    expect(find.text(creditosBlogBoton), findsOneWidget);
    final screen = tester.widget<CreditsScreen>(find.byType(CreditsScreen));
    expect(screen.gameName, t.creditosTitulo);
    expect(screen.background, chapter1.walkingBackground);
    expect(screen.coautores, isNull);
  });

  testWidgets('las licencias de las tipografías están en la pantalla de '
      'licencias', (tester) async {
    registerFontLicenses(
      nunitoLicense: 'canon/assets/fuentes/Nunito/OFL.txt',
      luckiestGuyLicense: 'canon/assets/fuentes/LuckiestGuy/LICENSE.txt',
    );
    final names = <String>{};
    await for (final entry in LicenseRegistry.licenses) {
      names.addAll(entry.packages);
    }
    expect(names, containsAll(['Nunito', 'Luckiest Guy']));
  });
}
