# Caminando por Gramonia: informe del proyecto

Estado al 24 nov 2026: versión **1.2.0** (código 3), tag `v1.2.0`, más la tanda C sin commitear: una sola moneda (sin monedas de oro), partida versión 7 y la pregunta de los avisos en la presentación.

## Resumen

Caminando por Gramonia es un juego de caminata para Android, basado en los Cuentos de Gramonia. Quien juega acompaña a **Sofía** caminando en la vida real, a lo largo de las **8 etapas** del Capítulo 1, "La pluma del Rocanón".
- **Cómo se avanza:** cada cambio de lugar es un tramo de caminata. En cada etapa hay que juntar objetos que aparecen mientras se camina: algunos al azar, otros fijos cada tantos pasos y otros por canje.
- **Cuánto dura:** empieza en el jardín de la abuelita y termina cuando zarpa el barco hacia la Isla Negra ("Continuará..."). Son unos **110.000 pasos**, unos 24 días y medio a 4.500 pasos por día.
- **Monedas (1.2.0):** una sola moneda. Se ganan caminando y con un bono diario, y se gastan en la **Tienda del Lobo**, que vende lo que falta de la etapa, y en el botón "Comprar bien" del barco. Quien compra todo lo posible termina unos 3,7 días antes (17%).

**Estado actual**
- **La app** tiene portada, presentación (nombre y si quien juega es chico, chica o prefiere no decir), introducción, diálogos tipo historieta entre etapas, pantallas de llegada, cierre y créditos. Suma música, tipografías propias, la pestaña "Mis pasos" con el historial, monedas, la Tienda del Lobo y notificaciones del celular.
- **Versiones repartidas:** 1.1.0 (tag `v1.1.0`), firmada con la keystore propia. La 1.2.0 está lista en el repo, sin probar todavía en el celular.
- **Probado en un Xiaomi Redmi 13C:** la lectura de pasos. **Todo lo de la 1.2.0 está probado con tests, no en el celular** (ver "Pendientes").
- **Calidad:**
  - pasan los 333 tests;
  - `flutter analyze` no da avisos;
  - el APK de debug de la 1.2.0 compila (con las notificaciones y el desugaring nuevo). El de release de la 1.2.0 todavía no se generó.
- **Repositorio:** github.com/Ivanknop/gramonia-steps (rama `main`), con 52 commits y los tags `v1.1.0` y `v1.2.0`. Los push los hace Iván: los tres commits de la 1.2.0 y su tag todavía no se subieron.
- **Licencia:** archivo `LICENSE` en el repo.

## Estado del plan de desarrollo

| # | Parte | Estado |
| --- | --- | --- |
| 1 | App vacía que abre en el celular | ✅ Hecha |
| 2 | Leer los pasos y mostrarlos | ✅ Hecha y probada en un Redmi 13C. Con historial por día |
| 3 | Las etapas con su barra y sus objetos | ✅ Hecha (8 etapas, con tramos y llegadas). Falta probarla en el celular |
| 4 | Guardado de la partida | ✅ Partida versión 7, con conversión de las versiones 1 a 6 |
| 5 | Monedas y tienda | 🟡 Monedas, bonos y Tienda del Lobo (objetos de la etapa) hechos. Faltan las mejoras |
| 6 | Textos, dibujos y sonidos | 🟡 Textos y música hechos. Dibujos: faltan 3 recompensas |

## Historia de los cambios de diseño

1. **Primera versión:** combate por turnos contra enemigos de Mututu, 30.000 pasos.
2. **Sin combate:** cada etapa se completaba juntando objetos fijos, 30.000 pasos.
3. **Capítulo de 100.000 pasos:** objetos al azar con garantía, objetos fijos, canjes y tramos de viaje.
   - En el barco, los bienes salen 1 en 100 y la compra cuesta 20 monedas. Con los números originales (1 en 1.000 y 200 monedas), el capítulo duraba unos 234.000 pasos.
4. **Arte (22 y 23 nov):** fondos por etapa, dibujos de objetos y personajes, cartel "¡Encontraste…!", bolsa y ventana de fin de etapa.
5. **Jardín (23 nov):** nueva etapa 1, con 15 flores amarillas.
6. **Tanda 1 (23 nov):**
   - historial de pasos y pestaña "Mis pasos";
   - todo cambio de lugar es un tramo de caminata (nuevos: 3.000 y 2.000 pasos; el capítulo pasa a unos 110.000);
   - pantalla de llegada con "Entrar";
   - personajes animados.
7. **Tanda 2:**
   - el ave se llama **Rocanón**;
   - todos los textos en `lib/data/textos.dart`, con el estilo de los cuentos;
   - portada, presentación con el nombre, introducción, siete diálogos, cierre "Continuará..." y créditos.
   - Ajustes para que coincida con los cuentos: la protagonista es Sofía, el Campo de Caperucitas, y la casa de papá en la Ciudad.
