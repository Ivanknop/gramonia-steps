"""Saca el fondo de cuadritos pintado (falsa transparencia) de un dibujo.

    python3 tool/clean_checker.py arte/soplidi.jpeg arte/objetos/tormenta_calmada.png

Algunos dibujos generados traen el damero gris y blanco "pintado" en vez de
transparencia de verdad. Esto lo pasa a blanco (y la neblina que está encima,
a semitransparente sobre blanco), para que después tool/convert_art.py lo
recorte como a los demás. Revisar el resultado a ojo.
"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

src, dst = sys.argv[1], sys.argv[2]
a = np.asarray(Image.open(src).convert('RGB')).astype(float)
CYCLE = 23  # Dos celdas del damero: promediando esto, el damero queda parejo.
b = ndimage.uniform_filter(a, size=(CYCLE, CYCLE, 1))
mn = b.min(axis=2); sat = b.max(axis=2) - mn
g = a.mean(axis=2)
hf = ndimage.uniform_filter(np.abs(g - b.mean(axis=2)), CYCLE)

def from_border(mask):
    lab, _ = ndimage.label(mask)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    return np.isin(lab, edge[edge != 0])

# 1) Fondo puro: claro y gris (ya promediado), pegado al borde.
bg = ndimage.binary_dilation(from_border((mn > 150) & (sat < 40)), iterations=6)
# 2) Neblina sobre el damero: sigue saltando (hf alto), es clara y toca el fondo.
cand = (hf > 13) & (mn > 110) & (sat < 35) & ~bg
lab, _ = ndimage.label(cand)
touch = np.unique(lab[ndimage.binary_dilation(bg, iterations=2) & cand])
mist = np.isin(lab, touch[touch != 0])
mist = ndimage.binary_dilation(mist, iterations=4) & ~bg

alpha = np.ones(g.shape)
alpha[bg] = 0
color = a.copy()
# En la neblina: el color promediado, más transparente cuanto más se parece
# al gris del damero.
gray = b[bg].mean() if bg.any() else 216
dist = np.abs(b - gray).max(axis=2)
alpha[mist] = np.clip(dist[mist] / 45, 0, 1) * 0.85
color[mist] = b[mist]
alpha = ndimage.gaussian_filter(alpha, 1.2)
out = np.dstack([np.clip(color, 0, 255), alpha * 255]).astype(np.uint8)
rgba = Image.fromarray(out, 'RGBA')
white = Image.new('RGBA', rgba.size, (255, 255, 255, 255))
white.alpha_composite(rgba)
white.convert('RGB').save(dst, optimize=True)
