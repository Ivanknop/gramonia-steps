# Notas del código

Explicaciones que antes estaban en comentarios largos del código. Los comentarios quedaron cortos (hasta 200 caracteres) y lo demás está acá.

## Datos (`lib/data/`)

### `capitulos.dart`, `juego.dart` y `chapterN.dart`

- `capitulos.dart` tiene la lista de capítulos, en orden (`Campaign`). Al terminar uno, la partida pasa al siguiente. Se suman al final, nunca en el medio: el `id` del capítulo (`cap1`, `cap2`) queda guardado en el celular.
- `juego.dart` tiene las cifras comunes a todos los capítulos: monedas por tirada, bono del día y de bienvenida, precios de la tienda, música, tope de pasos por día y los botones de debug.
- Cada `chapterN.dart` tiene las cifras de su capítulo: etapas, objetos, personajes, mapa, quién atiende la tienda y su fondo.

### `chapter1.dart`

- Son las cifras del Capítulo 1: para ajustar el juego, se cambian ahí.
- Los textos están en `textos.dart` y las reglas, en `docs/diseno.md`. Si se cambian números, hay que repetir la simulación: `dart run tool/simulate.dart`.
- Los `id` quedan guardados en el celular: no se cambian sin migrar la partida.
- `test/data/chapter1_test.dart` revisa que todo lo que pide cada etapa tenga una forma de aparecer y que no falte ningún texto.
- `maxStepsPerDay` (en `juego.dart`): tope de pasos por cada día que pasó desde la última lectura del sensor. Si una lectura trae más que eso de golpe, se considera absurda: no se suma y se toma como base nueva. Como depende del tiempo, no se pierden pasos reales si la app pasa varios días sin abrirse.
- Mapa de las caminatas: cada lugar es un punto de `assets/backgrounds/walking.webp`, medido como fracción del dibujo (x: 0 a la izquierda y 1 a la derecha; y: 0 arriba y 1 abajo). Mientras se camina, una cruz va de un lugar al otro según los pasos del tramo.

### `textos.dart`

- Están **todos** los textos visibles. Arriba, los de las pantallas (botones, avisos, "Mis pasos"); abajo, la historia de cada capítulo (personajes, etapas y objetos). Cada capítulo tiene su `TextoCapitulo`: número, título, introducción, cierre, título del final y textos de la tienda.
- Los del Capítulo 2 son provisorios: están marcados "REVISAR CON REGI (cap. 2)".
- Estilo de los Cuentos de Gramonia: frases cortas, para chicas y chicos de primaria. A quien juega se le habla de "vos".
- Género: en la presentación, quien juega elige chico, chica o "prefiero no decir". Todo lo que tiene género lleva sus tres variantes, `{chico|chica|neutro}`; por ejemplo, `lo damos {juntos|juntas|en equipo}`. La neutra es la de "prefiero no decir" y también la de quien todavía no respondió: nada de "lista/listo" ni "bienvenido/a". Cuando Sofía y quien juega van juntos, el plural sigue a quien juega (Sofía es chica: con un chico, "cansados"; con una chica, "cansadas").
- Historia: cada línea es `Linea(quién habla, 'qué dice')`. Puede hablar `_sofia`, `_sofiaSinCaperuza`, `_sofiaPreocupada`, `_hada`, `_rocanon`, `_dragones`, `_papa`, `_jugador` (quien juega) o `_narracion` (sin personaje). Sofía habla desde la izquierda y los demás, desde la derecha. `{nombre}` se reemplaza por el nombre de quien juega.
- Tienda del Lobo: como todos los Lobos de Gramonia, es guardián y habla poco. Este, además, junta cosas en su mochila y las cambia por monedas. Les habla a Sofía y a quien juega ("ustedes").
- Capítulo 1: se puede cambiar cualquier texto entre comillas. Si un texto lleva una comilla simple adentro, se escribe `\'`. Los números (cuántas flores, cuántos pasos) están en `chapter1.dart`: si cambia un número allá, hay que revisar que el texto diga lo mismo.

### `version.dart`

Tiene que ser igual a la versión de `version:` en `pubspec.yaml` (lo que va antes del "+"). Si no, falla `test/data/version_test.dart`. Al subir la versión en `pubspec.yaml`, hay que cambiarla también ahí.

## Lógica (`lib/logic/`)