8. **Tanda 3:** música, con un tema para cada momento.
9. **Tanda 4:** tipografías Luckiest Guy y Nunito.
10. **Auditoría A2:** el tope de pasos por lectura depende del tiempo transcurrido.
11. **Versión 1.1.0:**
    - firma de release con la keystore propia (auditoría A1);
    - nombre debajo del ícono: "Gramonia";
    - la versión de debug es otra app (`ar.gramonia.rpg.debug`, "Gramonia DEV"), con su propia partida;
    - `docs/` deja de estar en git (queda solo en la compu);
    - licencia.
12. **Versión 1.2.0, tanda A (24 nov):**
    - monedas: al fallar una tirada al azar (6 a 25), bono del día (35 a 78) y bono de bienvenida para quien venía de la 1.1.0 (en la tanda C se bajó a 20 monedas cada 500 pasos);
    - **Tienda del Lobo**, con su personaje y sus textos;
    - partida versión 6, con conversión de la 1.1.0 sin perder nada.
    - Al principio las monedas por tirada eran de 13 a 51. Con eso, quien compraba todo se ahorraba 7,6 días (31%), y se bajaron.
13. **Versión 1.2.0, tanda B (24 nov):**
    - notificaciones del celular con el juego en segundo plano;
    - los avisos de objetos y monedas duran 6 segundos y tienen una "x";
    - género: Sofía pregunta si quien juega es chico o chica (o "prefiero no decir"), y los textos con género tienen tres variantes.

14. **Tanda C (24 nov, sin commitear):**
    - **una sola moneda:** el barco ya no tiene monedas de oro. Los bienes se compran con monedas de la billetera, 20 cada uno, con el botón "Comprar bien"; donde salían monedas de oro, sale 1 moneda;
    - partida versión 7: las monedas de oro del inventario pasan a la billetera 1 a 1;
    - Sofía pregunta si avisar en el celular, después de la presentación (o una vez al abrir una partida vieja);
    - dibujos de la pluma del Rocanón y del ramo de flores amarillas;
    - bono de bienvenida: de 10 monedas cada 100 pasos a 20 cada 500.
    - **Efecto en el balance:** el barco pasa a ser solo su caminata (5.000 pasos) y el capítulo sin tienda baja de 109.611 a 95.397 pasos (sigue en el rango de 90.000 a 120.000).

Las mejoras de la tienda y la experiencia quedan para más adelante. El diseño vigente está en `docs/diseno.md`: ante una duda de reglas, ese archivo manda.

## Recorrido de quien juega

1. **Portada:** el mapa de la isla, el logo "Caminando por Gramonia" y "Basado en los Cuentos de Gramonia". Botón "Empezar" (o "Seguir caminando") y "Créditos". Aparece siempre al abrir la app.
2. **Presentación (una sola vez):** Sofía se presenta y pregunta el nombre, después "¿Sos chico o chica?" (Chico, Chica o Prefiero no decir) y por último "¿Querés que te avise en el celular cuando encontrás algo?" ("¡Sí!" o "Ahora no"). Todo se guarda. Las partidas viejas responden lo que les falta, una vez, al abrir.
3. **Introducción (una sola vez):** sobre la Isla Negra, Mututu despierta y Sofía pide ayuda por el nombre.
4. **Juego:** dos pestañas, "Juego" y "Mis pasos".
   - Al terminar cada tramo de caminata, la **pantalla de llegada**: el fondo de la etapa, "Llegaste al …" y "Entrar".
   - Después de "Entrar" viene el **diálogo** de la etapa. Recién ahí aparecen los carteles de lo que salió mientras tanto. Los pasos se siguen sumando igual.
   - Arriba a la izquierda, el **saldo de monedas**. Tocándolo, o con la tarjeta "Tienda del Lobo", se entra a la tienda.
   - La primera vez del día, el aviso "¡Bono del día: N monedas!".
5. **Cierre:** después de que zarpa el barco, la Isla Negra y "Continuará...". Se puede volver a ver desde la tarjeta del final.
6. **Créditos:** desde la portada y desde el cierre. Tienen el link al blog y las licencias de las tipografías.

## Cómo funciona el juego

### Pasos
El sensor del celular (TYPE_STEP_COUNTER) cuenta los pasos desde el último reinicio. La app guarda la última lectura y la hora en que llegó, y suma la diferencia.
- La primera lectura es solo la base: los pasos de antes de instalar no cuentan.
- Si la lectura nueva es menor que la anterior, hubo un reinicio y se suma la lectura completa.
- **Tope:** hasta 30.000 pasos por cada día desde la lectura anterior, y como mínimo 30.000. Si una lectura trae más, es absurda: no se suma y queda como base nueva. Así no se pierden pasos reales si la app no se abre por varios días (auditoría A2).
- A medianoche, los "pasos de hoy" vuelven a 0. El total no se reinicia.
- **Historial:** cada día queda guardado en una base local (SQLite). "Mis pasos" muestra barras de los últimos 7 días, del mes en 4 semanas y de los últimos 6 meses.

