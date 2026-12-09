/// Los capítulos del juego, en orden. Al terminar uno, la partida pasa al
/// siguiente. Se pueden sumar al final, nunca en el medio (docs/codigo.md).
library;

import '../logic/campaign.dart';
import 'chapter1.dart';
import 'chapter2.dart';
import 'chapter3.dart';

const capitulos = Campaign([chapter1, chapter2, chapter3]);