- `ChapterEngine.advance`: al completar una etapa, los pasos que sobran no pasan a la siguiente; vuelven en `ChapterAdvance.unused`. `advanceAll` sí los pasa: solo se usa para rearmar una partida vieja desde el total de pasos.
- Paradas (`Stop`): van dentro del tramo de llegar de una etapa. El motor avisa `StopReached` al pasar por sus pasos; `pendingStops` dice cuáles se pasaron y todavía no se vieron (por ejemplo, con la app cerrada, o si la etapa terminó antes de abrirla), y `markStopSeen` las guarda en `ChapterProgress.stopsSeen`. Ese campo es opcional en el JSON: las partidas de antes no lo tienen.
- `Stage.handsOver`: al completar la etapa, los objetos que pide salen del inventario (se entregan). En `found` siguen, para la bolsa.
- `Campaign` (`campaign.dart`): suma los pasos al capítulo actual y, si termina, pasa la partida al siguiente (`moveOn`) en su etapa 0, con 0 pasos. Si ese capítulo ya estaba empezado, sigue donde había quedado. Los eventos de cada avance llevan su capítulo (`ChapterEvents`), porque la partida ya puede estar en el siguiente.

- `Spawn` (`chapter.dart`): si todos los `items` son objetos que pide la etapa, sale el primero que falte, y dejan de salir cuando no falta ninguno. Si son objetos comunes (la etapa no los pide), sale uno al azar y siguen saliendo.
- `CoinSpawn`: cada `every` pasos se tira un número del 1 al `oneIn`; si sale 1, suma `coins` monedas. No es un objeto: no va a la bolsa ni tiene garantía, y si no sale, tampoco da las monedas de una tirada fallida. Sale mientras a la etapa le falte algo.
- Quién camina en cada tramo: `Chapter.walkerFor(stage)`, que es `Stage.walkingCharacter` si la etapa tiene uno propio, o si no el del capítulo (`Chapter.walkingCharacter`). En el capítulo 1, Sofía va de espaldas (`caperucita_espalda`, animada con `sofia_caminando`) salvo hasta el Muelle (el puerto y el barco), donde va de frente (`sofia_frente`, animada con `sofia_caminando_frente`; el dibujo quieto es el primer cuadro de la animación).
- `ChapterEngine.mapPosition`: en un tramo de caminata, Sofía avanza en línea recta desde el lugar de la etapa anterior (o desde `Chapter.startPoint`, en la primera etapa) hasta el de esta, según los pasos del tramo. Durante la etapa está en su lugar, y después del final, en el último.
- `ChapterProgress.fromJson`: las partidas guardadas antes de la bolsa no tienen `found` ni `unseen`. Lo conseguido arranca igual al inventario y no queda nada sin ver. Las de antes de la pantalla de llegada cuentan como que ya entraron.
- `StepTracker.maxStepsFor`: el tope es `maxStepsPerDay` por cada día desde la lectura anterior (como mínimo, un día). En las partidas de antes no se sabe la hora de la última lectura: se cuenta desde el comienzo del día de los pasos guardados.
- `NotificationSummary`: junta todo lo que pasó mientras el juego no estaba a la vista para mostrarlo en UNA sola notificación, que se va actualizando (nunca diez seguidas). Suena la primera vez y cada vez que se completa una etapa; si solo aparecen más objetos, se actualiza en silencio.

### `game_save.dart`