### Mecánicas de los objetos

| Mecánica | Regla |
| --- | --- |
| Aparición al azar | Cada K pasos se tira un número del 1 al N; si sale 1, aparece el objeto. |
| Garantía de mala suerte | Si pasan 3×N×K pasos sin que aparezca, sale seguro. |
| Objeto fijo | Sale uno cada M pasos, en orden. |
| Canje | X objetos comunes se cambian solos por el primer objeto de la etapa que falte. |
| Llegar | Tramo de caminata al principio de la etapa, sin objetos. Todo cambio de lugar tiene uno. |

- Al juntar todo, se entrega la recompensa y empieza la siguiente etapa. Los pasos que sobran pasan a la siguiente, y un salto grande puede completar varias.
- El botón de debug "+1.000 pasos" (solo en las versiones de debug) avanza igual que los pasos reales.

### Qué se ve cuando pasa algo
- **Objeto conseguido:** cartel grande "¡Encontraste…!". A los 6 segundos, al tocarlo o con la "x", vuela a la bolsa. Si salen muchos de golpe, como mucho 3 carteles; las gemas no tienen cartel.
- **Monedas:** aviso del bono del día o de bienvenida; se cierra solo a los 6 segundos, con la "x" o con "¡Genial!".
- **Fin de etapa:** ventana con el personaje, la recompensa y el texto final. No se cierra sola.
- **Llegada:** pantalla de llegada y, después de "Entrar", el diálogo.

### Monedas y Tienda del Lobo
- **Al caminar:** en cada tirada al azar en la que no sale el objeto, de 6 a 25 monedas. Los objetos fijos y los tramos de caminata no dan. Con la etapa completa, no se dan más.
- **Bono del día:** de 35 a 78 monedas la primera vez que se abre la app en el día (fecha local). Se guarda el último día cobrado: no se repite al reabrir ni al atrasar la fecha del celular.
- **Bono de bienvenida a la 1.2.0:** solo para las partidas de antes, una vez: 20 monedas cada 500 pasos ya caminados (antes, 10 cada 100). Queda marcado: no se repite al reabrir ni al reinstalar encima.
- **La tienda:** vende solo lo que pide la etapa actual y falta, de a uno. Precios según cuántos pide la etapa: más de 10 → 300 (flores); de 6 a 10 → 600; menos de 6 → 1.200. Los bienes del barco valen 20, como con el botón.
- **El barco:** el botón "Comprar bien (20 monedas)" compra el primer bien que falte; si no alcanza, avisa cuántas monedas faltan. El bien aparece con su cartel ("¡Compraste…!"). Donde antes salían monedas de oro, sale 1 moneda a la billetera. No vende durante un tramo de caminata, antes de entrar a la etapa ni después del final. Si la compra completa la etapa, se festeja al volver al juego.
- **El Lobo:** como todos los Lobos de Gramonia, es guardián y habla poco ("Comprar ayuda. Caminar ayuda más."). Saluda, comenta las compras, avisa cuántas monedas faltan y charla si se lo toca.
- El saldo se ve en el juego, en la tienda y en la bolsa.

### Notificaciones del celular
- Se activan con el "¡Sí!" de la pregunta de Sofía o en "Mis pasos" ("Avisos en el celular"); arrancan apagadas. El permiso (Android 13 o superior) se pide al activarlas. Si se niega, queda apagado y hay un botón a los Ajustes.
- Solo con el juego en segundo plano o la pantalla apagada. Es **una sola notificación** que se va actualizando: objetos ("Flor lila ×7"), llegadas y etapas. Suena la primera vez y al completar una etapa; si solo se suman objetos, se actualiza en silencio. Al volver al juego se borra.
- **Límite:** solo llegan mientras Android siga entregando los pasos con la app en segundo plano. Si la cierra (ahorro de batería), no hay pasos ni notificaciones hasta abrirla. No hay servicio en primer plano.

### Género
- Los textos con género tienen tres variantes, `{chico|chica|neutro}`; la neutra es la de "prefiero no decir". Cuando Sofía y quien juega van juntos, el plural sigue a quien juega ("juntos", "juntas", "en equipo").
- Con variantes: la bienvenida de la presentación, la introducción, papá ("cansados/cansadas/con hambre") y el saludo del Lobo. El resto de los textos ya era neutro.

### Música

