"""Baut die Räume im Raumschiff und speichert sie in spiel/modelle/. Alles ist selbst gemacht, ohne fremde Modelle.

Aufruf: python3 innenraum.py
Vorne ist -z, der Boden liegt bei y = 0, alle Maße in Metern. Aufteilung von vorn nach hinten:
Cockpit (z -8.5 bis -4.5), Wohnraum mit vier Betten (z -4.5 bis 2.5), darin hinten rechts die Küche
und hinten links die Toilette mit eigener Tür.
"""
import numpy as np

from modelle import eigenbau, quader, zylinder

HELL, WAND, GRAU, DUNKEL, ORANGE = "#d5dbe2", "#b9c1cb", "#7d8794", "#2b3038", "#e08a2e"
STOFF, KISSEN, HOLZ, WEISS, BLAU = "#3f6f8f", "#e9e4d8", "#a9825a", "#eef1f4", "#6fd0ff"
HOEHE = 2.6
DICKE = 0.16


def kasten(x, y, z, farbe):
    """Ein Quader aus drei Bereichen, zum Beispiel x = (0, 2)."""
    a = np.array([x, y, z], float)
    return quader(a.mean(1), a[:, 1] - a[:, 0], farbe)


def wand(achse, stelle, von, bis, loecher=(), farbe=WAND):
    """Eine Wand quer zur Achse ("x" oder "z") mit Fenstern und Türen als (von, bis, unten, oben)."""
    teile = []

    def stueck(a, b, unten, oben):
        if b - a > 0.01 and oben - unten > 0.01:
            dick, lang = (stelle - DICKE / 2, stelle + DICKE / 2), (a, b)
            x, z = (dick, lang) if achse == "x" else (lang, dick)
            # Unten läuft ein oranger Streifen um den ganzen Raum.
            for u, o, f in ((0, 0.12, DUNKEL), (0.12, 0.86, farbe), (0.86, 0.94, ORANGE), (0.94, HOEHE, farbe)):
                if min(o, oben) > max(u, unten):
                    teile.append(kasten(x, (max(u, unten), min(o, oben)), z, f))

    stelle_jetzt = von
    for a, b, unten, oben in sorted(loecher):
        stueck(stelle_jetzt, a, 0, HOEHE)
        stueck(a, b, 0, unten)
        stueck(a, b, oben, HOEHE)
        stelle_jetzt = b
    stueck(stelle_jetzt, bis, 0, HOEHE)
    return teile


def etagenbett(z):
    """Zwei Betten übereinander an der linken Wand, mit Leiter."""
    teile = []
    for y in (0.4, 1.5):
        teile += [
            kasten((-3.12, -2.12), (y - 0.12, y), (z, z + 2.0), GRAU),
            kasten((-3.08, -2.18), (y, y + 0.16), (z + 0.04, z + 1.96), WEISS),
            kasten((-3.1, -2.14), (y + 0.08, y + 0.2), (z + 0.6, z + 1.98), STOFF),
            kasten((-2.98, -2.28), (y + 0.16, y + 0.28), (z + 0.1, z + 0.5), KISSEN),
        ]
    for ecke in (z + 0.03, z + 1.97):
        teile += [kasten((x - 0.04, x + 0.04), (0, 2.0), (ecke - 0.04, ecke + 0.04), DUNKEL) for x in (-3.08, -2.12)]
    teile.append(kasten((-2.14, -2.1), (1.62, 1.86), (z + 0.7, z + 1.95), ORANGE))
    teile += [kasten((-2.08, -2.04), (h, h + 0.05), (z + 0.12, z + 0.52), ORANGE) for h in (0.35, 0.7, 1.05, 1.4)]
    teile += [kasten((-2.09, -2.03), (0, 1.75), (k - 0.03, k + 0.03), ORANGE) for k in (z + 0.12, z + 0.52)]
    return teile


def sitz(x, z):
    return [
        zylinder_stehend((x, 0.2, z), 0.12, 0.4, DUNKEL), kasten((x - 0.32, x + 0.32), (0.4, 0.54), (z - 0.32, z + 0.32), STOFF),
        kasten((x - 0.32, x + 0.32), (0.54, 1.35), (z + 0.24, z + 0.4), STOFF),
        kasten((x - 0.2, x + 0.2), (1.35, 1.62), (z + 0.26, z + 0.38), ORANGE),
        kasten((x - 0.42, x - 0.34), (0.54, 0.76), (z - 0.25, z + 0.3), GRAU), kasten((x + 0.34, x + 0.42), (0.54, 0.76), (z - 0.25, z + 0.3), GRAU),
    ]


