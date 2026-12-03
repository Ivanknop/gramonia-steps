# Qué probar en el celular (1.3.0)

Hay dos apps distintas, y cada una sirve para probar cosas distintas:

- **App de release** ("Gramonia Steps"): es la que usa la gente. Se instala encima de la 1.2.1 y usa la partida real. No tiene botones de debug.
  `bash tool/build_apk.sh release` → `apk/app-gramonia-steps-1.3.0-release.apk`
- **App de debug** ("Gramonia Steps DEV"): es otra app, que queda al lado de la de release y tiene su propia partida, que empieza de cero. Tiene los botones "+1.000 pasos" y "+10.000 pasos".
  `flutter run` (la instala sola), o `bash tool/build_apk.sh debug` → `apk/app-gramonia-steps-debug.apk`

La app de debug **no sirve para probar la actualización**: nunca ve la partida real.

## A. Actualización (app de release, encima de la 1.2.1)

Antes de instalar, anotar o sacar captura de: pasos totales, etapa, bolsa, monedas e historial de "Mis pasos".

- [ ] Se instala encima sin desinstalar (si dice "paquete no válido", el APK no se armó con `tool/build_apk.sh`).
- [ ] Se conservan los pasos totales y los de hoy.
- [ ] Se conserva la etapa y su progreso.
- [ ] Se conserva la bolsa.
- [ ] Las monedas pasan a ser piedritas, con la misma cantidad.
- [ ] Se conserva el historial de "Mis pasos".
- [ ] Se conservan el nombre, el género y las preferencias (música, avisos).
- [ ] Si la partida ya había zarpado: al abrir se ve el comienzo del capítulo 2.
- [ ] Al día siguiente, los pasos siguen contando con la app cerrada.

## B. Recorrido completo (app de debug)

### Capítulo 1 y el paso al 2

- [ ] Partida nueva: nombre, género, intro.
- [ ] Con "+10.000" llegar hasta que el barco zarpa.
- [x] Al zarpar: "Continuará...", créditos, título del capítulo 2 (con su portada) e intro.
- [x] La portada del juego pasa a "Navegando por Gramonia" con la portada del capítulo 2.
- [x] Las monedas ahora se llaman caracolas y son las mismas.

### Capítulo 2, etapa por etapa

En cada una mirar: el fondo, el diálogo al llegar (personaje y textos), la tarjeta con lo que hay que juntar, que los objetos salgan, la recompensa y el texto de fin de etapa.

- [x] **1. Hacia la Isla Roja:** tramo corto (3.000), peces para el delfín, entrega de los peces, recompensa "delfín amigo".
- [x] **2. El mapa de las Islas Arcoíris:** Cape-Lobos, regalo, los 5 rincones de la Isla Roja, recompensa del mapa.
- [x] **3. La Isla Naranja:** tramo de 10.000, enanos naranjas, hongos luminosos.
- [x] **4. La Isla Amarilla:** tramo de 14.000, esqueletos, huesitos.
- [x] **5. La Isla Celeste:** tramo de 40.000 con la **parada de la Isla Verde** (se ve el dibujo, la cruz pasa por ese punto del mapa y los pasos siguen contando), duendecillos, notas.
- [x] **6. La Isla Azul:** tramo de 10.000, los 6 animales azules, recompensa del paseo por la selva.
- [x] **7. La Isla Violeta:** tramo de 14.000, sirenahadas y princesa, conchas que se canjean (15 → 1 perla), 3 perlas.
- [x] **8. La última travesía:** tramo de 4.000, la tormenta, olas, "La Isla Negra a la vista".
- [x] El cierre: "El bote se hundió… ¿Dónde estará Mututu?" y los créditos.

### En el mar

- [x] En los tramos, el mapa con la cruz avanzando.
- [x] Al llegar a cada isla, la pantalla de llegada.
- [x] Los pasos que sobran al completar una etapa no pasan a la siguiente (empieza de 0), pero siguen en el total.
- [x] **El delfín** (desde la etapa 2): junta peces en el mar; con 20, "Alimentar" adelanta el tramo 1.000 pasos.
- [x] Cuando no sale un pez, a veces sale una caracola.