| Momento | Tema |
| --- | --- |
| Portada, presentación e introducción | `intro.ogg` (Walking for Gramonia, desde el segundo 11) |
| Jardín, caperuza, nido, laberinto, papá y barco, con sus caminatas | `aventura.ogg` (Path Through the Ferns) |
| Muelle de la tormenta y Montaña Dragón, con sus caminatas | `tension.ogg` (Across the Dragon Peaks) |
| "Continuará..." y créditos | `final.ogg` (Tales at Twilight) |

- **Los loops:** duran entre 41 y 58 segundos, cortados en compás y con fundido cruzado en la unión (`tool/make_loops.py`).
- **Cambios de tema:** fundido de 1,5 segundos. Si el tema no cambia, no se reinicia.
- **Volumen:** 50% del volumen multimedia.
- **Silenciar:** botón 🔊/🔇 en la pantalla del juego y "Silenciar música" en "Mis pasos". Es la misma preferencia y se guarda.
- **Cuándo no suena:**
  - se pausa en segundo plano o con la pantalla apagada;
  - nunca suena con la app cerrada;
  - con el celular en silencio no suena (en vibración, sí);
  - se pausa en una llamada o si otra app reproduce sonido.

```mermaid
flowchart LR
  S[Sensor de pasos] --> T[StepTracker<br/>hoy, total, tope por día]
  D[Botón +1.000] --> T
  T --> H[(Historial SQLite)]
  T -- pasos nuevos --> E[ChapterEngine<br/>azar, fijos, canjes, llegar, entrar]
  E -- eventos --> M[momentsFor<br/>carteles, fin, llegada, diálogo, cierre]
  M --> P[Pantallas]
  E --> MU[MusicController<br/>tema de la etapa]
  E -- monedas --> W[Wallet<br/>saldo, bonos, avisos]
  W --> SH[Tienda del Lobo]
  SH --> E
  E -- eventos --> N[NotificationController<br/>una notificación agrupada]
  T --> G[(GameSave v6)]
  E --> G
  W --> G
```

## Etapas del Capítulo 1

| # | Etapa | Lugar | Llegar | Qué hay que juntar | Recompensa | Música |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Un paseo por el jardín | Campo de Caperucitas | — | 15 flores amarillas (fijas, una cada 100) | Ramo de flores amarillas | aventura |
| 2 | La caperuza lila | Campo de Caperucitas | — | 15 flores lilas (1 en 10 cada 50) | Caperuza de aprendiz | aventura |
| 3 | El nido del Rocanón | Árbol Mágico | 3.000 | 3 semillas de fuego (canje: 10 de agua o hielo → 1) | Pluma del Rocanón | aventura |
| 4 | El laberinto de las hormigas | Bosque Mágico | 2.000 | 6 piezas del acertijo (fijas, una cada 1.000) | Salida a la costa | aventura |
| 5 | El puerto | Muelle | 10.000 | 1 pista (1 en 100 cada 50) | Pista: "los dragones pueden calmarla" | tensión |
| 6 | La Montaña Dragón | Montaña Dragón | 15.000 | 4 ofrendas (canje: 100 gemas → 1) | Los dragones calman la tormenta | tensión |
| 7 | La casa de papá | Ciudad | 5.000 | 4 cosas para la mochila (fijas, una cada 2.000) | Mochila con insumos | aventura |
| 8 | El barco | Muelle | 5.000 | 5 bienes (botón: 20 monedas → el que falte) | El barco zarpa | aventura |

**Diálogos:** cada etapa, menos el jardín, tiene su diálogo:
1. Hada Madrina;
2. Rocanón;
3. laberinto, entre Sofía y quien juega;
4. tormenta, entre Sofía y quien juega;
5. dragones;
6. papá;
7. barco, entre Sofía y quien juega.

**Personajes animados:** Sofía saludando y Sofía caminando (en los tramos), el Hada Madrina, el Rocanón y el Lobo (en la tienda).

### Balance: simulación de 1.000 partidas con el motor real

| # | Etapa | Promedio | Suerte (10%) | Mala suerte (90%) |
| --- | --- | --- | --- | --- |
| 1 | Un paseo por el jardín | 1.500 | 1.500 | 1.500 |
| 2 | La caperuza lila | 7.194 | 5.250 | 9.200 |
| 3 | El nido del Rocanón | 14.931 | 10.800 | 18.700 |
| 4 | El laberinto de las hormigas | 8.000 | 8.000 | 8.000 |
| 5 | El puerto | 14.906 | 10.550 | 22.050 |
| 6 | La Montaña Dragón | 31.378 | 25.400 | 35.000 |
| 7 | La casa de papá | 13.000 | 13.000 | 13.000 |
| 8 | El barco | 19.166 | 13.200 | 26.100 |
| | **Capítulo completo** | **110.076** | **100.050** | **120.450** |

