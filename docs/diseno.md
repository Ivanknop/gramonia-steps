# Gramonia RPG – Capítulo 1: La pluma del Rocanón

Diseño del 22 nov 2026 (Iván). Documento vivo: los nombres y números son una propuesta para revisar.

Cambios del 22 nov 2026:
- Se saca el combate. Cada etapa se completa juntando objetos que se consiguen caminando.
- El capítulo pasa a durar unos 100.000 pasos (unas 3 semanas a 4.500 pasos por día). Los objetos aparecen con azar, con objetos fijos, con canjes y con tramos de viaje.

Cambios del 23 nov 2026:
- Nueva etapa 1, **Un paseo por el jardín**: Caperucita, todavía sin caperuza, junta 15 flores amarillas (una fija cada 100 pasos, 1.500 en total). Al terminarla llega la mariposa con el mensaje del Hada Madrina. Las demás etapas corren un número: el capítulo pasa a tener 8.
- Las partidas guardadas antes de este cambio dan el jardín por hecho y siguen en la etapa en que estaban (partida versión 4).
- Dibujos de objetos, recompensas y personajes; cartel grande al encontrar un objeto, bolsa y ventana de fin de etapa (ver "Avisos").

Cambios del 23 nov 2026 (revisión 1.0.0, tanda 1):
- Todo cambio de lugar es un tramo de caminata. Nuevos: casa de la abuelita → Árbol Mágico (3.000 pasos) y Árbol Mágico → laberinto del Bosque Mágico (2.000). El jardín y la casa de la abuelita son el mismo lugar: sin tramo. El capítulo pasa a unos 110.000 pasos.
- Ya no está la pantalla de unos segundos "Caminando hasta…": la caminata es siempre un tramo de verdad.
- Las partidas guardadas en el nido o el laberinto dan el tramo nuevo por caminado (partida versión 5).
- Historial de pasos por día y pestaña "Mis pasos".

Cambios del 23 nov 2026 (revisión 1.0.0, tanda 2):
- El ave se llama Rocanón. La protagonista es Sofía, niña humana de la Ciudad y aprendiz de Caperucita. Lugares como en los cuentos: Campo de Caperucitas y la Ciudad (casa de papá). El Hada Madrina vive en la Flor, en el Prado de las Hadas.
- Portada, presentación (Sofía pregunta el nombre de quien juega y lo usa en los diálogos), introducción (Mututu despierta), diálogos tipo historieta al entrar a cada etapa (menos el jardín), cierre "Continuará..." con la Isla Negra y créditos.
- Todos los textos están en `lib/data/textos.dart`.

Cambios del 24 nov 2026 (versión 1.2.0, tanda A):
- Monedas, bono del día, bono de bienvenida y Tienda del Lobo (ver "Monedas y Tienda del Lobo").
- La partida guardada pasa a la versión 6. Las de la 1.1.0 (versión 5) se convierten sin perder nada y reciben el bono de bienvenida una sola vez.

Cambios del 24 nov 2026 (tanda C):
- **Una sola moneda.** El barco deja de usar monedas de oro como objeto. Los bienes se compran con las monedas de la billetera, 20 cada uno, con el botón "Comprar bien" de la etapa (y en la Tienda del Lobo, al mismo precio). Donde salían monedas de oro (1 en 10 cada 50 pasos), ahora sale 1 moneda a la billetera.
- Partida versión 7: las monedas de oro que hubiera en el inventario pasan a la billetera, 1 a 1, y se borran como objeto (también de la bolsa).
- Después de la presentación (y una vez al abrir una partida vieja), Sofía pregunta si avisar en el celular.

Cambios del 24 nov 2026 (versión 1.2.0, tanda B):
- Notificaciones del celular al conseguir objetos y al pasar de etapa (ver "Avisos").
- Los avisos de adentro del juego duran 6 segundos y tienen una "x".
- En la presentación, Sofía pregunta si quien juega es chico o chica (o "prefiero no decir"). Las partidas de antes lo responden una vez al abrir.

Cambios del 28 nov 2026 (versión 1.2.1):
- La caperuza lila pide **10 flores lilas** (antes 15). En la Tienda del Lobo siguen a 300 monedas: el primer precio pasa a ser para "10 o más". Las partidas guardadas no cambian (siguen en la versión 7); quien ya tenía 10 o más flores completa la etapa con el próximo paso y las que sobran quedan en la bolsa.
- En el Muelle, Sofía está preocupada (dibujo nuevo) y una línea nueva del diálogo insinúa al viejo marinero. La pista insinúa a los dragones sin nombrarlos.
- Mapa: durante una caminata, una cruz roja sobre el mapa del fondo marca por dónde va Sofía (ver "Mapa").
- Dibujos nuevos de las recompensas "Salida a la costa" (el pasadizo del laberinto) y "Los dragones calman la tormenta" (el soplido).
- Los textos que cambiaron están juntos en `lib/data/textos.dart`, en "REVISAR CON REGI (1.2.1)".

Cambios del 2 dic 2026:
- **Montaña Dragón:** los dragones piden las 4 ofrendas, pero ya no cambian gemas: el Lobo cambia 100 gemas por una ofrenda. En esta etapa la Tienda del Lobo no vende ofrendas: vende gemas, a 50 monedas cada una. Al comprar la gema número 100, el canje se hace enseguida. Las ofrendas siguen saliendo al azar, y las gemas y las monedas, caminando.
- La tarjeta de la etapa solo dice "Los dragones piden 4 ofrendas." En el diálogo, Sofía cuenta que el Lobo cambia gemas por ofrendas.
- Al entrar a la tienda, cuando hay algo para vender, el Lobo dice: "Puedo ayudarte con unas pocas monedas a cambio." (reemplaza los saludos al azar).
- **Comprar 10:** en la tienda, si a un objeto le faltan 10 o más (gemas para el canje, flores), hay un botón "Comprar 10" al precio de 10 sueltos. El número está en `shopBulkCount`. El Lobo dice "10 de una vez. Trato hecho."
- La cruz del mapa pasa a la portada: marca dónde está Sofía según la partida. En el fondo del juego ya no hay cruz.

