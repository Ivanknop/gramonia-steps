import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/textos.dart' as t;
import '../data/version.dart';
import 'music_controller.dart';
import 'title_screen.dart';

/// Abre los créditos de Gramonia (gramonia_core, iguales en todos los
/// juegos) con el logo del juego y el fondo del capítulo. Mientras se ven,
/// suena el tema del final.
Future<void> showCredits(
  BuildContext context,
  String background, {
  MusicController? music,
}) => CreditsScreen.show(
  context,
  gameName: t.creditosTitulo,
  version: appVersion,
  background: background,
  logo: const GameLogo(text: t.creditosTitulo, small: true),
  openLink: (link) => launchUrl(link, mode: LaunchMode.externalApplication),
  onOpen: music?.openCredits,
  onClose: music?.closeCredits,
);
