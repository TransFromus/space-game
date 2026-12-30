"""Malt die feinen Einzelheiten vom Lasergerät: Fugen, Streifen, Schrauben, Schlitze und Kratzer.

Das Bild hat drei Streifen: das Gerät von links, von rechts und von oben. Der Shader spiel/shader/lack.gdshader legt sie auf das Modell
(bemalt). Wo das Bild durchsichtig ist, bleibt die Farbe vom Modell. Maße in Metern wie in geraete.py, vorn ist links.
Aufruf: python3 lasertextur.py   Braucht numpy und Pillow.
"""
import pathlib

import numpy as np
from PIL import Image, ImageDraw

from formen import PAPIER, SIGNAL, SIGNAL_DUNKEL, STAHL, TINTE

# Ein Bildpunkt ist 0,4 Millimeter groß. Gemalt wird viermal so fein, damit die Kanten glatt werden.
N, FEIN = 1024, 4
JE_METER = N / 0.4 * FEIN
VORN, OBEN, QUER = -0.23, 0.26, -0.05
# Oberer Rand der drei Streifen im Bild
LINKS, RECHTS, DARAUF = 0, 384 * FEIN, 768 * FEIN
zufall = np.random.default_rng(11)
bild = Image.new("RGBA", (N * FEIN, N * FEIN), (0, 0, 0, 0))


def farbe(text, deckt=1.0):
    return tuple(int(text[i:i + 2], 16) for i in (1, 3, 5)) + (round(255 * deckt),)


class Streifen:
    """Malt in einen der drei Streifen. h ist seitlich die Höhe (y) und oben die Breite (x)."""

    def __init__(self, oben):
        self.oben = oben
        self.von_oben = oben == DARAUF

    def punkt(self, z, h):
        return ((z - VORN) * JE_METER, self.oben + ((h - QUER) if self.von_oben else (OBEN - h)) * JE_METER)

    def flaeche(self, punkte, ton, deckt=1.0):
        # Jede Fläche einzeln auflegen, sonst ersetzt eine durchsichtige das, was darunter liegt.
        lage = Image.new("RGBA", bild.size, (0, 0, 0, 0))
        ImageDraw.Draw(lage).polygon([self.punkt(*p) for p in punkte], farbe(ton, deckt))
        bild.alpha_composite(lage)

    def linie(self, punkte, breite, ton, deckt=1.0):
        lage = Image.new("RGBA", bild.size, (0, 0, 0, 0))
        ImageDraw.Draw(lage).line([self.punkt(*p) for p in punkte], farbe(ton, deckt), round(breite * JE_METER), "curve")
        bild.alpha_composite(lage)

    def fuge(self, *punkte):
        """Ein Spalt zwischen zwei Blechen: dunkel, daneben die Kante, an der die Farbe ab ist."""
        self.linie([(z + 0.0011, h) for z, h in punkte], 0.0012, "#fffaf0", 0.8)
        self.linie(punkte, 0.0014, TINTE, 0.85)

    def schraube(self, z, h, weit=0.0028):
        for radius, ton in ((weit, TINTE), (weit * 0.68, STAHL)):
            self.flaeche([(z + radius * np.cos(w), h + radius * np.sin(w)) for w in np.linspace(0, 2 * np.pi, 13)[:-1]], ton)
        w = zufall.uniform(0, np.pi)
        a = np.array([np.cos(w), np.sin(w)]) * weit * 0.6
        self.linie([(z - a[0], h - a[1]), (z + a[0], h + a[1])], 0.0008, TINTE)

    def warnstreifen(self, z0, z1, h0, h1, schritt=0.0085):
        """Schräge Streifen in Orange und Dunkel."""
        self.flaeche([(z0, h0), (z1, h0), (z1, h1), (z0, h1)], SIGNAL)
        hoch = h1 - h0
        for i in range(-8, 24):
            a = z0 + i * schritt
            ecken = [(a, h0), (a + schritt / 2, h0), (a + schritt / 2 + hoch * 0.7, h1), (a + hoch * 0.7, h1)]
            # An den Rändern gerade abschneiden
            ecken = _abschneiden(_abschneiden(ecken, z0, 1), z1, -1)
            if len(ecken) > 2:
                self.flaeche(ecken, TINTE)

    def abgeplatzt(self, z, h, weit, zackig=9):
        """Eine Stelle, an der der Lack ab ist: unten das Blech, am Rand ein dunkler Saum."""
        w = np.sort(zufall.uniform(0, 2 * np.pi, zackig))
        r = weit * zufall.uniform(0.35, 1.0, zackig)
        p = np.stack([z + np.cos(w) * r * 1.7, h + np.sin(w) * r], 1)
        self.flaeche(p + [0.0005, -0.0005 if not self.von_oben else 0.0005], TINTE, 0.55)
        self.flaeche(p, STAHL)

    def falten(self, z0, z1, h0, h1, viele):
        """Große ebene Flächen in leicht verschiedenen Tönen, wie gefaltetes Papier."""
        z = np.linspace(z0, z1, viele + 1)
        z[1:-1] += zufall.uniform(-0.3, 0.3, viele - 1) * (z1 - z0) / viele
        schief = np.concatenate([[0], zufall.uniform(-0.6, 0.6, viele - 1) * (z1 - z0) / viele, [0]])
        for i in range(viele):
            ton, deckt = (("#ffffff", 0.32), ("#b09a86", 0.24), ("#ffffff", 0.0), ("#8d7f86", 0.2))[zufall.integers(4)]
            if deckt:
                self.flaeche([(z[i], h0), (z[i + 1], h0), (z[i + 1] + schief[i + 1], h1), (z[i] + schief[i], h1)], ton, deckt)