- Son unos 24 días y medio en promedio; 8 de cada 10 partidas terminan entre los 22 y los 27 días.
- **Esta tabla es de antes de la tanda C.** Con una sola moneda (tanda C), el barco pasa a 5.000 pasos (solo la caminata: se llega con miles de monedas y los bienes cuestan 20) y el capítulo sin tienda a **95.397** (87.350 a 103.500 en 8 de cada 10 partidas), unos 21 días. Ver la tabla nueva en `docs/diseno.md`.
- **Comprando todo lo posible en la tienda** (con el bono del día, sin el de bienvenida): 78.935 pasos en promedio, 17,5 días. Se ahorran unos 16.500 pasos, 3,7 días (17%). Ayuda más en el nido (40%) y las flores lilas (31%); en el laberinto, la casa de papá y el barco, casi nada. Los tramos de caminata (40.000 pasos) no se compran.
- Para repetir la simulación: `dart run tool/simulate.dart` (imprime las dos tablas: sin tienda y comprando todo). Un test avisa si el promedio sale del rango de 90.000 a 120.000.

### Cómo ajustar el juego
- **Textos:** todos están en `lib/data/textos.dart`. Ahí están los de pantallas, historia, diálogos, etapas, objetos, el Lobo, las notificaciones y los créditos, ordenados por etapa. `{nombre}` se reemplaza por el nombre de quien juega, y `{chico|chica|neutro}` por la variante de género.
- **Números e ids:** en `lib/data/chapter1.dart`. Ahí también están el tope de pasos por día, el volumen y el fundido de la música, y la sección "Monedas y Tienda del Lobo" (monedas por tirada, bonos y precios).
- **Tests:** verifican que todo lo que pide una etapa tenga cómo aparecer, que no haya textos vacíos, que los diálogos usen personajes que existen, que todo cambio de lugar tenga su tramo y que las variantes de género estén bien escritas.
- **No cambiar los `id` ni agregar etapas antes de otras** sin convertir la partida vieja en `lib/logic/game_save.dart`. Si cambia lo que se guarda: subir la versión de la partida, convertir la vieja y sumar un test con una partida real de la versión anterior.

## Dibujos, música y tipografías

- **Dibujos:**
  - Los originales van en `arte/objetos/`, `arte/personajes/` y `arte/lugares/`; `arte/` no va a git.
  - `python3 tool/convert_art.py <ids>` los pasa a WebP con transparencia. Los GIF salen animados.
  - `dart run tool/check_art.dart` lista los que faltan.
  - **Moneda de oro (tanda C):** se sacó `assets/items/moneda_oro.webp`. El original sigue en `arte/objetos/moneda_oro.jpeg`: si se corre `convert_art.py` sin ids, vuelve a aparecer el WebP (y `check_art.dart` lo marca como sobrante).
  - **Lobo y tienda (1.2.0):** `arte/personajes/lobo.jpeg` y `lobo_animado.gif` (con `convert_art.py`), y `arte/fondos/tienda.jpeg` → `assets/backgrounds/tienda.webp` (con `cwebp`, a mano).
  - **Faltan 3 recompensas:** salida a la costa, tormenta calmada y barco zarpa. En su lugar se ve un ícono genérico. El ramo de flores amarillas y la pluma del Rocanón llegaron el 24 nov.
  - Las imágenes de lugar para las llegadas son opcionales: sin ellas se ve el fondo de la etapa.
- **Música:** los originales están en `arte/musica/` y los loops se arman con `python3 tool/make_loops.py`.
- **Tipografías** (incluidas en la app, funcionan sin conexión):
  - Luckiest Guy para títulos, logo, lugares y "Continuará...", con licencia Apache 2.0.
  - Nunito (400, 700 y 800) para textos, diálogos, botones y números, con licencia SIL OFL 1.1.
  - Las licencias se ven en Créditos → "Ver las licencias".
- **Peso en la app:**

  | Qué | Peso |
  | --- | --- |
  | Personajes (con los animados) | 3,9 MB |
  | Música | 2,2 MB |
  | Fondos (con la tienda) | 1,2 MB |
  | Objetos | 640 KB |
  | Tipografías | 640 KB |

## Estructura del código