Cambios del 2 dic 2026 (versión 1.3.0, tanda A: varios capítulos):
- **Los pasos que sobran ya no pasan.** Al completar una etapa (o un capítulo), los pasos que sobran de esa lectura quedan en el total y en "Mis pasos", pero no cuentan para lo que sigue: la etapa nueva empieza de 0. Un salto grande completa como mucho una etapa. Las partidas muy viejas que se rearman desde el total de pasos (versiones 1 y 2) siguen pasándolos, para no perder etapas. La simulación del capítulo 1 no cambia (avanza de a 50 pasos y todo es múltiplo de 50).
- **Varios capítulos.** Al zarpar el barco se ve el cierre de siempre ("Continuará..." y créditos) y, al tocar "Volver", la pantalla de título del Capítulo 2 y su introducción. Quien ya había zarpado la ve una sola vez al abrir. Los pasos de la lectura que hizo zarpar el barco no cuentan para el capítulo 2.
- Partida versión 8: guarda el capítulo actual y el progreso de cada capítulo por separado. La billetera, el nombre, el género, las preferencias y los pasos son de toda la partida. Si el barco ya había zarpado, la partida pasa al capítulo 2, en su etapa 0 y con 0 pasos: lo caminado después de zarpar queda en el total y en "Mis pasos".
- **Bolsa:** muestra el capítulo actual. Con más de un capítulo empezado, arriba hay un botón por capítulo para mirar los objetos y recompensas de los anteriores.
- **Tienda por capítulo:** quién atiende, el fondo, el nombre de la tienda y lo que dice con el capítulo terminado son datos del capítulo (el Lobo en el 1, el Lobo-Caballito de Mar en el 2).
- Lo común a todos los capítulos (monedas, bonos, precios, música, debug) pasa a `lib/data/juego.dart`. La simulación acepta el capítulo: `dart run tool/simulate.dart cap2`.
- Debug: además de "+1.000 pasos", "+10.000 pasos".
- Para probar, el Capítulo 2 tiene por ahora solo su primera etapa (Hacia la Isla Roja: 20 peces para el delfín, 1 en 4 cada 100 pasos). El resto llega en la tanda B.

Cambios del 2 dic 2026 (versión 1.3.0, tanda B: el Capítulo 2):
- **Capítulo 2: Hacia la Isla Negra**, completo: 6 etapas, unos 100.000 pasos (ver "Capítulo 2" al final).
- **En el mar, los pasos empujan el barco.** Los tramos dicen "Navegando hasta…" y los textos lo cuentan (`TextoCapitulo.viaje`).
- **Paradas** (mecánica nueva, chica): una etapa puede tener paradas dentro de su tramo de llegar. Al pasar por sus pasos se ve una ventana con el dibujo del lugar, un texto corto y "Seguir". No frena los pasos ni pide nada; si la app estaba cerrada, se muestra al abrir. Se guarda que ya se vio (`stopsSeen`, en el progreso del capítulo). La primera: la Isla Verde.
- **Entregar lo juntado** (`Stage.handsOver`): al completar "Hacia la Isla Roja", los 20 peces se le dan al delfín y salen del inventario (en la bolsa siguen contando). Así no se canjean enseguida por regalos en la etapa 2.
- Cada capítulo tiene sus frases de la tienda: el Lobo-Caballito de Mar tiene las suyas.
- Lo nuevo del universo (islas, personajes, Caperucitas Piratas) está en `docs/universo.md`, **(a confirmar)**. `canon/` no se toca.

Cambios del 2 dic 2026 (versión 1.3.0, tanda C: tienda estética):
- La tienda (el Lobo en el capítulo 1, el Lobo-Caballito en el 2) tiene dos pestañas: **"Para la etapa"** (lo de antes, sin cambios) y **"Para Sofía"** (nueva). Ver "Tienda estética".
- Colores de caperuza, canciones y estéticas (Navidad y Halloween). Se compran una vez, quedan para siempre y se eligen en la tienda y en "Mis pasos".
- La partida sigue en la versión 8 (todavía no salió): suma `cosmetics`, que es opcional. Sin ese campo, se arranca con lo de siempre.

Cambios del 2 dic 2026 (versión 1.3.0, tanda D: misión diaria y racha):
- **Misión del día** y **racha** (ver "Misión del día y racha"). Funciona en cualquier capítulo, también durante un tramo o con el capítulo terminado.
- La partida suma `mission` (opcional, sigue en la versión 8).

Cambios del 2 dic 2026 (capítulo 2 con tramos entre islas):
- **Entre isla e isla hay un tramo de navegación:** Muelle → Roja 3.000; Roja → Naranja 5.000; Naranja → Amarilla 7.000; Amarilla → Verde 10.000; Verde → Celeste 10.000; Celeste → Azul 5.000; Azul → Violeta 7.000; Violeta → Isla Negra 2.000.
- Cada isla es su etapa: el capítulo 2 pasa de 6 a 8 etapas (la Naranja y la Amarilla, y la Celeste y la Azul, se separan). Recompensas nuevas: "Los túneles iluminados" y "Un paseo por la selva azul". La Isla Verde sigue siendo una parada, a mitad del tramo hasta la Celeste.
- Lo que se junta no cambia: el capítulo pasa de unos 100.000 a unos 150.000 pasos.
- En el primer tramo, la cruz del mapa sale del Muelle (`Chapter.startPoint`).
- Los colores de caperuza aparecen al llegar a cada isla (la roja, al llegar a la Isla Roja).

## Resumen

El Capítulo 1 lleva a la jugadora de la casa de la abuelita hasta el barco, en unos 110.000 pasos reales repartidos en 8 etapas.

- **Misión:** el Hada Madrina pide llevar una pluma del Rocanón hasta la Isla Negra para calmar la furia de Mututu.
- **Recorrido:** jardín de la abuelita → casa de la abuelita → nido del Rocanón (bosque) → laberinto de las hormigas → puerto en la costa → montaña dragón → casa de papá Caperucita → barco (en el puerto).
- **Cómo se avanza:** cada etapa pide juntar ciertos objetos. Los objetos aparecen mientras se camina: algunos al azar, otros fijos cada tantos pasos, y otros se canjean juntando objetos comunes.
- **Final:** el capítulo termina cuando el barco zarpa. Isla Negra queda para un capítulo posterior.

