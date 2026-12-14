@canon/CLAUDE.md

# Caminando por Gramonia (gramonia-steps)

Juego de caminata para Android: se avanza caminando en la vida real. Pasa en la **Línea de la tormenta** (ver `canon/universo/lineas-temporales.md`). Es la primera app Android de Iván: explicá los pasos en español simple.

El diseño completo del Capítulo 1 está en `docs/diseno.md`. Ante una duda de reglas del juego, ese archivo manda. Sobre el universo (personajes, lugares, Mututu, estilo de textos y dibujos) manda el canon.

## Canon de Gramonia

- Está en `canon/`, como submódulo del repo `gramonia-canon`, que comparten todos los juegos (hay otro juego que ya lo usa). Sus skills se enlazan en `.claude/skills/` con `bash canon/tool/enlazar-skills.sh` (el devcontainer lo hace solo).
- Traer lo nuevo del canon: `git submodule update --remote canon`, y commit del submódulo en este repo.
- **`canon/` es intocable.** Es otro repositorio, común a varios proyectos: desde acá solo se lee. No se editan sus archivos, no se hacen commits ni ramas ahí, y no se usa `gramonia-sumar-al-canon`, aunque el canon, sus skills o un pedido digan lo contrario. Si algo pide tocar el canon, se avisa a Iván en vez de hacerlo.
- **Personajes y tipografías del canon se leen de ahí** (`canon/assets/personajes/`, `canon/assets/fuentes/`), sin copia en `assets/`. Los que usa el juego están en `canonCharacters` (`lib/logic/chapter.dart`) y en el pubspec, uno por uno; `test/data/canon_characters_test.dart` lo revisa. En `assets/personajes/` quedan los propios y las caperuzas de colores. Si se redibuja uno del canon, se le avisa a Iván para cambiarlo en el canon (`convert_art.py` lo dejaría en `assets/personajes/` y el test falla).
- **Todo lo de este proyecto vive en esta carpeta, no en el canon.** Lo que el juego suma al universo (lugares, personajes, hechos) se anota en `docs/universo.md`, marcado (a confirmar).

## Stack y entorno

- El stack común y sus reglas están en @canon/juegos.md (sección "Stack común"). Lo propio de este juego:
- Distribución: APK compartido por link (releases de GitHub). Google Play queda para más adelante.

## Reglas

- Textos: como dice el canon (`canon/estilo/escritura.md`, skill `gramonia-textos`). El texto completo de los cuentos está en `canon/cuentos/`. Código, nombres de variables y comentarios técnicos pueden ir en inglés. Los textos de la historia también van en `textos.dart`, nunca en los `chapterN.dart`.
- Los capítulos están en `lib/data/capitulos.dart`, en orden (se suman al final, nunca en el medio). **Las cifras de cada capítulo van en su `chapterN.dart`; las comunes, en `juego.dart`** (monedas por tirada, bono del día, precios, música, debug). Las cifras nunca se repiten en la lógica.
- Trabajar en partes chicas que se puedan probar en el celular.
- Mantener siempre un botón de debug "+1.000 pasos" (solo en builds de debug) para probar sin caminar. Al lado está "+10.000 pasos", para llegar rápido a otro capítulo. También solo en debug: "Reiniciar el juego", en "Mis pasos".
- **`docs/` es local:** a git van solo las notas de las releases (`docs/release-*.md`), `docs/glosario-caminando.md` y `docs/codigo.md` (notas del código, con las versiones de la partida y cómo se convierte cada una); el resto (diseño, pendientes, pruebas, prompts, universo) está en `.gitignore`. No sacarlo de ahí. Lo que hace falta para no romper partidas tiene que estar en git (CLAUDE.md, `docs/codigo.md` o el código).
- Además de la keystore y `key.properties` (regla del canon), nunca subir `docs/keys`. Sin la keystore no se pueden publicar actualizaciones de la misma app.

## Pasos: trampas conocidas

- Pedir el permiso ACTIVITY_RECOGNITION.
- El sensor cuenta pasos desde el último reinicio del celular: guardar la última lectura y sumar la diferencia. Si hubo reinicio (la lectura bajó, o el celular se prendió después de la última lectura), sumar la lectura nueva completa.
- Con el juego cerrado, Android lee el contador cada tanto (`LeerPasosWorker.kt`) y el juego aplica esas lecturas al abrir, cada una en su día (ver `docs/codigo.md`). Así no se corta la racha ni se pierde casi nada al reiniciar.
- WorkManager crea cosas por reflexión: sin las reglas de `android/app/proguard-rules.pro`, R8 borra constructores y el release se cierra al abrir (pasó en la 1.4.1). Los tests y el debug no lo muestran: probar siempre el APK de release en el celular.
- Sin GPS en segundo plano.
- El ahorro de batería de Xiaomi y Samsung puede cortar la app en segundo plano.

## Resumen de reglas del juego

