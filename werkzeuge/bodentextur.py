"""Packt vier Bodentexturen von Poly Haven in ein Bild: Wiese (rot), Waldboden (grün), Fels (blau), Sand (alpha).

Gebraucht wird nur die Helligkeit, die Farbe mischt der Shader szenen/boden.gdshader.
Aufruf: python3 bodentextur.py QUELLORDNER   Braucht numpy und Pillow.
"""
import pathlib
import sys

import numpy as np
from PIL import Image, ImageFilter

QUELLE = pathlib.Path(sys.argv[1])
ZIEL = pathlib.Path(__file__).parent.parent / "spiel" / "texturen"
kanaele = []
for name in ("leafy_grass", "forrest_ground_01", "rock_ground", "sand_01"):
    bild = Image.open(QUELLE / f"{name}.jpg").convert("L").resize((1024, 1024), Image.LANCZOS)
    hell = np.asarray(bild, float)
    # Große Flecken entfernen, sonst sieht man, dass sich die Textur wiederholt.
    dreimal = Image.fromarray(np.tile(hell, (3, 3)).astype("u1")).filter(ImageFilter.GaussianBlur(90))
    hell -= np.asarray(dreimal, float)[1024:2048, 1024:2048]
    kanaele.append(np.clip(128 + hell / hell.std() * 34, 0, 255).astype("u1"))
ZIEL.mkdir(exist_ok=True)
Image.fromarray(np.dstack(kanaele), "RGBA").save(ZIEL / "boden.png")
