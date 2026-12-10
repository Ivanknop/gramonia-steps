/// TODOS los textos visibles del juego. Lo que tiene género lleva tres
/// variantes: `{chico|chica|neutro}`. Estilo y reglas en docs/codigo.md.
library;

import '../logic/chapter.dart';
import '../logic/daily_mission.dart';
import '../logic/story.dart';

// ════════════════════════════════════════════════════════════════════════
// PANTALLAS
// ════════════════════════════════════════════════════════════════════════

abstract final class Strings {
  static const appTitle = 'Caminando por Gramonia';

  /// Nombre corto debajo del ícono, en el celular (el largo se corta). Si se
  /// cambia, cambiar también appLabel en android/app/build.gradle.kts.
  static const launcherName = 'Gramonia Steps';

  // Portada.
  static const titleLogo = 'Caminando por Gramonia';
  static const titleSubtitle = 'Basado en los Cuentos de Gramonia';
  static const startButton = 'Empezar';
  static const resumeButton = 'Seguir caminando';

  /// Abajo de la portada: "v1.3.1".
  static String versionLabel(String version) => 'v$version';

  // Diálogos.
  static const tapForMore = 'Tocá para seguir';
  static const dialogueNext = 'Seguir';
  static const nameHint = 'Tu nombre';
  static const nameButton = 'Seguir';
  static const genderBoy = 'Chico';
  static const genderGirl = 'Chica';
  static const genderNone = 'Prefiero no decir';
  static const notificationsYes = '¡Sí!';
  static const notificationsNo = 'Ahora no';
  static const introButton = '¡Vamos!';
  static const chapterStart = 'Empezar';
  static const stageDialogueButton = '¡Vamos!';

  // Cierre del capítulo.
  static const backButton = 'Volver';
  static const seeEnding = 'Ver el final';
  static const creditsButton = 'Créditos';
  static const loading = 'Cargando…';
  static const todayLabel = 'Pasos de hoy';
  static String total(int steps) => 'Total: ${formatNumber(steps)} pasos';
  static const needsPermission =
      'Para contar tus pasos, Gramonia necesita el permiso de actividad física.';
  static const grantPermission = 'Dar permiso';
  static const permissionBlocked =
      'El permiso de actividad física está bloqueado. '
      'Activalo en los Ajustes de la app.';
  static const openSettings = 'Abrir ajustes';
  static const noSensor = 'Este celular no tiene sensor de pasos.';
  static String debugAdd(int steps) => '+${formatNumber(steps)} pasos';

  // Etapas y objetos.
  static String stageOf(int number, int count) => 'Etapa $number de $count';
  static String stageProgress(int steps, int goal) =>
      '${formatNumber(steps)} / ${formatNumber(goal)} pasos';

  /// [how]: "Caminando hasta" o "Navegando hasta" (según el capítulo).
  static String walkingTo(String how, String place, [String article = '']) =>
      '$how ${_withArticle(article, place)}';

  /// En la notificación, al pasar por una parada del tramo.
  static String passedBy(String place) => 'Pasaste por la $place';
  static const stopButton = 'Seguir';

  /// Título de la pantalla de llegada: el de la etapa, o "Llegaste a …".
  static String arrivalTitle(TextoEtapa texto) =>
      texto.llegada ?? arrivedAt(texto.lugar, texto.articulo);

  /// "Llegaste al Muelle", "Llegaste a la Montaña Dragón".
  static String arrivedAt(String place, [String article = '']) =>
      article == 'el'
      ? 'Llegaste al $place'
      : 'Llegaste a ${_withArticle(article, place)}';
  static const enterButton = 'Entrar';
  static String _withArticle(String article, String place) =>
      article.isEmpty ? place : '$article $place';
  static String reward(String reward) => 'Recompensa: $reward';
  static const goalsTitle = 'Para juntar';
  static String countOf(int have, int need) => '$have / $need';

  /// Textos de quien acompaña (el delfín), con sus cifras.
  static String companion(String text, int count, int steps) => text
      .replaceAll('{peces}', '$count')
      .replaceAll('{pasos}', formatNumber(steps));
  static String stepsToNext(int steps) =>
      steps == 1 ? 'Falta 1 paso' : 'Faltan ${formatNumber(steps)} pasos';
  static const appearsRandomly = 'Aparece al azar';

  /// Debajo de una práctica que espera: cuánto de lo que se compra a los
  /// escarabajos hace falta ("Ánimo necesario: 2").
  static String neededCount(String nombre, int count) =>
      '$nombre necesario: $count';
  static const afterArriving = 'Aparece al llegar';
  static String exchangeProgress(
    String inputs,
    int have,
    int need,
    String output,
  ) => '$inputs: $have / $need → $output';
  static const or = ' o ';
  static const and = ' y ';
  static const journeyTitle = 'El viaje';

  // Objetos conseguidos.
  static String found(String foundName) => '¡Encontraste $foundName!';
  static String bought(String foundName) => '¡Compraste $foundName!';
  static String foundMany(String name, int count) =>
      '¡Encontraste $name ×$count!';
  static const tapToContinue = 'Tocá para seguir';
  static const closeNotice = 'Cerrar el aviso';

  // Etapa del barco: comprar bienes con piedritas.
  static String buyGood(TextoMoneda m, int price) =>
      'Comprar bien (${coins(m, price)})';
  static String coinsMissing(TextoMoneda m, int n) =>
      'Te ${n == 1 ? 'falta' : 'faltan'} ${coins(m, n)}.';

  // Fin de etapa.
  static const stageDoneTitle = '¡Etapa completada!';
  static String youGot(String reward) => 'Conseguiste: $reward';
  static const continueButton = '¡Seguir!';

  // Bolsa.
  static const bagTitle = 'Tu bolsa';
  static const bagButton = 'Abrir la bolsa';
  static const bagItems = 'Objetos';
  static const bagRewards = 'Recompensas';
  static const bagEmpty = 'Todavía no conseguiste nada. ¡A caminar!';
  static const noRewardsYet = 'Las recompensas llegan al terminar cada etapa.';
  static String times(int count) => '×$count';
  static String usedIn(String stage) => 'Se usa en la etapa «$stage».';
  static const savedForLater = guardadoParaDespues;
  static String neededFor(int count, String stage) => count == 1
      ? 'Lo pide la etapa «$stage».'
      : 'Hay que juntar $count para la etapa «$stage».';
  static String tradedFor(int count, String output, String? together) =>
      together == null
      ? 'Juntá $count y se cambian por $output.'
      : 'Junto con $together, juntá $count y se cambian por $output.';
  static String recipeFor(String output, String others) =>
      'Con $others, se arma $output.';
  static String whatIsMissing(String stage) => 'lo que falte para «$stage»';
  static String foundIn(int number, String stage) =>
      'Se consigue en la etapa $number: $stage.';
  static String rewardOf(int number, String stage) =>
      'Recompensa de la etapa $number: $stage.';
  static const close = 'Cerrar';

  // Monedas: se llaman distinto en cada capítulo (piedritas, caracolas).
  /// "1 piedrita", "1.234 piedritas".
  static String coins(TextoMoneda m, int n) =>
      n == 1 ? '1 ${m.singular}' : '${formatNumber(n)} ${m.plural}';
  static String coinBalance(TextoMoneda m, int n) => 'Tenés ${coins(m, n)}';
  static String coinsTooltip(TextoMoneda m, String tienda) =>
      '${m.titulo} (abre la $tienda)';
  static String dailyBonus(TextoMoneda m, int n) =>
      '¡Bono del día: ${coins(m, n)}!';
  static String welcomeBonus(TextoMoneda m, int n, String tienda) =>
      '¡Gracias por jugar desde el principio! Recibiste ${coins(m, n)} para '
      'la $tienda';
  static const coinNoticeButton = '¡Genial!';

  // Misión del día y racha (REVISAR CON REGI, 1.3.0).
  static const missionTitle = 'Misión del día';
  static const bigMissionTitle = '¡Misión especial de la racha!';
  static String missionGoal(int steps) =>
      'Caminá ${formatNumber(steps)} pasos hoy';

  /// Con quién pide ayuda: "Ayudá al Oso a juntar néctar: caminá 3.000
  /// pasos."
  static String missionGoalFor(String pedido, int steps) =>
      '$pedido: caminá ${formatNumber(steps)} pasos.';
  static String missionProgress(int have, int need) =>
      '${formatNumber(have > need ? need : have)} de ${formatNumber(need)} pasos';
  static String missionPrize(TextoMoneda m, int n) => 'Premio: ${coins(m, n)}';
  static String missionDone(TextoMoneda m, int n) =>
      '¡Cumplida! Ganaste ${coins(m, n)}.';
  static String streak(int days) =>
      days == 1 ? 'Racha: 1 día' : 'Racha: $days días';
  static String streakToBig(int days) => days == 1
      ? 'Mañana toca la misión especial.'
      : 'Faltan $days días para la misión especial.';
  static String missionReward(TextoMoneda m, int n) =>
      '¡Misión del día cumplida! Ganaste ${coins(m, n)}.';
  static String bigMissionReward(TextoMoneda m, int n) =>
      '¡Una semana entera de misiones! ¡Misión especial cumplida: '
      '${coins(m, n)}!';
  static const missionNotification = '¡Misión del día cumplida!';
  static String missionAskedBy(String quien) => 'Pide ayuda: $quien';
  static const missionDoneShort = '¡Cumplida!';
  static const missionDetailButton = '¡Vamos!';
  static const missionOpenDetail = 'Ver la misión del día';
  // REVISAR CON REGI (1.3.1): misiones cumplidas con el juego cerrado.
  static String missionYesterdayReward(TextoMoneda m, int n) =>
      '¡Cumpliste la misión de ayer! Ganaste ${coins(m, n)}.';
  static String pastMissionsReward(TextoMoneda m, int n) =>
      'Mientras el juego estaba cerrado, cumpliste misiones del día. '
      '¡Ganaste ${coins(m, n)}!';
  static String coinsHowTo(TextoMoneda m) =>
      'Las ${m.plural} aparecen caminando, cuando no sale ningún objeto.';

  // Tienda del Lobo.
  static const shopEnter = 'Entrar a la tienda';
  static const shopForSale = 'Para la etapa';
  static String shopMissing(int n) => n == 1 ? 'Falta 1' : 'Faltan $n';
  static String shopPrice(int price) => formatNumber(price);
  static String shopBuyMany(int n, int price) =>
      'Comprar $n (${formatNumber(price)})';
  static const shopTapToChat = 'Tocá para charlar';

  // Notificaciones del celular.
  static const notificationsSwitch = 'Avisos en el celular';
  static const notificationsHint =
      'Te avisa cuando encontrás un objeto o pasás de etapa, aunque no '
      'estés mirando el juego.';
  static const notificationsDenied =
      'Sin permiso, el celular no puede mostrar los avisos.';
  static const notificationChannel = 'Objetos y etapas';
  static const notificationChannelDescription =
      'Avisos al conseguir objetos y al pasar de etapa.';
  static const newClue = nuevaPista;
  static const clueLocked = pistaBloqueada;

  static String notificationStageDone(String stage) =>
      '¡Etapa completada: $stage!';
  static String notificationStages(int n) => '¡Completaste $n etapas!';
  static String notificationItems(int n) => '¡Encontraste $n objetos!';

  // Música.
  static const muteMusic = 'Silenciar música';
  static const muteMusicHint = 'Se guarda para la próxima vez.';
  static const musicOff = 'Silenciar la música';
  static const musicOn = 'Activar la música';

  // Pestañas.
  static const tabGame = 'Juego';
  static const tabSteps = 'Mis pasos';
  static const tabTitle = 'Portada';

  // Reiniciar el juego (en "Mis pasos").
  static const resetButton = 'Reiniciar el juego';
  static const resetTitle = '¿Reiniciar el juego?';
  static const resetText =
      'Se borra todo: los pasos, las etapas, la bolsa, lo que juntaste y el '
      'historial. Se vuelve a empezar desde el capítulo 1. No se puede '
      'deshacer.';
  static const resetCancel = 'No, seguir jugando';
  static const resetConfirm = 'Sí, borrar todo';

  /// Solo en debug: cuántas lecturas guardó Android con el juego cerrado
  /// desde que se abrió, y la hora de la última.
  static String backgroundDebug(int count, DateTime? last) {
    String two(int n) => n.toString().padLeft(2, '0');
    final when = last == null
        ? ''
        : ' (la última: ${two(last.day)}/${two(last.month)} '
              '${two(last.hour)}:${two(last.minute)})';
    return 'Lecturas con el juego cerrado: $count$when';
  }

  // Mis pasos.
  static const historyTitle = 'Mis pasos';
  static const periodWeek = 'Semana';
  static const periodMonth = 'Mes';
  static const periodMonths = 'Meses';
  static const historySince =
      'El historial empieza el día que instalaste esta versión.';
  static String periodTotal(int steps) =>
      'En total: ${formatNumber(steps)} pasos';
  static const _weekdays = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
  static const _months = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  /// 1 = lunes … 7 = domingo (como [DateTime.weekday]).
  static String weekdayShort(int weekday) => _weekdays[weekday - 1];
  static String monthName(int month) => _months[month - 1];
  static String monthShort(int month) => _months[month - 1].substring(0, 3);
  static String monthTitle(int month, int year) =>
      '${monthName(month)[0].toUpperCase()}${monthName(month).substring(1)} '
      '$year';
  static String weekOfMonth(int week) => 'Sem. $week';
  static const lastSevenDays = 'Últimos 7 días';
  static String lastMonths(int count) => 'Últimos $count meses';

  /// "Del 9 al 15 de noviembre" o "Del 28 de octubre al 3 de noviembre".
  static String dayRange(DateTime from, DateTime to) => from.month == to.month
      ? 'Del ${from.day} al ${to.day} de ${monthName(to.month)}'
      : 'Del ${from.day} de ${monthName(from.month)} al ${to.day} de '
            '${monthName(to.month)}';

  /// "De junio a noviembre de 2026" o "De octubre de 2025 a marzo de 2026".
  static String monthRange(DateTime from, DateTime to) => from.year == to.year
      ? 'De ${monthName(from.month)} a ${monthName(to.month)} de ${to.year}'
      : 'De ${monthName(from.month)} de ${from.year} a '
            '${monthName(to.month)} de ${to.year}';
  static const historyBack = 'Ver antes';
  static const historyForward = 'Ver después';