- `GameSave` es toda la partida guardada: pasos, capítulo actual, progreso de cada capítulo y monedas. `chapter` es el progreso del capítulo actual; los demás están en `otherChapters`. El historial de pasos por día se guarda aparte (`StepHistoryStorage`). Las reglas para no perder la partida están en el `CLAUDE.md`.
- Versiones del formato guardado (no son las de la app). Cada una tiene que poder abrirse con todas las que vengan después:
  - 1: solo los pasos (`StepState`), guardados en `step_state_v1`. Se leen como `legacySource` y el capítulo se rearma con el total de pasos (`advanceAll`).
  - 2: pasos y un capítulo con otros objetos (`collected`), en `game_save_v2`. Los pasos se conservan y el capítulo se rearma con el total de pasos. Al guardar en el formato nuevo (`game_save`), las claves viejas se borran.
  - 3: etapas con inventario por cantidades (azar, fijos, canjes).
  - 4: se sumó una etapa al principio (el paseo por el jardín).
  - 5: el nido y el laberinto empiezan con un tramo de caminata. Es la de la app 1.0.0 y 1.1.0.
  - 6: monedas, bono diario y bono de bienvenida (app 1.2.0). En la 1.2.0 también se suma `player.gender`, que es opcional: si falta, se pregunta.
  - 7: una sola moneda. Las monedas de oro del barco dejan de ser un objeto: las que había en el inventario pasan a la billetera, 1 a 1. Se suma `player.notificationsAsked`.
  - 8: varios capítulos (app 1.3.0). Se guarda `chapterId` y un progreso por capítulo en `chapters`; `player.introSeen` pasa a `player.introsSeen` (lista de capítulos). Las de la 7 pasan a `cap1`; si el barco ya había zarpado, `moveOn` empieza el capítulo 2 desde 0.
  - 9: misiones con un propósito (app 1.3.1). La misión del día guarda `template` (el `id` de quién pide ayuda) y los avisos de monedas de las misiones, también. Las dos cosas son opcionales: una partida de la 8 no las tiene, y `StepController` le elige a la misión de hoy una plantilla de la etapa actual (`withTemplateFrom`, con su fecha) y la guarda. Partida de prueba: `v9_cap2.json`.
- Desde la 8, lo que existe desde una versión se lee con `>=` (`_chaptersSince`, `_coinsSince`), nunca con `== version`: así, subir `GameSave.version` no borra nada. En `test/fixtures/partidas/` hay una partida real de cada versión desde la 8 (`v8_cap2.json`); el test de `game_save_test.dart` exige una por versión y revisa que se abran igual con cualquier versión más nueva. Al subir la versión: convertir en `decode`, sumar la partida guardada de la nueva y anotarla acá.
- `decode`: `source` es la partida guardada (en el formato actual o en el de la versión 2) y `legacySource`, la de la versión 1 (solo pasos), si existe. Si el progreso del capítulo falta, está roto o es de una versión vieja (con otras etapas y objetos), se reconstruye aplicando el total de pasos a las reglas actuales: así no se pierde lo caminado. Las partidas de antes de las monedas (versión 5 o anterior) reciben una sola vez el `welcomeBonus`, según los pasos ya caminados. Queda marcado en la billetera, así que al volver a abrir (o al reinstalar encima) no se cobra de nuevo. Las partidas nuevas no lo reciben.

- `cosmetics.dart` (tienda "Para Sofía"): el catálogo (`CapeColor`, `ShopSong`, `Look`), cuándo aparece cada cosa (`Unlock`: siempre, al terminar una etapa, al llegar a un lugar o al pasar por una parada), lo comprado y elegido (`CosmeticState`, en la partida como `cosmetics`), y las reglas (`CosmeticShop`). Lo gratis (lila, aventura, clásica) no hace falta comprarlo. Si lo elegido ya no existe en el catálogo, se usa lo gratis. Qué se vende lo deciden dos interruptores de `juego.dart`: `capeShopOpen` (caperuzas) y `forSofiaExtrasOpen` (canciones y estéticas); `CosmeticShop.forSale` filtra la tienda y "Mis pasos". Desde la 1.3.1 las caperuzas no tienen `Unlock` (se venden desde el principio); el mecanismo queda para lo que venga.