```
lib/
  main.dart, app.dart        arranque, tema y ciclo de vida (pasos, música, avisos)
  data/
    textos.dart              TODOS los textos visibles
    chapter1.dart            números, ids, dibujos y música del capítulo
  logic/                     Dart puro, sin Flutter (todo testeado)
    step_state.dart          pasos de hoy, total, última lectura y su hora
    step_tracker.dart        lecturas → pasos (reinicio, día, tope por día)
    step_history.dart        semana, mes por semanas y meses
    chapter.dart             modelo: objetos, etapas, personajes, textos
    chapter_progress.dart    etapa, pasos, inventario, garantía, "entró"
    chapter_engine.dart      pasos → tiradas, objetos, canjes, etapas, eventos
    game_save.dart           partida v7 (+ nombre, género, intro, avisos, monedas) y conversiones
    story.dart               líneas de diálogo, {nombre} y variantes de género
    music.dart               qué tema suena en cada momento
    wallet.dart              monedas, bono del día, bono de bienvenida, avisos
    shop.dart                Tienda del Lobo: precios, qué se vende, comprar
    notification_summary.dart junta los eventos en una notificación
  services/
    step_sensor.dart         sensor (pedometer) y permiso
    game_storage.dart        partida en shared_preferences
    step_history_storage.dart historial en SQLite (sqflite)
    music_player.dart        just_audio con fundidos, modo silencio, preferencia
    system_notifier.dart     notificaciones (flutter_local_notifications) y preferencia
  ui/
    game_flow.dart           portada → presentación → intro → juego
    title_screen.dart, story_screens.dart
    presentation_screen.dart nombre, género y avisos (también para partidas viejas)
    main_screen.dart         pestañas "Juego" y "Mis pasos"
    home_screen.dart         pantalla del juego y cola de momentos
    dialogue.dart            diálogo tipo historieta
    arrival.dart, ending.dart, credits_screen.dart
    notices.dart, found_item.dart, stage_done.dart, bag.dart
    coins.dart               saldo y aviso de monedas
    shop_screen.dart         Tienda del Lobo
    my_steps_screen.dart     gráficos, "Silenciar música" y "Avisos en el celular"
    notification_controller.dart  cuándo mandar la notificación
    music_controller.dart    decide la música según la pantalla y la etapa
    step_controller.dart     une sensor, lógica, historial y guardado
    theme.dart               tipografías y texto con contorno
tool/  simulate.dart, convert_art.py, check_art.dart, make_loops.py
test/  333 tests
```

El código de la app tiene unas 7.700 líneas de Dart, y los tests unas 4.500.

**Paquetes**

| Paquete | Para qué |
| --- | --- |
| `pedometer` | Leer el sensor de pasos |
| `permission_handler` | Pedir el permiso y abrir los Ajustes |
| `shared_preferences` | Guardar la partida y la preferencia de música |
| `sqflite` | Historial de pasos por día |
| `just_audio`, `audio_session` | Música en loop con fundidos y pausa en llamadas |
| `url_launcher` | Abrir el blog desde los créditos |
| `flutter_local_notifications` | Notificaciones del celular (pide desugaring en Gradle) |
| `fake_async` | Probar las esperas de las notificaciones (solo en los tests) |
| `material_ui` | Widgets de Material |
| `flutter_launcher_icons` | Generar el ícono (solo al desarrollar) |

**Guardado:**
- **Partida:** clave `game_save`, versión 7. Guarda los pasos (con la hora de la última lectura), la etapa, el inventario, la garantía, lo conseguido para la bolsa, si ya se "entró" a la etapa, el nombre y el género de quien juega, si se vio la introducción, si ya se preguntó lo de los avisos y la billetera (monedas, último bono del día, bono de bienvenida cobrado y avisos sin ver).
- **Historial:** `pasos.db`.
- **Música silenciada:** `music_muted`.
- **Notificaciones activadas:** `notifications_enabled`.

**Partidas viejas:**
- v1 y v2: se rehacen con el total de pasos.
- v3: el jardín cuenta como hecho.
- v4: si estaba en el nido o el laberinto, el tramo nuevo cuenta como caminado.
- v5 (app 1.0.0 y 1.1.0): queda todo igual y recibe el bono de bienvenida, una sola vez. Hay tests con una partida 1.1.0 real.
- v6 (1.2.0) y anteriores: las monedas de oro del inventario pasan a la billetera, 1 a 1, y se borran como objeto (también de la bolsa). Hay tests con una partida v6 real en el barco y con una v5 de la 1.1.0.
- Sin nombre, sin género o sin la pregunta de los avisos: Sofía lo pregunta la próxima vez.

## Android

- **Identificador:** `ar.gramonia.rpg`. **Nombre visible:** "Gramonia" debajo del ícono (el largo se corta); "Caminando por Gramonia" dentro de la app.
- **Versión de debug:** es otra app, `ar.gramonia.rpg.debug` ("Gramonia DEV"), con su propia partida. Se instala al lado de la de release sin pisarla.
- **Permisos:** `ACTIVITY_RECOGNITION` (más el de Google para Android 9 o anterior) y, desde la 1.2.0, `POST_NOTIFICATIONS`, que se pide recién al activar los avisos. No usa GPS ni internet, y no tiene servicio en segundo plano: los pasos llegan mientras Android no cierre la app.
- **Ícono de las notificaciones:** `res/drawable/ic_notification.xml` (una mochila).
- **Abrir links:** el manifest permite consultar apps que abran links `https`, para el link de los créditos.
- **`MainActivity.kt`:** responde si el celular está en modo silencio (canal `gramonia/sonido`).
- **Firma:** el release se firma con la keystore propia, leída de `android/key.properties` (fuera de git). Si falta, el release falla a propósito: nunca sale firmado con debug.
- **Tamaño del APK de release (1.1.0):**
  - universal: 61,9 MB;
  - solo para 64 bits (`--split-per-abi`, el que usa el Redmi 13C): 27,2 MB.
  - La 1.2.0 suma el Lobo animado (600 KB), la tienda y la librería de notificaciones.

