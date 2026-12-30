"""Rechnet das Muster für die Übergänge am Boden aus: spiel/texturen/uebergang.png, benutzt von spiel/shader/boden.gdshaderinc.

Alles ist selbst gerechnet, es stecken keine Fotos darin. Das Bild lässt sich ohne Naht wiederholen. Die vier Kanäle:
  rot    große, weiche Flecken. Damit verläuft eine Grenze in Bögen statt gerade.
  grün   kleine Büschel. Damit franst die Wiese am Rand aus.
  blau   Kiesel aus ebenen Flächen, hell und dunkel, wie der Fels daneben.
  alpha  Reihenfolge der Kiesel: Wenig Kies zeigt nur einzelne Steine, viel Kies deckt den Boden zu.
Rot, grün und alpha sind gleichmäßig verteilt: Der Wert 0,3 heißt, dass 30 % der Fläche darunter liegen.
Aufruf: python3 uebergangstextur.py   Braucht numpy, scipy und Pillow.
"""
import pathlib

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

GROSS = 1024
ZIEL = pathlib.Path(__file__).parent.parent / "spiel" / "texturen" / "uebergang.png"
zufall = np.random.default_rng(90)


def gleichmaessig(werte):
    """Verteilt die Werte gleichmäßig auf 0 bis 1, die Reihenfolge bleibt."""
    rang = np.empty(werte.size)
    rang[np.argsort(werte, axis=None, kind="stable")] = np.linspace(0, 1, werte.size)
    return rang.reshape(werte.shape)


def flecken(von, bis, abfall):
    """Weiches Rauschen ohne Naht. von und bis: wie viele Wellen auf das Bild passen."""
    f = np.hypot(*np.meshgrid(np.fft.fftfreq(GROSS) * GROSS, np.fft.fftfreq(GROSS) * GROSS))
    staerke = np.where((f >= von) & (f <= bis), 1.0 / np.maximum(f, 1.0) ** abfall, 0.0)
    bild = np.fft.ifft2(np.fft.fft2(zufall.normal(size=(GROSS, GROSS))) * staerke).real
    return bild / bild.std()


def punkte(anzahl, abstand):
    """Zufällige Punkte, die einander nicht zu nah kommen, dazu ihre Wiederholungen rund um das Bild."""
    da = np.empty((0, 2))
    versuche = zufall.uniform(0, GROSS, (anzahl * 40, 2))
    for p in versuche:
        d = np.abs(da - p)
        if len(da) == 0 or np.hypot(*np.minimum(d, GROSS - d).T).min() > abstand:
            da = np.vstack([da, p])
            if len(da) == anzahl:
                break
    ringsum = np.concatenate([da + [x * GROSS, y * GROSS] for x in (-1, 0, 1) for y in (-1, 0, 1)])
    return ringsum, np.tile(np.arange(len(da)), 9), len(da)


y, x = np.mgrid[0:GROSS, 0:GROSS] + 0.5
stellen = np.dstack([x, y]).reshape(-1, 2)

# Rot: große Flecken
rot = gleichmaessig(flecken(2, 60, 1.75))

# Grün: Büschel. Jedes wächst von seiner Mitte aus, manche früher, manche später.
mitten, wer, anzahl = punkte(620, 17)
verzogen = stellen + np.dstack([flecken(6, 90, 1.1), flecken(6, 90, 1.1)]).reshape(-1, 2) * 5.0
abstand, naechste = cKDTree(mitten).query(verzogen, k=4)
gross, frueh = zufall.uniform(20, 46, anzahl), zufall.uniform(0.0, 0.8, anzahl)
gruen = np.max(1.0 - abstand / gross[wer[naechste]] + frueh[wer[naechste]], axis=1).reshape(GROSS, GROSS)
gruen = gleichmaessig(gruen + flecken(30, 200, 0.6) * 0.07)

# Blau und alpha: Kiesel. Die Fläche zur nächsten Kante hin bestimmt, wie hell ein Stück des Steins ist.
mitten, wer, anzahl = punkte(2600, 10)
abstand, naechste = cKDTree(mitten).query(stellen, k=9)
ich = mitten[naechste[:, 0]]
kante, seite = np.full(len(stellen), np.inf), np.zeros((len(stellen), 2))
for k in range(1, 9):
    hin = mitten[naechste[:, k]] - ich
    lang = np.linalg.norm(hin, axis=1)
    bis_kante = lang / 2 - ((stellen - ich) * hin).sum(1) / lang
    naeher = bis_kante < kante
    kante[naeher], seite[naeher] = bis_kante[naeher], (hin / lang[:, None])[naeher]
nummer = wer[naechste[:, 0]]
groesse = zufall.uniform(0.0, 5.0, anzahl)[nummer]
# Die Sonne steht auf dem Planeten immer gleich (spiel/planeten/planet_1.tres: 24 Grad), rechts im Bild ist x, unten ist z.
licht = seite @ np.array([0.41, 0.91])
oben = kante > 7.0 + groesse
hell = np.where(oben, 0.74, 0.55 + 0.27 * licht) + zufall.uniform(-0.12, 0.12, anzahl)[nummer]
stein = kante > 1.0 + groesse * 0.8
blau = np.where(stein, hell, 0.16).reshape(GROSS, GROSS)
reihe = np.where(stein, zufall.permutation(anzahl)[nummer] / anzahl * 0.86, 0.86 + 0.14 * np.clip(kante / 5.0, 0, 1))
alpha = reihe.reshape(GROSS, GROSS)

bild = np.dstack([rot, gruen, np.clip(blau, 0, 1), alpha])
Image.fromarray((bild * 255 + 0.5).astype("u1"), "RGBA").save(ZIEL, optimize=True)
print(ZIEL.name, ZIEL.stat().st_size // 1024, "KB,", "Steine decken %.0f %%" % (stein.mean() * 100))