def zylinder_stehend(mitte, radius, hoehe, farbe, ecken=12):
    e, f = zylinder((0, 0, 0), radius, hoehe, farbe, ecken)
    return np.stack([e[:, :, 1], e[:, :, 0], -e[:, :, 2]], 2) + np.array(mitte), f


def huelle():
    teile = [
        kasten((-2.4, 2.4), (-0.2, 0), (-8.6, -4.5), GRAU), kasten((-3.2, 3.2), (-0.2, 0), (-4.5, 2.6), GRAU),
        kasten((-2.5, 2.5), (HOEHE, HOEHE + 0.2), (-8.6, -4.5), HELL), kasten((-3.3, 3.3), (HOEHE, HOEHE + 0.2), (-4.5, 2.6), HELL),
        # Läufer auf dem Boden
        kasten((-0.7, 0.7), (0, 0.012), (-8.0, 2.4), "#8f99a6"),
        # Bug vor der Scheibe, den sieht man vom Pilotensitz aus
        quader((0, 0.42, -9.6), (3.6, 0.5, 2.2), ORANGE), quader((0, 0.5, -10.9), (2.4, 0.3, 0.9), DUNKEL),
    ]
    teile += wand("z", -8.5, -2.4, 2.4, [(-2.1, 2.1, 0.95, 2.35)])
    teile += [kasten((x - 0.05, x + 0.05), (0.95, 2.35), (-8.56, -8.44), DUNKEL) for x in (-0.95, 0.95)]
    teile += wand("x", -2.4, -8.5, -4.5, [(-7.9, -5.7, 1.0, 2.2)]) + wand("x", 2.4, -8.5, -4.5, [(-7.9, -5.7, 1.0, 2.2)])
    teile += wand("z", -4.5, -3.2, 3.2, [(-0.85, 0.85, 0, 2.2)])
    teile += wand("x", -3.2, -4.5, 2.5) + wand("x", 3.2, -4.5, 2.5, [(-3.9, -0.7, 0.95, 2.15)])
    teile += wand("z", 2.5, -3.2, 3.2)
    # Trennwände der Toilette
    teile += wand("z", 0.45, -3.2, -1.1) + wand("x", -1.1, 0.45, 2.5, [(1.0, 1.9, 0, 2.1)])
    # Luke zum Maschinenraum
    teile += [kasten((-0.6, 0.6), (0.1, 2.1), (2.36, 2.43), GRAU), kasten((-0.5, 0.5), (0.2, 2.0), (2.33, 2.37), DUNKEL),
              kasten((0.25, 0.4), (1.0, 1.2), (2.29, 2.34), ORANGE)]
    return teile