## Entorno de desarrollo

- Devcontainer con Ubuntu 24.04, Flutter estable, JDK 17 y Android SDK sin Android Studio.
- El Dockerfile instala también `webp`, `python3-pil`, `python3-numpy`, `python3-scipy` y `ffmpeg`, para los dibujos y la música.
- **Volúmenes que sobreviven a reconstruir el contenedor:** `.gradle`, `.pub-cache`, `.claude` y `.android`.
- **Clave de debug:** está en el volumen `.android`, con copia en `.devcontainer/android-keys/` (fuera de git). Sin la misma clave, el celular no acepta actualizaciones de la app.

## Probar en el celular

**Instalar el APK sin modo desarrollador**
1. Generarlo:
   - para probar: `flutter build apk --debug`;
   - para repartir: `flutter build apk --release --split-per-abi`, y usar el `arm64-v8a`.
2. Copiarlo al celular y abrirlo desde la app Archivos. Permitir "instalar apps desconocidas".
3. Se instala encima y conserva la partida, siempre que esté firmado con la misma clave.

**Correr con `flutter run` por WiFi:** `adb pair IP:PUERTO CÓDIGO`, `adb connect IP:PUERTO`, `adb devices` y `flutter run`.

**Particularidades del Redmi 13C**
- El chip manda los pasos en tandas de 5 a 10, así que el contador sube a saltos.
- Xiaomi cierra apps en segundo plano. No se pierden pasos: se suman al volver a abrir la app.

**Pruebas hechas en el Redmi**

| Prueba | Resultado |
| --- | --- |
| Permiso, lecturas del sensor y suma de pasos | ✅ |
| Cerrar y volver a abrir conserva el total | ✅ |
| Reiniciar el celular | ✅ |
| Etapas, carteles, llegadas, diálogos, música, historial (1.0.0 y 1.1.0) | ✅ |
| Actualizar de la 1.1.0 a la 1.2.0 sin perder nada, con el bono de bienvenida | ⏳ Pendiente |
| Pregunta del género y de los avisos al abrir una partida vieja | ⏳ Pendiente |
| Barco: botón "Comprar bien", aviso de monedas que faltan, monedas de oro pasadas a la billetera | ⏳ Pendiente |
| Bono del día (y que no se repita al reabrir) | ⏳ Pendiente |
| Tienda del Lobo: comprar, sin monedas, completar etapa comprando | ⏳ Pendiente |
| Notificaciones: permiso, interruptor, una sola agrupada, con pantalla apagada | ⏳ Pendiente |
| Avisos de 6 segundos y la "x" | ⏳ Pendiente |
| APK de release de la 1.2.0 | ⏳ Pendiente |

## Pendientes

### 🔴 Antes de repartir la 1.2.0

1. **Subir los commits y el tag:** `git push` y `git push origin v1.2.0`.
2. **Probar en el celular la actualización desde la 1.1.0:** instalar el APK de release de la 1.2.0 encima de la 1.1.0 y revisar que queden los pasos, la etapa, la bolsa y el historial, que aparezca el bono de bienvenida una sola vez y que Sofía pregunte el género.
3. **Probar las notificaciones en el Redmi** con la pantalla apagada y caminando de verdad. El ahorro de batería de Xiaomi puede cortarlas: conviene repetir en el README cómo sacar la app del ahorro de batería.
4. **Generar el APK de release** (`flutter build apk --release --split-per-abi`) y probarlo: la compilación optimizada de la 1.2.0 nunca se corrió.

### 🟠 Conviene resolverlo

5. **Faltan 3 dibujos de recompensas:** salida a la costa, tormenta calmada y barco zarpa. Hoy muestran un ícono genérico en la ventana de fin de etapa.
6. **Revisar con Regi** los textos nuevos: el Lobo, la pregunta del género y sus variantes.
7. **El barco ya no pide caminar más allá del tramo** (tanda C): se llega con miles de monedas y los bienes cuestan 20. Si se quiere que vuelva a durar, subir `goodsPrice` en `chapter1.dart` (ver las pruebas con 1.200 y 3.000 en `docs/diseno.md`).

### 🟢 Puede esperar