- `daily_mission.dart`: `MissionEngine.refresh` arma la misión al empezar un día nuevo (con la fecha como semilla) y decide si la racha sigue: sigue solo si la misión de ayer se cumplió. Antes, `catchUp` revisa con el historial de pasos (`StepHistory`) la última misión sin cumplir y los días en que no se abrió el juego (como mucho `catchUpDays`, 7): rearma la misión de cada día con `missionFor` (la fecha da los pasos; la racha, si es la especial), y los cumplidos suman racha y premio, todo en un solo aviso (`missionYesterday` si fue solo la de ayer, `pastMissions` si no). El primero sin cumplir corta la racha. `check` la da por cumplida con los pasos del día y devuelve el premio una sola vez. `StepController` la revisa al abrir, con cada lectura y en el chequeo del cambio de día (cada minuto), y avisa por `missionsDone` (para la notificación del celular; los días pasados no avisan ahí).
- Misiones con un propósito: cada `Stage` tiene `missions` (plantillas: `id`, texto con pedido y agradecimiento, y el dibujo de quien pide ayuda, si tiene), cada `Chapter` sus `bigMissions` (las especiales) y `juego.dart` las generales, para cuando se termina el último capítulo. `MissionCatalog.poolFor` da la lista de donde va Sofía: la etapa actual, también durante su tramo. `missionFor` saca primero los pasos y después la plantilla del mismo `Random` de la fecha (así los pasos son los mismos que antes de las plantillas) y no repite la del día anterior si hay otra. Los textos, en `textos.dart`, sección "Misiones del día" (quién pide ayuda, que se ve en el recuadro; para qué, y su agradecimiento, en el aviso del premio). Cuáles van en cada etapa: `chapter1.dart`, `chapter2.dart` y, con el capítulo 2 terminado, `juego.dart`; el pedido no lleva punto final porque la tarjeta suma ": caminá N pasos.". En la pantalla principal, el recuadro (`MissionCard`, en `ui/mission.dart`) muestra solo el título, el objetivo y quién la pidió (`TextoMision.quien`); al tocarlo se abre la tarjeta con todo (`MissionDetailOverlay`: pedido, avance, premio y racha). La tarjeta se abre sola una vez por misión, como un momento más de la cola de avisos (`MissionMoment`, después de los de monedas): queda marcada en la misión (`seen`, opcional en el JSON). La tarjeta, el recuadro y el aviso del premio muestran el dibujo quieto de quien pide ayuda.
- Margen de la medianoche (`lateStepsGrace`, 30 minutos): si la primera lectura del día llega dentro del margen y la anterior fue de ayer, `StepTracker.read` devuelve sus pasos como de ayer (`late`): van al total y al historial de ayer, no a los de hoy. Una lectura sin pasos nuevos no gasta el margen. Por eso el día de las misiones cambia a las 00:30: hasta entonces se puede cumplir la de ayer, y la tarjeta de la misión no se ve. Si Android cerró la app todo el día, los pasos llegan juntos al volver a abrirla y cuentan para ese día: no hay forma de saber cuándo se caminaron.

## Servicios y pantallas

- `barco_navega` (`chapter2.dart`): Sofía en la proa del barco, en los tramos. Lleva el nombre de Sofía porque los diálogos la reconocen por el nombre de quien camina. Cambia con la caperuza de la tienda; la bandera no (`arte/personajes/barco_navega_mascara.png`).
- `CapeScope` (`widgets.dart`): está arriba de todas las pantallas (en `app.dart`) con el sufijo del color de la caperuza. `GameImage` cambia los dibujos de Sofía (`capeCharacters`) por `<id>_<sufijo>.webp`; si ese archivo no está, usa el de siempre.
- Estética: `app.dart` arma el tema con el color base de la estética y pone `LookOverlay` encima de todo (nieve o murciélagos; no se puede tocar). Con la clásica no hay adorno: así los tests que esperan a que todo quede quieto (`pumpAndSettle`) siguen andando.
- `MusicController`: si hay una canción de la tienda elegida (y su archivo está), suena en vez de "aventura".
- `loadAssetList` (`services/asset_list.dart`): la lista de archivos de la app, para saber qué canciones hay.
- `LocalSystemNotifier`, pedido de permiso: se pide con permission_handler, así que no depende de que el plugin de notificaciones haya arrancado (si le faltara el ícono, por ejemplo, igual se puede responder). En Android 12 o anterior no hay pedido: solo dice si las notificaciones de la app están activadas.
- `DialogueView`: diálogo tipo historieta, con un globo por vez y el dibujo de quien habla al lado. Se toca para ver el globo siguiente, y al final aparece el botón (o `footer`, por ejemplo para escribir el nombre). Sofía habla desde la izquierda; los demás personajes y quien juega, desde la derecha. La narración va en un cuadro, sin dibujo.
- `MusicController`: las pantallas le cuentan dónde está quien juega; el controlador elige el tema y le pide al reproductor que cambie (con fundido), pause o siga. Si el tema no cambia, no se reinicia. Si está silenciada (preferencia guardada) o el celular está en silencio, no suena. En segundo plano (o con la pantalla apagada) se pausa, y sigue al volver.
- `momentsFor` (`notices.dart`): arma los momentos de un grupo de eventos, en el orden en que pasaron. Los objetos iguales de una misma etapa se juntan en un cartel (×N), y los objetos sin aviso (gemas) no tienen cartel. Si hay más de `maxFoundMoments` carteles, van primero los objetos que pide la etapa.
- `NotificationController`: notificaciones del celular al conseguir objetos y al pasar de etapa, mientras el juego no está a la vista. Con el juego abierto ya están los avisos de adentro. Solo llegan si Android sigue entregando los pasos: si cierra la app (por ejemplo, por ahorro de batería), no hay pasos ni notificaciones hasta que se vuelve a abrir.
- `PresentationScreen`: Sofía se presenta y pregunta, en orden, lo que todavía no sabe: el nombre, si quien juega es chico o chica, y si quiere avisos en el celular. Si el nombre ya se sabe (partidas de antes), saluda y pregunta solo lo que falta, una vez.