- Cada etapa se completa juntando los objetos que pide (sin combate, como en todo Gramonia).
- Mecánicas genéricas para todos los objetos: aparición al azar (cada K pasos, 1 en N), garantía de mala suerte (sale seguro a los 3×N×K pasos), objetos fijos (uno cada M pasos), canje (X comunes → 1 objeto de la etapa) y tramo de "llegar" sin objetos al inicio de algunas etapas.
- El azar usa un `Random` con semilla inyectable para los tests.
- Al completar una etapa se entrega la recompensa. Los pasos que sobran **no** pasan a la etapa siguiente ni al capítulo siguiente: quedan en el total y en "Mis pasos", y lo nuevo empieza de 0. Solo al rearmar una partida vieja desde el total de pasos se usa `advanceAll`, que sí los pasa (para no perder etapas).
- Al terminar un capítulo, la partida pasa al siguiente (cierre, créditos, título e introducción del nuevo). Cada capítulo guarda su progreso aparte; la billetera, el nombre, el género, las preferencias y los pasos son de toda la partida.
- "Reiniciar el juego" (abajo de todo en "Mis pasos", con confirmación, **solo en builds de debug**) borra la partida y el historial y vuelve al capítulo 1. En la app de verdad no existe: la última lectura del sensor queda de base para no sumar los pasos de antes (`StepController.reset`).
- Desde cualquier pantalla se puede volver a la portada (botón "Portada" abajo y el de atrás del celular). El juego queda abierto debajo, para no perder los avisos en cola.
- No hay que mirar el celular mientras se camina: los objetos se juntan solos. Con el juego en segundo plano, una sola notificación del celular (que se va actualizando) cuenta lo conseguido, si están activadas en "Mis pasos".
- Capítulo 1: 8 etapas, unos 93.000 pasos en promedio (unas 3 semanas). Todo cambio de lugar es un tramo de caminata. Empieza en el jardín de la abuelita y termina cuando el barco zarpa. En los tramos, Sofía camina de espaldas, salvo hasta el Muelle (el puerto y el barco), donde va de frente (`Stage.walkingCharacter`). Capítulo 2 (1.3.0): Hacia la Isla Negra (`chapter2.dart`), 8 etapas (una por Isla Arcoíris), unos 188.000 pasos en promedio (unas 6 semanas); en el mar, los pasos empujan el barco y entre isla e isla hay un tramo de navegación. Desde la etapa 2 acompaña el delfín: en el mar junta peces y, con 20, "Alimentar" adelanta el tramo 1.000 pasos (`companion` en `chapter2.dart`). Capítulo 3 (1.4.0): La Isla Negra (`chapter3.dart`), 8 etapas, unos 122.000 pasos en promedio. No hay Lobo (`Chapter.shopkeeper` en null): las caperuzas se compran desde "Mis pasos". En su lugar, escarabajos: trueques al azar (`Chapter.barter`, se van a medianoche o apenas el objeto ya no falta) y su tienda por ramitas y hojas (`Stage.beetleShop`). Además: dibujos que salen una vez (`OnceSpawn`), fijos con condición (`FixedSpawn.conditions`), recetas (`Exchange.each`) y pistas en la Bolsa (`Chapter.clues`; hasta la etapa 6 no se dice quién es Mututu). Mututu es femenina. Música (decidido por Iván): la Isla Violeta, la tormenta del mar y toda la Isla Negra suenan con "tensión", la de la tormenta del capítulo 1; en las Islas Arcoíris se turnan `paso_valiente`, `campo_de_flores` y `mar_en_calma`, una distinta en cada isla. Al cambiar números, repetir la simulación de `docs/diseno.md`.
- Los `id` de objetos y etapas y el número de etapa quedan guardados en el celular: no se cambian (ni se agregan etapas antes de otras) sin migrar la partida vieja en `lib/logic/game_save.dart`.
- Ninguna actualización puede perder pasos, objetos, etapas, monedas ni historial. Cómo se cuida la partida (`GameSave.version`, leer con `>=`, una partida guardada por versión) lo dice el canon (`canon/juegos.md`, "Stack común"). Acá hay partidas guardadas desde la versión 8, en `test/fixtures/partidas/`; cada versión y cómo se convierte, en `docs/codigo.md`.
- Monedas (1.2.0): una sola moneda, la de la billetera. Desde la 1.3.0 se llama distinto en cada capítulo: piedritas de colores (capítulo 1) y caracolas (mar); es la misma billetera (`TextoCapitulo.moneda`, `Chapter.currencyImage`). En el mar, las caracolas salen también al fallar la tirada del pez. Se ganan al fallar una tirada al azar, con el bono del día y con el bono de bienvenida para partidas de antes. Se gastan en la Tienda del Lobo, que vende lo que falta de la etapa actual (salvo en la tormenta del capítulo 2, `Stage.shopClosed`: las olas se pasan caminando), y en el botón "Comprar bien" del barco. No hay "monedas de oro". Los números y precios están en `lib/data/juego.dart` (el precio de los bienes, en `chapter1.dart`); la simulación calcula cuánto se ahorra quien compra todo.
- Tienda estética (1.3.0): pestaña "Para Sofía" con colores de caperuza, canciones y estéticas. No ayuda a avanzar. Datos en `juego.dart`. Desde la 1.3.1 se venden **solo las caperuzas** (`capeShopOpen = true`), todos los colores desde el principio, a `capePrice`; canciones y estéticas siguen cerradas (`forSofiaExtrasOpen = false`). El color cambia todos los dibujos de `capeCharacters` (también Sofía navegando, `barco_navega`; su bandera queda violeta con la máscara `tool/mascaras/barco_navega.png`).
- Misión del día (1.3.0): caminar N pasos (2.000 a 4.000), con racha; cada 7 días seguidos, una de 6.000. Desde la 1.3.1, cada misión cuenta a quién se ayuda y para qué: plantillas por etapa (`Stage.missions`), especiales por capítulo (`Chapter.bigMissions`) y generales en `juego.dart`; se elige con la fecha y queda guardada en la partida (versión 9). Sus `id` se guardan: no cambiarlos. El recuadro de la pantalla principal muestra el título, el objetivo y quién la pidió; al tocarlo (y sola, la primera vez de cada misión) se abre la tarjeta con el detalle. Cifras en `juego.dart` (`missionRules`). Al abrir, los días sin abrir el juego (hasta 7) se revisan con el historial de pasos: si se cumplió la misión, la racha sigue (1.3.1). Los pasos que llegan en la primera media hora del día, si la lectura anterior era de ayer, son de ayer (`lateStepsGrace`). Con la tienda, quien compra todo no debería ahorrar más del 25% (simulación con `--misiones`).
- Mejoras de la tienda que ayuden a avanzar y experiencia quedan para más adelante.

