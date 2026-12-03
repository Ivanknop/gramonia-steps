# Pendientes

Cosas por decidir o revisar que estaban anotadas en comentarios del código.

## Revisar con Regi (versión 1.2.1)

De `lib/data/textos.dart`, sección "REVISAR CON REGI". Son los textos que cambiaron en la 1.2.1, juntos en un solo lugar. Más abajo, cada etapa los usa por su nombre:

- `revisarFloresHada`: lo último que dice Sofía en el diálogo del Hada Madrina (etapa 2, ahora 10 flores lilas en vez de 15).
- `revisarFloresTarjeta`: la tarjeta de la etapa "La caperuza lila".
- `dialogoTormenta`: el diálogo al llegar al Muelle (etapa 5). Sofía está preocupada (dibujo nuevo, `sofia_preocupada`) y una línea nueva insinúa al viejo marinero.
- `revisarPistaMensaje`: el mensaje de la pista del viejo marinero, que insinúa a los dragones sin nombrarlos.
- Créditos: `creditosHistoriaTitulo`, `creditosHistoria` y `creditosIA`.

## Revisar con Regi (Montaña Dragón y Tienda, 2 dic 2026)

Textos nuevos en `lib/data/textos.dart`:

- `dialogoDragones`: la última línea ahora la dice Sofía: "¡Y el Lobo cambia gemas por ofrendas! Juntemos 100 gemas por cada una." (antes, los dragones daban una ofrenda por 100 gemas).
- `canjeGemas`: "El Lobo cuenta tus 100 gemas, una por una, y te da a cambio: {objeto}."
- `montana.tarjeta`: "Los dragones piden 4 ofrendas."
- `loboVende`: "Puedo ayudarte con unas pocas monedas a cambio." Reemplaza los cuatro saludos al azar del Lobo.
- `loboCompraVarias`: "{cantidad} de una vez. Trato hecho." (al usar "Comprar 10").

## Versión 1.3.0: dónde quedamos (pausa del 2 dic 2026)

### Qué está hecho

Todo en `main`, con commits, **sin push**. Pasan `flutter analyze` y los 451 tests.

- **Tanda A (`ddc057f`):** varios capítulos. Partida versión 8, migración desde la 7 y bolsa con los capítulos anteriores. Los pasos que sobran al completar una etapa o un capítulo ya no pasan a lo siguiente.
- **Tanda B (`2b950fc`):** el Capítulo 2 completo, con paradas en los tramos (la Isla Verde) y la entrega de lo juntado (los peces al delfín).
- **Tanda C (`540da45`, precios en `2ed239b`):** tienda "Para Sofía", con caperuzas de colores, canciones y estéticas. **Desactivada el 3 dic** (`forSofiaShopOpen = false` en `juego.dart`): no se ve la pestaña ni la sección de "Mis pasos". El código, los datos y los tests siguen. Para volver a abrirla: ponerla en `true`, devolver a `docs/release-1.3.0.md` el texto de abajo y probar lo de `docs/pruebas-1.3.0.md`.

  Texto para las notas de la release, cuando vuelva:

  ### 🎨 Tienda "Para Sofía"
  - La tienda ahora tiene dos pestañas: **"Para la etapa"** (como siempre) y **"Para Sofía"**.
  - **Caperuzas de colores:** roja, naranja, amarilla, verde, celeste y azul. Cada color aparece cuando llegás a la isla de ese color. Sofía la usa en todos lados.
  - **Estéticas:** Navidad (con nieve) y Halloween (con murciélagos). Cambian los colores del juego.
  - Lo de "Para Sofía" no ayuda a avanzar: es solo para que se vea lindo. Se compra una vez y queda para siempre. Lo elegís en la tienda o en **Mis pasos**.
- **Tanda D (`0787240`):** misión del día y racha.
- **Después (`e4dfea1`):** tramos de navegación entre isla e isla. El capítulo 2 pasa a 8 etapas y unos 150.000 pasos.
- **Después (3 dic):** en los tramos del mar se ve el barco navegando (`barco_navega`), y en la bolsa, "Ver el final" para los capítulos terminados.
- **Reglas:** `canon/` es intocable (`f2fd794`), y lo nuevo del universo va en `docs/universo.md`.

### Antes de publicar la 1.3.0

