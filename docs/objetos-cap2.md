# Gramonia – Dibujos y música que faltan para el Capítulo 2

Lista sacada de `lib/data/chapter2.dart` (actualizada el 2 dic 2026: 8 etapas, una por isla). Mientras no estén, el juego muestra un ícono genérico (objetos y personajes) o un fondo oscuro (fondos y mapa): no se rompe nada. `dart run tool/check_art.dart` los lista en "Faltan".

- **Prompts para Gemini:** en `docs/prompts-arte-cap2.md`. ✅ = ya está en el juego.
- **Nombres de archivo:** cada dibujo se llama como su `id`.
- **Objetos y recompensas:** `arte/objetos/<id>.jpeg` → `python3 tool/convert_art.py` → `assets/items/<id>.webp`.
- **Personajes:** `arte/personajes/<id>.jpeg` (o `.gif`, animado) → `assets/characters/<id>.webp`.
- **Parada de la Isla Verde:** `arte/lugares/isla_verde.gif` → `assets/places/isla_verde.webp`. Si es una imagen quieta, mejor directo del JPEG con `cwebp -q 82` (como los fondos): el GIF la deja en 256 colores.
- **Fondos y mapa:** van directo a `assets/backgrounds/` como WebP, igual que los del capítulo 1 (verticales, como `walking.webp`, 768 × 1376).
- Estilo: como dice `canon/estilo/visual.md` (skill `gramonia-arte`).
- **Música:** el capítulo usa los temas de siempre (aventura en las etapas 1 a 4, tensión en la 5 y la 6). No falta ninguna.
- **Canciones de la tienda "Para Sofía":** la lista (`shopSongs`, en `lib/data/juego.dart`) está vacía. Para cada canción nueva: el MP3 en `arte/musica/`, una línea en `TRACKS` de `tool/make_loops.py` con nombre `tienda/<nombre>` (sale a `assets/music/tienda/<nombre>.ogg`) y una entrada en `shopSongs`.
- **Caperuzas de colores:** salen solas de los dibujos de Sofía (`python3 tool/caperuzas.py`). Si algún color no queda bien, se puede poner uno hecho a mano en `arte/personajes/<id>_<color>.jpeg` (por ejemplo, `caperucita_roja.jpeg`).

## Personajes

| Archivo | Quién | Notas |
| --- | --- | --- |
| `arte/personajes/sofia_barco.jpeg` (o `.gif`) | Sofía en el barco | Se ve en los tramos de navegación, en lugar de Sofía caminando. Con la caperuza lila, para que después salga de cada color (ver la nota en `chapter2.dart`). |
| ✅ `arte/personajes/delfin.jpeg` | El delfín | Acompaña al barco. Amigable, juguetón. |
| `arte/personajes/capelobos.jpeg` | Los Cape-Lobos de la Isla Roja | Nadie sabe si son Caperucitas disfrazadas de lobos o lobos disfrazados de Caperucitas. Asustadizos. |
| `arte/personajes/enanos_naranjas.jpeg` | Enanos naranjas | Viven bajo tierra, en túneles. |
| `arte/personajes/esqueletos_amarillos.jpeg` | Esqueletos amarillos | Simpáticos, juegan a la pelota ("clac, clac"). Nada de miedo. |
| `arte/personajes/duendecillos.jpeg` | Duendecillos bailarines | Bailan y cantan; de noche, traviesos. |
| `arte/personajes/sirenahadas.jpeg` | Sirenahadas | Mitad sirena, mitad hada. Enojadas al principio. |
| `arte/personajes/princesa_sirenahada.jpeg` | Princesa sirenahada | Calma a sus hermanas. |
| `arte/personajes/lobo_caballito.jpeg` | Lobo-Caballito de Mar | Atiende la tienda en el mar. Guardián, de pocas palabras. Mitad lobo, mitad caballito de mar. |

## Objetos y recompensas, por etapa

### 1. Hacia la Isla Roja

| Archivo | Nombre | Rol |
| --- | --- | --- |
| ✅ `arte/objetos/pez.jpeg` | Pez | Hay que juntar 20 para el delfín; después, en el mar, se juntan para alimentarlo |
| ✅ `arte/objetos/delfin_amigo.jpeg` | Delfín amigo | Recompensa |

### 2. El mapa de las Islas Arcoíris

| Archivo | Nombre | Rol |
| --- | --- | --- |
| ✅ `arte/objetos/regalo_capelobos.jpeg` | Regalo para los Cape-Lobos | Hay que juntar 3 (envuelto en hojas de palmera) |
| ✅ `arte/objetos/rincon_playa.jpeg` | La playa roja | Rincón explorado |
| ✅ `arte/objetos/rincon_cueva.jpeg` | La cueva de los ecos | Rincón explorado |
| ✅ `arte/objetos/rincon_volcan.jpeg` | El volcán dormido | Rincón explorado |
| ✅ `arte/objetos/rincon_palmeras.jpeg` | El bosque de palmeras | Rincón explorado |
| ✅ `arte/objetos/rincon_mirador.jpeg` | El mirador | Rincón explorado |
| ✅ `arte/objetos/mapa_islas.jpeg` | Mapa de las Islas Arcoíris | Recompensa |

### 3. La Isla Naranja

| Archivo | Nombre | Rol |
| --- | --- | --- |
| ✅ `arte/objetos/hongo_luminoso.jpeg` | Hongo luminoso | Hay que juntar 3 |
| `arte/objetos/tuneles_iluminados.jpeg` | Los túneles iluminados | Recompensa |

