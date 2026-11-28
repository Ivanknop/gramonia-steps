# Gramonia – Objetos del Capítulo 1 (para los dibujos)

Lista sacada de `lib/data/chapter1.dart` (actualizada el 23 nov 2026). Son 27 objetos y todos se usan en alguna etapa.

- **Nombres de archivo:** conviene nombrar cada dibujo con su `id` (por ejemplo, `flor_lila.png`) para conectarlo directo con el objeto.
- **Recompensas:** tienen su propio `id` (ver cada etapa). El dibujo va en `arte/objetos/<id>.jpeg`.
- **Personajes:** van en `arte/personajes/<id>.jpeg`.
- Después de agregar dibujos: `python3 tool/convert_art.py` y `dart run tool/check_art.dart` para ver qué falta.
- **Columna "Rol":**
  - "Hay que juntar N": lo pide la etapa.
  - "Común": no lo pide la etapa, pero se canjea por algo que sí pide.

## 1. Un paseo por el jardín

| id | Nombre | Rol |
| --- | --- | --- |
| `flor_amarilla` | Flor amarilla | Hay que juntar 15 (**falta el dibujo**) |

**Recompensa:** Ramo de flores amarillas (`ramo_flores_amarillas`)

## 2. Salir de la casa de la abuelita

| id | Nombre | Rol |
| --- | --- | --- |
| `flor_lila` | Flor lila | Hay que juntar 15 |

**Recompensa:** Caperuza de aprendiz (`caperuza_aprendiz`)

## 3. El nido del Rocanrón

| id | Nombre | Rol |
| --- | --- | --- |
| `semilla_fuego` | Semilla de fuego | Hay que juntar 3 |
| `semilla_agua` | Semilla de agua | Común (10 de agua o hielo → 1 de fuego) |
| `semilla_hielo` | Semilla de hielo | Común (10 de agua o hielo → 1 de fuego) |

**Recompensa:** Pluma del Rocanón (`pluma_rocanon`)

## 4. El laberinto de las hormigas

| id | Nombre | Rol |
| --- | --- | --- |
| `pieza_hoja` | Pieza de la hoja | Pieza del acertijo |
| `pieza_gota` | Pieza de la gota | Pieza del acertijo |
| `pieza_piedra` | Pieza de la piedra | Pieza del acertijo |
| `pieza_sol` | Pieza del sol | Pieza del acertijo |
| `pieza_luna` | Pieza de la luna | Pieza del acertijo |
| `pieza_estrella` | Pieza de la estrella | Pieza del acertijo |

**Recompensa:** Salida a la costa (`salida_costa`, **falta el dibujo**)

## 5. El puerto

| id | Nombre | Rol |
| --- | --- | --- |
| `pista` | Pista del viejo marinero | Hay que conseguir 1 |

**Recompensa:** Pista: "los dragones pueden calmarla" (`pista_dragones` — usa el dibujo de `pista`)

## 6. La montaña dragón

| id | Nombre | Rol |
| --- | --- | --- |
| `piedra_fuego` | Piedra de fuego | Ofrenda |
| `agua_cascada` | Agua de la cascada | Ofrenda |
| `escama` | Escama brillante | Ofrenda |
| `flor_nubes` | Flor de las nubes | Ofrenda |
| `gema` | Gema preciosa | Común (100 → 1 ofrenda) |

**Recompensa:** Los dragones calman la tormenta (`tormenta_calmada`, **falta el dibujo**)

## 7. La casa de papá Caperucita

| id | Nombre | Rol |
| --- | --- | --- |
| `farol_luciernagas` | Farol de luciérnagas | Para la mochila |
| `manta` | Manta tejida | Para la mochila |
| `pan` | Pan casero | Para la mochila |
| `mermelada` | Frasco de mermelada | Para la mochila |

**Recompensa:** Mochila con insumos (`mochila`)

## 8. El barco

| id | Nombre | Rol |
| --- | --- | --- |
| `madera` | Madera | Bien para el barco |
| `clavos` | Clavos | Bien para el barco |
| `cuerdas` | Cuerdas | Bien para el barco |
| `bandera` | Bandera pirata | Bien para el barco |
| `ancla` | Ancla | Bien para el barco |

**Recompensa:** El barco zarpa (`barco_zarpa`, **falta el dibujo**)

## Personajes

| id | Quién | Dónde aparece |
| --- | --- | --- |
| `caperucita_sin_caperuza` | Caperucita sin caperuza | Intro del jardín y de las flores lilas |
| `caperucita` | Caperucita con caperuza | Fin de las flores lilas, puerto y barco |
| `caperucita_espalda` | Caperucita de espaldas | Mientras se camina |
| `hada_madrina` | Hada Madrina | Fin del jardín y final del capítulo |
| `rocanron` | Rocanrón | Nido del Rocanrón |
| `hormigas` | Hormigas guardianas | Laberinto (**falta el dibujo**) |
| `dragones` | Dragones | Montaña dragón |
| `papa_caperucita` | Papá Caperucita | Casa de papá (**falta el dibujo**) |

## Notas para dibujar

- **Recompensas que no son cosas:** la etapa 4 (Salida a la costa) y la etapa 8 (El barco zarpa) quizás quedan mejor como escenas que como íconos.
- **Pluma del Rocanrón:** ya aparece en el ícono de la app.
- **Objetos que se ven seguido:** la flor lila, las semillas de agua y de hielo, y la gema aparecen muchas veces. Sus dibujos se van a ver chicos y repetidos, en contadores.
