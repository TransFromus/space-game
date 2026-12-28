"""Erzeugt das Schmutzmuster für den Shader spiel/shader/lack.gdshader.

Rot sind weiche Flecken, grün feines Korn, blau abgeplatzte Stellen und Kratzer. Das Bild wiederholt sich nahtlos.
Aufruf: python3 lacktextur.py   Braucht numpy und Pillow.
"""
import pathlib

import numpy as np
from PIL import Image

N = 512
zufall = np.random.default_rng(3)
fx, fy = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N)


def rauschen(steil, klein=0.0, gross=1e9, streckung=1.0):
    """Zufällige Wellen, die am Rand genau zusammenpassen. steil bestimmt, wie weich das Muster ist."""
    weite = np.hypot(fx, fy * streckung)
    staerke = np.where((weite > klein) & (weite < gross), np.maximum(weite, 1.0) ** -steil, 0)
    bild = np.fft.ifft2(np.fft.fft2(zufall.normal(size=(N, N))) * staerke).real
    return (bild - bild.mean()) / bild.std()


flecken = rauschen(1.6, 1, 60)
korn = rauschen(0.4, 20)
# Kratzer sind lang und dünn, Abplatzer rund und selten.
kratzer = np.maximum(np.clip(rauschen(0.7, 8, 200, 14) - 2.5, 0, 1), np.clip(rauschen(0.7, 8, 200, 1 / 14) - 2.7, 0, 1))
platzer = np.clip((rauschen(1.0, 6, 120) - 2.15) * 2.4, 0, 1)
bild = np.dstack([128 + flecken * 42, 128 + korn * 40, 255 * np.clip(kratzer * 0.8 + platzer, 0, 1)])
ziel = pathlib.Path(__file__).parent.parent / "spiel" / "texturen" / "schmutz.png"
Image.fromarray(np.clip(bild, 0, 255).astype("u1")).save(ziel)