- [ ] Probar en el celular: lista completa en `docs/pruebas-1.3.0.md`.
- [ ] Revisar con Regi los textos provisorios (ver abajo).
- [ ] Revisar las notas de la release: `docs/release-1.3.0.md`.
- [ ] Push.
- [ ] APK: `bash tool/build_apk.sh release`. La versión ya es 1.3.0+5, así que el de 64 bits queda con código 2005. Subir los dos de `apk/` a la release de GitHub.
- [ ] **Después de publicar,** la partida versión 8 queda fija. Cualquier cambio a lo que se guarda (incluidos `cosmetics`, `mission` y los `id` de etapas y objetos del capítulo 2) va a necesitar la versión 9, con migración y test. Hasta publicar, los `id` del capítulo 2 se pueden cambiar sin migrar.

### Revisar con Regi (1.3.0)

Todo está en `lib/data/textos.dart`:

- **Capítulo 2**, sección "REVISAR CON REGI (cap. 2)":
  - la intro;
  - los diálogos de las 8 etapas, sus tarjetas, los textos de los tramos y los de fin de etapa;
  - la parada de la Isla Verde;
  - los nombres y mensajes de los objetos;
  - las recompensas;
  - el cierre ("El bote se hundió… ¿Dónde estará Mututu?");
  - lo que dice el Lobo-Caballito.
  - Prestar atención a lo nuevo: el diálogo de la Isla Azul, y las recompensas "Los túneles iluminados" y "Un paseo por la selva azul".
  - Textos de Iván del 3 dic (noche), ya puestos: el pergamino y la despedida de los Cape-Lobos (fin de la etapa 2 y tramo a la Isla Naranja), el refugio de los esqueletos, el cartel de piedra de la Isla Verde, el pueblo sabio que cuentan los animales de la Isla Azul (con "Mar Arcoíris", nombre nuevo), las disculpas de la princesa sirenahada y las letras del bote. En la tormenta la tienda no abre ("Con esta tormenta no abro. Las olas se pasan caminando.", `loboCaballitoTormenta`).
  - Se sacó del final de la Isla Violeta que la Pluma del Rocanón brilla con las perlas: ¿va en otro lado?
- **Qué piden los enanos y los esqueletos:** hongos luminosos y huesitos perdidos (provisorio).
- **Universo nuevo**, en `docs/universo.md`, todo (a confirmar):
  - las 7 islas;
  - Cape-Lobos (con guion, como en el glosario del canon), enanos naranjas, esqueletos amarillos, duendecillos bailarines, sirenahadas y su princesa, el delfín y el Lobo-Caballito de Mar;
  - las Caperucitas Piratas.

  Si se confirma, Iván lo pasa al canon (desde acá no se toca).
- **Tienda estética**, sección "TIENDA ESTÉTICA": los nombres de las caperuzas y las estéticas, y lo que dicen el Lobo y el Lobo-Caballito al vender (`loboEstetica`, `loboCaballitoEstetica`).
- **Misión y racha** (en `Strings`): "Misión del día", "Caminá N pasos hoy", "¡Misión especial de la racha!", "¡Una semana entera de misiones!…", "Racha: N días".
- **Notas de la release.**

### Dibujos y música que faltan

Los originales de `arte/` no se suben a git (`.gitignore`): no borrarlos. Los fondos del capítulo 1 están en `arte/fondos/`.

Lista completa, con nombres de archivo, en `docs/objetos-cap2.md` (✅ = ya está), y prompts para Gemini en `docs/prompts-arte-cap2.md`. `dart run tool/check_art.dart` muestra 26 que faltan (3 dic 2026); el juego anda igual, con placeholders.

- **Portada del capítulo 2 (3 dic):** `arte/fondos/portada_cap2_original.webp` venía de raphael.app, chica (480 × 864) y con marca de agua: se recortó abajo y se agrandó (`portada_cap2.png`). Si se puede, una versión más grande y sin marca. En la portada, el título pasa a "Navegando por Gramonia" (`TextoCapitulo.nombreJuego`, revisar con Regi). ¿Los créditos dicen solo Gemini?
- **Tanda del 3 dic (tarde):** fondos del mapa, intro/cierre, etapa 1 y tienda del mar; concha violeta, nota (tenía falsa transparencia) y un pez nuevo. Puntos del mapa medidos; la cruz pasa por la Isla Verde (`Stop.mapPoint`).
  - **`arte/hueso.png` no se usó:** tiene la marca "©DESIGNALIKIE" (es de un sitio de dibujos). Antes de usarlo, ver si la licencia lo permite, o hacer uno con Gemini. Además, es blanco: el huesito tendría que ser amarillo.
  - **El pez nuevo es muy chico** (164 × 148): se ve algo borroso. El anterior quedó en `arte/descartes/pez_plano.jpeg`.
  - **Estilo:** la concha, la nota y el pez son de dibujo plano, no de lápiz de color como el resto.
  - **En el fondo de la tienda del mar ya hay un lobo** atendiendo (con sombrero, sin cola de caballito de mar), y adelante se dibuja el Lobo-Caballito: se verían dos. Revisarlo en el celular.