### Lo nuevo del 3 dic (noche): probar con un APK nuevo

Probado el 3 dic con el APK de las 18:24, que todavía no traía esto:

- [ ] Los textos nuevos: el pergamino y la despedida de los Cape-Lobos, el refugio de los esqueletos, el cartel de la Isla Verde, el pueblo sabio (Isla Azul) y las disculpas de la princesa con las letras del bote.
- [ ] En la tormenta (etapa 8) la tienda no abre, ni en el tramo ni para los peces, y el Lobo-Caballito dice por qué.
- [ ] En los tramos se ve el barco navegando.

### Portada

- [ ] Desde el juego y desde "Mis pasos", el botón "Portada" (abajo) lleva a la portada, y "Seguir caminando" vuelve donde estaba.
- [ ] El botón de atrás del celular, desde el juego, la intro o la presentación, también va a la portada. En la portada, sale de la app.
- [ ] Si había carteles o una ventana de fin de etapa esperando, siguen ahí al volver.

### Reiniciar el juego (solo en la app de debug)

- [ ] En la app de release **no** aparece.
- [ ] Abajo de todo en "Mis pasos": "Reiniciar el juego". Pregunta antes; con "No, seguir jugando" no pasa nada.
- [ ] Con "Sí, borrar todo": va a la portada, y al empezar aparece la presentación de Sofía, en el capítulo 1, con 0 pasos y sin historial.
- [ ] Después de reiniciar, caminar un poco: se suman solo los pasos nuevos (no los de antes del reinicio).

### Tiendas

- [x] **Tienda del Lobo-Caballito** (pestaña "Para la etapa"): vende lo que falta de la etapa y peces mientras se navega; "Comprar 10".
- **Pestaña "Para Sofía": desactivada por ahora** (`forSofiaShopOpen`). Probar que no aparece en la tienda ni en "Mis pasos":
  - [ ] La tienda no tiene pestañas: se ve directamente lo de la etapa.
  - [ ] En "Mis pasos" no está la sección "Para Sofía".
- Cuando se vuelva a abrir:
  - [ ] Cada caperuza aparece al llegar a la isla de su color.
  - [ ] Con otra caperuza, Sofía cambia en los diálogos, en la caminata y preocupada (en el barco no se la ve).
  - [ ] Navidad (con nieve) y Halloween (con murciélagos) cambian los colores.
  - [ ] Canciones.
  - [ ] Lo comprado se puede elegir desde "Mis pasos".
- [ ] El bono del día da caracolas en el mar y piedritas en el capítulo 1.

### Misión del día y racha

- [ ] La tarjeta "Caminá N pasos hoy" (entre 2.000 y 4.000).
- [ ] Cuentan los pasos de antes de abrir la app (probarlo con pasos reales: caminar con la app cerrada y después abrirla).
- [ ] El aviso del premio al cumplirla.
- [ ] La racha en la tarjeta y en "Mis pasos"; al día siguiente sube, y si un día no se cumple, vuelve a 0.
- [ ] Cada 7 días seguidos, la misión especial de 6.000 (esta lleva una semana: dejarla corriendo con la app de release).

### Mis pasos

- [ ] Con ‹ se ven las semanas, meses o grupos de 6 meses anteriores, hasta el primer día guardado; › vuelve. Al cambiar de pestaña vuelve al presente.

### Bolsa

- [ ] Muestra el capítulo actual.
- [ ] El botón para ver lo juntado en el capítulo 1.
- [ ] "Ver el final" del capítulo 1.

### Segundo plano y notificación

- [ ] Con los avisos activados en "Mis pasos": una sola notificación que se va actualizando con lo conseguido (objetos, canjes, paradas).
- [ ] Con los avisos desactivados: no aparece nada.
- [ ] Con el ahorro de batería en "Sin restricciones", los pasos siguen contando con la app cerrada.

## C. Antes de publicar

- [ ] Revisar con Regi los textos provisorios (lista en `docs/pendientes.md`).
- [ ] Revisar las notas de la release: `docs/release-1.3.0.md`.
- [ ] Push, APK de release y subirlo a GitHub (pasos en `docs/pendientes.md`).
