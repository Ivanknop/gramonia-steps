/// TODOS los textos visibles del juego. Lo que tiene género lleva tres
/// variantes: `{chico|chica|neutro}`. Estilo y reglas en docs/codigo.md.
library;

import '../logic/chapter.dart';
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

  /// Abajo de la portada: "v1.2.1".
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
  static String walkingTo(String place, [String article = '']) =>
      'Caminando hasta ${_withArticle(article, place)}';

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
  static String stepsToNext(int steps) =>
      steps == 1 ? 'Falta 1 paso' : 'Faltan ${formatNumber(steps)} pasos';
  static const appearsRandomly = 'Aparece al azar';
  static const afterArriving = 'Aparece al llegar';
  static String exchangeProgress(
    String inputs,
    int have,
    int need,
    String output,
  ) => '$inputs: $have / $need → $output';
  static const or = ' o ';
  static const journeyTitle = 'El viaje';

  // Objetos conseguidos.
  static String found(String foundName) => '¡Encontraste $foundName!';
  static String bought(String foundName) => '¡Compraste $foundName!';
  static String foundMany(String name, int count) =>
      '¡Encontraste $name ×$count!';
  static const tapToContinue = 'Tocá para seguir';
  static const closeNotice = 'Cerrar el aviso';

  // Etapa del barco: comprar bienes con monedas.
  static String buyGood(int price) => 'Comprar bien (${coins(price)})';
  static String coinsMissing(int n) =>
      n == 1 ? 'Te falta 1 moneda.' : 'Te faltan ${formatNumber(n)} monedas.';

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
  static String neededFor(int count, String stage) => count == 1
      ? 'Lo pide la etapa «$stage».'
      : 'Hay que juntar $count para la etapa «$stage».';
  static String tradedFor(int count, String output, String? together) =>
      together == null
      ? 'Juntá $count y se cambian por $output.'
      : 'Junto con $together, juntá $count y se cambian por $output.';
  static String whatIsMissing(String stage) => 'lo que falte para «$stage»';
  static String foundIn(int number, String stage) =>
      'Se consigue en la etapa $number: $stage.';
  static String rewardOf(int number, String stage) =>
      'Recompensa de la etapa $number: $stage.';
  static const close = 'Cerrar';
  static const bagCoins = 'Monedas';

  // Monedas.
  /// "1 moneda", "1.234 monedas".
  static String coins(int n) =>
      n == 1 ? '1 moneda' : '${formatNumber(n)} monedas';
  static String coinBalance(int n) => 'Tenés ${coins(n)}';
  static const coinsTooltip = 'Monedas (abre la Tienda del Lobo)';
  static String dailyBonus(int n) => '¡Bono del día: ${coins(n)}!';
  static String welcomeBonus(int n) =>
      '¡Gracias por jugar desde el principio! Recibiste ${coins(n)} para '
      'la Tienda del Lobo';
  static const coinNoticeButton = '¡Genial!';
  static const coinsHowTo =
      'Las monedas aparecen caminando, cuando no sale ningún objeto.';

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
    'Pero una noche, Mututu se despertó. ¡Y se despertó furioso!',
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
    'Solo una pluma del Rocanón puede calmarlo. Hay que llevarla hasta la '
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
    'Con nuestras monedas, el vendedor del puerto nos vende lo que falte.',
  ),
  Linea(_jugador, '¡Manos a la obra!'),
];

// ── Tienda del Lobo ──
// Habla poco y les habla a Sofía y a quien juega ("ustedes").

/// Al entrar a la tienda, cuando hay algo para vender.
const loboVende = 'Puedo ayudarte con unas pocas monedas a cambio.';

