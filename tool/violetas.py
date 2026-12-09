"""Genera los secuaces de Mututu de la Isla Violeta (capítulo 2): los
personajes de otras islas, pero violetas.

    python3 tool/violetas.py                     # todos
    python3 tool/violetas.py enanos_violetas     # solo algunos id
    python3 tool/violetas.py --muestra carpeta/  # además, una muestra PNG

Toma el dibujo de arte/personajes/ de cada personaje de VIOLETAS, pasa a
violeta todos sus colores (conservando luces y sombras; los grises, blancos
y negros quedan igual) y lo convierte como canon/tool/convert_art.py a
assets/characters/<id>.webp.

Si hay un dibujo hecho a mano en arte/personajes/<id>.*, se usa ese (lo
convierte convert_art.py) y acá no se genera.
Necesita lo mismo que convert_art.py.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import caperuzas  # noqa: E402

convert_art = caperuzas.convert_art
ROOT = caperuzas.ROOT
ART = caperuzas.ART
OUT = caperuzas.OUT

# id del violeta: id del dibujo de origen.
VIOLETAS = {
    'capelobos_violetas': 'capelobos',
    'enanos_violetas': 'enanos_naranjas',
    'esqueletos_violetas': 'esqueletos_amarillos',
    'sirenhadas_violetas': 'sirenhadas',
}

HUE = 280  # Violeta, en grados.
SAT_K = 1.15  # Multiplicador de saturación.
MIN_SAT = 0.10  # Menos saturado que esto es gris o blanco: no cambia.


def violet(img: Image.Image) -> Image.Image:
    rgba = np.asarray(img.convert('RGBA'), dtype=np.float32)
    hsv = caperuzas.to_hsv(rgba[..., :3])
    weight = np.clip((hsv[..., 1] - MIN_SAT) / MIN_SAT, 0, 1)
    new = hsv.copy()
    new[..., 0] = HUE / 360.0
    new[..., 1] = np.clip(hsv[..., 1] * SAT_K, 0, 1)
    rgb = (caperuzas.to_rgb(new) * weight[..., None]
           + rgba[..., :3] * (1 - weight[..., None]))
    return Image.fromarray(
        np.dstack([rgb, rgba[..., 3]]).astype(np.uint8), 'RGBA'
    )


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
    for new_id, from_id in VIOLETAS.items():
        if only and new_id not in only:
            continue
        dst = OUT / f'{new_id}.webp'
        if caperuzas.source(new_id) is not None:
            print(f'{dst.relative_to(ROOT)}: hecho a mano (convert_art.py)')
            continue
        src = caperuzas.source(from_id)
        if src is None:
            print(f'falta arte/personajes/{from_id}: se saltea')
            continue
        img = violet(Image.open(src))
        convert_art.convert_image(img.copy(), dst, 512)
        if sample_dir is not None:
            img.thumbnail((360, 360))
            img.convert('RGB').save(sample_dir / f'{new_id}.png')
        print(f'{dst.relative_to(ROOT)}  {dst.stat().st_size // 1024} KB')


if __name__ == '__main__':
    main()