## Mecánicas

Las mismas reglas sirven para todos los objetos. Solo cambian el objeto y sus números.

- **Aparición al azar (cada K pasos, 1 en N):** cada K pasos se tira un número del 1 al N; si sale 1, aparece el objeto. En promedio aparece uno cada N×K pasos.
- **Garantía de mala suerte:** si pasan 3×N×K pasos sin que el objeto aparezca, en la tirada siguiente sale seguro. El contador vuelve a 0 cada vez que el objeto aparece.
- **Objeto fijo (cada M pasos):** sale uno cada M pasos, sin azar. Si son varios objetos distintos, salen en orden.
- **Canje:** al juntar X objetos comunes, se cambian solos por 1 objeto de la etapa. Si la etapa pide varios objetos distintos, el canje da el primero que falte.
- **Llegar:** toda etapa que es en otro lugar empieza con un tramo de viaje. Durante ese tramo no aparece nada. Los objetos empiezan a aparecer al llegar.
- **Fin de etapa:** cuando se juntan todos los objetos que pide la etapa, se entrega la recompensa y empieza la siguiente.
  - Los pasos que sobran no pasan a la etapa siguiente: quedan en el total y en "Mis pasos", y la etapa nueva empieza de 0 (desde la 1.3.0).
  - Un objeto de etapa que ya no hace falta deja de aparecer.
  - Los objetos comunes que sobran quedan en el inventario.
- Cuando el barco zarpa, empieza el Capítulo 2 (desde la 1.3.0), también de 0.
- No hace falta mirar el celular mientras se camina: todo se junta solo y los avisos se ven al abrir la app.

## Etapas del capítulo

| # | Etapa | Llegar | Qué hay que juntar | Cómo aparecen | Recompensa |
| --- | --- | --- | --- | --- | --- |
| 1 | Un paseo por el jardín | — | 15 flores amarillas | Fijas: una cada 100 pasos | Ramo de flores amarillas |
| 2 | Salir de la casa de la abuelita | — | 10 flores lilas | Flor lila: 1 en 10 cada 50 pasos | Caperuza de aprendiz |
| 3 | El nido del Rocanón | 3.000 | 3 semillas de fuego | Semilla de fuego: 1 en 100 cada 200 pasos. Semilla de agua o de hielo: 1 en 10 cada 50 pasos (mitad y mitad). **Canje:** 10 de agua o hielo → 1 de fuego | Pluma del Rocanón |
| 4 | El laberinto de las hormigas | 2.000 | 6 piezas del acertijo | Fijas: una cada 1.000 pasos | Salida a la costa |
| 5 | El puerto | 10.000 | 1 pista | Pista: 1 en 100 cada 50 pasos | Pista: "los dragones pueden calmarla" |
| 6 | La montaña dragón | 15.000 | 4 ofrendas | Ofrenda: 1 en 200 cada 100 pasos. Gema preciosa: fija, una cada 50 pasos. **Canje con el Lobo:** 100 gemas → 1 ofrenda. La tienda vende gemas a 50 monedas | Los dragones calman la tormenta |
| 7 | La casa de papá Caperucita | 5.000 | 4 objetos para la mochila | Fijos: uno cada 2.000 pasos | Mochila con insumos |
| 8 | El barco (en el puerto) | 5.000 | 5 bienes: madera, clavos, cuerdas, bandera pirata y ancla | Cada bien: 1 en **100** cada 100 pasos. 1 moneda a la billetera: 1 en 10 cada 50 pasos. **Botón "Comprar bien":** 20 monedas → el bien que falte | El barco zarpa: fin del capítulo |

**Ajuste aprobado en la etapa del barco** (hoy la 8; historia: desde la tanda C ya no hay monedas de oro, ver arriba). El pedido original era "cada bien 1 en 1.000" y "200 monedas". Con esos números, el barco solo tarda unos 149.000 pasos en promedio y el capítulo llega a unos 234.000 (ver la simulación). Con "1 en 100" y "20 monedas", el capítulo queda en unos 100.000.

## Monedas y Tienda del Lobo

**Desde la 1.3.0 (3 dic 2026), la moneda se llama distinto en cada capítulo:** piedritas de colores en el capítulo 1 y caracolas en el mar (capítulo 2). Es una sola billetera: lo que sobra del capítulo 1 sigue sirviendo en el mar, ya como caracolas. Cada capítulo tiene su nombre (`TextoCapitulo.moneda`, en `textos.dart`) y su dibujo (`Chapter.currencyImage`: `piedrita.webp` y `caracola.webp`, que todavía faltan; mientras, el ícono de siempre). Abajo dice "monedas" por la historia.

Los números están en `lib/data/juego.dart` (sección "Monedas y Tienda del Lobo"); el precio de los bienes del barco, en `chapter1.dart`.

- **Al caminar:** en cada tirada al azar en la que no sale el objeto, entre 6 y 25 monedas (antes 13 a 51; se bajó el 24 nov 2026 para que la tienda ayude menos). Los objetos fijos y los tramos de caminata no dan monedas. Cuando la etapa ya tiene todo lo que pide, no da más monedas.
- **Bono del día:** entre 35 y 78 monedas la primera vez que se abre la app en el día (fecha local). Se guarda el último día cobrado: no se repite al reabrir, y si se atrasa la fecha del celular tampoco. Aviso: "¡Bono del día: N monedas!".
- **Bono de bienvenida a la 1.2.0:** solo las partidas de antes (1.1.0 o anteriores), una vez: 20 monedas por cada 500 pasos ya caminados, redondeado hacia abajo (antes de la tanda C eran 10 cada 100). Queda marcado en la partida: no se vuelve a cobrar al reabrir ni al reinstalar encima. Aviso: "¡Gracias por jugar desde el principio! Recibiste N monedas para la Tienda del Lobo". Las partidas nuevas no lo reciben.
- **Tienda del Lobo:** se entra desde la pantalla del juego (la tarjeta de la tienda o el saldo de arriba a la izquierda). Vende solo los objetos que pide la etapa actual y faltan, de a uno. En la Montaña Dragón, en cambio, vende solo gemas (50 monedas cada una) para el canje de ofrendas. No vende nada durante un tramo de caminata, antes de entrar a la etapa ni después de que zarpa el barco. Si la compra completa la etapa, se festeja al volver al juego.
- **Precios**, según cuántos de ese objeto pide la etapa: 10 o más → 300 monedas (flores); de 6 a 9 → 600; menos de 6 → 1.200 (semillas de fuego, piezas, pista, cosas de la mochila). Las ofrendas no se venden.
- **Bienes del barco:** 20 monedas cada uno, con el botón "Comprar bien (20 monedas)" de la etapa: compra el primero que falte. Si no alcanza, avisa cuántas faltan. En la tienda valen lo mismo.
- El saldo se ve en la pantalla del juego, en la tienda y en la bolsa.
- **El Lobo:** como todos los Lobos de Gramonia, es guardián y habla poco. Ofrece ayuda ("Puedo ayudarte con unas pocas monedas a cambio."), comenta cada compra, avisa cuántas monedas faltan y, si se lo toca, charla.