### 4. La Isla Amarilla

| Archivo | Nombre | Rol |
| --- | --- | --- |
| `arte/objetos/huesito.jpeg` | Huesito perdido | Hay que juntar 3 |
| `arte/objetos/noche_descanso.jpeg` | Una noche de descanso | Recompensa (dormir en la playa bajo las estrellas) |

### 5. La Isla Celeste

| Archivo | Nombre | Rol |
| --- | --- | --- |
| ✅ `arte/lugares/isla_verde.jpeg` | Isla Verde | Parada en el tramo: isla desierta con el muelle destruido |
| ✅ `arte/objetos/nota_cancion.jpeg` | Nota de canción | Hay que juntar 5 |
| `arte/objetos/escape_duendecillos.jpeg` | Escape de los duendecillos | Recompensa |

### 6. La Isla Azul

| Archivo | Nombre | Rol |
| --- | --- | --- |
| `arte/objetos/mono_azul.jpeg` | Mono azul | Animal azul visto |
| `arte/objetos/tucan_azul.jpeg` | Tucán azul | Animal azul visto |
| `arte/objetos/rana_azul.jpeg` | Rana azul | Animal azul visto |
| `arte/objetos/jaguar_azul.jpeg` | Jaguar azul | Animal azul visto |
| `arte/objetos/mariposa_azul.jpeg` | Mariposa azul | Animal azul visto |
| `arte/objetos/tortuga_azul.jpeg` | Tortuga azul | Animal azul visto |
| `arte/objetos/paseo_selva.jpeg` | Un paseo por la selva azul | Recompensa |

### 7. La Isla Violeta

| Archivo | Nombre | Rol |
| --- | --- | --- |
| ✅ `arte/objetos/concha_violeta.jpeg` | Concha violeta | Común: 15 se canjean por una perla |
| ✅ `arte/objetos/perla_calma.jpeg` | Perla de calma | Hay que juntar 3 |
| `arte/objetos/bote_escondido.jpeg` | El bote escondido | Recompensa |

### 8. La última travesía

| Archivo | Nombre | Rol |
| --- | --- | --- |
| `arte/objetos/ola.jpeg` | Ola superada | Hay que juntar 10 |
| `arte/objetos/isla_negra_vista.jpeg` | La Isla Negra a la vista | Recompensa |

## Llegadas (opcionales)

Al terminar cada tramo se ve la pantalla de llegada con el fondo de la etapa. Si hay un dibujo o GIF propio del lugar, va encima: `arte/lugares/<id de etapa>.gif` → `assets/places/<id>.webp` (`hacia_isla_roja`, `isla_naranja`, `isla_amarilla`, `isla_celeste`, `isla_azul`, `isla_violeta`, `ultima_travesia`).

## Monedas

| Archivo | Qué es |
| --- | --- |
| ✅ `arte/objetos/piedrita.jpeg` | La moneda del capítulo 1: una piedrita de color (o un puñadito de colores). Se ve chiquita, al lado del saldo: que se lea bien en 24 px. |
| ✅ `arte/objetos/caracola.jpeg` | La moneda en el mar (capítulo 2): una caracola. Igual de chiquita. |

Se convierten con `python3 tool/convert_art.py` a `assets/items/`. Mientras no estén, se ve el ícono de moneda de siempre.

## Fondos y mapa

| Archivo | Qué es |
| --- | --- |
| ✅ `assets/backgrounds/portada_cap2.webp` | Portada del capítulo 2: se ve en la portada del juego (con "Capítulo 2: Hacia la Isla Negra" debajo del título) y en el cartel del título al empezar el capítulo. Vertical. Por ejemplo, el barco con Sofía y el delfín, con las Islas Arcoíris de fondo. |
| ✅ `assets/backgrounds/mapa_cap2.webp` | Mapa de las caminatas del capítulo 2: el Muelle abajo, las siete Islas Arcoíris (Roja, Naranja, Amarilla, Verde, Celeste, Azul, Violeta) y la Isla Negra arriba. Los puntos de la cruz están en `chapter2.dart` y son provisorios: hay que medirlos cuando esté el dibujo. |
| ✅ `assets/backgrounds/cap2_isla_negra.webp` | Introducción y cierre: el barco en el mar con la Isla Negra a lo lejos. |
| ✅ `assets/backgrounds/cap2_stage_1.webp` | Etapa 1: el barco en el mar, con el delfín al lado y la Isla Roja cerca. |
| `assets/backgrounds/cap2_stage_2.webp` | Etapa 2: la Isla Roja. |
| `assets/backgrounds/cap2_stage_3.webp` | Etapa 3: la Isla Naranja (túneles). |
| ✅ `assets/backgrounds/cap2_stage_4.webp` | Etapa 4: la Isla Amarilla. |
| `assets/backgrounds/cap2_stage_5.webp` | Etapa 5: la Isla Celeste, con duendecillos. |
| `assets/backgrounds/cap2_stage_6.webp` | Etapa 6: la selva de la Isla Azul. |
| ✅ `assets/backgrounds/cap2_stage_7.webp` | Etapa 7: la Isla Violeta, con sirenahadas. |
| ✅ `assets/backgrounds/cap2_stage_8.webp` | Etapa 8: la tormenta, el bote entre olas. |
| ✅ `assets/backgrounds/tienda_mar.webp` | La tienda del Lobo-Caballito, en el mar. |
