import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  registerFontLicenses(
    nunitoLicense: 'assets/fonts/Nunito/OFL.txt',
    luckiestGuyLicense: 'assets/fonts/LuckiestGuy/LICENSE.txt',
  );
  runApp(const GramoniaApp());
}