### Cuánto dura el capítulo, con tienda y sin tienda (simulación de 1.000 partidas, 2 dic 2026)

"Sin tienda" no entra nunca a la Tienda del Lobo, pero en el barco usa el botón "Comprar bien" (es parte de la etapa, como antes el canje). "Comprando todo" compra apenas alcanzan las monedas. Los dos cobran el bono del día cada 4.500 pasos; ninguno tiene bono de bienvenida.

| # | Etapa | Sin tienda | Comprando todo | Ahorro |
| --- | --- | --- | --- | --- |
| 1 | Un paseo por el jardín | 1.500 | 1.500 | 0% |
| 2 | La caperuza lila | 4.778 | 3.310 | 31% |
| 3 | El nido del Rocanón | 14.944 | 8.882 | 41% |
| 4 | El laberinto de las hormigas | 8.000 | 7.973 | 0% |
| 5 | El puerto | 14.603 | 11.926 | 18% |
| 6 | La Montaña Dragón | 31.306 | 28.965 | 7% |
| 7 | La casa de papá | 13.000 | 13.000 | 0% |
| 8 | El barco | 5.000 | 5.000 | 0% |
| | **Capítulo completo** | **93.132** | **80.556** | **14%** |

- Sin tienda: 20,7 días a 4.500 pasos (entre 84.950 y 101.450 en 8 de cada 10 partidas). Comprando todo: 17,9 días. Ahorro: unos 12.600 pasos, 2,8 días.
- Con las gemas a 50 monedas, una ofrenda comprada cuesta hasta 5.000 monedas (antes, 1.200 la ofrenda): en la Montaña Dragón la tienda ahorra 7% (antes, 18%). Sin tienda, la etapa no cambia.
- Antes del 2 dic 2026 (ofrendas a 1.200 en la tienda): comprando todo, 77.248 pasos y 3,5 días de ahorro.
- Con 15 flores lilas (tanda C): la caperuza duraba 7.139 sin tienda y 4.953 comprando todo; el capítulo, 95.397 y 78.935.
- **El barco ya es solo su caminata (5.000 pasos):** al llegar hay miles de monedas juntadas en el camino, y los 5 bienes cuestan 100. Antes de la tanda C la etapa duraba unos 19.000 pasos.
- Si se quisiera que el barco vuelva a pedir caminar, se probaron otros precios por bien (500 partidas): con 1.200, el capítulo sin tienda sigue en 95.292 (se junta igual antes de llegar) y comprando todo pasa a 88.313; con 3.000, el barco dura 12.287 sin tienda (capítulo 103.084) y 19.689 comprando todo (capítulo 93.679).
- Antes de la tanda C (con monedas de oro y monedas por tirada de 6 a 25): sin tienda 109.611 pasos, comprando todo 84.859, ahorro de 5,5 días (23%). Con las monedas por tirada de 13 a 51, el ahorro era de 7,6 días (31%).

## Pasos por etapa: simulación de 1.000 partidas

Cada número es el total de pasos de la etapa, incluido el tramo de "llegar".
- **Suerte (10%):** solo 1 de cada 10 partidas termina más rápido que esto.
- **Mala suerte (90%):** 9 de cada 10 partidas terminan antes que esto.

**Reglas actuales (bienes 1 en 100, 20 monedas, tramos nuevos de 3.000 y 2.000), con el motor real del juego:**

| # | Etapa | Promedio | Suerte (10%) | Mala suerte (90%) |
| --- | --- | --- | --- | --- |
| 1 | Un paseo por el jardín | 1.500 | 1.500 | 1.500 |
| 2 | Salir de la casa de la abuelita | 7.194 | 5.250 | 9.200 |
| 3 | El nido del Rocanón | 14.931 | 10.800 | 18.700 |
| 4 | El laberinto de las hormigas | 8.000 | 8.000 | 8.000 |
| 5 | El puerto | 14.906 | 10.550 | 22.050 |
| 6 | La montaña dragón | 31.378 | 25.400 | 35.000 |
| 7 | La casa de papá Caperucita | 13.000 | 13.000 | 13.000 |
| 8 | El barco | 19.166 | 13.200 | 26.100 |
| | **Capítulo completo** | **110.076** | **100.050** | **120.450** |

A 4.500 pasos por día, son unos 24 días y medio en promedio: entre 22 y 27 días en 8 de cada 10 partidas. La partida más corta de la simulación fue de 89.300 pasos y la más larga de 142.150.

Antes de los tramos nuevos, el capítulo daba 105.076 en promedio (95.050 con suerte, 115.450 con mala suerte), unos 23 días.

**Con los números originales (bienes 1 en 1.000, 200 monedas), simulación preliminar** (antes de sumar el jardín; las etapas tienen la numeración vieja):

| # | Etapa | Promedio | Suerte (10%) | Mala suerte (90%) |
| --- | --- | --- | --- | --- |
| 1 | Casa de la abuelita | 7.161 | 5.250 | 9.200 |
| 2 | Nido del Rocanón | 12.086 | 7.800 | 16.100 |
| 3 | Laberinto de las hormigas | 6.000 | 6.000 | 6.000 |
| 4 | El puerto | 14.875 | 10.600 | 22.000 |
| 5 | Montaña dragón | 31.409 | 25.700 | 35.000 |
| 6 | Casa de papá Caperucita | 13.000 | 13.000 | 13.000 |
| 7 | El barco | 149.286 | 93.600 | 205.250 |
| | **Capítulo completo** | **233.817** | **176.000** | **291.700** |