- **Notificaciones con la app abierta:** hoy solo llegan en segundo plano. Si se quieren también con el juego a la vista, es un cambio chico.
- **Servicio en primer plano** para contar pasos aunque Android cierre la app (con una notificación fija). Es un cambio grande.
- **Modo silencio:** si se cambia con el juego abierto, se nota recién al volver a abrir la app.
- **Pasos con la app cerrada:** cuentan para el día en que se abre la app. El gráfico de "Mis pasos" puede mostrar ese día con un número grande.
- **`pedometer`:** avisa que una versión futura de Flutter no lo va a aceptar (M4).
- **Desinstalar borra la partida (M5):** el backup automático de Android no está probado.
- **Accesibilidad:** los dibujos no tienen descripción para el lector de pantalla (B5).
- **Código:** `home_screen.dart` tiene unas 900 líneas, y `StepState` choca de nombre con un widget de Material (B3, B4).

## Próximos pasos sugeridos

1. Resolver la lista "Antes de repartir la 1.2.0", en ese orden.
2. Revisar los textos de `lib/data/textos.dart` con Regi.
3. Mejoras de la tienda (que ayuden a conseguir más objetos).
4. Imágenes (o GIF) de los lugares para las pantallas de llegada.

## Historial de commits

| Commit | Qué se hizo |
| --- | --- |
| `7aa5d92` | App vacía de Flutter para Android y diseño movido a docs/ |
| `a2f393d` | Lógica de pasos en Dart puro con tests |
| `42965aa` | Guardado de los pasos y dependencias de sensor y permisos |
| `f83b05c` | Sensor de pasos, permiso y controlador con log de lecturas |
| `257e494` | Pantalla de pasos con avisos de permiso y botón de debug +1.000 |
| `f916495` | Devcontainer con Android 37 y las herramientas que pide Gradle |
| `0db81c6` | Diseño sin combate |
| `0692fdf` | Datos del capítulo 1 |
| `7dd9766` | Motor de etapas |
| `2ad51b2` | Guardado de la partida con etapas e inventario |
| `d89837f` | Los pasos reales y el botón de debug avanzan las etapas |
| `910f23f` | Pantalla de etapas |
| `5600fda` | Clave de debug y vinculación de adb en un volumen |
| `d8c3f5b` | Informe del estado del proyecto |
| `36842bd` | Diseño de 100.000 pasos |
| `2430bdd` | Capítulo de 100.000 pasos |
| `6d7e833` | Simulación con el motor real |
| `8b92d59` | La herramienta de simulación puede usar print |
| `c63ccd0` | Informe actualizado al capítulo de 100.000 pasos |
| `bde3d5e` | Fondos ilustrados por etapa, paneles e ícono |
| `138917f` | Caminatas entre etapas |
| `7c8a3e2` | Dibujos, bolsa, ventana de fin de etapa y jardín |
| `ef93e6f` | Historial de pasos por día y pestaña "Mis pasos" |
| `b0ac352` | Todo cambio de lugar es un tramo de caminata |
| `b1599f5` | Pantalla de llegada con "Entrar" |
| `fc09848` | Personajes animados |
| `4609b01` | Sofía caminando en los tramos |
| `6df3a69` | El ave se llama Rocanón |
| `a80dc9c` | Todos los textos en textos.dart, con el estilo de los cuentos |
| `d071291` | Portada |
| `190ccd0` | Presentación con el nombre |
| `c858a8a` | Introducción |
| `7a81a2b` | Diálogos entre etapas |
| `118f19a` | Cierre "Continuará..." |
| `89bf201` | Créditos |
| `1d15f2e` | Dibujo de la flor amarilla |
| `0181acb` | Llegada con el fondo de la etapa |
| `e3d1b92` | Música |
| `12e75e5` | Tipografías |
| `7f46c40` | Tope de pasos por día (auditoría A2) |
| `6137358` | Nombre de la app en el celular: Caminando por Gramonia |
| `0fad872` | Debajo del ícono, el nombre corto: Gramonia |
| `78034c7` | Firma de release con la keystore propia (auditoría A1) |
| `b9863a3` | README: Capítulo 1 con 8 etapas y unos 110.000 pasos |
| `1870e55` | Versión 1.1.0 (código 2), tag `v1.1.0` |
| `59664c7` | `docs/` deja de estar en git |
| `cd99080` | Devcontainer: la configuración de Claude Code en su volumen |
| `eaf987d` | La versión de debug es otra app: "Gramonia DEV" |
| `13a93ea` | Licencia |
| `feeea5f` | Monedas, bonos y Tienda del Lobo (1.2.0, tanda A) |
| `9a2d2de` | Monedas por tirada: de 6 a 25 |
| `3dae542` | Notificaciones, avisos de 6 segundos y género (1.2.0, tanda B), tag `v1.2.0` |