def _abschneiden(ecken, grenze, seite):
    """Lässt von einem Vieleck nur den Teil rechts (1) oder links (-1) von der Grenze übrig."""
    neu = []
    for a, b in zip(ecken, ecken[1:] + ecken[:1]):
        da, db = (a[0] - grenze) * seite, (b[0] - grenze) * seite
        if da >= 0:
            neu.append(a)
        if da * db < 0:
            t = da / (da - db)
            neu.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
    return neu


for oben in (LINKS, RECHTS):
    s = Streifen(oben)
    # Obere Schale (y 0,203 bis 0,238), untere Schale (y 0,135 bis 0,167)
    s.falten(-0.09, 0.15, 0.2, 0.242, 5)
    s.falten(-0.09, 0.15, 0.13, 0.17, 4)
    s.warnstreifen(-0.124, -0.093, 0.2, 0.242)
    s.warnstreifen(-0.124, -0.093, 0.13, 0.17)
    s.fuge((-0.0925, 0.2), (-0.0925, 0.242))
    s.fuge((-0.0925, 0.13), (-0.0925, 0.17))
    s.fuge((-0.02, 0.2), (-0.02, 0.216), (-0.005, 0.227), (-0.005, 0.242))
    s.fuge((0.074, 0.2), (0.074, 0.242))
    s.fuge((0.03, 0.17), (0.03, 0.152), (0.044, 0.13))
    # Ein oranges Band, das nach hinten breiter wird
    s.flaeche([(0.078, 0.2), (0.152, 0.2), (0.152, 0.2145), (0.09, 0.2145)], SIGNAL)
    s.linie([(0.078, 0.2), (0.09, 0.2145), (0.152, 0.2145)], 0.001, SIGNAL_DUNKEL)
    s.flaeche([(0.056, 0.13), (0.152, 0.13), (0.152, 0.167), (0.08, 0.167)], SIGNAL)
    s.linie([(0.056, 0.13), (0.08, 0.167)], 0.0016, TINTE)
    s.linie([(0.05, 0.13), (0.074, 0.167)], 0.0026, SIGNAL)
    # Schlitze zum Kühlen
    for k in range(5):
        z = -0.078 + k * 0.0105
        s.linie([(z, 0.145), (z + 0.006, 0.16)], 0.0042, TINTE)
        s.linie([(z + 0.0023, 0.1452), (z + 0.0083, 0.1602)], 0.0009, "#fffaf0", 0.8)
    # Dreieck mit einem Stern: Vorsicht, Strahl
    z, h, k = 0.024, 0.2205, 0.0085
    s.flaeche([(z - k, h - k * 0.72), (z + k, h - k * 0.72), (z, h + k * 0.95)], TINTE)
    s.flaeche([(z - k * 0.66, h - k * 0.52), (z + k * 0.66, h - k * 0.52), (z, h + k * 0.58)], SIGNAL)
    for w in np.radians((90, 210, 330)):
        s.linie([(z, h - k * 0.14), (z + np.cos(w) * k * 0.36, h - k * 0.14 + np.sin(w) * k * 0.36)], 0.0011, TINTE)
    # Eine Nummer aus Strichen
    for k, breit in enumerate((2, 1, 1, 3, 1, 2, 1, 1, 2)):
        s.linie([(0.041 + k * 0.0031, 0.2155), (0.041 + k * 0.0031, 0.2255)], 0.0006 * breit, TINTE, 0.9)
    for z, h in ((-0.085, 0.2095), (-0.027, 0.2095), (0.068, 0.2095), (-0.085, 0.1605), (0.0225, 0.1605), (0.0225, 0.1415), (0.143, 0.2205), (0.143, 0.1415)):
        s.schraube(z, h)
    # Abgeplatzter Lack vor allem an den Kanten, dazu feine Kratzer
    for h in (0.2025, 0.2335, 0.1665, 0.1385):
        for z in zufall.uniform(-0.09, 0.148, 9):
            s.abgeplatzt(z, h + zufall.normal(0, 0.0012), zufall.uniform(0.0009, 0.003))
    for _ in range(14):
        z, h, w = zufall.uniform(-0.09, 0.14), zufall.choice([0.219, 0.15]) + zufall.normal(0, 0.007), zufall.normal(0.25, 0.3)
        lang = zufall.uniform(0.006, 0.022)
        s.linie([(z, h), (z + lang * np.cos(w), h + lang * np.sin(w))], 0.0005, "#fffaf0", 0.75)

s = Streifen(DARAUF)
s.falten(-0.09, 0.105, -0.05, 0.05, 5)
s.warnstreifen(-0.124, -0.093, -0.05, 0.05)
s.fuge((-0.0925, -0.05), (-0.0925, 0.05))
s.fuge((-0.005, -0.05), (-0.005, 0.05))
s.fuge((0.074, -0.05), (0.074, 0.05))
for seite in (-1, 1):
    # Pfeile zur Düse
    for k in range(3):
        z = -0.075 + k * 0.017
        s.linie([(z + 0.008, seite * 0.0145), (z, seite * 0.0185), (z + 0.008, seite * 0.0225)], 0.0026, SIGNAL)
    for z in (0.003, 0.066):
        s.schraube(z, seite * 0.019)
    s.linie([(0.012, seite * 0.0185), (0.058, seite * 0.0185)], 0.0036, TINTE)
    for z in zufall.uniform(-0.09, 0.1, 7):
        s.abgeplatzt(z, seite * 0.0235, zufall.uniform(0.0009, 0.0026))

ziel = pathlib.Path(__file__).parent.parent / "spiel" / "texturen" / "lasergeraet.png"
bild.resize((N, N), Image.LANCZOS).save(ziel)
print(ziel.name, "fertig")