**Por qué el barco tardaba tanto:** con 1 en 1.000 cada 100 pasos, cada bien sale en promedio cada 100.000 pasos. Una compra con 200 monedas también cuesta unos 100.000 pasos (una moneda cada 500). Los primeros bienes salen rápido, pero los últimos tardan cada vez más.

**Notas de la simulación**
- La tabla de las reglas actuales sale del motor real del juego: `dart run tool/simulate.dart` (1.000 partidas, semilla 2026). Hay que repetirla cada vez que se cambien números en `lib/data/chapter1.dart`.
- La tabla de los números originales salió de un script preliminar en Python, antes de programar el juego. Con el ajuste, ese script daba casi lo mismo que el motor real (103.509 contra 103.576).
- Un test (`test/logic/chapter_engine_test.dart`) verifica que 300 partidas promedien entre 90.000 y 120.000 pasos. Si un cambio de números rompe el balance, el test avisa.
- En la montaña dragón, la mala suerte (90%) da justo 35.000: es el tope que ponen las gemas. Con una gema cada 50 pasos, 100 gemas son 5.000 pasos por ofrenda. Por eso las 4 ofrendas nunca tardan más de 20.000 pasos después de llegar.

## Avisos

- **Al conseguir un objeto** (o recibirlo por un canje): aparece grande en el centro con "¡Encontraste …!". A los 6 segundos, al tocarlo o con la "x", vuela hasta la bolsa, que rebota y suma al número de nuevos.
- **Monedas** (bono del día o de bienvenida): un aviso que se cierra solo a los 6 segundos, con la "x" o con "¡Genial!".
- **Fin de etapa, llegada y diálogos** no se cierran solos (tienen historia para leer o el botón "Entrar").
- **Muchos objetos de golpe** (por ejemplo, al abrir la app después de caminar mucho): un cartel por tipo de objeto ("×15"), como mucho 3. Primero van los que pide la etapa; el resto va directo a la bolsa.
- **Gemas preciosas:** salen cada 50 pasos, así que no tienen cartel ni suman al número de la bolsa.
- **Fin de etapa:** una ventana con el personaje, la recompensa en grande y el texto final.
- **Llegada** al final de un tramo de viaje: pantalla completa con solo la imagen del lugar (animada si hay `assets/places/<id de etapa>.webp`; si no, el fondo de la etapa), el título grande "Llegaste al …" y el botón **Entrar**. Mientras no se entra, los pasos siguen sumando a la etapa y los objetos que salen esperan a que se entre para mostrar su cartel. Si se cierra la app, al volver sigue en la pantalla de llegada.

### Mapa

- La portada es el mapa de Gramonia. Con una partida empezada, una cruz roja marca dónde está Sofía: en una caminata, sale del lugar de la etapa anterior y avanza en línea recta hasta el de la etapa, según los pasos del tramo; en una etapa, está en su lugar.
- Durante un tramo de caminata, el fondo del juego también es el mapa, pero sin cruz.
- Cada etapa tiene su punto en el mapa en `lib/data/chapter1.dart` (sección "Mapa de las caminatas"), como fracción del dibujo. Para moverlo, se cambian esos dos números.

### Notificaciones del celular

- Se activan con el interruptor "Avisos en el celular" en "Mis pasos" (se guarda). El permiso de notificaciones (Android 13 o superior) se pide al activarlas, no al abrir la app. Si se niega, el interruptor queda apagado y hay un botón para ir a los Ajustes.
- Solo con el juego en segundo plano o con la pantalla apagada: con el juego a la vista ya están los avisos de adentro.
- Una sola notificación que se va actualizando: junta los objetos ("Flor lila ×7"), las llegadas y las etapas completadas. Espera 15 segundos después del primer evento para juntar lo que viene de golpe. Suena la primera vez y cada vez que se completa una etapa; si solo se suman objetos, se actualiza en silencio. Al volver al juego se borra.
- Solo llegan si Android sigue entregando los pasos con la app en segundo plano. Si la cierra (ahorro de batería de Xiaomi o Samsung, por ejemplo), no hay pasos nuevos ni notificaciones hasta abrirla.

## Género

- Después del nombre, Sofía pregunta "¿Sos chico o chica?". Respuestas: Chico, Chica o Prefiero no decir. Las partidas de antes de la 1.2.0 lo responden una vez al abrir.
- Cada texto con género tiene tres variantes: `{chico|chica|neutro}` (función `conGenero`). Cuando Sofía y quien juega van juntos, el plural sigue a quien juega: con un chico, "juntos"; con una chica, "juntas"; sin decir, "en equipo".
- Textos con variantes: la bienvenida de la presentación, "lo damos juntos/juntas/en equipo" de la introducción, "cansados/cansadas/con hambre" de papá y el saludo del Lobo.

### La pregunta de los avisos
- Después de la presentación (y una vez al abrir una partida vieja), Sofía pregunta "¿Querés que te avise en el celular cuando encontrás algo?", con "¡Sí!" y "Ahora no".
- Con "¡Sí!" se pide el permiso y se activa el interruptor de "Mis pasos". Si se niega el permiso, Sofía lo dice y queda apagado.
- Se pregunta una sola vez y queda guardado en la partida. Si los avisos ya estaban activados, no se pregunta.

## Bolsa

Todo lo conseguido en el capítulo, con la cantidad total (aunque se haya canjeado), y las recompensas aparte. Al tocar un objeto se ve grande, con para qué sirve y en qué etapa se consigue.

## Música

| Momento | Tema (assets/music/) |
| --- | --- |
| Portada, presentación e introducción | intro.ogg (Walking for Gramonia, desde el segundo 11) |
| Jardín, caperuza, nido, laberinto, papá y barco, con sus caminatas | aventura.ogg (Path Through the Ferns) |
| Puerto (tormenta) y Montaña Dragón, con sus caminatas | tension.ogg (Across the Dragon Peaks) |
| "Continuará..." y créditos | final.ogg (Tales at Twilight) |

