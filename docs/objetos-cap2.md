# Gramonia – Dibujos y música que faltan para el Capítulo 2

Lista sacada de `lib/data/chapter2.dart` (actualizada el 2 dic 2026, tanda A). Mientras no estén, el juego muestra un ícono genérico (objetos y personajes) o un fondo oscuro (fondos y mapa): no se rompe nada. `dart run tool/check_art.dart` los lista en "Faltan".

- **Nombres de archivo:** cada dibujo se llama como su `id`.
- **Objetos y recompensas:** `arte/objetos/<id>.jpeg` → `python3 tool/convert_art.py` → `assets/items/<id>.webp`.
- **Personajes:** `arte/personajes/<id>.jpeg` (o `.gif`, animado) → `assets/characters/<id>.webp`.
- **Fondos y mapa:** van directo a `assets/backgrounds/` como WebP, igual que los del capítulo 1 (vertical, como `walking.webp`, 768 × 1376).
- Estilo: como dice `canon/estilo/visual.md` (skill `gramonia-arte`).

Por ahora el capítulo tiene solo su primera etapa (para probar la tanda A). En la tanda B se suma el resto.

## Personajes

| Archivo | Quién | Notas |
| --- | --- | --- |
| `arte/personajes/delfin.jpeg` | El delfín | Acompaña al barco. Amigable, juguetón. |
| `arte/personajes/lobo_caballito.jpeg` | Lobo-Caballito de Mar | Atiende la tienda en el mar. Como todos los Lobos: guardián, de pocas palabras. Mitad lobo, mitad caballito de mar. |

## Objetos y recompensas

| Archivo | Nombre | Etapa | Rol |
| --- | --- | --- | --- |
| `arte/objetos/pez.jpeg` | Pez | 1. Hacia la Isla Roja | Hay que juntar 20 (para el delfín) |
| `arte/objetos/delfin_amigo.jpeg` | Delfín amigo | 1. Hacia la Isla Roja | Recompensa |

## Fondos y mapa

| Archivo | Qué es |
| --- | --- |
| `assets/backgrounds/mapa_cap2.webp` | Mapa de las caminatas del capítulo 2: las Islas Arcoíris y la Isla Negra, con el Muelle de Gramonia en un borde. La cruz de la portada se ubica con los puntos de `chapter2.dart`: hay que medirlos cuando esté el dibujo. |
| `assets/backgrounds/cap2_isla_negra.webp` | Introducción y cierre del capítulo: el barco en el mar con la Isla Negra a lo lejos (al final, el bote hundido frente a su muelle). |
| `assets/backgrounds/cap2_stage_1.webp` | Etapa 1: el barco en el mar, con el delfín al lado. |
| `assets/backgrounds/tienda_mar.webp` | La tienda del Lobo-Caballito, en el mar. |
