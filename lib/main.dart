import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  registerFontLicenses(
    nunitoLicense: 'canon/assets/fuentes/Nunito/OFL.txt',
    luckiestGuyLicense: 'canon/assets/fuentes/LuckiestGuy/LICENSE.txt',
  );
  runApp(const GramoniaApp());
}