- Loops de 40 a 60 segundos cortados en compás, con fundido cruzado en la unión (`tool/make_loops.py`).
- Fundido de 1,5 s al cambiar de tema; si el tema no cambia, no se reinicia. Volumen 50%.
- Botón para silenciar en la pantalla del juego y "Silenciar música" en "Mis pasos" (la misma preferencia, guardada).
- Se pausa en segundo plano o con la pantalla apagada. Con el celular en silencio no suena (en vibración, sí).

## Tienda estética ("Para Sofía")

Lo estético **no ayuda a avanzar**: solo cambia cómo se ve o se oye. Se compra una vez y queda para siempre en la partida. Se elige qué usar desde la tienda y desde "Mis pasos". Los datos están en `lib/data/juego.dart` y los textos en `textos.dart` ("TIENDA ESTÉTICA").

- **Precios:** caperuza 1.500, canción 1.500, estética 3.000 (aprobados el 2 dic 2026; antes, 500, 600 y 1.000).
- **Colores de caperuza:** la de siempre es la lila (gratis). Hay 6 más, los del arcoíris, y cada uno aparece en la tienda al llegar a la isla de su color en el capítulo 2:
  - roja: al llegar a la Isla Roja;
  - naranja y amarilla: al llegar a cada una;
  - verde: al pasar por la parada de la Isla Verde;
  - celeste y azul: al llegar a cada una.

  Antes de eso no se ven; la tienda solo dice que hay más.
- **Dibujos por color:** todos los de Sofía con caperuza (de frente, saludando, de espaldas, caminando, preocupada) se generan con `python3 tool/caperuzas.py`. El script cambia el tono solo de la caperuza lila, conservando luces y sombras, y en las animaciones lo hace cuadro por cuadro. Solo cambian las manchas violetas grandes, así que la franja violeta de la remera queda igual. Para casos raros: máscara `arte/personajes/<id>_mascara.png`, o un dibujo hecho a mano `arte/personajes/<id>_<color>.*`, que reemplaza al generado. El juego usa el color elegido en todos lados donde aparece Sofía; sin caperuza (en el jardín) no cambia. Si falta un dibujo de un color, se ve el lila.
- **Canciones:** reemplazan a "aventura" en las etapas tranquilas y sus caminatas. La de tensión, la de la portada y la del final no cambian. Salen de `shopSongs` (`juego.dart`), con su archivo en `assets/music/tienda/`. Si el archivo no está, no se ofrecen. Por ahora la lista está vacía.
- **Estéticas:** cambian el color base de la app y suman un adorno encima. "Clásica" es la de siempre y es gratis; Navidad (rojo, con nieve que cae) y Halloween (naranja, con murciélagos) están siempre a la venta. Hay una sola activa a la vez.
- **Quien atiende** comenta cada compra estética con una línea propia: el Lobo ("Les queda bien. No digo más.") y el Lobo-Caballito ("Se ve desde lejos en el mar.").

**Precios y simulación** (`dart run tool/simulate.dart`, 2 dic 2026). Sin usar la tienda de la etapa, en el capítulo 1 se ganan unas 10.700 monedas y en el 2 unas 15.400. Con los primeros precios (caperuza 500, canción 600, estética 1.000) todo costaba 5.000 y alcanzaba para todo más de 5 veces. Con los de ahora (1.500, 1.500 y 3.000), todo cuesta 15.000 (más las canciones, cuando haya): lo estético compite con la tienda de la etapa y es una meta de verdad.

## Misión del día y racha

Cifras en `lib/data/juego.dart` (`missionRules`), textos en `textos.dart` (provisorios, para revisar con Regi).

- **Una misión por día:** "Caminá N pasos hoy". N es al azar entre 2.000 y 4.000, de a 500. Se renueva a medianoche (fecha local, igual que el bono del día). Si se atrasa la fecha del celular, no se regenera. Sale de una semilla con la fecha y se guarda en la partida: abrir y cerrar la app no la cambia.
- **Los pasos son los del día:** los mismos del historial de "Mis pasos", aunque se hayan caminado antes de abrir la app.
- **Racha:** cada día con la misión cumplida suma 1. Si un día no se cumple (o no se abre la app), vuelve a 0. Cuando la racha llega a 6, la misión del día siguiente (la séptima seguida) es sí o sí de **6.000 pasos**. Después sigue la cuenta (8, 9…), y cada séptimo día (14, 21…) vuelve a ser de 6.000.
- **Premios (provisorios):** misión común, de 30 a 60 monedas según N (30 por 2.000, 45 por 3.000, 60 por 4.000). La de 6.000, 200 monedas, con un aviso propio de festejo. Se cobran solas al cumplirse, con un aviso de 6 segundos como el del bono.
- **Dónde se ve:** una tarjeta en la pantalla del juego con la misión, su avance, el premio, la racha y cuántos días faltan para la especial; y en "Mis pasos", "Racha: N días". Si las notificaciones están activadas, la notificación del celular también avisa cuando se cumple (y suena).

**Simulación con misiones** (`dart run tool/simulate.dart cap1 --misiones`, 2 dic 2026): se camina 8.000 pasos por día y se cumplen todas las misiones. El bono del día también se cobra una vez por día, ahora cada 8.000 pasos.

| Capítulo | Sin tienda | Comprando todo | Ahorro | Monedas ganadas (sin tienda) |
| --- | --- | --- | --- | --- |
| 1, sin misiones (4.500 pasos por día) | 93.132 | 80.556 | 14% | 10.671 |
| 1, con misiones (8.000 pasos por día) | 93.287 | 80.493 | 14% | 10.899 |
| 2, sin misiones (4.500 pasos por día) | 150.690 | 126.211 | 16% | 16.040 |
| 2, con misiones (8.000 pasos por día) | 151.035 | 124.977 | 17% | 16.517 |

- "Comprando todo" sigue por debajo del 25% en los dos capítulos: no hace falta cambiar premios ni precios.
- Por cada paso, las misiones dan más o menos lo mismo que se pierde al cobrar el bono del día menos seguido (cada 8.000 pasos en vez de cada 4.500). Sirven más para caminar todos los días que para avanzar más rápido.

## Más adelante

