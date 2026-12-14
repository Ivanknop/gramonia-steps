"""Genera los dibujos de Sofía con la caperuza de cada color.

    python3 tool/caperuzas.py            # todos
    python3 tool/caperuzas.py caperucita # solo algunos id
    python3 tool/caperuzas.py --muestra carpeta/  # además, una muestra PNG

Toma los dibujos ya convertidos de Sofía (los de SOFIA, en
canon/assets/personajes/), cambia el tono de los píxeles de la caperuza lila
(conservando luces y sombras) y los guarda en
assets/personajes/<id>_<color>.webp. Los animados, cuadro por cuadro. No usa
arte/: los originales están en arte_general/, afuera del juego.

- Solo cambian las manchas violetas grandes (la caperuza): las chiquitas,
  como la franja violeta de la remera, quedan igual.
- Si un dibujo tiene otras cosas lilas que no deben cambiar, se pinta una
  máscara: tool/mascaras/<id>.png, del mismo tamaño que el WebP convertido,
  blanca donde está la caperuza y negra en el resto. (No va en assets/: la
  carpeta de personajes entra entera al APK.)
- Si un color de un dibujo se hizo a mano, va en HECHOS_A_MANO y acá no se
  genera.

Los id de los colores tienen que ser los de lib/data/juego.dart
(caperuzaColors): lo revisa test/data/caperuzas_test.dart.
Necesita lo mismo que convert_art.py.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'canon/tool'))
import convert_art  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / 'canon/assets/personajes'  # Sofía es del canon.
OUT = ROOT / 'assets/personajes'
MASKS = ROOT / 'tool/mascaras'

# '<id>_<color>' hechos a mano (no se generan).
HECHOS_A_MANO: set[str] = set()

# Dibujos de Sofía con caperuza (sin caperuza, en el jardín, no cambia).
SOFIA = [
    'caperucita',
    'caperucita_animada',
    'caperucita_espalda',
    'sofia_caminando',
    'sofia_preocupada',
    'sofia_frente',  # Caminando de frente (quieta: el primer cuadro).
    'sofia_caminando_frente',
    'barco_navega',  # Sofía en el barco (capítulo 2); la bandera, con máscara.
]

# Color: (tono en grados, multiplicador de saturación, de brillo).
COLORS = {
    'roja': (356, 2.5, 1.05),
    'naranja': (26, 2.7, 1.2),
    'amarilla': (50, 2.6, 1.35),
    'verde': (118, 1.6, 0.95),
    'celeste': (195, 1.5, 1.12),
    'azul': (222, 1.8, 0.9),
}

LILA = 295  # Centro del tono de la caperuza, en grados.
SPREAD = 28  # Hasta esta distancia al centro, es lila del todo.
SOFT = 14  # Y se va apagando en estos grados más.
MIN_SAT = 0.12  # Menos saturado que esto es gris o blanco: no cambia.
BIG = 0.15  # Mancha grande: al menos esta parte de la mancha más grande.


def lila_weight(hsv: np.ndarray) -> np.ndarray:
    """Cuánto de cada píxel es lila (0 a 1)."""
    h = hsv[..., 0] * 360.0
    dist = np.abs((h - LILA + 180) % 360 - 180)
    hue = np.clip(1 - (dist - SPREAD) / SOFT, 0, 1)
    sat = np.clip((hsv[..., 1] - MIN_SAT) / MIN_SAT, 0, 1)
    return hue * sat


def big_spots(weight: np.ndarray) -> np.ndarray:
    """Solo las manchas lilas grandes (la caperuza)."""
    labels, n = ndimage.label(ndimage.binary_dilation(weight > 0.5, iterations=2))
    if n == 0:
        return np.zeros(weight.shape, bool)
    sizes = ndimage.sum(np.ones(labels.shape), labels, range(1, n + 1))
    keep = np.nonzero(sizes >= BIG * sizes.max())[0] + 1
    return np.isin(labels, keep)


def to_hsv(rgb: np.ndarray) -> np.ndarray:
    return np.asarray(
        Image.fromarray(rgb.astype(np.uint8), 'RGB').convert('HSV'),
        dtype=np.float32,
    ) / 255.0


def to_rgb(hsv: np.ndarray) -> np.ndarray:
    data = np.clip(hsv * 255.0, 0, 255).astype(np.uint8)
    return np.asarray(Image.fromarray(data, 'HSV').convert('RGB'))


def recolor(img: Image.Image, color: str, mask: Image.Image | None) -> Image.Image:
    hue, sat_k, val_k = COLORS[color]
    rgba = np.asarray(img.convert('RGBA'), dtype=np.float32)
    hsv = to_hsv(rgba[..., :3])
    weight = lila_weight(hsv)
    if mask is not None:
        zone = np.asarray(mask.convert('L').resize(img.size)) > 127
    else:
        zone = big_spots(weight)
    weight = weight * zone
    new = hsv.copy()
    new[..., 0] = hue / 360.0
    new[..., 1] = np.clip(hsv[..., 1] * sat_k, 0, 1)
    new[..., 2] = np.clip(hsv[..., 2] * val_k, 0, 1)
    rgb = to_rgb(new) * weight[..., None] + rgba[..., :3] * (1 - weight[..., None])
    return Image.fromarray(
        np.dstack([rgb, rgba[..., 3]]).astype(np.uint8), 'RGBA'
    )


def frames(path: Path) -> list[tuple[Image.Image, int]]:
    """Los cuadros de un WebP (uno solo si es quieto), en RGBA."""
    return convert_art.frames(path)


def save(images: list[tuple[Image.Image, int]], dst: Path) -> None:
    """Guarda como WebP, sin volver a recortar: ya viene convertido."""
    if len(images) > 1:
        convert_art.save_animation([f for f, _ in images],
                                   [d for _, d in images], dst)
    else:
        convert_art.convert_image(images[0][0].copy(), dst,
                                  images[0][0].width)


def main() -> None:
    args = sys.argv[1:]
    sample_dir = None
    if '--muestra' in args:
        i = args.index('--muestra')
        sample_dir = Path(args[i + 1])
        sample_dir.mkdir(parents=True, exist_ok=True)
        args = args[:i] + args[i + 2:]
    only = set(args)
    OUT.mkdir(parents=True, exist_ok=True)
    for sofia_id in SOFIA:
        if only and sofia_id not in only:
            continue
        src = SRC / f'{sofia_id}.webp'
        if not src.exists():
            print(f'falta {src.relative_to(ROOT)}: se saltea')
            continue
        mask_path = MASKS / f'{sofia_id}.png'
        mask = Image.open(mask_path) if mask_path.exists() else None
        for color in COLORS:
            dst = OUT / f'{sofia_id}_{color}.webp'
            if f'{sofia_id}_{color}' in HECHOS_A_MANO:
                print(f'{dst.relative_to(ROOT)}: hecho a mano')
                continue
            clips = [(recolor(f, color, mask), d) for f, d in frames(src)]
            save(clips, dst)
            first = clips[0][0]
            if sample_dir is not None:
                first.thumbnail((360, 360))
                first.convert('RGB').save(sample_dir / f'{sofia_id}_{color}.png')
            print(f'{dst.relative_to(ROOT)}  {dst.stat().st_size // 1024} KB')


if __name__ == '__main__':
    main()