- **Tanda del 3 dic (noche):** fondos de las etapas 4 (esqueletos jugando a la pelota en la playa) y 8 (la tormenta), y la perla de calma. La perla venía con fondo rosa: se sacó con un script aparte (también la sombra de abajo); el original quedó en `arte/descartes/perla_fondo_rosa.jpeg`. Es de dibujo plano, como la concha. `arte/hueso.png` sigue sin usarse (ver arriba).
- **Tanda del 3 dic (noche, 2):** fondo de la etapa 7 (la laguna violeta) y la parada de la Isla Verde (`arte/lugares/isla_verde.jpeg`, convertida directo con `cwebp` para no perder colores). En `docs/prompts-arte-cap2.md` quedan solo los que faltan y los que conviene rehacer (🔁).
- **Ya están:** las monedas (piedrita y caracola), el pez, el regalo y los 5 rincones de la Isla Roja, el mapa de las islas, el hongo luminoso, el delfín (personaje y recompensa, mismo dibujo) y `barco_zarpa`. El pez tiene otro estilo (plano): quizás conviene rehacerlo.
- **7 personajes:** Cape-Lobos, enanos, esqueletos, duendecillos, sirenahadas, princesa sirenahada y Lobo-Caballito.
- **Objetos y recompensas del capítulo 2:** 11 objetos (huesito, nota, 6 animales azules, concha, perla, ola) y 6 recompensas (túneles, noche de descanso, escape, paseo por la selva, bote, Isla Negra a la vista).
- **Fondos:** el mapa del capítulo 2, la intro y el cierre, 8 fondos de etapa y la tienda en el mar.
- **Opcionales:** las llegadas a cada isla (`arte/lugares/<id de etapa>.gif`).
- **Canciones de la tienda:** la lista `shopSongs` está vacía. Cómo sumar una: `docs/objetos-cap2.md` y `assets/music/tienda/LEEME.txt`.
- **Si cambia un dibujo de Sofía,** volver a correr `python3 tool/caperuzas.py`. Los animados tardan unos 7 minutos.

### Decidido (3 dic 2026)

- **Peces:** quedan a 300, porque también hay que conseguirlos caminando.
- **Largo del capítulo 2:** los fijos quedan como están (rincones cada 3.200, animales cada 2.000, olas cada 1.500).
- **Piedritas y caracolas (3 dic):** las monedas se llaman piedritas (capítulo 1) y caracolas (mar). Misma billetera. En el mar, las caracolas salen al fallar el pez. Faltan los dibujos `piedrita` y `caracola`.
- **El delfín (3 dic):** acompaña desde la etapa 2. En el mar junta peces (1 en 4 cada 100, solo en los tramos); con 20, "Alimentar" adelanta 1.000 pasos. Peces a 300 en la tienda, también en el mar. Los tramos se duplicaron: el capítulo dura unos 188.000 pasos (6 semanas a 4.500 por día). En la Isla Roja ya no hay canje de peces. Textos nuevos para revisar con Regi: "El delfín en los tramos del mar" en `textos.dart`.
- **Tramos del mar:** Sofía en el barco. Falta el dibujo; mientras, se ve el ícono genérico.
- **"Ver el final" en la bolsa:** hecho, para cada capítulo terminado.

### Decisiones abiertas

- **Sofía caminando (GIF) con caperuza roja tira a rosado,** porque el dibujo original es más claro. Si molesta, se puede pintar a mano: `arte/personajes/sofia_caminando_roja.*`.
- **Peso del APK:** los dibujos de colores suman unos 8 MB. Se puede bajar la calidad de los animados.
- **Créditos:** no cambiaron (son generales). ¿Hace falta sumar algo del capítulo 2?
- **Partidas de prueba en el capítulo 2 de antes del cambio de etapas** (solo celulares de desarrollo): los `id` cambiaron y quedan en la etapa con el mismo número.