- **Mejoras en la tienda:** mejoras que ayudan a conseguir más objetos.
- **Experiencia y niveles:** quedan para más adelante, si suman al juego.
- **Laberinto con caminos:** la idea original de elegir un camino y resolver el acertijo de las hormigas (si se falla, el camino suma pasos) puede volver como mejora de la etapa del laberinto.

## Personajes y objetos clave

Personajes:

- **Sofía:** niña humana de la Ciudad, aprendiz de Caperucita. Empieza sin caperuza. Quien juega la acompaña (sin género, con su nombre).
- **La abuelita:** teje la caperuza de aprendiz antes del viaje.
- **Hada Madrina:** la más antigua de las Hadas; vive en la Flor, en el Prado de las Hadas. Manda la misión.
- **Rocanón:** dueño de la pluma que puede calmar a Mututu. Come semillas de fuego.
- **Hormigas guardianas:** custodian el laberinto del bosque mágico.
- **Dragones:** viven en la montaña dragón; con sus alas enormes pueden calmar la tormenta. Aman las gemas preciosas.
- **Papá de Sofía:** vive en la Ciudad; ayuda a preparar la mochila antes del viaje.
- **Mututu:** está furioso en la Isla Negra y su furia causa la gran tormenta. No aparece en este capítulo.

Objetos de misión:

- **Pluma del Rocanón:** el objetivo de todo el viaje.
- **Mochila con insumos:** lo necesario para el viaje en barco.
- **El barco:** destraba el mar y el próximo capítulo.

La caperuza de Caperucita Pirata no se consigue en este capítulo: se gana al final de la saga ("una caperucita no nace, se hace").

---

# Capítulo 2: Hacia la Isla Negra

Diseño del 2 dic 2026 (Iván). Textos provisorios: "REVISAR CON REGI (cap. 2)" en `lib/data/textos.dart`. Números en `lib/data/chapter2.dart`.

## Resumen

- Sofía y quien juega salen del Muelle en el barco rumbo a la Isla Negra. Hace mucho que nadie navega más allá de la costa: antes navegaban las Caperucitas Piratas, pero ya no queda ninguna. El camino pasa por las Islas Arcoíris, una por una.
- **Los pasos empujan el barco:** el barco no tiene motor; cada paso lo hace avanzar. **Entre isla e isla hay un tramo de navegación** (como viene del capítulo 1, el capítulo puede ser largo).
- **La Pluma del Rocanón sigue siendo para Mututu:** en la Isla Violeta ayuda a calmar a las sirenahadas, pero Sofía se la queda.
- **Final:** después de la tormenta, el bote se hunde frente al muelle de la Isla Negra. "Continuará..." y créditos.
- Mismas mecánicas que el capítulo 1 (azar con garantía 3×, fijos, canjes, tramos de llegar, monedas por tirada fallida), más las **paradas** y **entregar lo juntado** (ver "Cambios").
- **El delfín:** después de ayudarlo (etapa 1), acompaña al barco. En los tramos de navegación junta peces y, con 20, "Alimentar" adelanta el barco 1.000 pasos (ver "El delfín").
- 8 etapas, unos **188.000 pasos** en promedio, alimentando al delfín cada vez que se puede (unas 6 semanas a 4.500 por día; simulación del 3 dic 2026). Música: aventura en las etapas 1 a 6, tensión en la 7 y la 8. Tienda: el Lobo-Caballito de Mar.

## Etapas

| # | id | Etapa | Navegar | Qué hay que juntar | Cómo aparecen | Recompensa |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `hacia_isla_roja` | Hacia la Isla Roja | 3.000 (Muelle → Roja) | 20 peces para el delfín (se le entregan) | Pez: 1 en 7 cada 100 | Delfín amigo (`delfin_amigo`) |
| 2 | `mapa_arcoiris` | El mapa de las Islas Arcoíris | — (sigue en la Roja) | 3 regalos para los Cape-Lobos y 5 rincones explorados | Regalo: 1 en 40 cada 100. Rincones: fijos, uno cada 3.200, en orden | Mapa de las Islas Arcoíris (`mapa_islas`) |
| 3 | `isla_naranja` | La Isla Naranja | 10.000 (Roja → Naranja) | 3 hongos luminosos para los enanos naranjas | 1 en 40 cada 100 | Los túneles iluminados (`tuneles_iluminados`) |
| 4 | `isla_amarilla` | La Isla Amarilla | 14.000 (Naranja → Amarilla) | 3 huesitos perdidos de los esqueletos amarillos | 1 en 40 cada 100 | Una noche de descanso (`noche_descanso`) |
| 5 | `isla_celeste` | La Isla Celeste | 40.000 (Amarilla → Verde 20.000, parada en la Isla Verde, Verde → Celeste 20.000) | 5 notas de canción para los duendecillos | 1 en 25 cada 100 | Escape de los duendecillos (`escape_duendecillos`) |
| 6 | `isla_azul` | La Isla Azul | 10.000 (Celeste → Azul) | 6 animales azules vistos | Fijos, uno cada 2.000, en orden | Un paseo por la selva azul (`paseo_selva`) |
| 7 | `isla_violeta` | La Isla Violeta | 14.000 (Azul → Violeta) | 3 perlas de calma | Perla: 1 en 150 cada 100. Concha violeta: 1 en 6 cada 50. **Canje:** 15 conchas → 1 perla | El bote escondido (`bote_escondido`) |
| 8 | `ultima_travesia` | La última travesía | 4.000 (Violeta → Isla Negra) | 10 olas superadas | Fijas: una cada 1.500 | La Isla Negra a la vista (`isla_negra_vista`) |

**Historia de los números.** Primero eran 6 etapas (Naranja y Amarilla juntas, Celeste y Azul juntas) y unos 100.000 pasos. Para llegar a esa meta se había bajado el azar y alargado los fijos:
- "1 en N": pez 4 → 7; hongos y huesitos 50 → 40; notas 30 → 25; perla 100 → 150; concha 8 → 6.
- Fijos: rincones cada 2.000 → 3.200; animales cada 1.300 → 2.000; olas cada 1.000 → 1.500.

El 2 dic 2026, Iván sumó los tramos entre isla e isla. Cada isla pasó a ser su etapa, y el capítulo dura más (unos 150.000 pasos); lo que se junta quedó igual.