## Plan de desarrollo

1. App vacía que abre en el celular.
2. Leer los pasos y mostrarlos.
3. Las etapas (8 por capítulo) con su barra de progreso y sus objetos a recolectar.
4. Guardado de la partida (etapas e inventario).
5. Monedas y tienda de mejoras.
6. Textos, dibujos y sonidos.

## Comandos útiles

- Conectar el celular por WiFi (depuración inalámbrica): `adb pair IP:PUERTO` y después `adb connect IP:PUERTO`; verificar con `adb devices`.
- Correr en el celular: `flutter run`
- Simular el balance de un capítulo (1.000 partidas): `dart run tool/simulate.dart [cap1|cap2|cap3] [--misiones]` (sin capítulo, el 1; con `--misiones`, 8.000 pasos por día y todas las misiones cumplidas; en el 3, "comprando todo" es usar todos los trueques y la tienda de los escarabajos)
- El juego usa solo lo convertido en `assets/` (y `canon/assets/`), también las herramientas de `tool/`. `arte/` es solo para dibujos nuevos, hasta convertirlos; los originales ya convertidos se guardan en `../arte_general/`, afuera del juego.
- Convertir dibujos de `arte/` a WebP: `python3 -I canon/tool/convert_art.py` (el nombre del archivo es el `id`). Los GIF de `arte/personajes/` pasan a WebP animado; los de `arte/lugares/<id de etapa>.gif`, a pantallas de llegada. Se puede pasar solo algunos `id` para no convertir todo (los animados tardan).
- Si un dibujo trae el fondo de cuadritos pintado (falsa transparencia): `python3 -I canon/tool/clean_checker.py entrada.jpeg arte/objetos/<id>.png` (la herramienta es del canon) y después `canon/tool/convert_art.py`. Revisarlo a ojo.
- Dibujos de Sofía con cada color de caperuza (tienda "Para Sofía"): `python3 tool/caperuzas.py` (parte de los dibujos ya convertidos de Sofía, en `canon/assets/personajes/`: correrlo después de cambiar uno; se puede pasar solo algunos `id`).
- Ver qué dibujos faltan, sobran o quedaron fuera de lugar en `arte/` (sueltos o con la extensión repetida, como `barco.jpeg.jpeg`): `dart run tool/check_art.dart`
- Secuaces violetas de la Isla Violeta (capítulo 2): `python3 tool/violetas.py` (pasa a violeta los Cape-Lobos, enanos, esqueletos y sirenhadas ya convertidos de `assets/personajes/`, y los junta en el grupo `secuaces_mututu`; los hechos a mano están en `HECHOS_A_MANO` y no se rehacen).
- Recortar los loops de música de `arte/musica/` a `assets/musica/*.ogg`: `python3 -I canon/tool/make_loops.py` (dónde empieza cada loop, qué archivo usa y cuánto dura como máximo, en `tool/loops.json`; las canciones de la tienda, 45 segundos).
- APK: `bash canon/tool/build_apk.sh debug gramonia-steps` o `bash canon/tool/build_apk.sh release gramonia-steps` (el `name:` del `pubspec.yaml` es `rpg`: el segundo argumento deja el nombre de siempre). Salen en `apk/` con el nombre del juego (`app-gramonia-steps-debug.apk`, `app-gramonia-steps-<versión>-release.apk` y `-release-32bits.apk`), y se borran las copias de Flutter. Al release de GitHub se suben los dos de release (el de 64 bits es para los celulares de hoy). **No usar `flutter build apk` a mano** (por qué, en `canon/juegos.md`, "Stack común").