/// Al tocar al Lobo (uno por vez, en orden).
const loboDichos = [
  '¿Por qué todos los caminos llevan al Árbol Mágico? Porque el Árbol está '
      'en el centro.',
  'Cada lugar de Gramonia tiene su Lobo. Yo cuido esta tienda.',
  'Los anteojos son para leer mapas. Y precios.',
  'Las monedas aparecen caminando. Como casi todo.',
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

/// No alcanzan las monedas. {faltan} es cuántas faltan.
const loboSinMonedas =
    'Faltan {faltan} monedas. Caminen un poco y vuelvan. Acá estoy.';

/// En el tramo de caminata: no hay nada para la etapa todavía.
const loboViajando =
    'Primero lleguen. Después hablamos de lo que hace falta allá.';

/// Antes de entrar a la etapa (pantalla de llegada o diálogo).
const loboSinEntrar = 'Entren primero. Las cosas de la etapa esperan adentro.';

/// Después de que zarpa el barco.
const loboFinal = 'El barco ya zarpó. Buen viaje. Cuando vuelvan, acá estoy.';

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

const capitulo1 = TextoCapitulo(
  numero: 'Capítulo 1',
  titulo: 'La pluma del Rocanón',
  intro: introduccion,
  cierre: cierre,
  terminado: '¡El barco zarpó!',
  tienda: 'Tienda del Lobo',
  tiendaCerrada: loboFinal,
);

// ── Personajes ──────────────────────────────────────────────────────────

const sofia = 'Sofía';
const hadaMadrina = 'Hada Madrina';
const rocanon = 'Rocanón';
const hormigas = 'Hormigas guardianas';
const dragones = 'Dragones';
const papa = 'Papá';
const lobo = 'Lobo';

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
      'Con monedas, el vendedor del puerto te da lo que falte.',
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
    'El vendedor del puerto cuenta tus monedas y te da: {objeto}.';

// ════ CAPÍTULO 2: Hacia la Isla Negra ════
// REVISAR CON REGI (cap. 2): todos los textos de esta sección son
// provisorios. Los números están en chapter2.dart: si cambian, revisar que
// el texto diga lo mismo.

const _delfin = 'delfin';

const capitulo2 = TextoCapitulo(
  numero: 'Capítulo 2',
  titulo: 'Hacia la Isla Negra',
  intro: introduccion2,
  cierre: [
    'La tormenta pasó. El bote se hundió frente al muelle de la Isla Negra.',
    '¿Y ahora? ¿Qué nos espera en la isla de Mututu?',
  ],
  terminado: '¡Llegamos a la Isla Negra!',
  tienda: 'Tienda del Lobo-Caballito',
  tiendaCerrada: 'Ya llegaron. Yo me quedo en el mar. Suerte.',
);

// ── Personajes ──────────────────────────────────────────────────────────

const delfin = 'Delfín';
const loboCaballito = 'Lobo-Caballito de Mar';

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
    'La Isla Negra está más allá. La pluma del Rocanón va bien guardada.',
  ),
  Linea(_sofia, 'Cada paso que des, el barco avanza. ¡Vamos!'),
];

// ── Etapa 1: Hacia la Isla Roja ─────────────────────────────────────────

const haciaIslaRoja = TextoEtapa(
  nombre: 'Hacia la Isla Roja',
  lugar: 'Isla Roja',
  articulo: 'la',
  tarjeta:
      'Un delfín acompaña al barco. ¡Pesquemos 20 peces para darle de comer! '
      'Así se hace amigo de viaje.',
  alTerminar:
      '¡Ñam, ñam! El delfín salta y da una vuelta en el aire. Ya es nuestro '
      'amigo. Allá adelante se ve una isla roja…',
);
const recompensaDelfin = 'Delfín amigo';

const dialogoDelfin = [
  Linea(_sofia, '¡Mirá, {nombre}! ¡Un delfín nada al lado del barco!'),
  Linea(_delfin, '¡Iiiik, iiiik!'),
  Linea(_sofia, 'Me parece que tiene hambre. ¿Le pescamos unos peces?'),
];

const pez = TextoObjeto(
  nombre: 'Pez',
  conArticulo: 'un pez',
  mensaje: '¡Un pez plateado! El delfín lo mira con ganas.',
);