El 3 dic 2026, Iván sumó el delfín que acompaña y ayuda a navegar. Los tramos se duplicaron (menos el primero, todavía sin el delfín) y el capítulo pasó a unos 188.000 pasos. En la Isla Roja ya no salen peces (solo en el mar): se sacó el canje de 8 peces por un regalo y el regalo pasó de 1 en 60 a 1 en 40.

## El delfín

- Acompaña desde la etapa 2, después de darle los 20 peces de la etapa 1.
- **Peces, solo en el mar:** en los tramos de navegación, 1 en 4 cada 100 pasos (con la garantía de siempre, 3×). En las islas no salen. Cuando no sale el pez, caracolas (6 a 25, como en las etapas). Es el único tramo que da monedas.
- **Alimentar:** solo en un tramo (en el barco, no en las islas). Con 20 peces, el botón "Darle 20 peces" de la tarjeta del delfín los gasta y adelanta el barco 1.000 pasos. Si faltan menos de 1.000 para llegar, llega (lo que sobra no pasa a la isla). No son pasos caminados: no suman a "Mis pasos" ni tiran objetos.
- **Tienda:** desde que acompaña, el Lobo-Caballito vende peces a 300, también en el mar (cuando no vende nada más). "Faltan" cuenta los que faltan para la próxima vez que se lo puede alimentar.
- Caminando sin tienda se lo alimenta unas 10 veces por capítulo (unos 10.000 pasos menos).
- Cifras en `chapter2.dart` (`companion`), textos en `textos.dart` ("El delfín en los tramos del mar").

## Qué pasa en cada etapa

1. **Hacia la Isla Roja:** se navega hasta la Isla Roja. Un delfín acompaña al barco; se pescan peces para darle de comer y se hace amigo de viaje. En la playa, los Cape-Lobos se asustan: hace muchísimo que no ven un barco con bandera pirata y confunden a Sofía con una Caperucita Pirata.
2. **El mapa:** los Cape-Lobos dan el mapa de las Islas Arcoíris solo a quien se gana su confianza: hay que explorar la isla y llevarles regalos.
3. **Isla Naranja:** los enanos naranjas (bajo tierra) necesitan hongos luminosos para sus túneles.
4. **Isla Amarilla:** los esqueletos amarillos perdieron huesitos jugando a la pelota. Al final, una noche de descanso.
5. **Isla Celeste:** un tramo largo, con la parada en la Isla Verde, abandonada (un desierto con el muelle destruido). Los duendecillos bailarines de la Celeste de noche se quedan con los barcos: las notas de canción los entretienen.
6. **Isla Azul:** una selva de animales azules; exploración tranquila.
7. **Isla Violeta:** las sirenahadas, cómplices de Mututu, quieren romper el barco. Las perlas de calma y la Pluma del Rocanón las calman; la princesa sirenahada les da un bote escondido hace miles de años. La pluma vuelve a la mochila.
8. **La última travesía:** estalla la tormenta; hay que mantenerse a flote. Llegan a la Isla Negra y el bote se hunde.

## Cuánto dura (simulación de 1.000 partidas, 3 dic 2026, con la tienda cerrada en la tormenta)

`dart run tool/simulate.dart cap2`. "Sin tienda" no entra nunca a la tienda; "comprando todo" compra apenas alcanzan las monedas (los peces, solo en el mar). Los dos alimentan al delfín apenas pueden, cobran el bono del día cada 4.500 pasos y **empiezan el capítulo sin monedas** (en el juego se llega con lo que sobró del capítulo 1).

| # | Etapa | Sin tienda | Suerte (10%) | Mala suerte (90%) | Comprando todo | Ahorro |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Hacia la Isla Roja | 16.505 | 13.400 | 20.000 | 13.151 | 20% |
| 2 | El mapa de las Islas Arcoíris | 16.769 | 16.000 | 19.000 | 15.827 | 6% |
| 3 | La Isla Naranja | 20.248 | 13.600 | 27.900 | 17.225 | 15% |
| 4 | La Isla Amarilla | 24.216 | 17.500 | 31.800 | 20.457 | 16% |
| 5 | La Isla Celeste | 47.424 | 41.600 | 53.200 | 44.425 | 6% |
| 6 | La Isla Azul | 20.904 | 20.200 | 21.000 | 20.682 | 1% |
| 7 | La Isla Violeta | 22.723 | 18.900 | 26.500 | 17.268 | 24% |
| 8 | La última travesía | 18.614 | 18.000 | 19.000 | 18.609 | 0% |
| | **Capítulo completo** | **187.404** | **174.700** | **201.150** | **167.644** | **11%** |

- Sin tienda: 41,6 días a 4.500 pasos; 8 de cada 10 partidas entre 174.700 y 201.150. Mínimo 161.500, máximo 222.450.
- Comprando todo: 37,3 días (entre 159.850 y 175.750). Ahorro: 19.760 pasos, 4,4 días.
- Al delfín se lo alimenta unas 10 veces por capítulo (10,2 sin tienda, 11,8 comprando todo).
- Caracolas ganadas en el capítulo, sin tienda: 24.690 en promedio. Comprando todo, ahorro de 11%; con misiones (`--misiones`, 8.000 pasos por día), también 11% (20.039 pasos).
- La tienda vende lo que falta de cada etapa con los mismos precios que el capítulo 1 (también rincones y animales, a 1.200). Mientras se navega, solo peces para el delfín. **En la tormenta (etapa 8) no abre** (`Stage.shopClosed`): las olas se pasan caminando, y tampoco hay peces.
- Test de balance: `test/data/chapter2_test.dart` (300 partidas alimentando al delfín: promedio entre 180.000 y 195.000, y al menos 75% entre 172.000 y 202.000).

## Personajes nuevos

Delfín (`delfin`), Cape-Lobos (`capelobos`), enanos naranjas (`enanos_naranjas`), esqueletos amarillos (`esqueletos_amarillos`), duendecillos bailarines (`duendecillos`), sirenahadas (`sirenahadas`), princesa sirenahada (`princesa_sirenahada`) y el Lobo-Caballito de Mar (`lobo_caballito`), que atiende la tienda en el mar. En los tramos se ve el barco navegando (`barco_navega`). Los dibujos que faltan están en `docs/objetos-cap2.md`.