## Herramientas (`tool/`)

- `caperuzas.py`: arma los dibujos de Sofía de cada color de caperuza (ver "Tienda estética" en `docs/diseno.md`). Usa las funciones de `convert_art.py`, que saltea las máscaras (`*_mascara.png`). Los animados tardan unos minutos. `test/data/caperuzas_test.dart` revisa que los colores y los dibujos sean los mismos que en `juego.dart`.
- `check_art.dart`: recorre todos los capítulos y lista los dibujos que faltan (también los fondos) (la app muestra un ícono genérico) y los que sobran (están en `assets/` pero ningún dato los usa). Aparte, muestra las animaciones y las pantallas de llegada que todavía no están; son opcionales, y sin ellas se ve el dibujo quieto o el fondo de la etapa. Al final lista los dibujos de `arte/` que `convert_art.py` no va a encontrar: sueltos en `arte/` o con la extensión repetida.
- `make_loops.py`: recorta un loop de cada tema de `arte/musica/` (`TRACKS`) empezando y terminando en un compás, donde mejor empalma, y une el final con el principio con un fundido corto. Las canciones de la tienda van a `assets/music/tienda/` y duran de 40 a 45 segundos (`SHOP_MAX_LEN`, unos 450 KB cada una); los temas del juego, de 40 a 60. "Parecido" es qué tan bien empalma (las de la 1.3.1, entre 1,34 y 1,41; los temas del juego, entre 1,10 y 1,38).
- `simulate.dart`: `dart run tool/simulate.dart [capítulo] [--misiones] [partidas] [semilla]` (capítulo: `cap1`, `cap2`…; sin capítulo, `cap1`). Con `--misiones`, cada día son 8.000 pasos y se cumplen todas las misiones del día. Imprime tablas en Markdown para pegar en `docs/diseno.md`: una sin usar la Tienda del Lobo (pero usando el botón "Comprar bien" del barco, que es parte de la etapa) y otra comprando en la Tienda todo lo posible apenas alcanzan las monedas (con el bono del día, sin el de bienvenida).

## Lo aprendido (para no repetirlo)

- **Versión de la partida:** lo que existe desde una versión se lee con `>=`, nunca con `== version`, y cada versión nueva suma su partida real a `test/fixtures/partidas/` (ver `game_save.dart`).
- **Dibujos de Gemini:** a veces llegan con la extensión repetida (`.jpeg.jpeg`) o fuera de su carpeta. `check_art.dart` los marca.
- **Dibujo quieto de un personaje animado** (como `sofia_frente`): conviene sacarlo del primer cuadro de la animación ya convertida (`assets/characters/<animación>.webp`), no del GIF crudo: los puntitos del fondo del GIF agrandan el recorte y el quieto sale más chico que el animado.
- **Colores de caperuza:** si un dibujo de Sofía tiene otra cosa lila que no es la caperuza (la bandera del barco), va una máscara en `arte/personajes/<id>_mascara.png`. Revisar los seis colores a ojo después de `caperuzas.py`.
- **Filas tocables adentro de un `Panel`** (`ListTile`): envolverlas en `Material(type: MaterialType.transparency)`; si no, no se ve el efecto al tocar (y los tests avisan).
- **Avisos con fundido** (`AnimatedSwitcher` de la pantalla del juego): en los tests, para ver que se cerraron, `pumpAndSettle()`; con `pump()` el aviso todavía está saliendo.
- **Tarjetas que se abren solas** (la de la misión): en los tests de otras pantallas se crea el `StepController` con `missions: null`, para que no tapen lo que se prueba.