  /// 12345 → "12.345".
  static String formatNumber(int n) {
    final digits = n.abs().toString();
    final buffer = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

// ════ REVISAR CON REGI (versión 1.2.1) ════
// Los textos que cambiaron en la 1.2.1. Ver docs/pendientes.md.

// ── Etapa 2: ahora son 10 flores lilas (antes, 15) ──────────────────────

/// Lo último que dice Sofía en el diálogo del Hada Madrina.
const revisarFloresHada =
    '{nombre}, juntemos 10 flores lilas. ¡Con ellas la abuelita tiñe la '
    'caperuza!';

/// Tarjeta de la etapa "La caperuza lila".
const revisarFloresTarjeta =
    'Juntá 10 flores lilas. Con ellas, la abuelita tiñe la caperuza de Sofía.';

// ── Etapa 5: el Muelle ──────────────────────────────────────────────────
// Sofía está preocupada (dibujo nuevo: sofia_preocupada). Hay una línea
// nueva que insinúa al viejo marinero, sin decir quién es.

const _sofiaPreocupada = 'sofia_preocupada';

/// Diálogo al llegar al Muelle, frente a la tormenta.
const dialogoTormenta = [
  Linea(_sofiaPreocupada, '¡Qué viento! El mar está negro y ruge.'),
  Linea(_jugador, 'Con esta tormenta no sale ningún barco.'),
  Linea(
    _sofiaPreocupada,
    'Alguien en el Muelle tiene que saber cómo calmarla.',
  ),
  // Nueva: la pista la tiene el viejo marinero.
  Linea(
    _sofiaPreocupada,
    'Alguien que conozca el mar desde hace muchos, muchos años. Alguien con '
    'olor a sal y botas mojadas.',
  ),
  Linea(_jugador, 'Busquemos una pista entre redes, cajones y gaviotas.'),
];

/// Cuando aparece la pista (opción "a"): insinúa a los dragones sin
/// nombrarlos.
const revisarPistaMensaje =
    'Un viejo marinero mira la montaña y susurra: «Arriba de todo viven unos '
    'que tienen alas enormes y aman las cosas que brillan. Ellos pueden '
    'calmar el mar».';

// ── Créditos (una sola pantalla) ────────────────────────────────────────

/// Lo central de los créditos, en grande.
const creditosHistoriaTitulo = 'Historia y personajes';
const creditosHistoria = 'Iván y Regina Knopoff';

/// Abajo, en chiquito.
const creditosIA =
    'Ilustraciones y música hechas con IA (Google Gemini), a partir de los '
    'cuentos.';

// ════ HISTORIA: presentación, introducción y diálogos ════
// Cada línea es Linea(quién habla, 'qué dice'). {nombre} es el nombre de
// quien juega. Quién puede hablar: ver docs/codigo.md.

const _sofia = 'caperucita';
const _sofiaSinCaperuza = 'caperucita_sin_caperuza';
const _hada = 'hada_madrina';
const _rocanon = 'rocanon';
const _dragones = 'dragones';
const _papa = 'papa';
const _jugador = Linea.jugador;

// ── Presentación (antes y después de escribir el nombre) ────────────────

const presentacion = [
  Linea(_sofiaSinCaperuza, '¡Hola! Soy Sofía.'),
  Linea(_sofiaSinCaperuza, 'Vivo en Gramonia, una isla enorme llena de magia.'),
  Linea(
    _sofiaSinCaperuza,
    'Hay hadas, dragones, hormigas guardianas… ¡y un Árbol Mágico que '
    'sostiene el cielo!',
  ),
  Linea(_sofiaSinCaperuza, '¿Y vos? ¿Cómo te llamás?'),
];

const presentacionDespues = [
  Linea(_sofiaSinCaperuza, '¡Qué lindo nombre, {nombre}!'),
];

/// Después del nombre: chico, chica o "prefiero no decir".
const preguntaGenero = [
  Linea(_sofiaSinCaperuza, 'Contame, ¿sos chico o chica?'),
];

/// Lo que dice Sofía después de que quien juega responde.
const respuestaGenero = [
  Linea(
    _sofiaSinCaperuza,
    '¡{Bienvenido a|Bienvenida a|Qué alegría tenerte en} Gramonia, {nombre}!',
  ),
];

/// Partidas de antes de la 1.2.0: se pregunta una vez, al abrir.
const preguntaGeneroDeNuevo = [
  Linea(_sofia, '¡Hola otra vez, {nombre}! Antes de seguir, una pregunta.'),
  Linea(_sofia, 'Contame, ¿sos chico o chica?'),
];
const respuestaGeneroDeNuevo = [
  Linea(_sofia, '¡Gracias! Sigamos caminando {juntos|juntas|en equipo}.'),
];

/// Partidas que ya saben el género pero no respondieron lo de los avisos.
const saludoAvisos = [
  Linea(_sofia, '¡Hola otra vez, {nombre}! Una pregunta rápida.'),
];

/// Después de la presentación (o una vez al abrir una partida vieja).
const preguntaAvisos = [
  Linea(_sofia, '¿Querés que te avise en el celular cuando encontrás algo?'),
];
const respuestaAvisosSi = [
  Linea(
    _sofia,
    '¡Genial! Cuando encontremos algo, te aviso. Vos guardá el celular y '
    'caminá.',
  ),
];
const respuestaAvisosNo = [
  Linea(_sofia, 'Está bien. Si cambiás de idea, está en "Mis pasos".'),
];
const respuestaAvisosSinPermiso = [
  Linea(
    _sofia,
    'Sin permiso, el celular no me deja avisarte. Si cambiás de idea, está '
    'en "Mis pasos".',
  ),
];

// ── Introducción: Mututu despierta ──────────────────────────────────────

const _narracion = Linea.narracion;

const introduccion = [
  Linea(
    _narracion,
    'Lejos, muy lejos, más allá de las Islas Arcoíris, está la Isla Negra.',
  ),
  Linea(_narracion, 'Ahí dormía Mututu. Dormía hacía miles y miles de años.'),
  Linea(
    _narracion,
    'Pero una noche, Mututu se despertó. ¡Y se despertó furiosa!',
  ),
  Linea(
    _narracion,
    'Quiere destruir Gramonia. Sobre el mar ya se ven nubes negras.',
  ),
  Linea(_narracion, 'Hace falta una heroína que salve la isla.'),
  Linea(_sofiaSinCaperuza, '¡Yo quiero ser esa heroína! Pero sola no puedo.'),
  Linea(
    _sofiaSinCaperuza,
    '{nombre}, ¿me ayudás? Cada paso que des, lo damos '
    '{juntos|juntas|en equipo}.',
  ),
  Linea(_sofiaSinCaperuza, 'Empecemos por el jardín de mi abuelita. ¡Vamos!'),
];

// ── Diálogos entre etapas ───────────────────────────────────────────────
// Se ven al entrar a cada etapa. Explican a dónde ir y qué juntar.

/// Etapa 2: al terminar el jardín, aparece el Hada Madrina.
const dialogoHada = [
  Linea(_hada, 'Hola, Sofía. Hola, {nombre}. Soy el Hada Madrina.'),
  Linea(_hada, 'Mututu despertó. Su furia trae una gran tormenta.'),
  Linea(
    _hada,
    'Solo una pluma del Rocanón puede calmarla. Hay que llevarla hasta la '
    'Isla Negra.',
  ),
  Linea(
    _sofiaSinCaperuza,
    '¿Una pluma del Rocanón? ¡Pero vive arriba de todo el Árbol Mágico!',
  ),
  Linea(
    _hada,
    'Para un viaje así, necesitás una caperuza. Pedile una a tu abuelita.',
  ),
  // Texto en "REVISAR CON REGI (1.2.1)", arriba.
  Linea(_sofiaSinCaperuza, revisarFloresHada),
];

/// Etapa 3: en el Árbol Mágico, el Rocanón.
const dialogoRocanon = [
  Linea(_sofia, '¡Mirá, {nombre}! ¡Es el Rocanón!'),
  Linea(
    _rocanon,
    'Hola, Sofía. Me acuerdo de vos, del CATAM. Te quedaste dormida junto a '
    'mi Árbol.',
  ),
  Linea(_sofia, 'Necesitamos una de tus plumas. Es para calmar a Mututu.'),
  Linea(_rocanon, '¿Mututu? Hmm… Hace mucho que no sé de Mututu.'),
  Linea(
    _rocanon,
    'Les doy una pluma. Pero tráiganme 3 semillas de fuego. ¡Son mi comida '
    'favorita!',
  ),
  Linea(
    _sofia,
    'Son difíciles de encontrar. Pero 10 semillas de agua o de hielo se '
    'vuelven una de fuego. ¡A buscar!',
  ),
];

/// Etapa 4: en el Bosque, pensando cómo salir del laberinto.
const dialogoLaberinto = [
  Linea(
    _sofia,
    'Uy, {nombre}. En el Bosque todo se parece. Este árbol es igual a aquel.',
  ),
  Linea(_jugador, '¿Y si estamos caminando en círculos?'),
  Linea(
    _sofia,
    '¡Mirá! Las hormigas guardianas. Ellas conocen todos los caminos.',
  ),
  Linea(_jugador, 'Dicen que dejan pasar a quien arma su acertijo.'),
  Linea(
    _sofia,
    'Son 6 piezas, escondidas entre los caminos. ¡Juntémoslas y salimos '
    'hacia la costa!',
  ),
];

// Etapa 5 (en el Muelle, frente a la tormenta): `dialogoTormenta` está en
// "REVISAR CON REGI (1.2.1)", arriba.

/// Etapa 6: en la Montaña Dragón.
const dialogoDragones = [
  Linea(
    _dragones,
    '¿Quién sube a la Montaña Dragón con este viento? *Sale un poco de humo*',
  ),
  Linea(
    _sofia,
    'Soy Sofía, y vengo con {nombre}. ¿Pueden calmar la tormenta con sus '
    'alas?',
  ),
  Linea(
    _dragones,
    'Podemos. Pero queremos 4 ofrendas: piedra de fuego, agua de la cascada, '
    'una escama brillante y una flor de las nubes.',
  ),
  Linea(
    _sofia,
    '¡Y el Lobo cambia gemas por ofrendas! Juntemos 100 gemas por cada una.',
  ),
];

/// Etapa 7: en la Ciudad, con papá.
const dialogoPapa = [
  Linea(_papa, '¡Sofía! ¡Y vos debés ser {nombre}! Pasen, pasen.'),
  Linea(
    _papa,
    'Deben estar {cansados|cansadas|con hambre} de tanto caminar. ¡Hay '
    'chocolatada!',
  ),
  Linea(_sofia, 'Papá, ¡nos vamos en barco a la Isla Negra!'),
  Linea(
    _papa,
    'Entonces hay que preparar la mochila: un farol, una manta, pan y '
    'mermelada.',
  ),
  Linea(_sofia, '¡La mermelada de frutillas no puede faltar!'),
];

/// Etapa 8: en el Muelle, buscando los materiales para zarpar.
const dialogoBarco = [
  Linea(_sofia, 'Ahí está nuestro barco. Es viejito… y tiene agujeros.'),
  Linea(
    _jugador,
    'Necesita madera, clavos, cuerdas, una bandera pirata y un ancla.',
  ),
  Linea(
    _sofia,
    'Con nuestras piedritas, el vendedor del puerto nos vende lo que falte.',
  ),
  Linea(_jugador, '¡Manos a la obra!'),
];

// ── Tienda del Lobo ──
// Habla poco y les habla a Sofía y a quien juega ("ustedes").

/// Al entrar a la tienda, cuando hay algo para vender.
/// {monedas}: piedritas o caracolas, según el capítulo.
const loboVende = 'Puedo ayudarte con unas pocas {monedas} a cambio.';

/// Al tocar al Lobo (uno por vez, en orden).
const loboDichos = [
  '¿Por qué todos los caminos llevan al Árbol Mágico? Porque el Árbol está '
      'en el centro.',
  'Cada lugar de Gramonia tiene su Lobo. Yo cuido esta tienda.',
  'Los anteojos son para leer mapas. Y precios.',
  'Las piedritas aparecen caminando. Como casi todo.',
  'Comprar ayuda. Caminar ayuda más.',
  'No explico mucho. Vendo.',
];

/// Al comprar (uno al azar). {objeto} es lo que se compró, con artículo
/// ("una flor lila").
const loboCompra = [
  'Buena elección: {objeto}.',
  'Trato hecho. Acá tienen {objeto}.',
  'Listo. Ya llevan {objeto} en la bolsa.',
];

/// Al comprar varios de una vez. {cantidad} es cuántos.
const loboCompraVarias = '{cantidad} de una vez. Trato hecho.';

/// Con la compra se completó la etapa.
const loboEtapaCompleta = '¡Ya tienen todo! Vayan. El camino espera.';

/// No alcanzan las monedas. {faltan} es cuántas faltan ("300 caracolas").
const loboSinMonedas = 'Faltan {faltan}. Caminen un poco y vuelvan. Acá estoy.';

/// En el tramo de caminata: no hay nada para la etapa todavía.
const loboViajando =
    'Primero lleguen. Después hablamos de lo que hace falta allá.';

/// Antes de entrar a la etapa (pantalla de llegada o diálogo).
const loboSinEntrar = 'Entren primero. Las cosas de la etapa esperan adentro.';

/// Después de que zarpa el barco.
const loboFinal = 'El barco ya zarpó. Buen viaje. Cuando vuelvan, acá estoy.';

/// Al vender algo de "Para Sofía" (uno al azar).
const loboEstetica = [
  '{objeto}. Les queda bien. No digo más.',
  'Lindo. No ayuda a caminar, pero es lindo.',
  'Para Sofía. Buena elección.',
];

// ── Cierre: después de que zarpa el barco ───────────────────────────────

const cierre = ['El barco navega hacia la Isla Negra.', '¿Qué esconde Mututu?'];
const continuara = 'Continuará...';

// ── Créditos ────────────────────────────────────────────────────────────

const creditosTitulo = 'Caminando por Gramonia';
const creditosSubtitulo = 'Basado en los Cuentos de Gramonia';

// Lo central (historia y personajes) y lo de la IA están en "REVISAR CON
// REGI (1.2.1)", arriba. Las licencias de las tipografías siguen en "Ver las
// licencias" (las licencias piden que viajen con la app).
const creditosLicencias = 'Ver las licencias';
const creditosBlog = 'https://cuentosdegramonia.substack.com/';
const creditosBlogBoton = 'Leer los cuentos';

// ════ CAPÍTULO 1: personajes, etapas, objetos y canjes ════
// Los números están en chapter1.dart: si cambian, revisar que el texto diga
// lo mismo.

// ── Monedas: una sola billetera; en cada capítulo se llama distinto ─────
const piedritas = TextoMoneda(singular: 'piedrita', plural: 'piedritas');
const caracolas = TextoMoneda(singular: 'caracola', plural: 'caracolas');

const capitulo1 = TextoCapitulo(
  moneda: piedritas,
  numero: 'Capítulo 1',
  titulo: 'La pluma del Rocanón',
  intro: introduccion,
  cierre: cierre,
  terminado: '¡El barco zarpó!',
  tienda: 'Tienda del Lobo',
  tiendaCerrada: loboFinal,
  tiendaDichos: loboDichos,
  tiendaEstetica: loboEstetica,
);

// ── Personajes ──────────────────────────────────────────────────────────

const sofia = 'Sofía';
const hadaMadrina = 'Hada Madrina';
const rocanon = 'Rocanón';
const hormigas = 'Hormigas guardianas';
const dragones = 'Dragones';
const papa = 'Papá';
const lobo = 'Lobo';
const viejoMarinero = 'Viejo marinero';
const timoteo = 'Timoteo';
const cleo = 'Cleo';
const kiribiki = 'Kiribiki';
const jirafa = 'Jirafa';
const robertita = 'Robertita';
const abuelita = 'La abuelita';
const oso = 'El Oso';
const alce = 'El Alce';

// ── Etapa 1: Un paseo por el jardín ─────────────────────────────────────

const jardin = TextoEtapa(
  nombre: 'Un paseo por el jardín',
  lugar: 'Campo de Caperucitas',
  articulo: 'el',
  tarjeta:
      'Hoy Sofía visita a su abuelita. El jardín está lleno de flores '
      'amarillas. ¡Juntemos 15 para regalarle un ramo!',
  alTerminar:
      'La abuelita pone el ramo en un florero. ¡Le encanta! De pronto, algo '
      'brilla entre las flores…',
);
const recompensaJardin = 'Ramo de flores amarillas';

const florAmarilla = TextoObjeto(
  nombre: 'Flor amarilla',
  conArticulo: 'una flor amarilla',
  mensaje: '¡Una flor amarilla! Brilla como un pedacito de sol.',
);

// ── Etapa 2: La caperuza lila ───────────────────────────────────────────

const caperuza = TextoEtapa(
  nombre: 'La caperuza lila',
  lugar: 'Campo de Caperucitas',
  articulo: 'el',
  // Texto en "REVISAR CON REGI (1.2.1)", arriba.
  tarjeta: revisarFloresTarjeta,
  alTerminar:
      'La abuelita teje toda la noche. A la mañana, ¡Sofía tiene su caperuza '
      'lila de aprendiz! Ahora, al Árbol Mágico.',
);
const recompensaCaperuza = 'Caperuza de aprendiz';

const florLila = TextoObjeto(
  nombre: 'Flor lila',
  conArticulo: 'una flor lila',
  mensaje: 'Una flor lila. Huele a lavanda y a aventura.',
);

// ── Etapa 3: El nido del Rocanón ────────────────────────────────────────

const nido = TextoEtapa(
  nombre: 'El nido del Rocanón',
  lugar: 'Árbol Mágico',
  articulo: 'el',
  camino:
      'En Gramonia todos lo saben: todos los caminos conducen al Árbol '
      'Mágico. Solo hay que caminar.',
  tarjeta:
      'El Rocanón quiere 3 semillas de fuego. 10 semillas de agua o de hielo '
      'se vuelven una de fuego.',
  alTerminar:
      'El Rocanón se come las semillas. ¡Ñam! Sus alas brillan como el sol y '
      'una pluma cae despacito. ¡Es la Pluma del Rocanón!',
);
const recompensaNido = 'Pluma del Rocanón';

const semillaFuego = TextoObjeto(
  nombre: 'Semilla de fuego',
  conArticulo: 'una semilla de fuego',
  mensaje: '¡Una semilla de fuego! Está tibia y brilla como una brasa.',
);
const semillaAgua = TextoObjeto(
  nombre: 'Semilla de agua',
  conArticulo: 'una semilla de agua',
  mensaje: 'Una semilla de agua. Hace glu glu cuando la sacudís.',
);
const semillaHielo = TextoObjeto(
  nombre: 'Semilla de hielo',
  conArticulo: 'una semilla de hielo',
  mensaje: 'Una semilla de hielo. ¡Está fresquita!',
);
const canjeSemillas =
    'Las 10 semillas giran en un remolino… ¡y se encienden! Ahora hay una '
    'semilla de fuego.';

// ── Etapa 4: El laberinto de las hormigas ───────────────────────────────

const laberinto = TextoEtapa(
  nombre: 'El laberinto de las hormigas',
  lugar: 'Bosque Mágico',
  articulo: 'el',
  camino:
      'El Bosque rodea al Árbol Mágico. Cada árbol se parece a otro árbol. '
      'Cada piedra, a otra piedra.',
  tarjeta:
      'Juntá las 6 piezas del acertijo. Las hormigas guardianas te muestran '
      'la salida.',
  alTerminar:
      'Las hormigas arman el acertijo y aplauden con sus seis patitas. '
      'Bailan, dan tres vueltas y un saltito: en hormigués, eso quiere decir '
      '"por acá". A lo lejos se escucha el mar.',
);
const recompensaLaberinto = 'Salida a la costa';

const piezaHoja = TextoObjeto(
  nombre: 'Pieza de la hoja',
  conArticulo: 'la pieza de la hoja',
  mensaje: 'Debajo de una hoja gigante aparece una pieza del acertijo.',
);
const piezaGota = TextoObjeto(
  nombre: 'Pieza de la gota',
  conArticulo: 'la pieza de la gota',
  mensaje: 'Una gota de rocío guardaba otra pieza del acertijo.',
);
const piezaPiedra = TextoObjeto(
  nombre: 'Pieza de la piedra',
  conArticulo: 'la pieza de la piedra',
  mensaje: 'Detrás de una piedra con musgo, una pieza te guiña un ojo.',
);
const piezaSol = TextoObjeto(
  nombre: 'Pieza del sol',
  conArticulo: 'la pieza del sol',
  mensaje: 'Un rayo de sol ilumina una pieza dorada entre los yuyos.',
);
const piezaLuna = TextoObjeto(
  nombre: 'Pieza de la luna',
  conArticulo: 'la pieza de la luna',
  mensaje: 'Una hormiga trae en la espalda una pieza con forma de luna.',
);
const piezaEstrella = TextoObjeto(
  nombre: 'Pieza de la estrella',
  conArticulo: 'la pieza de la estrella',
  mensaje: '¡Una pieza con forma de estrella! Brilla en tu mano.',
);

// ── Etapa 5: El puerto ──────────────────────────────────────────────────

const puerto = TextoEtapa(
  nombre: 'El puerto',
  lugar: 'Muelle',
  articulo: 'el',
  camino:
      'El camino hasta el Muelle es largo. Hay que bajar colinas, cruzar '
      'arroyos y seguir el olor a sal.',
  tarjeta:
      'La tormenta no deja salir a ningún barco. Buscá la pista en el Muelle.',
  alTerminar: 'Ya sabés qué hacer: ¡hay que subir a la Montaña Dragón!',
);
const recompensaPuerto = 'Pista: "los dragones pueden calmarla"';

const pista = TextoObjeto(
  nombre: 'Pista del viejo marinero',
  conArticulo: 'la pista del viejo marinero',
  // Texto en "REVISAR CON REGI (1.2.1)", arriba.
  mensaje: revisarPistaMensaje,
);

// ── Etapa 6: La Montaña Dragón ──────────────────────────────────────────

const montana = TextoEtapa(
  nombre: 'La Montaña Dragón',
  lugar: 'Montaña Dragón',
  articulo: 'la',
  camino:
      'La Montaña Dragón es la más alta de Gramonia. El sendero sube y sube '
      'entre piedras y nubes. Respirá hondo y seguí, paso a paso.',
  tarjeta: 'Los dragones piden 4 ofrendas.',
  alTerminar:
      'Los dragones reciben las ofrendas, abren sus alas enormes y vuelan '
      'hacia el mar. Con un gran soplido… ¡la tormenta se calma!',
);
const recompensaMontana = 'Los dragones calman la tormenta';

const gema = TextoObjeto(
  nombre: 'Gema preciosa',
  conArticulo: 'una gema preciosa',
  mensaje: 'Una gema preciosa: brilla de todos los colores.',
);
const piedraFuego = TextoObjeto(
  nombre: 'Piedra de fuego',
  conArticulo: 'la piedra de fuego',
  mensaje: 'Una piedra de fuego. Calentita, como un abrazo de dragón.',
);
const aguaCascada = TextoObjeto(
  nombre: 'Agua de la cascada',
  conArticulo: 'el agua de la cascada',
  mensaje: 'Un frasco con agua de la cascada que canta.',
);
const escama = TextoObjeto(
  nombre: 'Escama brillante',
  conArticulo: 'una escama brillante',
  mensaje: 'Una escama brillante cae del cielo. ¿Será de un dragón bebé?',
);
const florNubes = TextoObjeto(
  nombre: 'Flor de las nubes',
  conArticulo: 'la flor de las nubes',
  mensaje:
      'Entre las nubes crece una flor blanca y suave: ¡la flor de las nubes!',
);
const canjeGemas =
    'El Lobo cuenta tus 100 gemas, una por una, y te da a cambio: {objeto}.';

// ── Etapa 7: La casa de papá ────────────────────────────────────────────

const casaPapa = TextoEtapa(
  nombre: 'La casa de papá',
  lugar: 'Ciudad',
  articulo: 'la',
  camino:
      'Antes de embarcar, Sofía quiere ver a su papá. El sendero baja de la '
      'montaña hasta la Ciudad.',
  tarjeta: 'Prepará la mochila con papá: farol, manta, pan y mermelada.',
  alTerminar:
      'La mochila está lista. Papá le da un beso a Sofía y le dice: «Una '
      'Caperucita no nace: se hace». ¡Al barco!',
);
const recompensaCasaPapa = 'Mochila con insumos';

const farol = TextoObjeto(
  nombre: 'Farol de luciérnagas',
  conArticulo: 'el farol de luciérnagas',
  mensaje: 'Papá presta su farol de luciérnagas, para las noches en alta mar.',
);
const manta = TextoObjeto(
  nombre: 'Manta tejida',
  conArticulo: 'una manta tejida',
  mensaje: 'Una manta tejida, abrigada y con olor a casa.',
);
const pan = TextoObjeto(
  nombre: 'Pan casero',
  conArticulo: 'pan casero',
  mensaje: 'Pan casero recién horneado, ¡crujiente!',
);
const mermelada = TextoObjeto(
  nombre: 'Frasco de mermelada',
  conArticulo: 'un frasco de mermelada',
  mensaje: 'Un frasco de mermelada de frutillas, la favorita de papá.',
);

// ── Etapa 8: El barco ───────────────────────────────────────────────────

const barco = TextoEtapa(
  nombre: 'El barco',
  lugar: 'Muelle',
  articulo: 'el',
  camino:
      'De vuelta al Muelle. Ahora que la tormenta se calmó, el mar está '
      'tranquilo y brillante.',
  tarjeta:
      'Arreglá el barco: madera, clavos, cuerdas, bandera pirata y ancla. '
      'Con piedritas, el vendedor del puerto te da lo que falte.',
  alTerminar:
      'El barco está listo. Suben las velas y flamea la bandera pirata. ¡El '
      'barco zarpa hacia la Isla Negra!',
);
const recompensaBarco = 'El barco zarpa';

const madera = TextoObjeto(
  nombre: 'Madera',
  conArticulo: 'madera',
  mensaje: 'Tablas de madera para arreglar el casco.',
);
const clavos = TextoObjeto(
  nombre: 'Clavos',
  conArticulo: 'clavos',
  mensaje: 'Un puñado de clavos brillantes. ¡Toc, toc, toc!',
);
const cuerdas = TextoObjeto(
  nombre: 'Cuerdas',
  conArticulo: 'cuerdas',
  mensaje: 'Cuerdas de marinero, fuertes como trenzas de gigante.',
);
const bandera = TextoObjeto(
  nombre: 'Bandera pirata',
  conArticulo: 'una bandera pirata',
  mensaje: '¡Una bandera pirata! Flamea con el viento.',
);
const ancla = TextoObjeto(
  nombre: 'Ancla',
  conArticulo: 'un ancla',
  mensaje: 'Un ancla pesada, para que el barco no se escape.',
);

/// Al comprar un bien con el botón de la etapa.
const compraBien =
    'El vendedor del puerto cuenta tus piedritas y te da: {objeto}.';

// ════ CAPÍTULO 2: Hacia la Isla Negra ════
// REVISAR CON REGI (cap. 2): textos provisorios. Si cambian las cifras de
// chapter2.dart, revisar que el texto diga lo mismo.

const _delfin = 'delfin';
const _capelobos = 'capelobos';
const _enanos = 'enanos_naranjas';
const _esqueletos = 'esqueletos_amarillos';
const _sirenhadas = 'sirenhadas';
const _secuaces = 'secuaces_mututu';

const capitulo2 = TextoCapitulo(
  moneda: caracolas,
  // En la portada, mientras se navega (REVISAR CON REGI).
  nombreJuego: 'Navegando por Gramonia',
  numero: 'Capítulo 2',
  titulo: 'Hacia la Isla Negra',
  intro: introduccion2,
  cierre: [
    'El bote se hundió frente al muelle de la Isla Negra. Pero llegamos.',
    '¿Dónde estará Mututu?',
  ],
  terminado: '¡Llegamos a la Isla Negra!',
  tienda: 'Tienda del Lobo-Caballito',
  tiendaCerrada: 'Ya llegaron. Yo me quedo en el mar. Suerte.',
  tiendaDichos: loboCaballitoDichos,
  tiendaEstetica: loboCaballitoEstetica,
  viaje: 'Navegando hasta',
);

// ── Personajes ──────────────────────────────────────────────────────────

const delfin = 'Delfín';
const capelobos = 'Cape-Lobos';
const enanosNaranjas = 'Enanos naranjas';
const esqueletosAmarillos = 'Esqueletos amarillos';
const sirenhadas = 'Sirenhadas';
const secuacesMututu = 'Secuaces de Mututu';
const capelobosVioletas = 'Cape-Lobos violetas';
const enanosVioletas = 'Enanos violetas';
const esqueletosVioletas = 'Esqueletos violetas';
const sirenhadasVioletas = 'Sirenhadas violetas';
const capelobaVioleta = 'Cape-Loba violeta';
const loboCaballito = 'Lobo-Caballito de Mar';

// ── Tienda del Lobo-Caballito de Mar ──
// Como todos los Lobos: guardián y de pocas palabras.

/// Al tocarlo (uno por vez, en orden).
const loboCaballitoDichos = [
  'Cada lugar tiene su Lobo. El mar también.',
  'Sí, tengo cola de caballito de mar. No pregunten.',
  'Los pasos empujan el barco. Las caracolas, no.',
  'Las olas traen cosas. Yo las guardo.',
  'Vendo. No nado lejos.',
  'Todos los caminos conducen al Árbol Mágico. Este es de agua.',
];

/// En la tormenta (etapa 8) la tienda no vende nada.
const loboCaballitoTormenta =
    'Con esta tormenta no abro. Las olas se pasan caminando.';

/// Al vender algo de "Para Sofía".
const loboCaballitoEstetica = [
  '{objeto}. Se ve desde lejos en el mar.',
  'Las olas aplauden. Bueno, eso parece.',
  'Bonito. Ahora, a navegar.',
];

// ── Introducción: el barco zarpa ────────────────────────────────────────

const introduccion2 = [
  Linea(_narracion, 'El barco sale del Muelle. Adelante, solo hay mar.'),
  Linea(
    _narracion,
    'Hace mucho, mucho tiempo que nadie navega más allá de la costa.',
  ),
  Linea(
    _narracion,
    'Antes navegaban las Caperucitas Piratas. Pero ya no queda ninguna.',
  ),
  Linea(
    _sofia,
    '{nombre}, ¿ves esas islas de colores, allá lejos? ¡Son las Islas '
    'Arcoíris!',
  ),
  Linea(
    _sofia,
    'La Isla Negra está más allá. La Pluma del Rocanón va bien guardada.',
  ),
  Linea(
    _sofia,
    'El barco no tiene motor. ¡Lo empujan tus pasos! Cada paso que des, '
    'avanzamos un poquito.',
  ),
];

// ── Etapa 1: Hacia la Isla Roja ─────────────────────────────────────────

const haciaIslaRoja = TextoEtapa(
  nombre: 'Hacia la Isla Roja',
  lugar: 'Isla Roja',
  articulo: 'la',
  camino:
      'El barco sale del Muelle rumbo a la primera Isla Arcoíris: la Roja. '
      'Cada paso empuja el barco.',
  tarjeta:
      'Un delfín acompaña al barco. ¡Pesquemos 20 peces para darle de comer! '
      'Así se hace amigo de viaje.',
  alTerminar:
      '¡Ñam, ñam! El delfín da un salto. Ya es nuestro amigo. En la playa '
      'roja, los Cape-Lobos corren a esconderse…',
);
const recompensaDelfin = 'Delfín amigo';

const dialogoDelfin = [
  Linea(_sofia, '¡Mirá, {nombre}! ¡Un delfín nada al lado del barco!'),
  Linea(_delfin, '¡Iiiik, iiiik!'),
  Linea(_sofia, 'Me parece que tiene hambre. ¿Le pescamos unos peces?'),
  Linea(_jugador, 'Mientras caminamos, el barco avanza y la red pesca.'),
];

const pez = TextoObjeto(
  nombre: 'Pez',
  conArticulo: 'un pez',
  mensaje: '¡Un pez plateado! El delfín lo mira con ganas.',
);

// ── Etapa 2: El mapa de las Islas Arcoíris ──────────────────────────────

const mapaArcoiris = TextoEtapa(
  nombre: 'El mapa de las Islas Arcoíris',
  lugar: 'Isla Roja',
  articulo: 'la',
  tarjeta:
      'Los Cape-Lobos dan el mapa solo a quien es de confianza. Llevales 3 '
      'regalos y explorá 5 rincones de la isla. 8 peces se cambian por un '
      'regalo.',
  alTerminar:
      'Los Cape-Lobos se ríen y nos agradecen. Nos dan un pergamino viejo: '
      '"Esto les va a servir en el viaje por las islas". ¡Es el mapa de las '
      'Islas Arcoíris!',
);
const recompensaMapa = 'Mapa de las Islas Arcoíris';

const dialogoCapelobos = [
  Linea(_capelobos, '¡Una Caperucita Pirata! ¡Escóndanse!'),
  Linea(_sofia, '¡No soy pirata! La bandera venía con el barco.'),
  Linea(
    _capelobos,
    'Hace muchísimo que no llega un barco. Las piratas ya no navegan.',
  ),
  Linea(
    _narracion,
    'Nadie sabe si los Cape-Lobos son Caperucitas disfrazadas de lobos o '
    'lobos disfrazados de Caperucitas.',
  ),
  Linea(
    _capelobos,
    'El mapa de las Islas Arcoíris es solo para quien es de confianza.',
  ),
  Linea(_sofia, '{nombre}, exploremos la isla y llevémosles regalos.'),
  Linea(_jugador, 'Y si juntamos 8 peces, los envolvemos como regalo.'),
];

const regaloCapelobos = TextoObjeto(
  nombre: 'Regalo para los Cape-Lobos',
  conArticulo: 'un regalo para los Cape-Lobos',
  mensaje: 'Un regalo envuelto en hojas de palmera. ¡Con moño y todo!',
);
const rinconPlaya = TextoObjeto(
  nombre: 'La playa roja',
  conArticulo: 'la playa roja',
  mensaje: 'Una playa de arena roja. ¡Quema un poquito los pies!',
);
const rinconCueva = TextoObjeto(
  nombre: 'La cueva de los ecos',
  conArticulo: 'la cueva de los ecos',
  mensaje: 'Hola, hola, hola… ¡La cueva repite todo!',
);
const rinconVolcan = TextoObjeto(
  nombre: 'El volcán dormido',
  conArticulo: 'el volcán dormido',
  mensaje: 'Un volcán chiquito que ronca. Mejor no despertarlo.',
);
const rinconPalmeras = TextoObjeto(
  nombre: 'El bosque de palmeras',
  conArticulo: 'el bosque de palmeras',
  mensaje: 'Palmeras altísimas, llenas de cocos rojos.',
);
const rinconMirador = TextoObjeto(
  nombre: 'El mirador',
  conArticulo: 'el mirador',
  mensaje: 'Desde acá arriba se ven todas las Islas Arcoíris.',
);

// ── El delfín en los tramos del mar (desde la etapa 2) ───────────────────
// {peces} y {pasos} salen de chapter2.dart.

const delfinAcompana =
    'El delfín nada junto al barco. Con {peces} peces, te empuja más rápido.';
const delfinAlimentar = 'Darle {peces} peces';
const delfinEmpuja = '¡Ñam! El delfín empuja el barco: {pasos} pasos menos.';

// ── Etapa 3: La Isla Naranja ────────────────────────────────────────────

const islaNaranja = TextoEtapa(
  nombre: 'La Isla Naranja',
  lugar: 'Isla Naranja',
  articulo: 'la',
  camino:
      'Desde la orilla, los Cape-Lobos gritan: "¡Vuelvan pronto, y con más '
      'amigos!". Con el mapa, sabemos el camino: la próxima es la Isla '
      'Naranja. Cada paso empuja el barco.',
  tarjeta:
      'Los enanos naranjas viven bajo tierra. Necesitan 3 hongos luminosos '
      'para alumbrar sus túneles.',
  alTerminar:
      'Los túneles brillan otra vez. Los enanos aplauden desde abajo de la '
      'tierra. ¡Gracias, gracias!',
);
const recompensaTuneles = 'Los túneles iluminados';

const dialogoEnanos = [
  Linea(_enanos, '¡Hola, los de allá arriba! Vivimos abajo de la tierra.'),
  Linea(
    _enanos,
    'Se nos apagaron los hongos que alumbran los túneles. ¿Nos traen 3?',
  ),
  Linea(_sofia, '¡Claro! Buscamos hongos luminosos, {nombre}.'),
];

const hongoLuminoso = TextoObjeto(
  nombre: 'Hongo luminoso',
  conArticulo: 'un hongo luminoso',
  mensaje: 'Un hongo que brilla como una linterna.',
);

// ── Etapa 4: La Isla Amarilla ───────────────────────────────────────────

const islaAmarilla = TextoEtapa(
  nombre: 'La Isla Amarilla',
  lugar: 'Isla Amarilla',
  articulo: 'la',
  camino:
      'Navegamos hacia la Isla Amarilla. Desde lejos se escucha: clac, clac. '
      'Cada paso empuja el barco.',
  tarjeta: 'Los esqueletos amarillos perdieron 3 huesitos. ¡Busquémoslos!',
  alTerminar:
      'Los esqueletos bailan con sus huesitos: clac, clac. Nos ofrecen un '
      'refugio para descansar y recuperar energía. Mañana seguimos viaje.',
);
const recompensaDescanso = 'Una noche de descanso';

const dialogoEsqueletos = [
  Linea(_esqueletos, 'Clac, clac. ¡Hola! ¿Nos ayudan?'),
  Linea(_esqueletos, 'Jugando a la pelota perdimos 3 huesitos.'),
  Linea(_sofia, '¡Los buscamos, {nombre}! Y después, a descansar un poquito.'),
];

const huesito = TextoObjeto(
  nombre: 'Huesito perdido',
  conArticulo: 'un huesito perdido',
  mensaje: 'Un huesito amarillo. ¿De qué esqueleto será?',
);

// ── Etapa 5: La Isla Celeste ────────────────────────────────────────────

const islaCeleste = TextoEtapa(
  nombre: 'La Isla Celeste',
  lugar: 'Isla Celeste',
  articulo: 'la',
  camino:
      'Un tramo largo hasta la Isla Celeste. A mitad de camino está la Isla '
      'Verde. Cada paso empuja el barco.',
  tarjeta:
      'Las sirenhadas perdieron su canción. Juntá 5 notas para que vuelva la '
      'Fiesta de las Olas.',
  alTerminar:
      'La canción vuelve a sonar entera. Las sirenhadas bailan sobre las olas '
      'toda la noche, y Sofía baila en la cubierta. Al amanecer nos despiden '
      'con un consejo: "En la Isla Violeta todo es violeta. Hasta los '
      'Cape-Lobos. Tengan cuidado."',
);
const recompensaFiesta = 'La Fiesta de las Olas';

/// Parada en el tramo de la etapa 5.
const paradaIslaVerde = TextoParada(
  lugar: 'Isla Verde',
  texto:
      'La Isla Verde está vacía. Es un desierto, y su muelle está roto. A lo '
      'lejos hay un cartel de piedra con letras que no entendemos. Hace '
      'mucho que nadie vive acá. Seguimos navegando.',
);

const dialogoSirenhadas = [
  Linea(
    _sirenhadas,
    '¡Hola, hola! ¡Un barco! ¡Hace siglos que no viene nadie a la fiesta!',
  ),
  Linea(_sofia, '¿Qué fiesta?'),
  Linea(_sirenhadas, '¡La Fiesta de las Olas! Pero se nos perdió la canción.'),
  Linea(
    _sirenhadas,
    'Una sirenhada traviesa la sopló tan fuerte que se desarmó en notas. ¡Y '
    'el viento se las llevó!',
  ),
  Linea(
    _sirenhadas,
    'Sin canción no se puede bailar. Y sin baile, ¡no hay fiesta!',
  ),
  Linea(_jugador, 'Si juntamos las notas, armamos la canción.'),
  Linea(_sofia, '¡Juntemos 5 notas de canción, {nombre}!'),
];

const notaCancion = TextoObjeto(
  nombre: 'Nota de canción',
  conArticulo: 'una nota de canción',
  mensaje: '¡La, la, laaa! Una nota que da ganas de bailar.',
);

// ── Etapa 6: La Isla Azul ───────────────────────────────────────────────

const islaAzul = TextoEtapa(
  nombre: 'La Isla Azul',
  lugar: 'Isla Azul',
  articulo: 'la',
  camino:
      'Navegamos hacia la Isla Azul, una selva enorme. Cada paso empuja el '
      'barco.',
  tarjeta:
      'La selva de la Isla Azul está llena de animales azules. ¡Encontrá 6!',
  alTerminar:
      'Monos, tucanes, ranas, un jaguar, una mariposa y una tortuga. ¡Todos '
      'azules! Los animales nos cuentan que hace muchos años, en la Isla '
      'Verde, vivía un pueblo muy sabio. Ya nadie sabe nada de ellos. Desde '
      'que no navegan barcos por el Mar Arcoíris, las islas están '
      'desconectadas.',
);
const recompensaSelva = 'Un paseo por la selva azul';

const dialogoSelva = [
  Linea(_sofia, '{nombre}, ¡mirá esta selva! Todo es azul.'),
  Linea(_jugador, 'Hasta los animales son azules.'),
  Linea(_sofia, 'Exploremos despacito, a ver cuántos encontramos.'),
];

const monoAzul = TextoObjeto(
  nombre: 'Mono azul',
  conArticulo: 'un mono azul',
  mensaje: 'Un mono azul cuelga de la cola y saluda.',
);
const tucanAzul = TextoObjeto(
  nombre: 'Tucán azul',
  conArticulo: 'un tucán azul',
  mensaje: '¡Qué pico tan grande y tan azul!',
);
const ranaAzul = TextoObjeto(
  nombre: 'Rana azul',
  conArticulo: 'una rana azul',
  mensaje: 'Croac. Una rana azul salta de hoja en hoja.',
);
const jaguarAzul = TextoObjeto(
  nombre: 'Jaguar azul',
  conArticulo: 'un jaguar azul',
  mensaje: 'Un jaguar azul duerme la siesta. Shhh.',
);
const mariposaAzul = TextoObjeto(
  nombre: 'Mariposa azul',
  conArticulo: 'una mariposa azul',
  mensaje: 'Una mariposa azul se posa en la caperuza.',
);
const tortugaAzul = TextoObjeto(
  nombre: 'Tortuga azul',
  conArticulo: 'una tortuga azul',
  mensaje: 'Una tortuga azul camina despacito, despacito.',
);

// ── Etapa 7: La Isla Violeta ────────────────────────────────────────────

const islaVioleta = TextoEtapa(
  nombre: 'La Isla Violeta',
  lugar: 'Isla Violeta',
  articulo: 'la',
  camino:
      'El mar se pone violeta. Se escuchan canciones raras. Cada paso empuja '
      'el barco.',
  tarjeta:
      'Los secuaces de Mututu quieren romper el barco. Juntá 3 perlas de '
      'calma. 15 conchas violetas se cambian por una perla.',
  alTerminar:
      'Las perlas brillan, y los secuaces se calman. Se acerca una Cape-Loba '
      'de caperuza violeta, la más vieja de todas, y nos pide disculpas. Hace '
      'muchísimos años le juraron amistad eterna a Mututu, y no quieren '
      'traicionarla. Pero algo le dice que tiene que confiar en vos. Nos '
      'regala un bote que tenía escondido: el barco es muy grande para las '
      'olas de la Isla Negra. El bote tiene algo escrito, con letras que no '
      'entendemos: ¡son las mismas del cartel de la Isla Verde!',
);
const recompensaBote = 'El bote escondido';

const dialogoSecuaces = [
  Linea(
    _sofiaPreocupada,
    '{nombre}, ¡mirá la playa! Son Cape-Lobos… pero violetas.',
  ),
  Linea(
    _jugador,
    'Y enanos violetas. Y esqueletos violetas. Clac, clac. Son seres de todas '
    'las Islas Arcoíris, pero de color violeta. Les dicen los secuaces de '
    'Mututu.',
  ),
  Linea(_secuaces, 'Qué barco tan lindo… para romperlo.'),
  Linea(_sofiaPreocupada, '¡No! Vamos a la Isla Negra a calmar a Mututu.'),
  Linea(_secuaces, 'Mututu es nuestra amiga. Por acá no se pasa.'),
  Linea(
    _sofiaPreocupada,
    '{nombre}, si juntamos 3 perlas de calma, quizás nos escuchen.',
  ),
  Linea(_jugador, 'Y 15 conchas violetas valen una perla.'),
];

const conchaVioleta = TextoObjeto(
  nombre: 'Concha violeta',
  conArticulo: 'una concha violeta',
  mensaje: 'Si la acercás al oído, se escucha el mar.',
);
const perlaCalma = TextoObjeto(
  nombre: 'Perla de calma',
  conArticulo: 'una perla de calma',
  mensaje: 'Una perla tibia. Al tocarla, todo se calma.',
);

/// Canje de la etapa 7.
const canjeConchas =
    'Las 15 conchas violetas cantan juntas… y se vuelven {objeto}.';

// ── Etapa 8: La última travesía ─────────────────────────────────────────

const ultimaTravesia = TextoEtapa(
  nombre: 'La última travesía',
  lugar: 'Isla Negra',
  articulo: 'la',
  llegada: 'Hacia la Isla Negra',
  camino:
      'Remamos en el bote de la Cape-Loba, hacia la Isla Negra. A lo lejos se '
      'juntan nubes oscuras. Cada paso es un golpe de remo.',
  tarjeta:
      'La tormenta sacude el bote. Superá 10 olas, una cada 1.500 pasos. Con '
      'esta tormenta, no se puede ir a la tienda.',
  alTerminar:
      '¡La última ola! Ahí está el muelle de la Isla Negra… y el bote hace '
      'glu, glu. ¡Se hunde! Llegamos con lo justo.',
);
const recompensaIslaNegra = 'La Isla Negra a la vista';

const dialogoTormenta2 = [
  Linea(_sofiaPreocupada, '¡{nombre}, agarrate fuerte!'),
  Linea(_jugador, '¡Hay que pasar 10 olas!'),
  Linea(_sofia, 'Un paso, otro paso. ¡No paremos!'),
];

const ola = TextoObjeto(
  nombre: 'Ola superada',
  conArticulo: 'una ola superada',
  mensaje: '¡Uff! Una ola menos. El bote sigue a flote.',
);

// ════ CAPÍTULO 3: La Isla Negra ════
// REVISAR CON REGI (cap. 3): textos provisorios. Hasta la etapa 6 no se
// dice quién es Mututu: "algo enorme", "un monstruo", "una sombra".

const _escarabajo = 'escarabajo';
const _mututu = 'mututu';
const _mututuTormenta = 'mututu_tormenta';

const capitulo3 = TextoCapitulo(
  moneda: caracolas,
  numero: 'Capítulo 3',
  titulo: 'La Isla Negra',
  intro: introduccion3,
  cierre: [
    'Mututu vuela sobre la Isla Negra. La tormenta se fue.',
    'Sofía, en su lomo, mira hacia Gramonia.',
    '¿Qué pasará cuando Mututu vuelva?',
  ],
  terminado: '¡Mututu vuela otra vez!',
  pistas: 'Lo que sabemos de Mututu',
);

const introduccion3 = [
  Linea(_narracion, 'El bote se hundió frente al muelle de la Isla Negra.'),
  Linea(_narracion, 'Glu, glu, glu. Sofía y {nombre} flotan en el agua fría.'),
  Linea(_delfin, '¡Iiiik, iiiik!'),
  Linea(
    _sofia,
    '¡El delfín! Agarrate fuerte, {nombre}. Nos lleva a la orilla.',
  ),
  Linea(
    _sofia,
    '¡La pluma del Rocanón! Uf… Está acá, envuelta en mi caperuza.',
  ),
];

// ── Personajes ──
const escarabajo = 'Escarabajo';
const mututu = 'Mututu';
const sombraTormenta = 'Una sombra de tormenta';

// ── Escarabajos (trueque y su tienda) ──
// No hablan: hacen ruiditos y Sofía interpreta.
const truequeEscarabajo = TextoTrueque(
  nombre: escarabajo,
  aparece: '¡Cric-cric! Un escarabajo dibuja algo en la arena.',
  oferta: 'Dibujó {objeto}. Me parece que lo cambia por {precio}.',
  aceptar: 'Cambiar',
  gracias: '¡Trrr! El escarabajo se lleva su pago y te da {objeto}.',
  seVa: 'El escarabajo borró su dibujo y se fue.',
  tienda: 'Tienda de los escarabajos',
);

/// Lo que pide el escarabajo, para "{precio}": "3 ramitas y una hoja".
String precioTrueque(List<(int, TextoObjeto)> cost) {
  final parts = [
    for (final (n, o) in cost)
      n == 1 ? o.conArticulo : '$n ${o.nombre.toLowerCase()}',
  ];
  if (parts.length < 2) return parts.join();
  return '${parts.take(parts.length - 1).join(', ')} y ${parts.last}';
}

const nuevaPista = 'Nueva pista en tu Bolsa';
const pistaBloqueada = 'Todavía no sabemos…';
const guardadoParaDespues = 'Guardado para después';
const misPasosTiendaParaSofia = 'Tienda "Para Sofía"';
const paraSofiaSinTienda =
    'En esta isla no hay Lobo. Pero las caperuzas se pueden elegir igual.';

// ── Objetos comunes (para los escarabajos) ──
const ramita = TextoObjeto(
  nombre: 'Ramitas',
  conArticulo: 'una ramita',
  mensaje: 'Una ramita seca. A los escarabajos les encantan.',
);
const hoja = TextoObjeto(
  nombre: 'Hojas',
  conArticulo: 'una hoja',
  mensaje: 'Una hoja grande y dura. Los escarabajos la miran con ganas.',
);

// ── Etapa 1: Náufragos en la arena negra ──
const naufragos = TextoEtapa(
  nombre: 'Náufragos en la arena negra',
  lugar: 'Playa Negra',
  articulo: 'la',
  camino: 'El delfín nos empuja hasta la orilla. Un poquito más cerca.',
  tarjeta:
      'Rescatemos 6 restos del bote para armar un campamento. Y juntemos '
      'ramitas y hojas, por las dudas.',
  alTerminar:
      'Con los restos del bote armamos un campamento. Hay fogata y techo '
      'de hojas. Ya tenemos dónde dormir.',
);
const recompensaCampamento = 'Campamento en la playa';
const dialogoNaufragos = [
  Linea(_narracion, 'Arena negra. Cielo de tormenta. Y un silencio enorme.'),
  Linea(_delfin, '¡Iiiik!'),
  Linea(_sofia, 'Gracias, delfín. Sin vos no llegábamos.'),
  Linea(_sofia, 'No se oye nada, {nombre}. Ni un pájaro. Ni una ola.'),
  Linea(_jugador, 'Juntemos lo que flota del bote. Vamos a necesitar techo.'),
];
const restoBote = TextoObjeto(
  nombre: 'Resto del bote',
  conArticulo: 'un resto del bote',
  mensaje: 'Una tabla del bote, toda mojada. ¡Sirve!',
);

// ── Etapa 2: El muelle sin barcos ──
const muelleSinBarcos = TextoEtapa(
  nombre: 'El muelle sin barcos',
  lugar: 'Muelle antiguo',
  articulo: 'el',
  tarjeta: 'Recorramos los 4 rincones del puerto. Uno cada 2.640 pasos.',
  alTerminar:
      'Al final del muelle hay una pluma negra, más grande que Sofía. '
      '¿De qué pájaro puede ser algo así?',
);
const recompensaPlumaNegra = 'La pluma negra';
const dialogoMuelle = [
  Linea(
    _narracion,
    'Detrás de la playa hay un puerto enorme. Muy, muy antiguo.',
  ),
  Linea(_sofia, 'Mirá cuántos amarres, {nombre}. Acá llegaba muchísima gente.'),
  Linea(_sofia, 'Pero hace mucho que no viene nadie. No hay ni un barco.'),
  Linea(_jugador, 'Recorramos el puerto. Por ahí encontramos algo.'),
];
const rinconFaro = TextoObjeto(
  nombre: 'El faro',
  conArticulo: 'el faro',
  mensaje: 'Un faro apagado. Hace siglos que no alumbra a nadie.',
);
const rinconGrua = TextoObjeto(
  nombre: 'La grúa',
  conArticulo: 'la grúa',
  mensaje: 'Una grúa de madera, toda torcida. Cric, crac.',
);
const rinconBodega = TextoObjeto(
  nombre: 'La bodega',
  conArticulo: 'la bodega',
  mensaje: 'Barriles vacíos. Huele a sal y a viejo.',
);
const rinconEscollera = TextoObjeto(
  nombre: 'La escollera',
  conArticulo: 'la escollera',
  mensaje: 'Piedras negras contra el mar. Las olas rompen fuerte. ¡Splash!',
);
const plumaNegraGigante = TextoObjeto(
  nombre: 'Pluma negra gigante',
  conArticulo: 'una pluma negra gigante',
  mensaje: '¡Una pluma negra! Es más grande que Sofía.',
);
const dibujoPluma = TextoObjeto(
  nombre: 'Dibujo de una pluma',
  conArticulo: 'el dibujo de una pluma',
  mensaje:
      '¡Un escarabajo! No habla: hace "cric-cric". Y dibuja en la arena '
      'una pluma enorme.',
);

// ── Etapa 3: El bosque de piedra ──
const bosquePiedra = TextoEtapa(
  nombre: 'El bosque de piedra',
  lugar: 'Bosque de piedra',
  articulo: 'el',
  tarjeta:
      'Sigamos las 8 huellas gigantes (una cada 1.700 pasos) y copiemos 3 '
      'dibujos de escarabajo en el cuaderno.',
  alTerminar:
      'Tres dedos enormes. Sofía las copia todas en el cuaderno. ¿Qué bicho '
      'deja huellas así?',
);
const recompensaCuadernoHuellas = 'Cuaderno de huellas';
const dialogoBosque = [
  Linea(
    _narracion,
    'Árboles de piedra. No se mueven con el viento. No tienen hojas.',
  ),
  Linea(
    _sofia,
    '¡{nombre}, mirá el piso! Una huella de tres dedos. Es más grande que yo.',
  ),
  Linea(_sofia, 'Acá vive algo enorme. Un monstruo, me parece.'),
  Linea(_escarabajo, 'Trrr.'),
  Linea(
    _sofia,
    'El escarabajo no tiene miedo. Si él no tiene miedo, yo tampoco. '
    'Bueno… un poquito.',
  ),
];
const huellaGigante = TextoObjeto(
  nombre: 'Huella gigante',
  conArticulo: 'una huella gigante',
  mensaje: 'Otra huella de tres dedos. Va para el lado del volcán.',
);
const dibujoEscarabajo = TextoObjeto(
  nombre: 'Dibujo de escarabajo',
  conArticulo: 'un dibujo de escarabajo',
  mensaje: 'Un escarabajo dibuja en la arena. Sofía lo copia en el cuaderno.',
);
const dibujoCartelIslaVerde = TextoObjeto(
  nombre: 'Dibujo del cartel',
  conArticulo: 'el dibujo del cartel',
  mensaje:
      '¡Cric-cric! Un escarabajo dibuja un símbolo. ¡Es el mismo del cartel '
      'roto de la Isla Verde!',
);

// ── Etapa 4: Las cuevas de los murales ──
const cuevasMurales = TextoEtapa(
  nombre: 'Las cuevas de los murales',
  lugar: 'Cuevas',
  articulo: 'las',
  camino: 'Al pie del volcán hay cuevas. Algo se ve pintado en la entrada.',
  tarjeta:
      'Encendamos 4 antorchas (un palo y fuego de los escarabajos) para ver '
      'los 5 murales.',
  alTerminar:
      'El último mural está borroneado, como si alguien lo hubiera querido '
      'tapar. Apenas se ve el ave… alejándose.',
);
const recompensaMurales = 'Los murales';
const dialogoCuevas = [
  Linea(_narracion, 'Las cuevas son oscuras y frías. Huele a ceniza.'),
  Linea(_sofia, 'Está muy oscuro, {nombre}. Necesitamos antorchas.'),
  Linea(_escarabajo, 'Cric-cric. Cric.'),
  Linea(
    _sofia,
    'Los escarabajos guardan fuego. Me parece que lo cambian por ramitas y '
    'hojas.',
  ),
];
const paloAntorcha = TextoObjeto(
  nombre: 'Palo para antorcha',
  conArticulo: 'un palo para antorcha',
  mensaje: 'Un palo seco y derecho. Le falta el fuego.',
);
const fuego = TextoObjeto(
  nombre: 'Fuego',
  conArticulo: 'fuego',
  mensaje: 'Una brasa chiquita, guardada en una cáscara. ¡Quema un poquito!',
);
const tiendaFuego =
    'Los escarabajos guardan brasas en cáscaras. Cambian una por ramitas y '
    'hojas.';
const antorcha = TextoObjeto(
  nombre: 'Antorcha',
  conArticulo: 'una antorcha',
  mensaje: '¡Luz! Ahora se ve un poco más.',
);
const recetaAntorcha = 'Palo y fuego: ¡{objeto}! Ya se ve un poco más.';
const mural1 = TextoObjeto(
  nombre: 'Mural del ave',
  conArticulo: 'el mural del ave',
  mensaje: 'Un ave enorme vuela sobre una isla verde. Muy, muy verde.',
);
const mural2 = TextoObjeto(
  nombre: 'Mural de los barcos',
  conArticulo: 'el mural de los barcos',
  mensaje: 'Barcos con bandera pirata. ¡Caperucitas Piratas!',
);
const mural3 = TextoObjeto(
  nombre: 'Mural de las estrellas',
  conArticulo: 'el mural de las estrellas',
  mensaje: 'El ave, rodeada de estrellas.',
);
const mural4 = TextoObjeto(
  nombre: 'Mural de la ola',
  conArticulo: 'el mural de la ola',
  mensaje: 'El ave y los barcos, juntos, frente a una ola gigante.',
);
const mural5 = TextoObjeto(
  nombre: 'Mural borroneado',
  conArticulo: 'el mural borroneado',
  mensaje: 'Alguien lo quiso tapar. Apenas se ve el ave… alejándose.',
);
const muralEspera = 'Está muy oscuro. Necesitamos más luz.';
const dibujoBarco = TextoObjeto(
  nombre: 'Dibujo del barco',
  conArticulo: 'el dibujo de un barco',
  mensaje:
      '¡Cric-cric! Un escarabajo dibuja un barco. Tiene la misma bandera que '
      'el nuestro.',
);

// ── Etapa 5: Subida al volcán ──
const subidaVolcan = TextoEtapa(
  nombre: 'Subida al volcán',
  lugar: 'Volcán',
  articulo: 'el',
  camino: 'El camino sube y sube. El viento sopla cada vez más fuerte.',
  tarjeta:
      'Subamos 12 repisas (una cada 1.000 pasos) y busquemos 4 refugios '
      'para taparnos de la tormenta.',
  alTerminar:
      '¡La cima! Abajo está el cráter. Y adentro… algo se mueve entre las '
      'nubes.',
);
const recompensaCima = 'La cima';
const dialogoVolcan = [
  Linea(_narracion, 'Cuanto más suben, más fuerte es la tormenta.'),
  Linea(_narracion, 'Viento. Ceniza. ¡Brrrum! Un relámpago.'),
  Linea(_sofiaPreocupada, '¡Agarrate de la roca, {nombre}!'),
  Linea(_sofiaPreocupada, 'La tormenta sale de arriba. Del cráter.'),
  Linea(_jugador, 'Subamos de a poquito. Y busquemos dónde taparnos.'),
];
const repisa = TextoObjeto(
  nombre: 'Repisa',
  conArticulo: 'una repisa',
  mensaje: 'Una repisa más. Un escalón de piedra hacia arriba.',
);
const refugio = TextoObjeto(
  nombre: 'Refugio',
  conArticulo: 'un refugio',
  mensaje: 'Un hueco entre las rocas. Acá el viento no llega. ¡Uf!',
);
const tiendaRefugio =
    'Los escarabajos conocen un hueco entre las rocas. Te lo muestran por '
    'ramitas y hojas.';

// ── Etapa 6: El nido (la revelación) ──
const nidoMututu = TextoEtapa(
  nombre: 'El nido',
  lugar: 'Nido',
  articulo: 'el',
  camino: 'Bajamos al cráter. Adentro hay un nido gigante.',
  tarjeta:
      'En el cráter hay plumas viejas tiradas por todos lados. Juntemos 9.',
  alTerminar:
      'Las 9 plumas viejas, todas juntas. Mututu las mira y suspira. Ya no '
      'hay tormenta.',
);
const recompensaMututuCalma = 'Mututu en calma';
const dialogoNidoMututu = [
  Linea(
    _narracion,
    'En el cráter hay un nido gigante. Y encima, una sombra hecha de '
    'tormenta.',
  ),
  Linea(_mututuTormenta, '¡GRRRUUUUM!'),
  Linea(_sofiaPreocupada, '{nombre}… tengo miedo. Pero traje esto.'),
  Linea(_narracion, 'Sofía levanta la pluma del Rocanón.'),
  Linea(_narracion, 'La tormenta se queda quieta. Las nubes se abren.'),
  Linea(
    _narracion,
    'Y ahí está: un ave enorme y vieja, de plumas oscuras y opacas.',
  ),
  Linea(_mututu, '¿Una pluma del Rocanón? Hace mucho que no veía una…'),
  Linea(_sofia, '¿Vos sos… Mututu?'),
  Linea(_mututu, 'Sí. Y fui Rocanón antes que nadie.'),
  Linea(_sofia, '¿La primera Rocanón?'),
  Linea(_mututu, 'La primera. Hace mucho, mucho tiempo.'),
  Linea(_jugador, 'Mirá, Sofía. Hay plumas viejas por todo el cráter.'),
];
const plumaVieja = TextoObjeto(
  nombre: 'Pluma vieja',
  conArticulo: 'una pluma vieja',
  mensaje: 'Una pluma oscura y opaca, más grande que un brazo.',
);
const tiendaPlumaVieja =
    'Los escarabajos encontraron una pluma vieja entre las piedras. Te la '
    'cambian.';

// ── Etapa 7: Volver juntas ──
const volverJuntas = TextoEtapa(
  nombre: 'Volver juntas',
  lugar: 'Nido',
  articulo: 'el',
  tarjeta:
      'Juntemos provisiones para el viaje: 8 semillas de fuego y 5 cocos de '
      'agua.',
  alTerminar:
      'Las provisiones están listas. Ahora falta lo más difícil: que Mututu '
      'vuelva a volar.',
);
const recompensaProvisiones = 'Provisiones para el viaje';
const dialogoVolverJuntas = [
  Linea(_mututu, 'Hace mil años ayudé a salvar Gramonia.'),
  Linea(_mututu, 'Y después… me echaron. Desde entonces no la volví a pisar.'),
  Linea(_sofia, '¿Quién te echó? ¿Por qué?'),
  Linea(_mututu, 'Eso… es otra historia.'),
  Linea(_mututu, 'Extraño todo. El Árbol Mágico. El mar. Las Caperucitas.'),
  Linea(
    _sofia,
    '¡Entonces volvé! Volvé a Gramonia {con nosotros|con nosotras|con este '
    'equipo}.',
  ),
  Linea(_mututu, 'Hace tanto que no vuelo… No me acuerdo cómo.'),
  Linea(_jugador, 'Primero, provisiones. Después, a practicar.'),
];
const semillaFuegoIsla = TextoObjeto(
  nombre: 'Semilla de fuego',
  conArticulo: 'una semilla de fuego',
  mensaje: 'Tibia, brilla como una brasa. Mututu la mira con ganas. ¡Ñam!',
);
const cocoAgua = TextoObjeto(
  nombre: 'Coco de agua',
  conArticulo: 'un coco de agua',
  mensaje: 'Un coco lleno de agua fresca. Glu, glu.',
);
const tiendaSemilla =
    'Los escarabajos guardaban semillas de fuego bajo la arena. Te cambian '
    'una.';

// ── Etapa 8: Aprender a volar ──
const aprenderAVolar = TextoEtapa(
  nombre: 'Aprender a volar',
  lugar: 'Nido',
  articulo: 'el',
  tarjeta:
      'Ayudemos a Mututu a volar: 7 prácticas, 6 alas limpias, sus 9 plumas '
      'en su lugar y 7 ánimos. Los ánimos te los cambian los escarabajos.',
  alTerminar:
      '¡Mututu vuela! Da la vuelta a toda la isla y la tormenta se deshace '
      'en el aire.',
);
const recompensaAlasListas = 'Alas listas';
const dialogoVolar = [
  Linea(_mututu, '¿Y si me caigo? ¿Y si se ríen?'),
  Linea(
    _sofia,
    'Si te caés, te ayudamos a levantarte. Y si nos reímos, es con vos.',
  ),
  Linea(_mututu, 'Bueno… Paso a paso.'),
  Linea(_jugador, 'Primero, a limpiar la ceniza de las alas.'),
];
const practicaMiedoVolar = TextoObjeto(
  nombre: 'Subir a la roca',
  conArticulo: 'la práctica de subir a la roca',
  mensaje:
      'Mututu se sube a una roca y mira para abajo. Tiembla un poco… pero '
      'no se baja.',
);
const practicaMiedoVolarEspera =
    'Mututu mira el cielo y se esconde en el nido. Necesita que la '
    'ayudemos.';
const practicaAbrirAlas = TextoObjeto(
  nombre: 'Abrir las alas',
  conArticulo: 'la práctica de abrir las alas',
  mensaje: 'Mututu abre las alas. ¡Son enormes! Tapan todo el cielo.',
);
const practicaAbrirAlasEspera =
    'Mututu no se anima a abrir las alas. Necesita que la ayudemos.';
const practicaAletear = TextoObjeto(
  nombre: 'Aletear',
  conArticulo: 'la práctica de aletear',
  mensaje: 'Fuuu, fuuu. Mututu aletea y levanta una nube de ceniza. ¡Achís!',
);
const practicaAletearEspera =
    '¿Y si aletea y no pasa nada? Mututu necesita que la ayudemos.';
const practicaPlanear = TextoObjeto(
  nombre: 'Planear',
  conArticulo: 'la práctica de planear',
  mensaje:
      'Desde una roca, Mututu planea un ratito. ¡Plaf! Aterriza en la arena.',
);
const practicaPlanearEspera =
    'A Mututu le pesan las alas: tienen mucha ceniza. Hay que limpiar dos. '
    'Y necesita que la ayudemos.';
const practicaViento = TextoObjeto(
  nombre: 'Volar con viento',
  conArticulo: 'la práctica de volar con viento',
  mensaje: 'El viento sopla fuerte. Mututu se tambalea… ¡y sigue!',
);
const practicaVientoEspera =
    'Con este viento, Mututu tiene miedo de caerse. Le faltan plumas en su '
    'lugar. Necesita que la ayudemos.';
const practicaNoche = TextoObjeto(
  nombre: 'Volar de noche',
  conArticulo: 'la práctica de volar de noche',
  mensaje:
      'Mututu vuela bajo las estrellas. Bueno, bajo las plumas del Rocanón.',
);
const practicaNocheEspera =
    'Mututu no quiere que la vean caerse en la oscuridad. Necesita que la '
    'ayudemos.';
const practicaVueltaIsla = TextoObjeto(
  nombre: 'La vuelta a la isla',
  conArticulo: 'la vuelta a la isla',
  mensaje: '¡Mututu vuela de verdad! Da la vuelta a toda la isla.',
);
const practicaVueltaIslaEspera =
    'Todavía no. Primero, todo lo demás: alas limpias y plumas en su lugar. '
    'Y necesita que la ayudemos.';
const alaLimpia = TextoObjeto(
  nombre: 'Ala limpia',
  conArticulo: 'un ala limpia',
  mensaje: 'Sacamos la ceniza de un pedazo de ala. Brilla un poquito.',
);
const animo = TextoObjeto(
  nombre: 'Ánimo',
  conArticulo: 'un ánimo',
  mensaje: '"¡Vos podés!" Mututu sonríe.',
);
const tiendaAnimo =
    'Un coro de escarabajos: cric-cric-cric. ¡Es para darle ánimo a Mututu!';
const plumaEnSuLugar = TextoObjeto(
  nombre: 'Pluma en su lugar',
  conArticulo: 'una pluma en su lugar',
  mensaje: 'Una pluma vieja vuelve a su lugar. Mututu se ve un poco mejor.',
);
const plumaEnSuLugarEspera = 'Ya no quedan plumas viejas para poner.';

// ── Pistas: Lo que sabemos de Mututu ──
const pistaPlumaDibujoAntes =
    'Un bichito me dibujó una pluma enorme. ¿Me quiere decir algo?';
const pistaPlumaDibujoDespues =
    'Los escarabajos conocían a Mututu. Me estaban avisando.';
const pistaPlumaNegraAntes = 'Una pluma más grande que yo. ¿Un pájaro gigante?';
const pistaPlumaNegraDespues = 'Era de Mututu.';
const pistaHuellasAntes = 'Tres dedos enormes. ¿Un monstruo?';
const pistaHuellasDespues = 'Mututu caminaba por su isla, sola, hace mucho.';
const pistaCartelAntes = 'El mismo símbolo que el cartel de la Isla Verde.';
const pistaCartelDespues =
    'Algo une a Mututu con la Isla Verde. Todavía no sé qué.';
const pistaBarcoAntes = 'Los escarabajos conocen nuestra bandera.';
const pistaBarcoDespues = 'Las Caperucitas Piratas llegaban hasta acá.';
const pistaMuralesAntes = 'Un ave enorme salvando algo. ¿Y el último mural?';
const pistaMuralesDespues = 'Mututu ayudó a salvar Gramonia.';
const pistaQuienEs = 'Mututu es una Rocanón. La primera de todas.';
const pistaPorQueSola = 'La expulsaron. No me quiso decir quién.';

// ── Misiones del día (cap. 3) ──
// Antes de la etapa 6, ninguna nombra a Mututu.

// Etapa 1.
const misionSofiaCampamento = TextoMision(
  'Sofía',
  'Ayudá a Sofía a armar el campamento',
  '¡Listo! Esta noche dormimos calentitos.',
);
const misionDelfinOrilla = TextoMision(
  'El delfín',
  'Ayudá al delfín a llevar los restos del bote hasta la orilla',
  '¡Iiiik! El delfín salta y salpica a todos.',
);
const misionSofiaFogata = TextoMision(
  'Sofía',
  'Ayudá a Sofía a juntar ramitas para la fogata',
  'Crac, crac. La fogata ya calienta.',
);
const misionSofiaPlaya = TextoMision(
  'Sofía',
  'Acompañá a Sofía a recorrer la playa negra',
  'Encontramos un caracol rarísimo. Lo guardamos.',
);
// Etapa 2.
const misionSofiaFaro = TextoMision(
  'Sofía',
  'Acompañá a Sofía a subir al faro',
  'Desde arriba se ve toda la isla. ¡Y el volcán echa humo!',
);
const misionSofiaBodega = TextoMision(
  'Sofía',
  'Ayudá a Sofía a revisar los barriles de la bodega',
  'Todos vacíos. Pero uno tenía una caracola adentro.',
);
const misionDelfinEscollera = TextoMision(
  'El delfín',
  'Visitá al delfín en la escollera',
  '¡Iiiik! El delfín sigue ahí, esperando.',
);
const misionSofiaAmarres = TextoMision(
  'Sofía',
  'Ayudá a Sofía a contar los amarres del muelle',
  '¡Ciento veintitrés! Acá llegaban muchísimos barcos.',
);
// Etapa 3.
const misionEscarabajosRamitas = TextoMision(
  'Los escarabajos',
  'Ayudá a los escarabajos a juntar ramitas',
  '¡Cric-cric! Los escarabajos dibujan una flor en la arena.',
);
const misionEscarabajosHojas = TextoMision(
  'Los escarabajos',
  'Ayudá a los escarabajos a juntar hojas',
  '¡Trrr! Los escarabajos dibujan un sol en la arena.',
);
const misionSofiaCuaderno = TextoMision(
  'Sofía',
  'Ayudá a Sofía a copiar los dibujos en el cuaderno',
  'El cuaderno se llena de dibujos. ¿Qué querrán decir?',
);
const misionSofiaHuellas = TextoMision(
  'Sofía',
  'Acompañá a Sofía a seguir las huellas gigantes',
  'Las huellas van al volcán. Mañana seguimos.',
);
// Etapa 4.
const misionSofiaAntorchas = TextoMision(
  'Sofía',
  'Ayudá a Sofía a encender antorchas',
  '¡Luz! La cueva ya no da tanto miedo.',
);
const misionEscarabajosFuego = TextoMision(
  'Los escarabajos',
  'Ayudá a los escarabajos a cuidar sus brasas',
  'Cric-cric. Las brasas siguen calentitas.',
);
const misionSofiaMurales = TextoMision(
  'Sofía',
  'Acompañá a Sofía a mirar los murales de cerca',
  'Cuántos colores. Alguien los pintó hace muchísimo.',
);
const misionEscarabajosCueva = TextoMision(
  'Los escarabajos',
  'Seguí a los escarabajos por los túneles de la cueva',
  '¡Trrr! Los escarabajos conocen todos los atajos.',
);
// Etapa 5.
const misionSofiaSubida = TextoMision(
  'Sofía',
  'Acompañá a Sofía a subir el volcán',
  'Un escalón más. ¡Qué alto estamos!',
);
const misionSofiaRefugio = TextoMision(
  'Sofía',
  'Ayudá a Sofía a buscar un refugio',
  'Ahí está: un hueco entre las rocas. ¡Uf!',
);
const misionEscarabajosCamino = TextoMision(
  'Los escarabajos',
  'Seguí a los escarabajos por el camino de piedras',
  'Cric-cric. Por acá se sube más fácil.',
);
const misionSofiaViento = TextoMision(
  'Sofía',
  'Ayudá a Sofía a no volarse con el viento',
  '¡Fiuuu! Casi. Pero no nos volamos.',
);
// Etapa 6.
const misionMututuPlumasViejas = TextoMision(
  'Mututu',
  'Ayudá a Mututu a juntar sus plumas viejas',
  'Mututu las acomoda en el nido, una al lado de la otra.',
);
const misionMututuNido = TextoMision(
  'Mututu',
  'Ayudá a Mututu a ordenar el nido',
  '"Hace mil años que no estaba tan lindo", dice Mututu.',
);
const misionSofiaCrater = TextoMision(
  'Sofía',
  'Acompañá a Sofía a recorrer el cráter',
  'El cráter ya no echa humo. Está tibio y tranquilo.',
);
const misionEscarabajosNido = TextoMision(
  'Los escarabajos',
  'Ayudá a los escarabajos a llevar hojas al nido',
  '¡Cric-cric! Ahora el nido está más blandito.',
);
// Etapa 7.
const misionMututuSemillas = TextoMision(
  'Mututu',
  'Ayudá a Mututu a juntar semillas de fuego',
  '¡Ñam! Mututu se come una. "Me olvidaba de lo ricas que son."',
);
const misionSofiaCocos = TextoMision(
  'Sofía',
  'Ayudá a Sofía a juntar cocos de agua',
  'Glu, glu. ¡Qué fresquita!',
);
const misionMututuGramonia = TextoMision(
  'Mututu',
  'Acompañá a Mututu a escuchar cosas de Gramonia',
  'Mututu escucha todo con los ojos cerrados. Sonríe.',
);
const misionEscarabajosProvisiones = TextoMision(
  'Los escarabajos',
  'Ayudá a los escarabajos a guardar las provisiones',
  'Trrr. Todo guardado bajo la arena, para que no se enfríe.',
);
// Etapa 8.
const misionAcompanarPracticar = TextoMision(
  'Mututu',
  'Acompañá a Mututu a practicar',
  'Mututu da un saltito de alegría.',
);
const misionMututuAlas = TextoMision(
  'Mututu',
  'Ayudá a Mututu a limpiar la ceniza de las alas',
  'Mututu sacude las alas. ¡Brillan un poquito!',
);
const misionMututuPlumas = TextoMision(
  'Mututu',
  'Ayudá a Mututu a poner sus plumas en su lugar',
  '"Hace mucho que no me sentía así", dice Mututu.',
);
const misionSofiaAnimo = TextoMision(
  'Sofía',
  'Acompañá a Sofía a darle ánimo a Mututu',
  '"¡Vos podés!" Mututu se ríe bajito.',
);
// Especiales.
const misionEspecialIslaNegra = TextoMision(
  'Sofía',
  'Acompañá a Sofía a recorrer toda la isla',
  '¡Qué paseo! La isla tiene más secretos de lo que parece.',
);
const misionEspecialEscarabajos = TextoMision(
  'Los escarabajos',
  'Ayudá a los escarabajos a juntar un montón de hojas',
  '¡Cric-cric-cric! Los escarabajos bailan en ronda.',
);

// ════ TIENDA ESTÉTICA ("Para Sofía") ════
// REVISAR CON REGI (1.3.0): nombres provisorios.

const tiendaParaLaEtapa = 'Para la etapa';
const tiendaParaSofia = 'Para Sofía';
const tiendaCaperuzas = 'Caperuzas';
const tiendaCanciones = 'Canciones';
const tiendaEsteticas = 'Estéticas';
const tiendaEsteticaAviso =
    'Esto no ayuda a avanzar: solo cambia cómo se ve o se oye. Se compra una '
    'vez y queda para siempre.';
const tiendaCaperuzasPronto =
    'Hay más colores de caperuza: aparecen al llegar a cada Isla Arcoíris.';
const tiendaUsar = 'Usar';
const tiendaEnUso = 'En uso';

const caperuzaLila = 'Caperuza lila';
const caperuzaRoja = 'Caperuza roja';
const caperuzaNaranja = 'Caperuza naranja';
const caperuzaAmarilla = 'Caperuza amarilla';
const caperuzaVerde = 'Caperuza verde';
const caperuzaCeleste = 'Caperuza celeste';
const caperuzaAzul = 'Caperuza azul';

/// La música de siempre de las etapas tranquilas.
const cancionAventura = 'Aventura (la de siempre)';

// Canciones de la tienda (REVISAR CON REGI, 1.3.1).
const cancionCampoDeFlores = 'Campo de flores';
const cancionMarEnCalma = 'Mar en calma';
const cancionNanaDeLasEstrellas = 'Nana de las estrellas';
const cancionPasoValiente = 'Paso valiente';
const cancionAtardecerEnElMuelle = 'Atardecer en el muelle';

const esteticaClasica = 'Clásica';
const esteticaNavidad = 'Navidad';
const esteticaHalloween = 'Halloween';

/// En "Mis pasos".
const misPasosParaSofia = 'Para Sofía';
const misPasosCaperuza = 'Caperuza';
const misPasosCancion = 'Música de las etapas';
const misPasosEstetica = 'Estética';

// ══ Misiones del día ═════════════════════════════════════════════════════
// REVISAR CON REGI (1.3.1, en docs/pendientes.md). Detalle en docs/codigo.md.

// ── Capítulo 1 ──

// Jardín de la abuelita (Campo de Caperucitas).
const misionAbuelitaLana = TextoMision(
  'La abuelita',
  'Ayudá a la abuelita a juntar lana para tejer',
  '¡Gracias! Con esta lana la abuelita teje y teje y teje.',
);
const misionHormigasPetalos = TextoMision(
  'Las hormiguitas',
  'Ayudá a las hormiguitas a llevar pétalos al hormiguero',
  'Las hormiguitas bailan de contentas: tres vueltas y un saltito.',
);
const misionTimoteoRamo = TextoMision(
  'Timoteo',
  'Ayudá a Timoteo a armar un ramo para su Caperucita Verde Oliva',
  '¡Gracias! Timoteo está feliz con su ramo. ¡Qué lobito tan dulce!',
);
const misionCleoOvejas = TextoMision(
  'Cleo',
  'Ayudá a Cleo a encontrar las ovejas que se escaparon al campo',
  '¡Ya están todas! Una, dos, tres… Cleo bosteza feliz.',
);
const misionAbuelitaRegar = TextoMision(
  'La abuelita',
  'Ayudá a la abuelita a regar las flores amarillas',
  '¡Glu glu! Las flores amarillas quedaron felices.',
);

// Casa de la abuelita (Campo de Caperucitas).
const misionAbuelitaMoras = TextoMision(
  'La abuelita',
  'Ayudá a la abuelita a buscar moras para teñir caperuzas',
  '¡Gracias! Con estas moras sale un lila precioso.',
);
const misionAbuelitaOvillo = TextoMision(
  'La abuelita',
  'Ayudá a la abuelita a buscar el ovillo que rodó por el campo',
  '¡Ahí estaba! Rodó y rodó hasta abajo de una flor.',
);
const misionTimoteoCaminar = TextoMision(
  'Timoteo',
  'Ayudá a Timoteo a practicar cómo camina una Caperucita',
  '¡Gracias! Timoteo ya camina casi, casi como una Caperucita.',
);
const misionHadaRocio = TextoMision(
  'El Hada Madrina',
  'Ayudá al Hada Madrina a juntar gotitas de rocío',
  '¡Gracias! El rocío brilla como estrellitas.',
);
const misionHormigasMigas = TextoMision(
  'Las hormiguitas',
  'Ayudá a las hormiguitas a juntar migas de la merienda',
  'Las hormiguitas bailan: ¡gracias, gracias, gracias!',
);

// Nido del Rocanón (Árbol Mágico).
const misionRocanonSemillas = TextoMision(
  'El Rocanón',
  'Ayudá al Rocanón a juntar semillas de fuego para la merienda',
  '¡Ñam! El Rocanón se las come de un solo bocado.',
);
const misionRocanonRamitas = TextoMision(
  'El Rocanón',
  'Ayudá al Rocanón a juntar ramitas para arreglar su nido',
  '¡Gracias! El nido quedó como nuevo, allá arriba en la copa.',
);
const misionHadaRaices = TextoMision(
  'El Hada Madrina',
  'Ayudá al Hada Madrina a cuidar las raíces del Árbol Mágico',
  '¡Gracias! Si el Árbol está bien, Gramonia está bien.',
);
const misionHormigasHojas = TextoMision(
  'Las hormiguitas',
  'Ayudá a las hormiguitas a subir hojas por el tronco del Árbol',
  'Las hormiguitas bailan en fila: ¡llegaron todas!',
);
const misionCleoSiesta = TextoMision(
  'Cleo',
  'Ayudá a Cleo a buscar un lugar tranquilo para la siesta',
  '¡Gracias! A la sombra del Árbol Mágico se duerme tan bien… zzz.',
);

// Laberinto de las hormigas (Bosque Mágico).
const misionHormigasCamino = TextoMision(
  'Las hormiguitas',
  'Ayudá a las hormiguitas a revisar los caminos del laberinto',
  'Las hormiguitas dan tres vueltas y un saltito: ¡por acá!',
);
const misionOsoNectar = TextoMision(
  'El Oso',
  'Ayudá al Oso a juntar néctar',
  '¡Gracias! Con este néctar el Oso pasa el invierno.',
);
const misionAlceCamino = TextoMision(
  'El Alce',
  'Ayudá al Alce a encontrar el camino de vuelta al Reino Animal',
  '¡Gracias! El Alce ya ve las luces del Reino Animal.',
);
const misionJirafaBufanda = TextoMision(
  'La Jirafa',
  'Ayudá a la Jirafa a buscar su bufanda larga, larga, larga',
  '¡Gracias! La bufanda le da tres vueltas al cuello.',
);
const misionHormigasInvierno = TextoMision(
  'Las hormiguitas',
  'Ayudá a las hormiguitas a guardar semillas para el invierno',
  'Las hormiguitas bailan: ¡el hormiguero está lleno!',
);

// Puerto (Muelle).
const misionMarineroRedes = TextoMision(
  'El viejo marinero',
  'Ayudá al viejo marinero a juntar sus redes',
  '¡Gracias! Huele a sal y a botas mojadas, pero está contento.',
);
const misionMarineroCaracoles = TextoMision(
  'El viejo marinero',
  'Ayudá al viejo marinero a buscar caracoles en la orilla',
  '¡Gracias! El viejo marinero se pone un caracol en la oreja: ¡el mar!',
);
const misionKiribikiEnsalada = TextoMision(
  'Kiribiki',
  'Ayudá a Kiribiki a juntar verduras para la ensalada de León',
  '¡Gracias! Kiribiki cocina una ensalada riquísima.',
);
const misionLoboMochila = TextoMision(
  'El Lobo',
  'Ayudá al Lobo a llenar su mochila',
  '—Bien. Gracias. —dice el Lobo. Y nada más.',
);

// Montaña Dragón.
const misionRobertitaPiedra = TextoMision(
  'La dragona Robertita',
  'Ayudá a la dragona Robertita a buscar una piedra dorada',
  '¡Gracias! Robertita está tan contenta que le sale humito.',
);
const misionDragonesGemas = TextoMision(
  'Los dragones',
  'Ayudá a los dragones a juntar gemas brillantes',
  'Los dragones miran las gemas y dicen: ¡Oooooh!',
);
const misionRobertitaVolar = TextoMision(
  'La dragona Robertita',
  'Ayudá a la dragona Robertita a practicar vuelos cortitos',
  '¡Gracias! Robertita ya vuela de una roca a la otra.',
);
const misionDragonesLustrar = TextoMision(
  'Los dragones',
  'Ayudá a los dragones a lustrar su colección de gemas',
  '¡Brillan tanto que hay que cerrar los ojos!',
);

// Casa de papá (Ciudad).
const misionPapaFrutillas = TextoMision(
  'Papá',
  'Ayudá a papá a buscar frutillas para la mermelada',
  '¡Gracias! Papá prepara mermelada de frutillas, su favorita.',
);
const misionPapaChocolatada = TextoMision(
  'Papá',
  'Ayudá a papá a hacer las compras para la chocolatada',
  '¡Gracias! Hay chocolatada calentita para todos.',
);
const misionCleoCiudad = TextoMision(
  'Cleo',
  'Ayudá a Cleo a contar ovejas para que la Ciudad duerma tranquila',
  '¡Gracias! Una oveja, dos ovejas… zzz.',
);
const misionKiribikiQueso = TextoMision(
  'Kiribiki',
  'Ayudá a Kiribiki a llevarle un queso a León',
  '¡Gracias! Esta vez el queso llegó entero. ¡Ni un mordisco!',
);
const misionOsoCorreo = TextoMision(
  'El Oso',
  'Ayudá al Oso a llevar cartas al correo del Reino Animal',
  '¡Gracias! León ya está repartiendo las cartas.',
);

// El barco (Muelle).
const misionMarineroSogas = TextoMision(
  'El viejo marinero',
  'Ayudá al viejo marinero a juntar sogas para el barco',
  '¡Gracias! Con estas sogas, el barco aguanta cualquier viento.',
);
const misionPapaViaje = TextoMision(
  'Papá',
  'Ayudá a papá a juntar comida para el viaje',
  '¡Gracias! Papá guardó todo en la mochila. ¡Y un frasco de mermelada!',
);
const misionLoboCajas = TextoMision(
  'El Lobo',
  'Ayudá al Lobo a subir cajas al barco',
  '—Bien hecho. —dice el Lobo. Para un Lobo, es muchísimo.',
);
const misionHadaBrujula = TextoMision(
  'El Hada Madrina',
  'Ayudá al Hada Madrina a buscar una brújula para el viaje',
  '¡Gracias! La aguja apunta lejos, más allá de las Islas Arcoíris.',
);

// Especiales del capítulo 1.
const misionEspecialRocanon = TextoMision(
  'El Rocanón',
  'Ayudá al Rocanón a llevar semillas de fuego hasta la copa del Árbol Mágico',
  '¡Gracias! Desde la copa, el Rocanón te saluda con un grito enorme.',
);
const misionEspecialDragones = TextoMision(
  'Los dragones',
  'Ayudá a los dragones a buscar las gemas más brillantes de Gramonia',
  'Los dragones echan humito de la emoción. ¡Qué tesoro!',
);
const misionEspecialHada = TextoMision(
  'El Hada Madrina',
  'Ayudá al Hada Madrina a recorrer los caminos que llevan al Árbol Mágico',
  '¡Gracias! Todos los caminos quedaron listos para quien los necesite.',
);

// ── Capítulo 2 ──

// Hacia la Isla Roja (navegando).
const misionDelfinPeces = TextoMision(
  'El delfín',
  'Ayudá al delfín a juntar peces para la cena',
  '¡Ñam! El delfín salta de contento.',
);
const misionSofiaEmpujar = TextoMision(
  'Sofía',
  'Ayudá a Sofía a llevar el barco hasta la Isla Roja',
  '¡Gracias! Ya se ve la arena roja a lo lejos.',
);
const misionCapelobosMuelle = TextoMision(
  'Los Cape-Lobos',
  'Ayudá a los Cape-Lobos a preparar su muelle para el barco',
  '¡Gracias! Hace muchísimo que no llega un barco.',
);
const misionLoboCaballitoConchas = TextoMision(
  'El Lobo-Caballito de Mar',
  'Ayudá al Lobo-Caballito de Mar a juntar conchas para su tienda',
  '—Bien. Gracias. —dice el Lobo-Caballito. Y vuelve al agua.',
);

// El mapa de las Islas Arcoíris (Isla Roja).
const misionCapelobosCocos = TextoMision(
  'Los Cape-Lobos',
  'Ayudá a los Cape-Lobos a juntar cocos de las palmeras',
  '¡Gracias! Hay cocos para todos. ¡Toc, toc, toc!',
);
const misionCapelobosMirador = TextoMision(
  'Los Cape-Lobos',
  'Ayudá a los Cape-Lobos a mirar el mar desde el mirador',
  '¡Gracias! Ni una Caperucita Pirata a la vista.',
);
const misionCapelobosEcos = TextoMision(
  'Los Cape-Lobos',
  'Ayudá a los Cape-Lobos a contar los ecos de la cueva',
  '¡Gracias! Gracias… gracias… gracias…',
);
const misionDelfinPlaya = TextoMision(
  'El delfín',
  'Ayudá al delfín a buscar peces cerca de la playa roja',
  '¡Ñam! El delfín da una voltereta en el aire.',
);

// Isla Naranja.
const misionEnanosTunel = TextoMision(
  'Los enanos naranjas',
  'Ayudá a los enanos naranjas a cavar un túnel nuevo',
  '¡Gracias! El túnel nuevo ya llega hasta la playa.',
);
const misionEnanosHongos = TextoMision(
  'Los enanos naranjas',
  'Ayudá a los enanos naranjas a regar los hongos luminosos',
  '¡Gracias! Los túneles brillan más que nunca.',
);
const misionEnanosZanahorias = TextoMision(
  'Los enanos naranjas',
  'Ayudá a los enanos naranjas a buscar zanahorias bajo tierra',
  '¡Ñam! Zanahorias naranjas para los enanos naranjas.',
);
const misionDelfinVuelta = TextoMision(
  'El delfín',
  'Ayudá al delfín a dar la vuelta a la Isla Naranja',
  '¡Gracias! El delfín ya conoce todas sus playas.',
);

// Isla Amarilla.
const misionEsqueletosPelota = TextoMision(
  'Los esqueletos amarillos',
  'Ayudá a los esqueletos amarillos a buscar su pelota',
  '¡Clac, clac! Ya pueden seguir jugando.',
);
const misionEsqueletosCamas = TextoMision(
  'Los esqueletos amarillos',
  'Ayudá a los esqueletos amarillos a preparar camas para los viajeros',
  '¡Gracias! Esta noche todos duermen bien.',
);
const misionEsqueletosFogata = TextoMision(
  'Los esqueletos amarillos',
  'Ayudá a los esqueletos amarillos a juntar ramitas para la fogata',
  '¡Clac, clac, clac! Así bailan los esqueletos alrededor del fuego.',
);
const misionEnanosVecinos = TextoMision(
  'Los enanos naranjas',
  'Ayudá a los enanos naranjas a llevarles hongos luminosos a sus vecinos',
  '¡Gracias! Ahora la Isla Amarilla también brilla de noche.',
);

// Isla Celeste.
const misionSirenhadasBaile = TextoMision(
  'Las sirenhadas',
  'Ayudá a las sirenhadas a ensayar un baile nuevo',
  '¡Gracias! Bailan sobre las olas, para acá, para allá y media vuelta.',
);
const misionSirenhadasCancion = TextoMision(
  'Las sirenhadas',
  'Ayudá a las sirenhadas a juntar notas para una canción',
  '¡La la la! Las sirenhadas cantan felices.',
);
const misionSirenhadaTraviesa = TextoMision(
  'La sirenhada traviesa',
  'Ayudá a la sirenhada traviesa a pedir perdón por soplar la canción',
  '¡Gracias! Las demás la abrazan y la invitan a bailar.',
);
const misionDelfinMancha = TextoMision(
  'El delfín',
  'Ayudá al delfín a jugar a la mancha con las sirenhadas',
  '¡Gracias! Nadie sabe quién ganó, pero todos se rieron.',
);
const misionDelfinFiesta = TextoMision(
  'El delfín',
  'Ayudá al delfín a llevar a las sirenhadas a la fiesta',
  '¡Iiiik! El delfín baila con la cola.',
);

// Isla Azul.
const misionMonosBananas = TextoMision(
  'Los monos azules',
  'Ayudá a los monos azules a juntar bananas',
  '¡Gracias! Los monos azules aplauden colgados de la cola.',
);
const misionRanasCharco = TextoMision(
  'Las ranas azules',
  'Ayudá a las ranas azules a encontrar su charco',
  '¡Croac, croac! ¡Gracias!',
);
const misionTortugaPlaya = TextoMision(
  'La tortuga azul',
  'Ayudá a la tortuga azul a llegar a la playa',
  '¡Gracias! Lento, lento, pero llegó.',
);
const misionTucanesFrutas = TextoMision(
  'Los tucanes azules',
  'Ayudá a los tucanes azules a buscar frutas',
  '¡Gracias! Los tucanes comparten las frutas con todos.',
);
const misionMariposasFlores = TextoMision(
  'Las mariposas azules',
  'Ayudá a las mariposas azules a encontrar flores',
  '¡Gracias! Las mariposas azules vuelan de flor en flor.',
);

// Isla Violeta.
const misionCapelobosVioletasConchas = TextoMision(
  'Los Cape-Lobos violetas',
  'Ayudá a los Cape-Lobos violetas a juntar conchas violetas',
  '¡Gracias! Con las conchas arman un collar enorme.',
);
const misionEsqueletosVioletasCancion = TextoMision(
  'Los esqueletos violetas',
  'Ayudá a los esqueletos violetas a ensayar una canción tranquila',
  'Clac… clac… Hasta las olas se calmaron.',
);
const misionEnanosVioletasHongos = TextoMision(
  'Los enanos violetas',
  'Ayudá a los enanos violetas a buscar hongos que brillen en violeta',
  '¡Gracias! Los túneles parecen una noche con luna.',
);
const misionCapelobaVioletaRemo = TextoMision(
  'La Cape-Loba violeta',
  'Ayudá a la Cape-Loba violeta a buscar su remo de caracol',
  '¡Gracias! Era el remo del bote escondido.',
);

// La última travesía (hacia la Isla Negra).
const misionSofiaRemar = TextoMision(
  'Sofía',
  'Ayudá a Sofía a remar el bote hacia la Isla Negra',
  '¡Gracias! La Isla Negra está cada vez más cerca.',
);
const misionDelfinOlas = TextoMision(
  'El delfín',
  'Ayudá al delfín a abrir camino entre las olas',
  '¡Gracias! El delfín salta y muestra el camino.',
);
const misionLoboCaballitoVigilar = TextoMision(
  'El Lobo-Caballito de Mar',
  'Ayudá al Lobo-Caballito de Mar a vigilar las olas grandes',
  '—Buen trabajo. Seguimos. —dice el Lobo-Caballito.',
);
const misionSofiaPluma = TextoMision(
  'Sofía',
  'Ayudá a Sofía a cuidar la pluma del Rocanón del viento',
  '¡Gracias! La pluma sigue brillando, sana y salva.',
);

// Especiales del capítulo 2.
const misionEspecialIslas = TextoMision(
  'Las Islas Arcoíris',
  'Ayudá a llevar noticias de isla en isla',
  '¡Gracias! Las Islas Arcoíris vuelven a estar conectadas.',
);
const misionEspecialDelfin = TextoMision(
  'El delfín',
  'Ayudá al delfín a cruzar el Mar Arcoíris de punta a punta',
  '¡Gracias! El delfín salta tan alto que toca una nube.',
);
const misionEspecialCapelobos = TextoMision(
  'Los Cape-Lobos',
  'Ayudá a los Cape-Lobos a invitar a todas las islas a una fiesta',
  '¡Gracias! Los Cape-Lobos gritan: ¡Vuelvan pronto, y con más amigos!',
);

// ── Generales (con el capítulo 2 terminado) ──

const misionGeneralAbuelita = TextoMision(
  'La abuelita',
  'Ayudá a la abuelita a tejer caperuzas de todos los colores',
  '¡Gracias! Hay una caperuza para cada Isla Arcoíris.',
);
const misionGeneralPapa = TextoMision(
  'Papá',
  'Ayudá a papá a preparar mermelada para cuando vuelvan',
  '¡Gracias! Papá guarda el frasco más grande para vos.',
);
const misionGeneralRocanon = TextoMision(
  'El Rocanón',
  'Ayudá al Rocanón a buscar semillas de fuego',
  '¡Ñam! El Rocanón te guarda una pluma brillante.',
);
const misionGeneralHormigas = TextoMision(
  'Las hormiguitas',
  'Ayudá a las hormiguitas a abrir un camino nuevo en el Bosque',
  'Las hormiguitas bailan: tres vueltas y un saltito.',
);
const misionGeneralDragones = TextoMision(
  'Los dragones',
  'Ayudá a los dragones a juntar gemas',
  'Los dragones echan humito de alegría.',
);
const misionGeneralEspecialArbol = TextoMision(
  'El Árbol Mágico',
  'Ayudá a cuidar el Árbol Mágico, de las raíces a la copa',
  '¡Gracias! Si el Árbol está bien, Gramonia está bien.',
);
const misionGeneralEspecialIslas = TextoMision(
  'Los amigos de las Islas Arcoíris',
  'Ayudá a visitar a los amigos de las Islas Arcoíris',
  '¡Gracias! Todas las islas te mandan saludos.',
);