def einrichtung():
    teile = etagenbett(-4.35) + etagenbett(-2.1)
    # Cockpit: Pult mit Bildschirmen und zwei Sitze. Der linke ist der Pilotensitz.
    teile += [kasten((-2.3, 2.3), (0, 0.72), (-8.42, -7.75), DUNKEL), quader((0, 0.82, -8.1), (4.6, 0.2, 0.66), GRAU, 0.7)]
    teile += [quader((x, 0.95, -8.12), (0.7, 0.1, 0.34), BLAU, 0.8) for x in (-1.75, -0.7, 0.7, 1.75)]
    for i, farbe in enumerate(["#e5483f", "#ffd34d", "#7be07b", BLAU] * 3):
        teile.append(kasten((-0.24 + 0.09 * (i % 4 * 1.4), -0.18 + 0.09 * (i % 4 * 1.4)), (0.9, 0.96), (-7.96 + 0.08 * (i // 4), -7.92 + 0.08 * (i // 4)), farbe))
    teile += sitz(0, -6.75) + sitz(1.55, -6.3) + sitz(-1.55, -6.3)
    # Steuerknüppel
    teile += [kasten((-0.03, 0.03), (0.5, 0.86), (-7.42, -7.36), GRAU), kasten((-0.05, 0.05), (0.84, 1.0), (-7.44, -7.34), ORANGE)]
    # Wohnraum: Tisch mit Bank und Hockern unter dem Fenster
    teile += [kasten((2.55, 3.1), (0, 0.45), (-3.9, -0.7), GRAU), kasten((2.55, 3.1), (0.45, 0.58), (-3.88, -0.72), STOFF),
              zylinder_stehend((1.85, 0.36, -2.3), 0.09, 0.72, DUNKEL), kasten((1.4, 2.3), (0.72, 0.78), (-3.1, -1.5), HOLZ),
              zylinder_stehend((1.7, 0.83, -2.6), 0.05, 0.11, ORANGE), zylinder_stehend((2.0, 0.83, -1.9), 0.05, 0.11, WEISS)]
    teile += [zylinder_stehend((1.05, 0.23, z), 0.2, 0.46, ORANGE) for z in (-2.75, -1.85)]
    # Küche: Zeile an der rechten Wand mit Spüle, Herd, Oberschrank und Kühlschrank
    teile += [kasten((2.5, 3.1), (0.1, 0.86), (-0.3, 1.7), HELL), kasten((2.55, 3.1), (0, 0.1), (-0.3, 1.7), DUNKEL),
              kasten((2.44, 3.12), (0.86, 0.92), (-0.34, 1.7), HOLZ),
              kasten((2.6, 3.0), (0.921, 0.93), (-0.1, 0.4), DUNKEL), kasten((2.96, 3.02), (0.92, 1.2), (0.12, 0.18), GRAU),
              kasten((2.8, 3.02), (1.16, 1.2), (0.12, 0.18), GRAU),
              kasten((2.52, 3.04), (0.921, 0.935), (0.75, 1.45), DUNKEL),
              kasten((2.75, 3.1), (1.55, 2.2), (-0.3, 1.7), HELL), kasten((2.44, 3.1), (0, 2.1), (1.75, 2.4), WEISS),
              kasten((2.41, 2.44), (1.0, 1.5), (1.82, 1.86), DUNKEL)]
    teile += [zylinder_stehend((x, 0.94, z), 0.1, 0.012, "#e5483f") for x in (2.66, 2.9) for z in (0.93, 1.27)]
    teile += [kasten((2.47, 2.5), (0.7, 0.74), (z, z + 0.4), DUNKEL) for z in (-0.2, 0.45, 1.1)]
    teile += [kasten((2.72, 2.75), (1.62, 1.66), (z, z + 0.4), DUNKEL) for z in (-0.2, 0.45, 1.1)]
    teile += [zylinder_stehend((2.78, 1.03, 1.1), 0.13, 0.18, GRAU), kasten((2.56, 2.66), (0.98, 1.1), (1.08, 1.12), DUNKEL)]
    # Toilette und Waschbecken
    teile += [zylinder_stehend((-2.6, 0.2, 1.75), 0.2, 0.4, WEISS), zylinder_stehend((-2.55, 0.42, 1.75), 0.25, 0.06, WEISS),
              zylinder_stehend((-2.55, 0.452, 1.75), 0.16, 0.012, DUNKEL), kasten((-3.1, -2.82), (0.35, 0.95), (1.5, 2.0), WEISS),
              kasten((-2.98, -2.9), (0.95, 0.98), (1.7, 1.8), GRAU),
              kasten((-2.4, -1.75), (0.7, 0.85), (0.55, 0.95), WEISS), kasten((-2.3, -1.85), (0.851, 0.86), (0.62, 0.88), GRAU),
              kasten((-2.1, -2.05), (0.85, 1.02), (0.56, 0.6), GRAU), kasten((-2.4, -1.75), (1.25, 1.95), (0.54, 0.56), "#9fc4d8"),
              zylinder_stehend((-1.35, 0.85, 2.3), 0.07, 0.14, KISSEN)]
    return teile


if __name__ == "__main__":
    eigenbau("innen_huelle", *huelle())
    eigenbau("innen_einrichtung", *einrichtung())
    eigenbau("innen_tuer", kasten((-0.03, 0.03), (0, 2.1), (-0.45, 0.45), ORANGE), kasten((-0.045, 0.045), (1.0, 1.1), (0.25, 0.37), DUNKEL))
