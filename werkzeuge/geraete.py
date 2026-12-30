"""Baut Geräte, Fahrzeug, Drohne, Werkzeuge und alles, was der Spieler setzen kann, im selben Stil wie das Raumschiff.

Alles ist selbst gemacht: gleiche Farben, abgeschrägte und abgewetzte Kanten, eingerechnetes Licht (formen.py).

Aufruf: python3 geraete.py [NAME ...]      Ohne Namen baut es alles neu, mit Namen nur diese Modelle.

Der Nullpunkt liegt unten in der Mitte, alle Maße in Metern. Geräte schauen hier nach -z, wie im Raumschiff.
Im Spiel ist ihre Vorderseite +z, deshalb drehen wir sie beim Speichern um.
"""
import sys

import numpy as np

from formen import (
    ANZUG, ANZUG_MATT, BLECH, HOLZ, HOLZ_HELL, LUFT, LUFT_TIEF, MOOS, MOOS_TIEF, PAPIER, PAPIER_MATT, SIGNAL, SIGNAL_DUNKEL, STAHL, STOFF, STREIFEN,
    Slotfarbe, AUGE, HANDSCHUH, HOSE, HOSE_MATT, SCHUH, GEIST, GEIST_LICHT, GEIST_MATT, GEIST_RING, VISIER, VISIER_TIEF, WANDFARBE, WANDFARBE_TIEF, TINTE, TINTE_HELL, TINTE_RAND, Bau, abgewetzt, backen, drehmatrix, farbwert, nach_aussen, speichern, wuerfel,
)
from schiff import WARM, Raum, bildschirm, fass, kiste, scheibe as glasscheibe

STEIN, EISEN, SEIL = "#a39794", "#8d98a9", "#c4aa80"
GLUT, GUMMI = "#ff8b3d", "#262a2f"


# --- Helfer -----------------------------------------------------------------------------------------------------

def gepresst(r, profil, breite, farbe, fase=0.03, fein=0.4, mitte=0.0):
    """Zieht ein Seitenprofil aus (z, y)-Punkten in die Breite. Die Kanten links und rechts sind abgeschrägt.

    Hat das Profil eine Ecke, die nach innen zeigt, muss sie als erste in der Liste stehen.
    """
    p = np.array(profil, float)
    weg = p - p.mean(0)
    innen = p - weg / np.linalg.norm(weg, axis=1)[:, None] * fase * 1.3

    def schnitt(form, x):
        return np.array([(x, y, z) for z, y in form])

    b = breite / 2
    r.koerper(schnitt(p, mitte - b + fase), schnitt(p, mitte + b - fase), farbe, fein, False)
    for s in (-1, 1):
        r.koerper(schnitt(p, mitte + s * (b - fase)), schnitt(innen, mitte + s * b), abgewetzt(farbe), fein, False)
        q = schnitt(innen, mitte + s * b)
        r.dazu(nach_aussen(np.array([[q[0], q[i], q[i + 1]] for i in range(1, len(q) - 1)]), np.array([mitte, *p.mean(0)[::-1]])), farbe, fein=fein)
    return r


def scheibe(r, ecken, rand, zu, farbe=TINTE, schein=LUFT_TIEF):
    """Ein dunkles Fenster mit einem hellen Streifen, als würde sich der Himmel darin spiegeln. ecken im Kreis."""
    r.tafel(ecken, farbe, 1, 1, rand, 0.012, 0.008, None, zu=zu)
    q = np.asarray(ecken, float)
    n = np.cross(q[1] - q[0], q[3] - q[0])
    n = n / np.linalg.norm(n)
    n = n if np.dot(n, np.asarray(zu) - q.mean(0)) > 0 else -n

    def punkt(u, v):
        return (q[0] * (1 - u) + q[1] * u) * (1 - v) + (q[3] * (1 - u) + q[2] * u) * v + n * 0.018

    for a, b in ((0.2, 0.34), (0.4, 0.46)):
        r.viereck([punkt(a, 0.16), punkt(b, 0.16), punkt(b + 0.16, 0.84), punkt(a + 0.16, 0.84)], schein, zu=q.mean(0) + n)


def ringe(r, ort, radius, stellen, breite, farbe, ecken=14, achse="x"):
    """Schmale Bänder um einen Zylinder."""
    n = "xyz".index(achse)
    for s in stellen:
        o = np.array(ort, float)
        o[n] = s - breite / 2
        r.zylinder(o, radius, breite, farbe, ecken, 0.01, achse=achse)


def tasten(r, x, y, z, farben, neigung=0.0, abstand=0.05):
    for i, ton in enumerate(farben):
        r.kasten((-0.015, 0.015), (-0.012, 0.012), (-0.012, 0.004), ton, 0.004, "z+", (drehmatrix("x", neigung), (x + i * abstand, y, z)))


def schraube(r, ort, achse="z", groesse=0.018, farbe=STAHL):
    r.zylinder(ort, groesse, groesse * 0.7, farbe, 6, 0.003, achse=achse)


# --- Bauteile für Häuser ----------------------------------------------------------------------------------------
# Wände liegen hier quer (x). In der Datei stehen sie längs (z), so wie die Szenen sie erwarten.

REIHEN = (0.1, 0.62, 0.68, 1.55, 2.4)
REIHENFARBEN = (WANDFARBE_TIEF, SIGNAL, WANDFARBE, WANDFARBE)


def wandtafeln(r, von, bis, spalten=1):
    """Die Verkleidung einer Wand, von beiden Seiten."""
    stellen = (np.array(REIHEN) - 0.1) / 2.3
    for s in (-1, 1):
        z = s * 0.026
        r.tafel([(von, 0.1, z), (bis, 0.1, z), (bis, 2.4, z), (von, 2.4, z)], lambda i, j: REIHENFARBEN[j], spalten, stellen,
                0.007, 0.016, 0.009, zu=(0, 1, s * 9), fein=0.8)


def wandrahmen(r, oben=2.4):
    for s in (-1, 1):
        r.kasten(sorted((s * 1.0, s * 0.92)), (0, 2.5), (-0.05, 0.05), TINTE_RAND, 0.012, "y-", fein=0.8)
    r.kasten((-0.92, 0.92), (oben, 2.5), (-0.047, 0.047), TINTE_RAND, 0.012, "x- x+", fein=0.8)


def wand():
    r = Raum()
    wandrahmen(r)
    r.kasten((-0.92, 0.92), (0, 0.1), (-0.047, 0.047), TINTE_RAND, 0.012, "x- x+ y-", fein=0.8)
    r.kasten((-0.035, 0.035), (0.1, 2.4), (-0.05, 0.05), TINTE_RAND, 0.012, "y- y+", fein=0.8)
    for s in (-1, 1):
        wandtafeln(r, *sorted((s * 0.92, s * 0.035)))
    return r


def tuerrahmen():
    r = Raum()
    wandrahmen(r, 2.3)
    for s in (-1, 1):
        wandtafeln(r, *sorted((s * 0.92, s * 0.64)))
        r.kasten(sorted((s * 0.92, s * 0.64)), (0, 0.1), (-0.047, 0.047), TINTE_RAND, 0.012, "x- x+ y-", fein=0.8)
        r.kasten(sorted((s * 0.55, s * 0.65)), (0, 2.2), (-0.085, 0.085), SIGNAL, 0.018, "y- y+", fein=0.8)
        # Schräge Ecke oben, wie bei den Bögen im Raumschiff
        ecke = [(s * 0.551, 2.02), (s * 0.4, 2.201), (s * 0.551, 2.201)]
        r.koerper([(x, y, -0.083) for x, y in ecke], [(x, y, 0.083) for x, y in ecke], SIGNAL)
    r.kasten((-0.65, 0.65), (2.2, 2.31), (-0.085, 0.085), SIGNAL, 0.018, fein=0.8)
    return r


def wandfeld(r, x, y, spalten=1, reihen=1, ton=None):
    """Ein Stück Verkleidung an einer beliebigen Stelle der Wand, von beiden Seiten."""
    for s in (-1, 1):
        z = s * 0.026
        r.tafel([(x[0], y[0], z), (x[1], y[0], z), (x[1], y[1], z), (x[0], y[1], z)], ton or WANDFARBE, spalten, reihen, 0.007, 0.016, 0.009, zu=(0, 1, s * 9), fein=0.8)


def wand_streben():
    """Eine Wand mit sichtbaren Trägern: zwei Streben über Kreuz auf jeder Seite."""
    r = Raum()
    wandrahmen(r)
    r.kasten((-0.92, 0.92), (0, 0.1), (-0.047, 0.047), TINTE_RAND, 0.012, "x- x+ y-", fein=0.8)
    wandfeld(r, (-0.92, 0.92), (0.1, 2.4), 2, 3)
    w = np.degrees(np.arctan2(2.3, 1.84))
    for s in (-1, 1):
        for k, richtung in enumerate((1, -1)):
            tief = 0.05 + k * 0.012
            r.kasten((-1.43, 1.43), (-0.045, 0.045), sorted((s * tief, s * (tief + 0.022))), SIGNAL_DUNKEL, 0.008, "z-" if s > 0 else "z+", (drehmatrix("z", w * richtung), (0, 1.25, 0)))
        r.kasten((-0.14, 0.14), (1.11, 1.39), sorted((s * 0.07, s * 0.095)), TINTE_RAND, 0.01, "z-" if s > 0 else "z+")
    return r


def wand_niedrig():
    """Eine Brüstung, 1,1 m hoch, zum Beispiel für eine Terrasse."""
    r = Raum()
    for s in (-1, 1):
        r.kasten(sorted((s * 1.0, s * 0.92)), (0, 1.04), (-0.05, 0.05), TINTE_RAND, 0.012, "y- y+", fein=0.8)
    r.kasten((-0.92, 0.92), (0, 0.1), (-0.047, 0.047), TINTE_RAND, 0.012, "x- x+ y-", fein=0.8)
    r.kasten((-1.0, 1.0), (1.04, 1.12), (-0.075, 0.075), HOLZ_HELL, 0.018, "x- x+", fein=0.8)
    wandfeld(r, (-0.92, 0.92), (0.1, 0.62), 2, 1, WANDFARBE_TIEF)
    wandfeld(r, (-0.92, 0.92), (0.62, 1.04), 2, 1)
    return r


def durchgang():
    """Ein breiter, offener Bogen ohne Wand an den Seiten."""
    r = Raum()
    wandrahmen(r, 2.3)
    for s in (-1, 1):
        r.kasten(sorted((s * 0.93, s * 0.8)), (0, 2.22), (-0.085, 0.085), SIGNAL, 0.018, "y- y+", fein=0.8)
        ecke = [(s * 0.801, 1.86), (s * 0.45, 2.201), (s * 0.801, 2.201)]
        r.koerper([(x, y, -0.083) for x, y in ecke], [(x, y, 0.083) for x, y in ecke], SIGNAL)
    r.kasten((-0.93, 0.93), (2.2, 2.31), (-0.085, 0.085), SIGNAL, 0.018, fein=0.8)
    return r


def fensterrahmen(r, x, y, farbe=SIGNAL):
    """Ein Rahmen um ein Fensterloch, außen und innen gleich."""
    for s in (0, 1):
        r.kasten(sorted((x[s], x[s] + (0.06 if s else -0.06))), (y[0] - 0.06, y[1] + 0.06), (-0.075, 0.075), farbe, 0.014, fein=0.8)
        r.kasten(x, sorted((y[s], y[s] + (0.06 if s else -0.06))), (-0.075, 0.075), farbe, 0.014, "x- x+", fein=0.8)


def fensterwand():
    r, glas = Raum(), Bau()
    wandrahmen(r)
    r.kasten((-0.92, 0.92), (0, 0.1), (-0.047, 0.047), TINTE_RAND, 0.012, "x- x+ y-", fein=0.8)
    x, y = (-0.52, 0.52), (0.98, 1.98)
    wandfeld(r, (-0.92, 0.92), (0.1, 0.62), 2, 1, WANDFARBE_TIEF)
    wandfeld(r, (-0.92, 0.92), (0.62, y[0]), 1, 1)
    wandfeld(r, (-0.92, 0.92), (y[1], 2.4), 1, 1)
    for s in (-1, 1):
        wandfeld(r, sorted((s * 0.92, s * 0.52)), y)
    fensterrahmen(r, x, y)
    r.kasten((-0.02, 0.02), y, (-0.03, 0.03), TINTE_RAND, 0.006, "y- y+")
    r.kasten((-0.6, 0.6), (y[0] - 0.085, y[0] - 0.055), (-0.13, 0.13), HOLZ_HELL, 0.01)
    glasscheibe(glas, [(x[0], y[0], 0), (x[1], y[0], 0), (x[1], y[1], 0), (x[0], y[1], 0)])
    return r, glas


def panoramafenster():
    """Fast die ganze Wand ist Glas. Streichen kann man den Streifen unten."""
    r, glas = Raum(), Bau()
    wandrahmen(r)
    r.kasten((-0.92, 0.92), (0, 0.1), (-0.047, 0.047), TINTE_RAND, 0.012, "x- x+ y-", fein=0.8)
    wandfeld(r, (-0.92, 0.92), (0.1, 0.4), 2, 1)
    x, y = (-0.84, 0.84), (0.48, 2.32)
    fensterrahmen(r, x, y, TINTE_HELL)
    for h in (1.6,):
        r.kasten(x, (h - 0.02, h + 0.02), (-0.03, 0.03), TINTE_RAND, 0.006, "x- x+")
    glasscheibe(glas, [(x[0], y[0], 0), (x[1], y[0], 0), (x[1], y[1], 0), (x[0], y[1], 0)])
    return r, glas


def tuerblatt():
    """Eine Drehtür. Das Scharnier ist der Nullpunkt, das Blatt reicht nach +x."""
    r, glas = Raum(), Bau()
    x, y = (0.02, 1.08), (0.02, 2.0)
    f = ((0.3, 0.8), (1.2, 1.75))
    for a, b, c, d in ((x[0], f[0][0], y[0], y[1]), (f[0][1], x[1], y[0], y[1]), (f[0][0], f[0][1], y[0], f[1][0]), (f[0][0], f[0][1], f[1][1], y[1])):
        r.kasten((a, b), (c, d), (-0.03, 0.03), WANDFARBE, 0, fein=0.8)
    for s in (-1, 1):
        r.kasten((0.12, 0.98), (0.2, 0.9), sorted((s * 0.03, s * 0.042)), WANDFARBE_TIEF, 0.008, "z-" if s > 0 else "z+")
        r.rohr([(0.96, 0.98, s * 0.03), (0.96, 0.98, s * 0.08), (0.84, 0.98, s * 0.08)], 0.014, SIGNAL)
    for a, b, c, d in ((0.27, 0.306, 1.17, 1.78), (0.794, 0.83, 1.17, 1.78), (0.2, 0.9, 1.176, 1.206), (0.2, 0.9, 1.744, 1.774)):
        t = 0.045 if b - a < 0.1 else 0.038  # die Querleisten stecken in den Pfosten
        r.kasten((max(a, 0.29), min(b, 0.81)) if t < 0.04 else (a, b), (c, d), (-t, t), TINTE_RAND, 0.006)
    glasscheibe(glas, [(0.3, 1.2, 0), (0.8, 1.2, 0), (0.8, 1.75, 0), (0.3, 1.75, 0)])
    return r, glas


def schiebetuerblatt():
    """Eine Hälfte der Schiebetür, von x = 0 bis 0,55. Die andere ist dieselbe, umgedreht."""
    r = Raum()
    r.kasten((0.003, 0.552), (0.02, 2.19), (-0.02, 0.02), TINTE_RAND, 0.006, fein=0.8)
    for s in (-1, 1):
        z = s * 0.02
        for a, b, ton in ((0.06, 0.62, WANDFARBE_TIEF), (0.62, 0.72, SIGNAL), (0.72, 2.0, WANDFARBE)):
            r.tafel([(0.02, a, z), (0.54, a, z), (0.54, b, z), (0.02, b, z)], ton, 1, 1, 0.006, 0.008, 0.006, fuge=None, zu=(0.3, 1, s * 9), fein=0.8)
        r.kasten((0.22, 0.34), (1.1, 1.7), sorted((s * 0.026, s * 0.034)), LUFT_TIEF, 0.004, "z-" if s > 0 else "z+", leuchten=(0, 0.6))
    return r


def lichtschalter():
    """Die Platte eines Lichtschalters im Schiff. Der Nullpunkt liegt hinten in der Mitte, vorn ist -z.
    Der kleine Punkt leuchtet immer, damit man ihn im Dunkeln findet."""
    r = Raum()
    r.kasten((-0.045, 0.045), (-0.07, 0.07), (-0.014, 0), STAHL, 0.005, "z+")
    r.kasten((-0.027, 0.027), (-0.042, 0.03), (-0.0185, -0.014), TINTE, 0, "z+")
    r.kasten((-0.008, 0.008), (0.044, 0.056), (-0.019, -0.014), LUFT, 0, "z+", leuchten=(0, 2.0))
    return r


def lichtwippe():
    """Die Wippe des Lichtschalters. Sie kippt um den Nullpunkt."""
    r = Raum()
    r.koerper([(-0.023, -0.032, 0), (0.023, -0.032, 0), (0.023, 0.032, 0), (-0.023, 0.032, 0)][::-1],
              [(-0.023, -0.032, -0.012), (0.023, -0.032, -0.012), (0.023, 0.032, -0.012), (-0.023, 0.032, -0.012)][::-1], PAPIER)
    r.kasten((-0.012, 0.012), (0.012, 0.02), (-0.014, -0.012), SIGNAL, 0, "z+")
    return r


def dach_schraeg():
    """Eine Schräge, vorn (-z) 1 m höher als hinten. Zwei davon ergeben einen First."""
    r = Raum()
    w = np.degrees(np.arctan2(1.0, 2.0))
    lang = np.hypot(1.0, 2.0) / 2
    l = (drehmatrix("x", w), (0, 0.5, 0))
    for s in (-1, 1):
        r.kasten(sorted((s * 1.0, s * 0.9)), (0, 0.17), (-lang, lang), TINTE_RAND, 0.014, "y+", l, fein=0.8)
        r.kasten((-0.9, 0.9), (0, 0.17), sorted((s * lang, s * (lang - 0.1))), TINTE_RAND, 0.014, "x- x+ y+", l, fein=0.8)
    f = lambda x, y, z: versetzen_(l, x, y, z)
    r.tafel([f(-0.9, 0.07, -lang + 0.1), f(0.9, 0.07, -lang + 0.1), f(0.9, 0.07, lang - 0.1), f(-0.9, 0.07, lang - 0.1)], PAPIER_MATT, 2, 2, 0.012, 0.018, 0.01, zu=(0, -9, 0), fein=0.8)
    r.tafel([f(-1, 0.168, lang), f(1, 0.168, lang), f(1, 0.168, -lang), f(-1, 0.168, -lang)], lambda i, j: SIGNAL_DUNKEL if (i + j) % 2 else "#cf7350", 4, 4, 0.008, 0.022, 0.01, zu=(0, 9, 0), fein=0.8)
    return r


def versetzen_(lage, x, y, z):
    return lage[0] @ np.array([x, y, z]) + np.array(lage[1])


def dach_glas():
    """Ein Dach aus Glas mit schmalen Trägern. Darunter bleibt es hell."""
    r, glas = Raum(), Bau()
    for s in (-1, 1):
        r.kasten(sorted((s * 1.0, s * 0.92)), (0, 0.17), (-1.0, 1.0), TINTE_RAND, 0.014, fein=0.8)
        r.kasten((-0.92, 0.92), (0, 0.17), sorted((s * 1.0, s * 0.92)), TINTE_RAND, 0.014, "x- x+", fein=0.8)
    r.kasten((-0.03, 0.03), (0.03, 0.15), (-0.92, 0.92), TINTE_RAND, 0.01, "z- z+", fein=0.8)
    r.kasten((-0.92, 0.92), (0.04, 0.14), (-0.03, 0.03), TINTE_RAND, 0.01, "x- x+", fein=0.8)
    glasscheibe(glas, [(-0.92, 0.1, -0.92), (0.92, 0.1, -0.92), (0.92, 0.1, 0.92), (-0.92, 0.1, 0.92)])
    return r, glas


def farbroller():
    """Damit streicht man Wände. Griff im Nullpunkt, die Walze zeigt nach oben und vorn (-z)."""
    r = Raum()
    r.zylinder((0, -0.16, 0), 0.021, 0.24, HOLZ, 8, 0.006)
    r.zylinder((0, -0.17, 0), 0.024, 0.04, SIGNAL, 8, 0.006)
    r.rohr([(0, 0.07, 0), (0, 0.2, 0), (0.14, 0.24, -0.02), (0.14, 0.33, -0.05), (0.1, 0.33, -0.05)], 0.008, STAHL, 6)
    r.zylinder((-0.11, 0.33, -0.05), 0.042, 0.21, WANDFARBE, 12, 0.008, achse="x")
    r.zylinder((-0.118, 0.33, -0.05), 0.02, 0.23, TINTE_RAND, 8, 0.004, achse="x")
    return r


def kabeltrommel():
    """Zeigt im Baumenü das Stromkabel: eine Trommel, von der ein Ende mit Stecker hängt."""
    r = Raum()
    for s in (-1, 1):
        r.zylinder((s * 0.2 - 0.02, 0.36, 0), 0.36, 0.04, TINTE_RAND, 16, 0.01, achse="x")
        r.zylinder((s * 0.228 - 0.01, 0.36, 0), 0.1, 0.02, SIGNAL, 12, 0.005, achse="x")
    r.zylinder((-0.18, 0.36, 0), 0.13, 0.36, STAHL, 12, 0.002, achse="x")
    for k in range(6):
        r.zylinder((-0.17 + k * 0.057, 0.36, 0), 0.26 + (k % 2) * 0.008, 0.05, SIGNAL_DUNKEL, 14, 0.014, achse="x")
    r.rohr([(0.05, 0.36, -0.26), (0.05, 0.12, -0.3), (0.05, 0.03, -0.42), (0.16, 0.03, -0.55)], 0.02, SIGNAL_DUNKEL)
    r.kasten((0.13, 0.25), (0.0, 0.08), (-0.66, -0.52), TINTE_RAND, 0.014)
    for s in (-1, 1):
        r.zylinder((0.19 + s * 0.03, 0.04, -0.72), 0.008, 0.07, STAHL, 6, 0.001, achse="z")
    return r


# --- Der Platz vor dem Schiff -----------------------------------------------------------------------------------

def wegleuchte():
    """Eine Notleuchte am Weg zur Schleuse: ein Pfosten auf drei Beinen, oben ein warmer Ring."""
    r = Raum()
    for k in range(3):
        w = k * 2 * np.pi / 3 + 0.4
        r.rohr([(np.cos(w) * 0.03, 0.34, np.sin(w) * 0.03), (np.cos(w) * 0.2, 0.0, np.sin(w) * 0.2)], 0.016, TINTE_RAND, 6)
    r.zylinder((0, 0.28, 0), 0.036, 0.52, STAHL, 8, 0.006)
    r.zylinder((0, 0.8, 0), 0.075, 0.05, SIGNAL, 10, 0.012)
    r.zylinder((0, 0.85, 0), 0.055, 0.12, WARM, 10, 0.004, leuchten=(2.6, 0))
    r.drehkoerper([(0.09, 0), (0.085, 0.025), (0.02, 0.06), (0, 0.06)], (0, 0.97, 0), SIGNAL, 10)
    return r


def frachtstapel():
    """Was die Mannschaft nach dem Absturz ausgeladen hat."""
    r = Raum()
    r.kasten((-0.95, 0.95), (0.0, 0.1), (-0.65, 0.65), HOLZ, 0.015)
    for x in (-0.62, 0.0, 0.62):
        r.kasten((x - 0.27, x + 0.27), (0.1, 0.13), (-0.68, 0.68), HOLZ_HELL, 0.01, "y-")
    r.einfuegen(kiste(0.86, 0.6, 0.7, SIGNAL_DUNKEL), 2, (-0.42, 0.13, 0.36))
    r.einfuegen(kiste(0.7, 0.5, 0.6, PAPIER_MATT, LUFT_TIEF), -5, (0.47, 0.13, 0.3))
    r.einfuegen(kiste(0.6, 0.4, 0.5, MOOS_TIEF), 9, (-0.38, 0.74, 0.27))
    r.einfuegen(fass(LUFT_TIEF, 0.74, 0.24), 0, (1.32, 0.0, 0.45))
    r.einfuegen(fass(SIGNAL, 0.74, 0.24), 30, (1.6, 0.0, 0.0))
    return r


def notlager():
    """Ein Sonnensegel an vier Stangen, darunter ein Tisch aus Kisten mit Funkgerät und zwei Hocker."""
    r = Raum()
    ecken = {(-1, -1): 2.05, (1, -1): 2.3, (1, 1): 2.0, (-1, 1): 2.2}
    p = {k: np.array([k[0] * 1.6, h, k[1] * 1.3]) for k, h in ecken.items()}
    for k, q in p.items():
        r.rohr([(q[0] * 1.03, -0.4, q[2] * 1.03), tuple(q + [0, 0.12, 0])], 0.026, STAHL, 6)
        r.zylinder((q[0], q[1] + 0.02, q[2]), 0.045, 0.08, SIGNAL, 8, 0.008)
    n = 6
    def segel(u, v):
        q = (p[(-1, -1)] * (1 - u) + p[(1, -1)] * u) * (1 - v) + (p[(-1, 1)] * (1 - u) + p[(1, 1)] * u) * v
        return q - [0, 0.5 * np.sin(np.pi * u) * np.sin(np.pi * v) * 0.55, 0]
    for i in range(n):
        for j in range(n):
            q = np.array([segel(i / n, j / n), segel((i + 1) / n, j / n), segel((i + 1) / n, (j + 1) / n), segel(i / n, (j + 1) / n)])
            ton = SIGNAL if i in (1, 4) else PAPIER
            for d in ([q[0], q[2], q[1]], [q[0], q[3], q[2]]):
                r.dazu(np.array([d]), ton, fein=None)
                # Der Stoff lässt etwas Sonne durch, deshalb ist er auch von unten hell.
                r.dazu(np.array([d[::-1]]) - [0, 0.012, 0], ton, (0.6, 0), fein=None)
    r.einfuegen(kiste(1.1, 0.62, 0.62, TINTE_HELL, SIGNAL), 0, (0, 0, 0.3))
    r.kasten((-0.3, 0.12), (0.63, 0.86), (-0.12, 0.12), MOOS_TIEF, 0.02, "y-")
    r.kasten((-0.26, -0.02), (0.68, 0.82), (-0.135, -0.12), LUFT_TIEF, 0.004, "z+", leuchten=(0, 1.0))
    r.zylinder((0.05, 0.745, -0.14), 0.028, 0.02, SIGNAL, 8, 0.004, achse="z")
    r.zylinder((0.08, 0.86, 0.06), 0.007, 0.55, STAHL, 6, 0.001)
    r.zylinder((0.38, 0.63, 0.02), 0.04, 0.1, PAPIER, 10, 0.006)
    for x, z in ((-0.95, -0.35), (0.9, -0.5)):
        r.zylinder((x, 0, z), 0.2, 0.36, SIGNAL_DUNKEL, 10, 0.02)
        r.zylinder((x, 0.36, z), 0.19, 0.06, STOFF, 10, 0.02)
    return r


def truemmer(art):
    """Ein abgerissenes Stück Außenhaut, das im Boden steckt."""
    r = Raum()
    if art == 0:
        l = (drehmatrix("z", 24) @ drehmatrix("x", -38), (0, 0.42, 0))
        r.kasten((-0.9, 0.9), (-0.05, 0.05), (-0.75, 0.75), "#5b5a6e", 0.02, lage=l)
        for x in (-0.6, 0.0, 0.6):
            r.kasten((x - 0.04, x + 0.04), (0.05, 0.11), (-0.72, 0.72), TINTE_RAND, 0.012, "y-", l)
        r.kasten((-0.86, 0.86), (0.05, 0.062), (0.4, 0.6), SIGNAL, 0.004, "y-", l)
    else:
        l = (drehmatrix("y", 30) @ drehmatrix("z", -62), (0, 0.5, 0))
        r.kasten((-1.1, 0.9), (-0.06, 0.06), (-0.35, 0.35), STAHL, 0.02, lage=l)
        r.kasten((-1.0, 0.8), (0.06, 0.1), (-0.05, 0.05), TINTE_RAND, 0.01, "y-", l)
        r.rohr([versetzen_(l, 0.5, 0.05, -0.2), versetzen_(l, 1.1, 0.12, -0.25), versetzen_(l, 1.3, 0.3, -0.1)], 0.03, SIGNAL_DUNKEL, 6)
    return r


def boden():
    """Eine Bodenplatte, 12 cm dick, mit geriffeltem Blech."""
    r = Raum()
    r.kasten((-1.0, 1.0), (0, 0.098), (-1.0, 1.0), TINTE_HELL, 0.012, "y-", fein=0.8)
    r.tafel([(-0.985, 0.104, 0.985), (0.985, 0.104, 0.985), (0.985, 0.104, -0.985), (-0.985, 0.104, -0.985)], BLECH, 2, 2, 0.01, 0.016, 0.01, TINTE, zu=(0, 9, 0), fein=0.8)
    for x in (-0.5, 0.5):
        for z in (-0.5, 0.5):
            for k in range(5):
                r.kasten((x - 0.36, x + 0.36), (0.118, 0.1245), (z - 0.32 + k * 0.16 - 0.012, z - 0.32 + k * 0.16 + 0.012), STAHL, 0.003, "y-", fein=None)
    return r


def dach():
    """Von unten sieht man eine Zimmerdecke, von oben Dachplatten."""
    r = Raum()
    for s in (-1, 1):
        r.kasten(sorted((s * 1.0, s * 0.9)), (0, 0.17), (-1.0, 1.0), TINTE_RAND, 0.014, "y+", fein=0.8)
        r.kasten((-0.9, 0.9), (0, 0.17), sorted((s * 1.0, s * 0.9)), TINTE_RAND, 0.014, "x- x+ y+", fein=0.8)
    r.kasten((-0.05, 0.05), (0.02, 0.1), (-0.9, 0.9), TINTE_RAND, 0.012, "z- z+ y+", fein=0.8)
    for s in (-1, 1):
        a, b = sorted((s * 0.05, s * 0.9))
        r.tafel([(a, 0.07, -0.9), (b, 0.07, -0.9), (b, 0.07, 0.9), (a, 0.07, 0.9)], PAPIER_MATT, 1, 2, 0.012, 0.018, 0.01, zu=(0, -9, 0), fein=0.8)
    r.tafel([(-1, 0.168, 1), (1, 0.168, 1), (1, 0.168, -1), (-1, 0.168, -1)], PAPIER_MATT, 2, 2, 0.012, 0.022, 0.014, zu=(0, 9, 0), fein=0.8)
    for x in (-0.5, 0.5):
        r.kasten((x - 0.03, x + 0.03), (0.18, 0.2), (-0.95, 0.95), STAHL, 0.008, "y-", fein=0.8)
    return r


def fundament(breite, tiefe, hoehe, oben=0.0):
    """Der Sockel, der im Hang steckt: ein dunkler Kasten mit Rippen und einem Flansch oben. Die Oberkante liegt bei oben."""
    r = Raum()
    b, t = breite / 2, tiefe / 2
    if tiefe < 0.2:
        r.kasten((-b, b), (oben - hoehe, oben), (-t, t), TINTE_HELL, 0.01, "y- y+", fein=0.8)
        for x in np.linspace(-b + 0.04, b - 0.04, 5):
            r.kasten((x - 0.03, x + 0.03), (oben - hoehe, oben), (-t - 0.012, t + 0.012), TINTE_RAND, 0.008, "y- y+", fein=0.8)
        return r
    r.kasten((-b + 0.05, b - 0.05), (oben - hoehe, oben - 0.05), (-t + 0.05, t - 0.05), TINTE_HELL, 0.02, "y- y+", fein=0.6)
    r.kasten((-b, b), (oben - 0.09, oben - 0.001), (-t, t), TINTE_RAND, 0.02, fein=0.6)
    for x in np.linspace(-b + 0.12, b - 0.12, max(3, round(breite / 0.45))):
        for s in (-1, 1):
            r.kasten((x - 0.04, x + 0.04), (oben - hoehe, oben - 0.09), sorted((s * (t - 0.055), s * (t - 0.015))), TINTE_RAND, 0.01, "y- y+ " + ("z-" if s > 0 else "z+"), fein=0.8)
    for z in np.linspace(-t + 0.16, t - 0.16, max(2, round(tiefe / 0.5))):
        for s in (-1, 1):
            r.kasten(sorted((s * (b - 0.055), s * (b - 0.015))), (oben - hoehe, oben - 0.09), (z - 0.04, z + 0.04), TINTE_RAND, 0.01, "y- y+ " + ("x-" if s > 0 else "x+"), fein=0.8)
    return r


# --- Geräte -----------------------------------------------------------------------------------------------------

def generator():
    """Verbrennt Holz: links der Kessel mit der Feuerklappe, rechts die Maschine, davor der Schaltkasten."""
    r = Raum()
    for z in (-0.46, 0.46):
        r.kasten((-0.83, 0.83), (0, 0.1), (z - 0.07, z + 0.07), TINTE_RAND, 0.02, "y-")
    for x in (-0.62, 0.0, 0.66):
        r.kasten((x - 0.06, x + 0.06), (0.02, 0.12), (-0.4, 0.4), TINTE_HELL, 0.012, "y-")
    # Kessel
    y, z = 0.53, 0.06
    r.zylinder((-0.76, y, z), 0.36, 0.98, PAPIER, 16, 0.045, achse="x")
    ringe(r, (0, y, z), 0.374, (-0.62, 0.1), 0.06, TINTE_RAND, 16)
    ringe(r, (0, y, z), 0.368, (-0.26,), 0.12, SIGNAL, 16)
    r.zylinder((-0.8, y, z), 0.2, 0.05, STAHL, 12, 0.012, achse="x")
    for w in range(6):
        schraube(r, (-0.815, y + np.sin(w * np.pi / 3) * 0.15, z + np.cos(w * np.pi / 3) * 0.15), "x")
    # Feuerklappe: hinter dem Gitter glüht es
    r.kasten((-0.55, 0.03), (0.16, 0.74), (-0.46, -0.05), TINTE_HELL, 0.03, "y-")
    r.kasten((-0.5, -0.02), (0.22, 0.68), (-0.485, -0.45), STAHL, 0.012, "z+")
    r.kasten((-0.43, -0.09), (0.34, 0.6), (-0.4905, -0.48), GLUT, 0, "z+", leuchten=(2.0, 0), fein=0.1)
    for k in range(5):
        x = -0.4 + k * 0.07
        r.kasten((x - 0.012, x + 0.012), (0.33, 0.61), (-0.505, -0.488), TINTE, 0.004, "z+")
    r.kasten((-0.43, -0.09), (0.455, 0.485), (-0.51, -0.49), TINTE, 0.004, "z+")
    r.kasten((-0.08, -0.05), (0.38, 0.56), (-0.53, -0.485), SIGNAL, 0.008, "z+")
    r.kasten((-0.43, -0.09), (0.25, 0.3), (-0.5, -0.48), TINTE, 0.004, "z+")
    r.licht((-0.26, 0.47, -0.56), 0.4, 0, (0.25, 0.2, 0), (0, -0.6, -1))
    # Schornstein
    r.zylinder((-0.52, 0.84, 0.16), 0.11, 0.06, TINTE_RAND, 12, 0.012)
    r.zylinder((-0.52, 0.89, 0.16), 0.075, 0.24, STAHL, 12, 0.008)
    r.zylinder((-0.52, 1.11, 0.16), 0.095, 0.05, TINTE, 12, 0.012)
    # Maschine mit Kühlrippen
    r.zylinder((0.24, 0.5, z), 0.24, 0.46, SIGNAL_DUNKEL, 16, 0.03, achse="x")
    ringe(r, (0, 0.5, z), 0.285, (0.34, 0.41, 0.48, 0.55, 0.62), 0.028, STAHL, 16)
    r.zylinder((0.7, 0.5, z), 0.15, 0.07, TINTE_RAND, 12, 0.012, achse="x")
    r.kasten((0.3, 0.66), (0.12, 0.3), (-0.12, 0.26), TINTE_RAND, 0.02, "y-")
    r.rohr([(0.1, 0.8, 0.2), (0.1, 0.97, 0.2), (0.44, 0.97, 0.2), (0.44, 0.74, 0.12)], 0.04, STAHL, 8, 0.4)
    # Schaltkasten
    r.kasten((0.18, 0.74), (0.12, 0.72), (-0.5, -0.24), PAPIER, 0.025, "y-")
    r.kasten((0.18, 0.74), (0.72, 0.78), (-0.51, -0.23), SIGNAL, 0.015)
    bildschirm(r, 0.38, 0.56, -0.522, 0.3, 0.2, 8, 1.3)
    r.licht((0.38, 0.56, -0.56), 0.1, 1, (0.2, 0.1, 0), (0, 0, -1), True)
    tasten(r, 0.6, 0.6, -0.504, (SIGNAL, MOOS), abstand=0.06)
    tasten(r, 0.6, 0.53, -0.504, (PAPIER_MATT, PAPIER_MATT), abstand=0.06)
    for k in range(4):
        r.kasten((0.25, 0.67), (0.2 + k * 0.05, 0.22 + k * 0.05), (-0.508, -0.495), TINTE_RAND, 0.004, "z+")
    r.rohr([(0.7, 0.3, -0.24), (0.7, 0.3, 0.0), (0.76, 0.16, 0.1), (0.76, 0.05, 0.5)], 0.022, TINTE, 6, 0.4)
    return r


def lager():
    """Eine Truhe aus Blech mit Riegeln, Rippen und einer kleinen Anzeige."""
    r = Raum()
    for x in (-0.55, 0.55):
        r.kasten((x - 0.14, x + 0.14), (0, 0.1), (-0.58, 0.58), TINTE_RAND, 0.02, "y-")
    r.kasten((-0.78, 0.78), (0.08, 0.82), (-0.53, 0.53), PAPIER_MATT, 0.02)
    # Tafeln vorn und hinten, dazwischen Rippen
    for s in (-1, 1):
        r.tafel([(-0.7, 0.14, s * 0.53), (0.7, 0.14, s * 0.53), (0.7, 0.8, s * 0.53), (-0.7, 0.8, s * 0.53)], lambda i, j: STAHL if j == 0 else PAPIER,
                (0, 0.3, 0.7, 1), (0, 0.24, 1), 0.02, 0.022, 0.014, None, zu=(0, 0.5, s * 9))
        r.tafel([(s * 0.78, 0.14, -0.45), (s * 0.78, 0.14, 0.45), (s * 0.78, 0.8, 0.45), (s * 0.78, 0.8, -0.45)], lambda i, j: STAHL if j == 0 else MOOS_TIEF,
                2, (0, 0.24, 1), 0.02, 0.022, 0.014, None, zu=(s * 9, 0.5, 0))
        r.rohr([(s * 0.8, 0.56, -0.16), (s * 0.855, 0.56, -0.14), (s * 0.855, 0.56, 0.14), (s * 0.8, 0.56, 0.16)], 0.016, TINTE_RAND, 6, None)
        for z in (-1, 1):
            r.kasten(sorted((s * 0.71, s * 0.815)), (0.04, 0.84), sorted((z * 0.46, z * 0.565)), TINTE_RAND, 0.018)
    # Deckel
    r.kasten((-0.84, 0.84), (0.83, 0.96), (-0.59, 0.59), SIGNAL, 0.03)
    for x in (-0.42, 0.42):
        r.kasten((x - 0.07, x + 0.07), (0.9, 1.0), (-0.6, 0.6), TINTE_RAND, 0.02, "y-")
    r.tafel([(-0.33, 0.96, 0.5), (0.33, 0.96, 0.5), (0.33, 0.96, -0.5), (-0.33, 0.96, -0.5)], SIGNAL_DUNKEL, 1, 2, 0.02, 0.014, 0.01, None, zu=(0, 9, 0))
    for x in (-0.42, 0.42):
        r.kasten((x - 0.05, x + 0.05), (0.7, 0.9), (-0.625, -0.545), STAHL, 0.012)
        r.kasten((x - 0.03, x + 0.03), (0.74, 0.8), (-0.65, -0.62), TINTE, 0.01)
    bildschirm(r, 0, 0.6, -0.588, 0.36, 0.22, 0, 1.2)
    r.licht((0, 0.6, -0.63), 0.1, 1, (0.2, 0.1, 0), (0, 0, -1), True)
    return r


def kraftfeldgenerator():
    """Ein Sender: unten der Sockel mit zwei Speichern, in der Mitte die Energiesäule, oben drei Finger um eine Kugel."""
    r = Raum()
    r.zylinder((0, 0, 0), 0.8, 0.14, TINTE_RAND, 8, 0.03)
    r.zylinder((0, 0.14, 0), 0.66, 0.16, TINTE_HELL, 8, 0.03, 0.6)
    for k in range(4):
        m = drehmatrix("y", 45 + k * 90)
        r.kasten((-0.12, 0.12), (0, 0.12), (0.62, 0.98), TINTE_RAND, 0.025, "y-", (m, (0, 0, 0)))
        r.kasten((-0.13, 0.13), (0.1, 0.135), (0.8, 0.9), SIGNAL, 0.008, "y-", (m, (0, 0, 0)))
    r.zylinder((0, 0.3, 0), 0.3, 0.14, STAHL, 12, 0.02)
    r.zylinder((0, 0.42, 0), 0.13, 1.12, LUFT, 10, 0.005, leuchten=(0, 1.7), fein=0.3)
    r.licht((0, 1.0, 0), 1.0, 1, (0.02, 0.5, 0.02), rundum=True)
    for h, weit in ((0.62, 0.24), (0.86, 0.225), (1.1, 0.21), (1.34, 0.195)):
        r.drehkoerper([(0.155, 0), (weit, 0), (weit + 0.012, 0.015), (weit + 0.012, 0.055), (weit, 0.07), (0.155, 0.07), (0.155, 0)], (0, h, 0), STAHL if h < 0.8 or h > 1.2 else SIGNAL, 12)
    for k in range(3):
        m = drehmatrix("y", k * 120 + 60)
        # Drei Streben halten die Säule und enden oben als Finger.
        punkte = [(0.5, 0.26), (0.42, 0.7), (0.32, 1.3), (0.34, 1.62), (0.42, 1.86), (0.36, 2.12), (0.2, 2.2)]
        dick = [0.07, 0.06, 0.05, 0.05, 0.045, 0.035, 0.02]
        for (a, h), (b, i), d, e in zip(punkte[:-1], punkte[1:], dick[:-1], dick[1:]):
            q = lambda x, y, w: np.array([(x - w, y, -w * 0.8), (x + w, y, -w * 0.8), (x + w, y, w * 0.8), (x - w, y, w * 0.8)]) @ m.T
            r.koerper(q(a, h, d), q(b, i, e), PAPIER if h < 1.6 else SIGNAL, 0.4)
    r.zylinder((0, 1.52, 0), 0.36, 0.1, TINTE_RAND, 12, 0.02, 0.3)
    r.zylinder((0, 1.61, 0), 0.18, 0.08, STAHL, 12, 0.015, 0.12)
    kugel = [(np.sin(w) * 0.17, -np.cos(w) * 0.17) for w in np.linspace(0, np.pi, 9)]
    r.drehkoerper(kugel, (0, 1.9, 0), LUFT, 14, leuchten=(0, 2.4), fein=None)
    r.licht((0, 1.9, 0), 0.7, 1, (0.1, 0.1, 0.1), rundum=True)
    # Speicher links und rechts
    for s in (-1, 1):
        r.zylinder((s * 0.8, 0.08, 0.1), 0.19, 0.86, PAPIER, 12, 0.03)
        ringe(r, (s * 0.8, 0, 0.1), 0.2, (0.24, 0.8), 0.06, TINTE_RAND, 12, "y")
        ringe(r, (s * 0.8, 0, 0.1), 0.197, (0.52,), 0.14, LUFT_TIEF, 12, "y")
        r.zylinder((s * 0.8, 0.94, 0.1), 0.08, 0.06, STAHL, 10, 0.01)
        r.rohr([(s * 0.8, 0.98, 0.1), (s * 0.8, 1.1, 0.1), (s * 0.5, 1.1, 0.1), (s * 0.3, 0.98, 0.06)], 0.03, SIGNAL_DUNKEL, 8, 0.4)
    # Schaltpult
    gepresst(r, [(-0.8, 0.006), (-0.8, 0.5), (-0.5, 0.74), (-0.42, 0.74), (-0.42, 0.006)], 0.52, PAPIER, 0.02)
    bildschirm(r, 0, 0.64, -0.68, 0.38, 0.24, 51, 1.3)
    r.licht((0, 0.72, -0.74), 0.12, 1, (0.2, 0.05, 0.1), rundum=True)
    tasten(r, -0.14, 0.42, -0.806, (SIGNAL, MOOS, PAPIER_MATT, PAPIER_MATT), abstand=0.09)
    r.kasten((-0.2, 0.2), (0.14, 0.32), (-0.815, -0.795), STAHL, 0.008, "z+")
    return r


def reinigungsmaschine():
    """Wäscht den Dreck von Holz und Stein: vorn die Trommel mit Bullauge, oben der Trichter, rechts der Wassertank."""
    r = Raum()
    r.kasten((-1.0, 1.0), (0, 0.12), (-1.0, 1.0), TINTE_RAND, 0.03, "y-")
    r.kasten((-0.86, 0.46), (0.1, 1.24), (-0.82, 0.78), PAPIER, 0.06)
    r.kasten((-0.9, 0.5), (0.1, 0.3), (-0.86, 0.82), STAHL, 0.03, "y-")
    for z in (-0.83, 0.79):
        r.kasten((-0.89, 0.49), (1.1, 1.17), (z - 0.02, z + 0.02), SIGNAL, 0.01)
    # Bullauge: Ring, dunkles Glas, dahinter Wasser
    m = (-0.2, 0.7, -0.82)
    liegen = (drehmatrix("x", -90), (0, 0, 0))
    r.drehkoerper([(0.4, 0), (0.42, 0.02), (0.42, 0.05), (0.39, 0.09), (0.33, 0.09), (0.3, 0.05), (0.3, 0.0)], m, [SIGNAL, SIGNAL, abgewetzt(SIGNAL), STAHL, TINTE_RAND, TINTE], 20, liegen)
    r.drehkoerper([(0.31, 0.012), (0, 0.045)], m, TINTE, 20, liegen)
    wasser = [(np.cos(w) * 0.285, np.sin(w) * 0.285 - 0.0) for w in np.linspace(np.pi * 1.06, np.pi * 1.94, 9)]
    r.dazu([[(m[0] + wasser[i][0], m[1] + wasser[i][1], m[2] - 0.05), (m[0] + wasser[i + 1][0], m[1] + wasser[i + 1][1], m[2] - 0.05), (m[0], m[1] - 0.05, m[2] - 0.052)][::-1] for i in range(8)], LUFT_TIEF, fein=None)
    for w in range(8):
        schraube(r, (m[0] + np.cos(w * np.pi / 4 + 0.4) * 0.36, m[1] + np.sin(w * np.pi / 4 + 0.4) * 0.36, m[2] - 0.105), "z", 0.02)
    r.kasten((0.19, 0.25), (0.6, 0.8), (-0.95, -0.86), TINTE_RAND, 0.015)
    # Trichter
    oben, unten = [(-0.72, -0.56), (0.3, -0.56), (0.3, 0.46), (-0.72, 0.46)], [(-0.4, -0.24), (-0.02, -0.24), (-0.02, 0.14), (-0.4, 0.14)]
    o, u = [(x, 1.6, z) for x, z in oben], [(x, 1.22, z) for x, z in unten]
    r.koerper(o, u, STAHL, 0.4, False)
    innen = Bau().koerper([(x * 0.94 - 0.012, 1.6, z * 0.94) for x, z in oben], [(x, 1.3, z) for x, z in unten], TINTE_RAND, 0.4, False)
    e, f, l, n = innen.alles()
    r.dazu(e[:, ::-1], f, fein=0.4)
    r.viereck([(x, 1.3, z) for x, z in unten], TINTE, zu=(0, 9, 0))
    for a, b, c, d in ((-0.76, 0.34, -0.6, -0.53), (-0.76, 0.34, 0.43, 0.5), (-0.76, -0.69, -0.53, 0.43), (0.27, 0.34, -0.53, 0.43)):
        r.kasten((a, b), (1.57, 1.64), (c, d), SIGNAL, 0.014)
    # Wassertank
    x, z = 0.74, 0.32
    r.zylinder((x, 0.12, z), 0.25, 1.3, LUFT, 14, 0.04)
    ringe(r, (x, 0, z), 0.26, (0.26, 0.76, 1.28), 0.05, TINTE_RAND, 14, "y")
    r.zylinder((x, 1.42, z), 0.1, 0.06, STAHL, 10, 0.012)
    r.rohr([(x, 1.46, z), (x, 1.58, z), (0.5, 1.58, z), (0.4, 1.58, z), (0.4, 1.2, z)], 0.04, STAHL, 8, 0.4)
    r.rohr([(x, 0.4, z - 0.2), (x, 0.4, -0.3), (0.44, 0.4, -0.3)], 0.04, SIGNAL_DUNKEL, 8, 0.4)
    r.zylinder((x, 0.36, -0.12), 0.07, 0.08, STAHL, 10, 0.012, achse="z")
    # Schaltkasten rechts vorn und die Klappe für das saubere Material
    r.kasten((0.5, 0.92), (0.1, 0.98), (-0.86, -0.5), PAPIER_MATT, 0.03, "y-")
    bildschirm(r, 0.71, 0.78, -0.882, 0.32, 0.24, 6, 1.3)
    r.licht((0.71, 0.78, -0.93), 0.12, 1, (0.2, 0.1, 0), (0, 0, -1), True)
    tasten(r, 0.62, 0.57, -0.866, (SIGNAL, MOOS, PAPIER), abstand=0.09)
    for k in range(4):
        r.kasten((0.58, 0.84), (0.22 + k * 0.06, 0.245 + k * 0.06), (-0.87, -0.85), TINTE_RAND, 0.005, "z+")
    r.koerper([(-0.5, 0.12, -1.0), (0.1, 0.12, -1.0), (0.1, 0.2, -1.0), (-0.5, 0.2, -1.0)], [(-0.5, 0.12, -0.84), (0.1, 0.12, -0.84), (0.1, 0.3, -0.84), (-0.5, 0.3, -0.84)], BLECH)
    return r


# Beim Kohleverdichter sitzt die Presse links von der Mitte, so weit in x und z.
PRESSE = (-0.3, 0.25)
KOHLE, KOHLE_HELL = "#2b2d35", "#555b69"


def brocken(r, ort, groesse, wo):
    """Ein kantiges Stück Kohle, zufällig gedreht. wo ist der Zufall dafür."""
    lage = (drehmatrix("y", wo.uniform(0, 90)) @ drehmatrix("x", wo.uniform(-40, 40)) @ drehmatrix("z", wo.uniform(-40, 40)), ort)
    b, h, t = groesse * wo.uniform(0.75, 1.1, 3) / 2
    r.kasten((-b, b), (-h, h), (-t, t), KOHLE if wo.uniform() < 0.7 else "#383b45", groesse * 0.2, lage=lage, fein=None, kante=0.22)


def kohleverdichter():
    """Presst Kohle zu Blöcken: die Presse mit ihren zwei Säulen, daneben der Trichter, vorn die Rutsche und der Schaltkasten.

    Der Stempel, die Kohle im Trichter und die fertigen Blöcke sind eigene Modelle, weil das Spiel sie bewegt oder versteckt.
    """
    r = Raum()
    x, z = PRESSE
    r.kasten((-0.88, 0.88), (0, 0.1), (-0.74, 0.74), TINTE_RAND, 0.03, "y-")
    # Tisch mit der Form, in die der Stempel drückt
    r.kasten((x - 0.42, x + 0.42), (0.09, 0.56), (z - 0.36, z + 0.38), PAPIER, 0.04, "y-")
    r.kasten((x - 0.45, x + 0.45), (0.09, 0.22), (z - 0.39, z + 0.41), STAHL, 0.02, "y-")
    r.kasten((x - 0.46, x + 0.46), (0.55, 0.64), (z - 0.4, z + 0.42), TINTE_RAND, 0.02)
    for s in (-1, 1):
        r.kasten(sorted((x + s * 0.18, x + s * 0.24)), (0.63, 0.8), (z - 0.21, z + 0.21), STAHL, 0.012, "y-")
        r.kasten((x - 0.18, x + 0.18), (0.63, 0.8), sorted((z + s * 0.15, z + s * 0.21)), STAHL, 0.012, "y- x- x+")
        r.kasten(sorted((x + s * 0.4, x + s * 0.44)), (0.27, 0.51), (z - 0.26, z + 0.28), MOOS_TIEF, 0.012)
    r.kasten((x - 0.18, x + 0.18), (0.63, 0.7), (z - 0.15, z + 0.15), KOHLE, 0, "y- x- x+ z- z+")
    # Säulen, Querbalken und der Zylinder, aus dem der Stempel kommt
    for s in (-1, 1):
        r.zylinder((x + s * 0.35, 0.61, z), 0.05, 0.88, STAHL, 12, 0.004)
        r.zylinder((x + s * 0.35, 0.63, z), 0.075, 0.06, TINTE, 12, 0.012)
        r.zylinder((x + s * 0.35, 1.41, z), 0.075, 0.06, TINTE, 12, 0.012)
    r.kasten((x - 0.46, x + 0.46), (1.46, 1.7), (z - 0.23, z + 0.25), SIGNAL, 0.04)
    r.kasten((x - 0.2, x + 0.2), (1.45, 1.71), (z - 0.245, z + 0.265), TINTE_RAND, 0.02)
    for s in (-1, 1):
        for h in (1.52, 1.64):
            schraube(r, (x + s * 0.33, h, z - 0.243), "z", 0.026)
    r.zylinder((x, 1.28, z), 0.12, 0.19, TINTE_RAND, 14, 0.02)
    r.zylinder((x, 1.7, z), 0.17, 0.22, PAPIER, 14, 0.03)
    ringe(r, (x, 0, z), 0.178, (1.75, 1.87), 0.03, STAHL, 14, "y")
    r.zylinder((x, 1.92, z), 0.07, 0.05, TINTE_RAND, 10, 0.01)
    # Motor mit der Pumpe, darauf der Trichter
    r.kasten((0.32, 0.82), (0.09, 0.66), (-0.14, 0.62), PAPIER_MATT, 0.03, "y-")
    r.kasten((0.3, 0.84), (0.63, 0.7), (-0.16, 0.64), SIGNAL_DUNKEL, 0.02)
    for k in range(5):
        r.kasten((0.812, 0.828), (0.22 + k * 0.07, 0.25 + k * 0.07), (0.0, 0.48), TINTE, 0.004, "x-")
    m = np.array([0.57, 0.0, 0.25])
    rechteck = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    for a, b in rechteck:
        r.kasten((m[0] + a * 0.23, m[0] + a * 0.19), (0.69, 1.34), (m[2] + b * 0.29, m[2] + b * 0.25), TINTE_RAND, 0.006, "y- y+")
    oben, unten = [m + (a * 0.3, 1.46, b * 0.33) for a, b in rechteck], [m + (a * 0.09, 0.98, b * 0.09) for a, b in rechteck]
    r.koerper(oben, unten, STAHL, 0.4, False)
    innen = Bau().koerper([m + (a * 0.285, 1.46, b * 0.315) for a, b in rechteck], [m + (a * 0.09, 1.05, b * 0.09) for a, b in rechteck], TINTE_RAND, 0.4, False)
    e, f, _, _ = innen.alles()
    r.dazu(e[:, ::-1], f, fein=0.4)
    r.viereck([m + (a * 0.09, 1.05, b * 0.09) for a, b in rechteck], TINTE, zu=(0, 9, 0))
    for s in (-1, 1):
        r.kasten((m[0] - 0.325, m[0] + 0.325), (1.43, 1.5), sorted((m[2] + s * 0.315, m[2] + s * 0.36)), SIGNAL, 0.014)
        r.kasten(sorted((m[0] + s * 0.28, m[0] + s * 0.325)), (1.43, 1.5), (m[2] - 0.315, m[2] + 0.315), SIGNAL, 0.014, "z- z+")
    # Die Schnecke bringt die Kohle vom Trichter in die Form.
    r.kasten((m[0] - 0.11, m[0] + 0.11), (0.7, 1.0), (m[2] - 0.11, m[2] + 0.11), TINTE_RAND, 0.02, "y-")
    r.zylinder((x + 0.23, 0.79, z + 0.11), 0.055, 0.6, STAHL, 10, 0.006, achse="x")
    r.zylinder((x + 0.24, 0.79, z + 0.11), 0.07, 0.03, TINTE_RAND, 10, 0.008, achse="x")
    r.zylinder((0.68, 0.84, m[2]), 0.06, 0.1, SIGNAL_DUNKEL, 10, 0.012, achse="x")
    # Druckleitung von der Pumpe zum Zylinder
    r.rohr([(0.34, 0.5, 0.55), (0.22, 0.5, 0.6), (0.22, 1.2, 0.6), (0.16, 1.82, 0.5), (0.0, 1.86, 0.36), (x + 0.14, 1.83, z + 0.03)], 0.03, SIGNAL_DUNKEL, 8, 0.4)
    # Rutsche für die fertigen Blöcke
    gepresst(r, [(-0.42, 0.2), (-0.14, 0.6), (-0.14, 0.09), (-0.7, 0.09), (-0.7, 0.2)], 0.44, BLECH, 0.012, mitte=x)
    for s in (-1, 1):
        gepresst(r, [(-0.44, 0.3), (-0.13, 0.7), (-0.13, 0.12), (-0.72, 0.12), (-0.72, 0.3)], 0.04, SIGNAL, 0.008, mitte=x + s * 0.24)
    r.kasten((x - 0.22, x + 0.22), (0.12, 0.27), (-0.725, -0.69), SIGNAL_DUNKEL, 0.01)
    # Schaltkasten
    r.kasten((0.36, 0.82), (0.09, 0.98), (-0.68, -0.3), PAPIER_MATT, 0.03, "y-")
    r.kasten((0.34, 0.84), (0.97, 1.03), (-0.7, -0.28), SIGNAL, 0.02)
    bildschirm(r, 0.59, 0.78, -0.702, 0.36, 0.26, 6, 1.3)
    r.licht((0.59, 0.78, -0.75), 0.12, 1, (0.2, 0.1, 0), (0, 0, -1), True)
    tasten(r, 0.48, 0.55, -0.684, (SIGNAL, MOOS, PAPIER), abstand=0.1)
    r.zylinder((0.59, 0.42, -0.71), 0.07, 0.035, STAHL, 14, 0.01, achse="z")
    r.zylinder((0.59, 0.42, -0.716), 0.055, 0.01, PAPIER, 14, 0.002, achse="z")
    r.kasten((-0.004, 0.004), (0, 0.045), (-0.006, 0), SIGNAL_DUNKEL, 0, lage=(drehmatrix("z", -35), (0.59, 0.42, -0.717)), fein=None)
    for k in range(3):
        r.kasten((0.45, 0.73), (0.18 + k * 0.05, 0.2 + k * 0.05), (-0.688, -0.67), TINTE_RAND, 0.004, "z+")
    return r


def kohleverdichter_stempel():
    """Fährt im Spiel auf und ab. Der Nullpunkt liegt in der Mitte der Druckfläche, ganz unten."""
    r = Raum()
    r.kasten((-0.165, 0.165), (0, 0.13), (-0.135, 0.135), STAHL, 0.012)
    r.kasten((-0.42, 0.42), (0.12, 0.23), (-0.15, 0.15), SIGNAL_DUNKEL, 0.025)
    for s in (-1, 1):
        r.zylinder((s * 0.35, 0.09, 0), 0.085, 0.17, TINTE_RAND, 12, 0.012)
    r.zylinder((0, 0.22, 0), 0.1, 0.04, TINTE_RAND, 14, 0.012)
    r.zylinder((0, 0.24, 0), 0.065, 0.5, BLECH, 12, 0.004)
    return r


def kohleverdichter_kohle():
    """Der Haufen im Trichter. Der Nullpunkt liegt in der Mitte der Trichteröffnung."""
    r, wo = Raum(), np.random.default_rng(12)
    r.koerper([(a * 0.27, -0.05, b * 0.3) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(a * 0.16, -0.22, b * 0.18) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], KOHLE)
    for a in np.linspace(-0.19, 0.19, 4):
        for b in np.linspace(-0.22, 0.22, 4):
            weg = np.hypot(a / 0.27, b / 0.3)
            brocken(r, (a + wo.uniform(-0.02, 0.02), 0.05 - weg * 0.09, b + wo.uniform(-0.02, 0.02)), 0.17, wo)
    return r


def kohleblock():
    """Ein Stück verdichtete Kohle: ein glatter Block mit einer eingedrückten Rille."""
    r = Raum()
    r.kasten((-0.12, 0.12), (0, 0.1), (-0.085, 0.085), KOHLE, 0.028, fein=None, kante=0.25)
    for s in (-1, 1):
        r.kasten(sorted((s * 0.075, s * 0.02)), (0.09, 0.112), (-0.05, 0.05), KOHLE_HELL, 0.008, "y-", fein=None, kante=0.25)
    return r


def drohnenstation():
    """Vorn der Landeplatz, hinten der Schrank mit Holzklappe, Anzeige und Antenne."""
    r = Raum()
    ecke = 0.22
    form = [(-0.9 + ecke, -0.9), (0.9 - ecke, -0.9), (0.9, -0.9 + ecke), (0.9, 0.9 - ecke), (0.9 - ecke, 0.9), (-0.9 + ecke, 0.9), (-0.9, 0.9 - ecke), (-0.9, -0.9 + ecke)]
    r.koerper([(x, 0, z) for x, z in form], [(x, 0.14, z) for x, z in form], TINTE_RAND, 0.4)
    r.koerper([(x, 0.14, z) for x, z in form], [(x * 0.97, 0.18, z * 0.97) for x, z in form], abgewetzt(TINTE_RAND), 0.4)
    # Landeplatz: Scheibe, oranger Ring und ein Kreuz aus Licht
    m = (0, 0.18, -0.28)
    r.drehkoerper([(0.6, 0), (0.585, 0.03), (0.52, 0.03), (0.52, 0.03)], m, [abgewetzt(BLECH), BLECH, BLECH], 16)
    r.drehkoerper([(0.52, 0.03), (0.51, 0.045), (0.43, 0.045), (0.42, 0.03)], m, [abgewetzt(SIGNAL), SIGNAL, abgewetzt(SIGNAL)], 16)
    r.drehkoerper([(0.42, 0.03), (0, 0.03)], m, STAHL, 16)
    for k in range(4):
        w = k * np.pi / 2 + np.pi / 4
        r.zylinder((m[0] + np.cos(w) * 0.55, 0.2, m[2] + np.sin(w) * 0.55), 0.03, 0.03, LUFT, 8, 0.004, leuchten=(0, 1.8))
    for a, b, c in ((-0.03, 0.03, 0.2), (-0.2, -0.03, 0.03), (0.03, 0.2, 0.03)):
        r.kasten((a, b), (0.208, 0.216), (m[2] - c, m[2] + c), PAPIER, 0.003, "y-")
    # Schrank
    r.kasten((-0.76, 0.76), (0.16, 0.96), (0.34, 0.86), PAPIER, 0.03, "y-")
    r.kasten((-0.79, 0.79), (0.95, 1.04), (0.31, 0.89), SIGNAL, 0.025)
    r.kasten((-0.78, 0.78), (0.16, 0.28), (0.32, 0.88), STAHL, 0.02, "y-")
    for x in (-0.02, 0.76):
        r.kasten((x - 0.03, x + 0.03), (0.28, 0.95), (0.315, 0.36), TINTE_RAND, 0.012, "y- y+")
    # Links (vom Spieler aus rechts) die Anzeige, daneben die Klappe für das Holz
    bildschirm(r, -0.4, 0.68, 0.318, 0.42, 0.28, 0, 1.4)
    r.licht((-0.4, 0.68, 0.27), 0.14, 1, (0.3, 0.2, 0), (0, 0, -1), True)
    tasten(r, -0.55, 0.44, 0.334, (SIGNAL, MOOS, PAPIER_MATT, PAPIER_MATT), abstand=0.08)
    r.kasten((0.1, 0.62), (0.36, 0.86), (0.315, 0.35), TINTE_HELL, 0.02, "z+")
    r.kasten((0.15, 0.57), (0.41, 0.81), (0.3, 0.325), SIGNAL_DUNKEL, 0.015, "z+")
    r.kasten((0.27, 0.45), (0.71, 0.745), (0.27, 0.305), PAPIER_MATT, 0.008)
    # Antenne
    r.zylinder((-0.62, 1.04, 0.72), 0.05, 0.05, TINTE_RAND, 10, 0.01)
    r.zylinder((-0.62, 1.08, 0.72), 0.015, 0.3, STAHL, 6, 0.002)
    r.drehkoerper([(0, 0), (0.05, 0.005), (0.12, 0.04), (0.115, 0.048), (0.05, 0.016), (0, 0.012)], (-0.62, 1.36, 0.72), PAPIER, 12, (drehmatrix("x", -50), (0, 0, 0)))
    r.zylinder((-0.62, 1.36, 0.72), 0.008, 0.09, SIGNAL, 6, 0.001)
    # Lüfter
    for k in range(5):
        r.kasten((0.1, 0.5), (1.035, 1.052), (0.42 + k * 0.08, 0.46 + k * 0.08), TINTE, 0.004, "y-")
    # Rahmen für die Lampe, die das Spiel selbst einfärbt
    r.kasten((-0.7, -0.5), (1.03, 1.13), (0.21, 0.34), TINTE_RAND, 0.012)
    return r


def drohne():
    """Vorn (-z) das Auge, an vier Armen die Lüfter. Gibt den Körper und die Scheiben der drehenden Flügel zurück."""
    r, glas = Raum(), Bau()
    gepresst(r, [(-0.4, 0.09), (-0.47, 0.17), (-0.36, 0.29), (0.12, 0.34), (0.4, 0.27), (0.44, 0.16), (0.3, 0.07)], 0.36, PAPIER, 0.04)
    r.kasten((-0.06, 0.06), (0.3, 0.345), (-0.2, 0.2), SIGNAL, 0.015, lage=(drehmatrix("x", -6), (0, 0.004, 0)))
    for s in (-1, 1):
        r.kasten(sorted((s * 0.176, s * 0.19)), (0.14, 0.22), (-0.22, 0.24), TINTE_HELL, 0.008)
        r.kasten(sorted((s * 0.188, s * 0.194)), (0.165, 0.195), (-0.16, 0.18), SIGNAL, 0.004)
    # Auge
    vorn = (drehmatrix("x", -90 + 14), (0, 0, 0))
    r.drehkoerper([(0.13, 0), (0.13, 0.05), (0.11, 0.08), (0.085, 0.08), (0.08, 0.055), (0, 0.05)], (0, 0.185, -0.39), [TINTE_RAND, abgewetzt(TINTE_RAND), TINTE_RAND, TINTE, TINTE], 16, vorn)
    r.drehkoerper([(0.062, 0.052), (0.05, 0.075), (0, 0.088)], (0, 0.185, -0.39), LUFT, 14, vorn, (0, 2.2), None)
    r.licht((0, 0.17, -0.5), 0.05, 1, (0.05, 0.05, 0), rundum=True)
    for x in (-1, 1):
        for z, weit in ((-0.26, 0.36), (0.28, 0.36)):
            m = (x * weit, 0.24, z)
            r.koerper([(x * 0.14, 0.2, z * 0.7 - 0.035), (x * 0.14, 0.26, z * 0.7 - 0.035), (x * 0.14, 0.26, z * 0.7 + 0.035), (x * 0.14, 0.2, z * 0.7 + 0.035)],
                      [(x * (weit - 0.13), 0.235, z - 0.022), (x * (weit - 0.13), 0.27, z - 0.022), (x * (weit - 0.13), 0.27, z + 0.022), (x * (weit - 0.13), 0.235, z + 0.022)], TINTE_RAND)
            r.drehkoerper([(0.145, 0), (0.165, 0), (0.175, 0.015), (0.175, 0.055), (0.16, 0.07), (0.145, 0.06), (0.145, 0)], m,
                          [TINTE_HELL, abgewetzt(TINTE_HELL), SIGNAL if z < 0 else TINTE_HELL, abgewetzt(TINTE_HELL), TINTE, TINTE], 16)
            for w in (30, 90, 150):
                r.kasten((-0.15, 0.15), (0.012, 0.024), (-0.008, 0.008), TINTE_RAND, 0.002, "x- x+", (drehmatrix("y", w), m))
            r.zylinder((m[0], m[1] + 0.005, m[2]), 0.032, 0.05, STAHL, 10, 0.008)
            for seite in (1, -1):
                k = np.arange(17) * 2 * np.pi / 16
                kreis = np.stack([np.cos(k) * 0.143 + m[0], np.full(17, m[1] + 0.045), np.sin(k) * 0.143 + m[2]], 1)
                glas.dazu([[np.array(m) + [0, 0.045, 0], kreis[i], kreis[i + 1]][::seite] for i in range(16)], STAHL, fein=None)
    for s in (-1, 1):
        r.rohr([(s * 0.13, 0.1, -0.2), (s * 0.19, 0.016, -0.17), (s * 0.19, 0.016, 0.2), (s * 0.13, 0.1, 0.23)], 0.014, TINTE_RAND, 6, None)
    # Heck: zwei Düsen und eine kleine Flosse
    for s in (-1, 1):
        r.zylinder((s * 0.09, 0.18, 0.42), 0.045, 0.05, TINTE_RAND, 10, 0.01, achse="z")
    gepresst(r, [(0.16, 0.32), (0.34, 0.29), (0.44, 0.42), (0.36, 0.42)], 0.03, SIGNAL, 0.006)
    # Greifer unter dem Bauch
    r.zylinder((0, 0.02, -0.02), 0.07, 0.07, STAHL, 10, 0.012)
    for k in range(3):
        r.kasten((-0.012, 0.012), (0.0, 0.05), (0.05, 0.085), TINTE_RAND, 0.005, lage=(drehmatrix("y", k * 120), (0, 0, -0.02)))
    return r, glas


# --- Fahrzeug ---------------------------------------------------------------------------------------------------

def kapselring(z, breit, hoch, mitte):
    """Acht Ecken rundherum: unten flach, seitlich eine Schulter, oben schmaler. Daraus entsteht die Kanzel."""
    form = [(-0.6, -1), (0.6, -1), (1, -0.45), (1, 0.12), (0.62, 1), (-0.62, 1), (-1, 0.12), (-1, -0.45)]
    return [(x * breit, mitte + y * hoch, z) for x, y in form]


# Wo die lenkbaren Räder vom Rover sitzen, von seiner Mitte zur Seite und nach vorn oder hinten, und wie hoch die Plattform liegt.
# Dieselben Plätze stehen in spiel/szenen/fahrzeug.tscn.
RADMITTE, PLATTFORM = (0.88, 1.5), 0.98


def fahrzeug():
    """Ein Rover für fremde Planeten: vorn (-z) eine Glaskanzel, dahinter der Kranarm, hinten die Plattform für die Last.
    Sechs einzeln aufgehängte Räder, Strom kommt aus dem Reaktor am Heck."""
    r = Raum()
    # Rückgrat und Achsen. Die mittleren Räder sitzen fest an einem Arm mit Motor.
    r.kasten((-0.34, 0.34), (0.6, 0.84), (-1.9, 2.2), TINTE, 0.06)
    for s in (-1, 1):
        r.zylinder((s * 0.34 - (0.2 if s < 0 else 0), 0.7, -0.75), 0.13, 0.2, SIGNAL, 10, 0.02, achse="x")
        r.zylinder((s * 0.5 - (0.2 if s < 0 else 0), 0.46, 0), 0.12, 0.2, TINTE_RAND, 10, 0.02, achse="x")
        r.rohr([(s * 0.3, 0.72, 0.28), (s * 0.55, 0.66, 0.14), (s * 0.6, 0.47, 0)], 0.05, STAHL, 6, None)
        r.rohr([(s * 0.52, 0.7, -0.75), (s * 0.6, 0.52, -0.1)], 0.035, TINTE_HELL, 6, None)
        # Die vorderen hängen an einem Lenkmotor unter der Kanzel, die hinteren unter der Plattform (fahrzeug_lenkung).
        r.zylinder((s * RADMITTE[0], 0.99, -RADMITTE[1]), 0.1, 0.26, SIGNAL, 10, 0.015)
        r.rohr([(s * 0.52, 0.7, -0.75), (s * 0.72, 0.99, -1.28), (s * 0.86, 1.04, -1.44)], 0.035, TINTE_HELL, 6, None)
        r.zylinder((s * RADMITTE[0], PLATTFORM - 0.018, RADMITTE[1]), 0.1, 0.04, SIGNAL, 10, 0.008)
    # Die Kanzel: unten weißer Rumpf, oben Scheiben mit hellen Rahmen
    nase, bug, schulter, heck = kapselring(-2.5, 0.42, 0.22, 1.2), kapselring(-2.2, 0.8, 0.42, 1.28), kapselring(-1.5, 1.0, 0.68, 1.56), kapselring(-0.98, 0.98, 0.64, 1.53)
    for vorn, hinten in ((nase, bug), (bug, schulter), (schulter, heck)):
        r.koerper(vorn, hinten, [TINTE_RAND, PAPIER, PAPIER, PAPIER, PAPIER, PAPIER, PAPIER, PAPIER], 0.4)
    fern = {3: (9, 2.0, -1.8), 4: (0, 9, -5), 5: (-9, 2.0, -1.8)}
    for a, b, seiten in ((bug, schulter, (3, 4, 5)), (schulter, heck, (3, 5))):
        for k in seiten:
            m = (k + 1) % 8
            scheibe(r, [a[k], a[m], b[m], b[k]], 0.055, fern[k], TINTE, LUFT)
    # Oranger Streifen und Griff an der Seite, ein Ring an der Nase mit Sensorauge
    for s in (-1, 1):
        r.kasten(sorted((s * 0.985, s * 1.012)), (1.34, 1.42), (-1.46, -1.02), SIGNAL, 0.01, "x-" if s > 0 else "x+")
        r.kasten(sorted((s * 0.99, s * 1.03)), (1.5, 1.53), (-1.32, -1.16), TINTE_RAND, 0.008)
    r.zylinder((0, 1.2, -2.6), 0.17, 0.14, TINTE_RAND, 12, 0.02, achse="z")
    r.zylinder((0, 1.2, -2.625), 0.115, 0.03, LUFT, 12, 0.008, achse="z", leuchten=(1.8, 0))
    for s in (-1, 1):
        # Scheinwerfer in Augenform, einer je Seite
        r.kasten((-0.17, 0.17), (-0.06, 0.06), (-0.07, 0.07), TINTE_RAND, 0.02, "", (drehmatrix("y", s * -30), (s * 0.55, 1.2, -2.36)))
        r.kasten((-0.14, 0.14), (-0.035, 0.035), (-0.082, -0.068), WARM, 0, "z+", (drehmatrix("y", s * -30), (s * 0.55, 1.2, -2.36)), leuchten=(2.4, 0))
        r.licht((s * 0.62, 1.2, -2.55), 0.25, 0, (0.15, 0.1, 0), (0, -0.5, -1))
        # Bügel unter der Nase
        r.rohr([(s * 0.36, 0.7, -1.88), (s * 0.5, 0.74, -2.3), (s * 0.3, 0.78, -2.6), (0, 0.78, -2.64)], 0.035, SIGNAL, 6, None)
    # Dach: Solarfläche, Leuchtband, Funkmast mit Schüssel
    r.kasten((-0.5, 0.5), (2.235, 2.262), (-1.44, -1.02), TINTE_RAND, 0.012, "y-")
    r.tafel([(-0.46, 2.27, -1.41), (0.46, 2.27, -1.41), (0.46, 2.27, -1.05), (-0.46, 2.27, -1.05)], TINTE_HELL, 5, 2, 0.012, 0.012, 0.006, TINTE, zu=(0, 9, -1.2))
    r.rohr([(0.72, 2.0, -1.06), (0.72, 2.62, -1.06)], 0.02, STAHL, 6, None)
    schuessel = (drehmatrix("x", -50), (0.72, 2.62, -1.06))
    r.drehkoerper([(0.03, -0.03), (0.13, 0.02), (0.2, 0.09), (0.185, 0.095), (0.11, 0.035), (0, 0.02)], (0, 0, 0), [PAPIER_MATT, PAPIER, TINTE_RAND, PAPIER, PAPIER], 10, schuessel)
    r.drehkoerper([(0.012, 0.02), (0.012, 0.14), (0.025, 0.15), (0, 0.17)], (0, 0, 0), SIGNAL, 6, schuessel)
    # Kranplatz, daneben zwei Borde für die Energiezellen vom stärkeren Motor
    for s in (-1, 1):
        r.kasten(sorted((s * 0.3, s * 0.98)), (0.86, 0.92), (-0.965, -0.44), TINTE_RAND, 0.015)
    r.drehkoerper([(0.5, 0.82), (0.5, 0.9), (0.42, 0.975), (0, 0.975)], (0, 0, -0.6), [TINTE_RAND, TINTE_HELL, TINTE_HELL], 10)
    # Plattform: Metallrost mit leuchtendem Rand und vier Klammern für die Last. Sie steht so hoch, dass die Räder darunter lenken können.
    u = PLATTFORM
    for z in (0.35, 1.08, 1.85):
        r.kasten((-0.26, 0.26), (0.82, u + 0.02), (z - 0.07, z + 0.07), TINTE_RAND, 0.02, "y- y+")
    for s in (-1, 1):
        r.rohr([(s * 0.3, 0.76, 0.78), (s * 0.7, u + 0.02, 0.78)], 0.03, STAHL, 6, None)
    ecken = [(-0.7, -0.12), (0.7, -0.12), (1.04, 0.2), (1.04, 1.95), (0.76, 2.28), (-0.76, 2.28), (-1.04, 1.95), (-1.04, 0.2)]
    r.koerper([(x * 0.94, u, 1.08 + (z - 1.08) * 0.95) for x, z in ecken], [(x, u + 0.09, z) for x, z in ecken], [PAPIER] * 8, 0.4)
    o = u + 0.105
    for x0, x1 in ((-0.98, -0.34), (-0.31, 0.31), (0.34, 0.98)):
        r.tafel([(x0, o, 0.24), (x1, o, 0.24), (x1, o, 1.9), (x0, o, 1.9)], BLECH, 1, 5, 0.012, 0.03, 0.012, TINTE, zu=(0, 9, 1))
    r.tafel([(-0.64, o, -0.08), (0.64, o, -0.08), (0.92, o, 0.2), (-0.92, o, 0.2)], TINTE_HELL, 1, 1, 0.01, 0.02, 0.01, None, zu=(0, 9, 1))
    r.tafel([(-0.94, o, 1.94), (0.94, o, 1.94), (0.7, o, 2.23), (-0.7, o, 2.23)], TINTE_HELL, 1, 1, 0.01, 0.02, 0.01, None, zu=(0, 9, 1))
    for s in (-1, 1):
        r.kasten(sorted((s * 1.035, s * 1.062)), (o - 0.03, o + 0.005), (0.3, 1.86), LUFT, 0.004, "x-" if s > 0 else "x+", leuchten=(1.3, 0))
        for z in (0.32, 1.84):
            # Klammer: Fuß, schräger Arm, Polster nach innen
            r.kasten(sorted((s * 0.9, s * 1.03)), (o + 0.005, o + 0.095), (z - 0.09, z + 0.09), TINTE_RAND, 0.02)
            q = lambda b: [(s * 0.95, o + 0.075, z + b * 0.05), (s * 1.02, o + 0.075, z + b * 0.05), (s * 1.0, o + 0.395, z + b * 0.04), (s * 0.93, o + 0.395, z + b * 0.04)]
            r.koerper(q(-1), q(1), SIGNAL, 0.4)
            r.kasten(sorted((s * 0.88, s * 0.94)), (o + 0.275, o + 0.395), (z - 0.06, z + 0.06), GUMMI, 0.012)
    # Heck: der Reaktor mit Kühlrippen, darüber die Rücklichter
    r.zylinder((-0.52, 0.62, 2.3), 0.15, 1.04, TINTE_RAND, 10, 0.03, achse="x")
    for k in range(7):
        x = -0.42 + k * 0.14
        r.zylinder((x - 0.014, 0.62, 2.3), 0.215, 0.028, PAPIER_MATT, 10, 0.006, achse="x")
    for s in (-1, 1):
        r.zylinder((s * 0.52 - (0.0 if s > 0 else 0.03), 0.62, 2.3), 0.09, 0.03, LUFT, 10, 0.006, achse="x", leuchten=(1.8, 0))
        r.kasten(sorted((s * 0.5, s * 0.68)), (PLATTFORM + 0.03, PLATTFORM + 0.08), (2.2, 2.262), SIGNAL, 0.004, "z-", leuchten=(1.5, 0))
    r.kasten((-0.1, 0.1), (0.68, 0.82), (2.2, 2.56), TINTE_RAND, 0.02)
    return r


def fahrzeug_rad():
    """Ein Rad ohne Luft, wie bei einem Mondauto: ein Metallband mit Greifkanten, innen federnde Speichen. Die Achse liegt auf x."""
    r = Raum()
    liegen = (drehmatrix("z", -90), (0, 0, 0))
    r.drehkoerper([(0.385, 0.0), (0.42, 0.02), (0.435, 0.08), (0.435, 0.26), (0.42, 0.32), (0.385, 0.34), (0.37, 0.3), (0.37, 0.04), (0.385, 0.0)], (-0.17, 0, 0),
                  [STAHL, TINTE_RAND, TINTE_RAND, TINTE_RAND, STAHL, STAHL, TINTE, STAHL], 18, liegen)
    for k in range(18):
        for s in (-1, 1):
            r.kasten((-0.085, 0.085), (0.425, 0.462), (-0.02, 0.02), GUMMI, 0.008, "y-", (drehmatrix("x", k * 20 + s * 4.0), (s * 0.075, 0, 0)), kante=0.18)
    for s in (-1, 1):
        r.drehkoerper([(0.15, -0.05), (0.14, 0.0), (0.09, 0.025), (0, 0.03)], (s * 0.12, 0, 0), [TINTE_RAND, SIGNAL, SIGNAL_DUNKEL], 9, (drehmatrix("z", -90 * s), (0, 0, 0)))
        for k in range(9):
            a = np.radians(k * 40 + (20 if s < 0 else 0))
            p = lambda radius, w: (s * 0.1, np.cos(a + w) * radius, np.sin(a + w) * radius)
            r.rohr([p(0.12, 0), p(0.25, 0.32 * s), p(0.378, 0.12 * s)], 0.018, PAPIER_MATT, 5, None)
    return r


def fahrzeug_lenkung():
    """Hält ein lenkbares Rad und dreht sich mit ihm: oben der Zapfen vom Lenkmotor, daran ein Bügel, der innen zum Antrieb hinunterführt.

    Der Nullpunkt ist die Mitte des Rads, innen ist -x."""
    r = Raum()
    r.zylinder((0, 0.49, 0), 0.07, 0.07, STAHL, 10, 0.008)
    # Der Bügel läuft oben schräg, sonst stieße er vorn an die Kanzel.
    linie = [((0.1, 0.477), (0.1, 0.506)), ((-0.165, 0.477), (-0.172, 0.506)), ((-0.235, 0.37), (-0.275, 0.36)), ((-0.225, -0.1), (-0.275, -0.1))]
    for a, b in zip(linie[:-1], linie[1:]):
        form = [a[0], a[1], b[1], b[0]]
        r.koerper([(x, y, -0.07) for x, y in form], [(x, y, 0.07) for x, y in form], PAPIER, 0.4)
    r.zylinder((-0.35, 0, 0), 0.115, 0.19, TINTE_RAND, 10, 0.02, achse="x")
    r.zylinder((-0.365, 0, 0), 0.07, 0.03, SIGNAL, 10, 0.008, achse="x")
    return r


def kran_sockel():
    """Die Schulter des Kranarms: ein drehbarer Turm mit Leuchtring und Gelenk."""
    r = Raum()
    r.drehkoerper([(0.3, 0), (0.3, 0.06), (0.25, 0.1), (0.25, 0.14)], (0, 0, 0), [STAHL, STAHL, TINTE_RAND], 10)
    r.drehkoerper([(0.255, 0.14), (0.255, 0.18)], (0, 0, 0), LUFT, 10, leuchten=(1.6, 0))
    r.drehkoerper([(0.25, 0.18), (0.23, 0.26), (0.13, 0.46), (0.11, 0.98), (0.135, 1.03), (0.135, 1.08)], (0, 0, 0), [TINTE_RAND, PAPIER, PAPIER, SIGNAL, TINTE_RAND], 8)
    for s in (-1, 1):
        q = lambda x: [(x, 1.02, -0.13), (x, 1.02, 0.13), (x, 1.25, 0.12), (x, 1.36, 0.0), (x, 1.25, -0.12)]
        r.koerper(q(s * 0.1), q(s * 0.144), PAPIER, 0.4)
        r.zylinder((s * 0.15 - (0.05 if s < 0 else 0), 1.25, 0), 0.085, 0.05, SIGNAL, 10, 0.012, achse="x")
    r.rohr([(0.12, 0.5, -0.1), (0.2, 0.75, -0.16), (0.13, 1.05, -0.08)], 0.018, TINTE, 6, None)
    return r


def kran_ausleger():
    """Der Arm reicht vom Drehpunkt bei z = 0 nach +z: glatte, kantige Segmente, die ineinander stecken."""
    r = Raum()

    def stueck(z0, z1, b0, b1, farbe):
        q = lambda b, z: [(-b * 0.55, -b, z), (b * 0.55, -b, z), (b * 0.85, -b * 0.3, z), (b * 0.85, b * 0.3, z), (b * 0.55, b, z), (-b * 0.55, b, z), (-b * 0.85, b * 0.3, z), (-b * 0.85, -b * 0.3, z)]
        r.koerper(q(b0, z0), q(b1, z1), farbe, 0.4)

    stueck(-0.34, -0.1, 0.12, 0.11, TINTE_RAND)
    stueck(-0.1, 0.14, 0.105, 0.105, SIGNAL)
    stueck(0.14, 0.9, 0.11, 0.095, PAPIER)
    stueck(0.86, 0.95, 0.105, 0.105, SIGNAL)
    stueck(0.95, 1.5, 0.08, 0.07, PAPIER_MATT)
    stueck(1.47, 1.55, 0.082, 0.082, TINTE_RAND)
    stueck(1.55, 2.0, 0.056, 0.05, STAHL)
    for s in (-1, 1):
        r.kasten(sorted((s * 0.088, s * 0.1)), (-0.012, 0.012), (0.24, 0.8), LUFT, 0.003, "x-" if s > 0 else "x+", leuchten=(1.2, 0))
    r.zylinder((-0.08, 0.0, 2.07), 0.095, 0.16, SIGNAL, 10, 0.02, achse="x")
    r.zylinder((-0.1, 0.0, 2.07), 0.04, 0.2, TINTE, 8, 0.008, achse="x")
    return r


def kran_haken():
    """Statt eines Hakens ein Greifmagnet: eine Scheibe mit Leuchtring, die von oben zupackt."""
    r = Raum()
    r.drehkoerper([(0.03, 0.13), (0.05, 0.07), (0.12, 0.03), (0.17, -0.02), (0.17, -0.07)][::-1], (0, 0, 0), [TINTE_RAND, PAPIER, PAPIER, STAHL], 10)
    r.drehkoerper([(0.13, -0.1), (0.172, -0.095), (0.172, -0.07)], (0, 0, 0), LUFT, 10, leuchten=(1.8, 0))
    r.drehkoerper([(0, -0.09), (0.13, -0.1)], (0, 0, 0), TINTE, 10)
    for k in range(3):
        a = np.radians(k * 120)
        c, d = np.cos(a), np.sin(a)
        r.rohr([(c * 0.15, 0.0, d * 0.15), (c * 0.2, -0.06, d * 0.2), (c * 0.17, -0.15, d * 0.17)], 0.02, SIGNAL, 6, None)
    return r


# --- Werkzeuge --------------------------------------------------------------------------------------------------
# Der Stiel steht senkrecht, die Schneide der Axt zeigt nach -x. In der Hand dreht das Spiel sie nach vorn.

def klinge(r, umriss, dicke, farbe, kern=0.55, mitte=None):
    """Eine flache Klinge aus einem Umriss in (x, y), innen dick und am Rand dünn. dicke sind die halben Stärken pro Punkt."""
    p, d = np.array(umriss, float), np.array(dicke, float)
    m = p.mean(0) if mitte is None else np.array(mitte)
    innen = m + (p - m) * kern
    voll = d.max()
    n = len(p)
    for s in (-1, 1):
        aussen_ = np.column_stack([p, s * d])
        flach = np.column_stack([innen, np.full(n, s * voll)])
        herz = np.array([*m, 0.0])
        r.dazu(nach_aussen(np.array([[[*m, s * voll], flach[i], flach[(i + 1) % n]] for i in range(n)]), herz), farbe, fein=None)
        for i in range(n):
            j = (i + 1) % n
            duenn = d[i] + d[j] < voll
            ton = abgewetzt(farbe, 0.8 if duenn else 0.35)
            r.dazu(nach_aussen(np.array([[flach[i], flach[j], aussen_[j]], [flach[i], aussen_[j], aussen_[i]]]), herz), ton, fein=None)
    for i in range(n):
        j = (i + 1) % n
        a, b = np.array([*p[i], d[i]]), np.array([*p[j], d[j]])
        u, v = a * [1, 1, -1], b * [1, 1, -1]
        r.dazu(nach_aussen(np.array([[a, b, v], [a, v, u]]), np.array([*m, 0.0])), abgewetzt(farbe, 0.6), fein=None)


def stiel(r, farbe, eisern=False):
    profil = [(0, 0), (0.014, 0), (0.02, 0.012), (0.0185, 0.035), (0.0145, 0.12), (0.013, 0.28), (0.0145, 0.44), (0.0155, 0.53), (0.012, 0.545), (0, 0.545)]
    r.drehkoerper(profil, (0, 0, 0), farbe, 8, fein=None)
    if eisern:
        for k in range(7):
            r.zylinder((0, 0.04 + k * 0.017, 0), 0.021, 0.015, SIGNAL_DUNKEL, 8, 0.004)


def bindung(r, hoehen, farbe=SEIL):
    for h in hoehen:
        r.zylinder((0, h, 0), 0.0245, 0.013, farbe, 8, 0.004)


def axt(art):
    r = Raum()
    if art == "holz":
        stiel(r, HOLZ)
        klinge(r, [(0.04, 0.44), (0.045, 0.515), (-0.03, 0.525), (-0.1, 0.545), (-0.118, 0.47), (-0.095, 0.4), (-0.03, 0.435)], [0.02, 0.02, 0.022, 0.006, 0.004, 0.006, 0.022], HOLZ_HELL)
        bindung(r, (0.418, 0.432, 0.527))
    elif art == "stein":
        stiel(r, HOLZ)
        klinge(r, [(0.05, 0.43), (0.055, 0.5), (0.01, 0.53), (-0.06, 0.535), (-0.112, 0.552), (-0.13, 0.49), (-0.122, 0.42), (-0.095, 0.385), (-0.045, 0.425)],
               [0.018, 0.02, 0.024, 0.018, 0.004, 0.003, 0.003, 0.004, 0.024], STEIN, 0.5)
        bindung(r, (0.4, 0.414, 0.428, 0.535))
    else:
        stiel(r, HOLZ, True)
        klinge(r, [(0.035, 0.45), (0.035, 0.52), (-0.03, 0.522), (-0.1, 0.55), (-0.138, 0.552), (-0.156, 0.47), (-0.138, 0.372), (-0.1, 0.385), (-0.03, 0.445)],
               [0.021, 0.021, 0.021, 0.01, 0.0025, 0.0015, 0.0025, 0.01, 0.021], EISEN, 0.62, (-0.045, 0.475))
        r.kasten((0.03, 0.075), (0.455, 0.515), (-0.02, 0.02), EISEN, 0.008)
        r.zylinder((0, 0.436, 0), 0.024, 0.016, SIGNAL, 8, 0.004)
        r.zylinder((0, 0.522, 0), 0.02, 0.012, STAHL, 8, 0.004)
    return r


def spitzhacke(art):
    r = Raum()
    farbe = {"holz": HOLZ_HELL, "stein": STEIN, "eisen": EISEN}[art]
    stiel(r, HOLZ, art == "eisen")
    schnitte = [(-0.205, 0.418, 0.005, 0.004), (-0.15, 0.462, 0.014, 0.011), (-0.085, 0.489, 0.02, 0.016), (-0.026, 0.499, 0.025, 0.021),
                (0.026, 0.499, 0.025, 0.021), (0.085, 0.489, 0.02, 0.016), (0.15, 0.462, 0.014, 0.011), (0.205, 0.418, 0.005, 0.004)]
    if art == "stein":
        schnitte = [(x * 0.97, y + wuerfel.uniform(-0.006, 0.006), h * wuerfel.uniform(1.0, 1.35), b * wuerfel.uniform(1.0, 1.3)) for x, y, h, b in schnitte]

    def rand(x, y, h, b):
        return np.array([(x, y - h, 0), (x, y - h * 0.2, b), (x, y + h * 0.8, b * 0.7), (x, y + h * 0.8, -b * 0.7), (x, y - h * 0.2, -b)])

    for i, (a, b) in enumerate(zip(schnitte[:-1], schnitte[1:])):
        r.koerper(rand(*a), rand(*b), abgewetzt(farbe, 0.7) if i in (0, 6) else farbe, None, i in (0, 6))
    if art == "eisen":
        r.kasten((-0.03, 0.03), (0.462, 0.538), (-0.026, 0.026), STAHL, 0.008)
        r.zylinder((0, 0.446, 0), 0.024, 0.016, SIGNAL, 8, 0.004)
    else:
        bindung(r, (0.442, 0.456, 0.527))
        for w in (35, -35):
            r.kasten((-0.03, 0.03), (-0.006, 0.006), (-0.0265, 0.0265), SEIL, 0.003, lage=(drehmatrix("z", w), (0, 0.497, 0)))
    return r


def lasergeraet():
    """Handgerät mit Griff, vorn (-z) die Düse, an den Seiten die Röhren mit der Energie, hinten oben ein kleiner Bildschirm.

    Alles Leuchtende hat das Material laserlicht und bekommt im Spiel die Farbe des gewählten Lasers, den Schein daneben auch
    (spiel/skripte/lasergeraet.gd). Fugen, Streifen, Schrauben und Kratzer malt lasertextur.py auf.
    """
    r = Raum()
    dunkel, rand, stahl, signal, griffton = (Slotfarbe(f, "laserlack") for f in (TINTE, TINTE_RAND, STAHL, SIGNAL, TINTE_HELL))
    hell, licht = Slotfarbe(PAPIER, "laserschale"), Slotfarbe("#ffffff", "laserlicht")
    # Zwei Schalen, dazwischen der dunkle Kern
    r.kasten((-0.026, 0.026), (0.155, 0.215), (-0.12, 0.147), dunkel, 0.004, fein=None)
    gepresst(r, [(-0.122, 0.203), (-0.122, 0.217), (-0.088, 0.238), (0.098, 0.238), (0.15, 0.214), (0.15, 0.203)], 0.07, hell, 0.013, None)
    gepresst(r, [(-0.122, 0.167), (-0.122, 0.152), (-0.1, 0.135), (0.125, 0.135), (0.15, 0.15), (0.15, 0.167)], 0.07, hell, 0.01, None)
    r.kasten((-0.03, 0.03), (0.143, 0.23), (-0.131, -0.12), rand, 0.006, fein=None)
    # Hinten: Platte, Ring aus Licht und ein Knopf
    r.kasten((-0.03, 0.03), (0.146, 0.22), (0.147, 0.157), rand, 0.006, fein=None)
    for s in (-1, 1):
        for y in (0.154, 0.212):
            schraube(r, (s * 0.0225, y, 0.1565), "z", 0.0035, stahl)
        r.kasten(sorted((s * 0.0205, s * 0.027)), (0.166, 0.2), (0.15, 0.158), dunkel, 0.001, fein=None)
    r.zylinder((0, 0.183, 0.156), 0.0185, 0.005, licht, 14, 0, achse="z", leuchten=(0, 1.1), fein=None)
    r.zylinder((0, 0.183, 0.156), 0.0135, 0.011, signal, 14, 0.003, achse="z", fein=None)
    # Röhren mit Klammern und Kappen, davor ein Kabel zur Düse
    for s in (-1, 1):
        r.zylinder((s * 0.029, 0.185, -0.1), 0.0115, 0.2, licht, 10, 0, achse="z", leuchten=(0, 1.5), fein=None)
        for z in (-0.056, -0.004, 0.048):
            r.zylinder((s * 0.029, 0.185, z), 0.0142, 0.008, stahl, 10, 0.002, achse="z", fein=None)
        for z in (-0.108, 0.094):
            r.zylinder((s * 0.029, 0.185, z), 0.0155, 0.014, signal, 10, 0.003, achse="z", fein=None)
        r.rohr([(s * 0.024, 0.216, -0.118), (s * 0.027, 0.214, -0.142), (s * 0.018, 0.2, -0.162)], 0.0035, signal, 6, None)
    # Lauf mit Kühlrippen und einem Ring aus Licht, dann die Düse mit der Linse
    r.zylinder((0, 0.188, -0.2), 0.0185, 0.08, stahl, 12, 0.003, achse="z", fein=None)
    for z, weit in ((-0.146, 0.029), (-0.159, 0.0275), (-0.172, 0.026)):
        r.zylinder((0, 0.188, z), weit, 0.007, rand, 12, 0.002, achse="z", fein=None)
    r.zylinder((0, 0.188, -0.187), 0.0225, 0.007, licht, 12, 0, achse="z", leuchten=(0, 1.8), fein=None)
    vorn = (drehmatrix("x", -90), (0, 0, 0))
    r.drehkoerper([(0.0185, 0), (0.0255, 0.005), (0.0255, 0.015), (0.021, 0.022), (0.0155, 0.022), (0.013, 0.012)], (0, 0.188, -0.196),
                  [rand, dunkel, abgewetzt(dunkel), rand, dunkel], 12, vorn, (0, 0), None)
    r.drehkoerper([(0.013, 0.012), (0, 0.016)], (0, 0.188, -0.196), licht, 12, vorn, (0, 2.6), None)
    for w in (0, 120, 240):
        r.kasten((-0.004, 0.004), (0.023, 0.031), (-0.03, 0.012), signal, 0.0025, lage=(drehmatrix("z", w), (0, 0.188, -0.194)), fein=None)
    # Oben: Schiene mit Rasten, Korn und das Gehäuse vom Bildschirm. Das Bild darin zeichnet das Spiel.
    r.kasten((-0.011, 0.011), (0.235, 0.244), (-0.086, 0.05), rand, 0.003, fein=None)
    for k in range(6):
        r.kasten((-0.012, 0.012), (0.243, 0.248), (-0.052 + k * 0.017, -0.043 + k * 0.017), dunkel, 0.0015, fein=None)
    r.kasten((-0.0035, 0.0035), (0.243, 0.264), (-0.082, -0.068), signal, 0.002, fein=None)
    r.kasten((-0.013, 0.013), (0.235, 0.262), (0.062, 0.084), rand, 0.004, fein=None)
    r.kasten((-0.031, 0.031), (-0.025, 0.025), (-0.009, 0.005), dunkel, 0.005, lage=(drehmatrix("x", -35), (0, 0.27, 0.082)), fein=None)
    # Griff und Abzug
    griff = lambda y, z, b, t: [(-b, y, z - t), (b, y, z - t), (b, y, z + t), (-b, y, z + t)]
    r.koerper(griff(0.14, 0.055, 0.02, 0.028), griff(0.006, 0.1027, 0.021, 0.027), griffton, None)
    r.koerper(griff(0.0, 0.105, 0.023, 0.03), griff(0.014, 0.1, 0.023, 0.03), rand, None)
    for k in range(4):
        r.koerper(griff(0.035 + k * 0.022, 0.0925 - k * 0.0079, 0.0225, 0.029), griff(0.045 + k * 0.022, 0.089 - k * 0.0079, 0.0225, 0.029), dunkel, None)
    r.rohr([(0, 0.138, -0.035), (0, 0.095, -0.03), (0, 0.082, 0.0), (0, 0.082, 0.05)], 0.005, rand, 6, None)
    r.kasten((-0.005, 0.005), (0.1, 0.138), (0.0, 0.012), signal, 0.003)
    return r


# --- Figur ------------------------------------------------------------------------------------------------------

# Die drei Helme: Name, Visier und Rahmen (jeweils von, bis in der Höhe und halbe Breite in Grad)
HELME = {"kugel": ((-32, 39, 60), (-49, 56, 75)), "panorama": ((-32, 56, 75), (-49, 73, 90)), "kamm": ((-15, 21, 75), (-32, 39, 90))}


def helm(art="kugel"):
    """Der Helm der Spielfigur, an der Stelle, an der er auf ihr sitzt: eine Kugel, vorn das dunkle Visier mit Rahmen."""
    r = Raum()
    r.zylinder((0, 1.45, 0), 0.155, 0.05, STAHL, 16, 0.012)
    mitte, weit = np.array([0, 1.655, 0.0]), 0.2
    breiten, laengen = np.radians(np.linspace(-66, 90, 10)), np.radians(np.linspace(-180, 180, 25))

    def punkt(b, l, radius):
        return mitte + radius * np.array([np.sin(l) * np.cos(b), np.sin(b) * 0.96, -np.cos(l) * np.cos(b)])

    def in_grenzen(hoch, quer, grenzen):
        return grenzen[0] < hoch < grenzen[1] and quer < grenzen[2]

    for u, o in zip(breiten[:-1], breiten[1:]):
        for a, b in zip(laengen[:-1], laengen[1:]):
            hoch, quer = np.degrees((u + o) / 2), abs(np.degrees((a + b) / 2))
            visier = in_grenzen(hoch, quer, HELME[art][0])
            rahmen = not visier and in_grenzen(hoch, quer, HELME[art][1])
            dick = weit - 0.012 if visier else weit + (0.008 if rahmen else 0)
            ton = (VISIER if hoch - quer * 0.3 > 8 else VISIER_TIEF) if visier else STREIFEN if rahmen else ANZUG
            r.dazu(nach_aussen(np.array([[punkt(u, a, dick), punkt(u, b, dick), punkt(o, b, dick)], [punkt(u, a, dick), punkt(o, b, dick), punkt(o, a, dick)]]), mitte), ton, fein=None)
    # Die Ränder zwischen Visier, Rahmen und Helm schließen
    kante = farbwert(STREIFEN) * 0.55
    for grenzen, innen, aussen in ((HELME[art][0], weit - 0.012, weit + 0.008), (HELME[art][1], weit + 0.008, weit)):
        us = [b for b in breiten if grenzen[0] <= np.degrees(b) <= grenzen[1]]
        ls = [l for l in laengen if abs(np.degrees(l)) <= grenzen[2] + 1]
        for l in (ls[0], ls[-1]):
            for u, o in zip(us[:-1], us[1:]):
                q = [punkt(u, l, innen), punkt(u, l, aussen), punkt(o, l, aussen), punkt(o, l, innen)]
                r.dazu(np.array([[q[0], q[1], q[2]], [q[0], q[2], q[3]], [q[2], q[1], q[0]], [q[3], q[2], q[0]]]), kante, fein=None)
        for u in (us[0], us[-1]):
            for a, b in zip(ls[:-1], ls[1:]):
                q = [punkt(u, a, innen), punkt(u, a, aussen), punkt(u, b, aussen), punkt(u, b, innen)]
                r.dazu(np.array([[q[0], q[1], q[2]], [q[0], q[2], q[3]], [q[2], q[1], q[0]], [q[3], q[2], q[0]]]), kante, fein=None)
    for s in (-1, 1):
        r.zylinder((s * 0.2 - 0.02, 1.66, 0.02), 0.055, 0.04, TINTE_RAND, 12, 0.01, achse="x")
    if art == "kamm":
        # Ein Kamm von der Stirn über den Scheitel bis in den Nacken
        bogen = np.radians(np.linspace(48, 168, 9))
        for a, b in zip(bogen[:-1], bogen[1:]):
            ecken = [[(x, 1.655 + np.sin(w) * h * 0.96, -np.cos(w) * h) for w, h in ((a, 0.19), (b, 0.19), (b, 0.232), (a, 0.232))] for x in (-0.022, 0.022)]
            r.koerper(ecken[0], ecken[1], STREIFEN, None)
    return r


def astronaut(haengt=False, frau=False):
    """Die Spielfigur ohne Helm, mit Helm 1,85 m groß, schaut nach -z. Man sieht sie am Kleiderschrank und auf den Bildern
    der Verbesserungen. haengt ist der leere Anzug auf dem Bügel im Schrank: Arme gerade nach unten, kein Tornister.
    frau hat schmalere Schultern, eine Taille und breitere Hüften (figurform)."""
    r = Raum()
    for s in (-1, 1):
        x = s * 0.14
        # Stiefel, Beine mit Knieschutz
        r.kasten((x - 0.095, x + 0.095), (0, 0.05), (-0.17, 0.14), TINTE, 0.015, "y-")
        r.kasten((x - 0.088, x + 0.088), (0.05, 0.17), (-0.16, 0.13), SCHUH, 0.03)
        r.kasten((x - 0.085, x + 0.085), (0.15, 0.4), (-0.095, 0.115), HOSE, 0.03)
        r.kasten((x - 0.092, x + 0.092), (0.36, 0.41), (-0.102, 0.122), STREIFEN, 0.012)
        r.koerper([(x + a * 0.075, 0.4, b * 0.08 + 0.01) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))],
                  [(x + a * 0.09, 0.88, b * 0.1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], HOSE, 0.3)
        r.kasten((x - 0.055, x + 0.055), (0.53, 0.66), (-0.112, -0.07), HOSE_MATT, 0.02)
        # Arme: Schulter, Oberarm, Ellbogen, Unterarm nach vorn, Handschuh
        oben, unten = (drehmatrix("z", s * 11), (s * 0.3, 1.37, 0)), (drehmatrix("x", 28), (s * 0.357, 1.1, 0.0))
        if haengt:
            oben, unten = (drehmatrix("z", s * 5), (s * 0.285, 1.37, 0)), (drehmatrix("z", s * 2), (s * 0.31, 1.09, 0.0))
        r.kasten((-0.085, 0.085), (-0.09, 0.075), (-0.09, 0.09), ANZUG, 0.035, lage=(drehmatrix("z", s * 14), (s * 0.29, 1.38, 0)))
        r.kasten((-0.062, 0.062), (-0.3, -0.05), (-0.066, 0.066), ANZUG, 0.025, lage=oben)
        r.kasten((-0.07, 0.07), (-0.2, -0.15), (-0.074, 0.074), STREIFEN, 0.012, lage=oben)
        r.kasten((-0.068, 0.068), (-0.055, 0.045), (-0.074, 0.074), ANZUG_MATT, 0.03, lage=unten)
        r.kasten((-0.058, 0.058), (-0.24, -0.02), (-0.06, 0.06), ANZUG, 0.022, lage=unten)
        r.kasten((-0.066, 0.066), (-0.265, -0.225), (-0.068, 0.068), TINTE_RAND, 0.012, lage=unten)
        r.kasten((-0.048, 0.048), (-0.37, -0.26), (-0.055, 0.05), HANDSCHUH, 0.025, lage=unten)
        r.kasten(sorted((-s * 0.04, -s * 0.075)), (-0.34, -0.27), (-0.07, -0.02), HANDSCHUH, 0.014, lage=unten)
    # Becken mit Gürtel und Rumpf
    r.kasten((-0.215, 0.215), (0.82, 0.98), (-0.125, 0.125), HOSE, 0.04)
    r.kasten((-0.225, 0.225), (0.95, 1.01), (-0.135, 0.135), TINTE_RAND, 0.015)
    for x in (-0.13, 0.13):
        r.kasten((x - 0.05, x + 0.05), (0.9, 1.0), (-0.165, -0.12), STOFF, 0.014)
    r.kasten((-0.04, 0.04), (0.955, 1.005), (-0.148, -0.12), STREIFEN, 0.01)
    r.koerper([(x * 0.2, 1.0, z * 0.12) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(x * 0.235, 1.36, z * 0.145) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], ANZUG, 0.3, False)
    r.koerper([(x * 0.235, 1.36, z * 0.145) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(x * 0.15, 1.47, z * 0.11) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], ANZUG, 0.3, True)
    # Brusttafel mit Anzeige und Schläuchen
    r.kasten((-0.12, 0.12), (1.14, 1.3), (-0.185, -0.12), TINTE_RAND, 0.02)
    r.kasten((-0.095, 0.01), (1.2, 1.28), (-0.191, -0.183), LUFT, 0, "z+", leuchten=(0, 1.2))
    tasten(r, 0.045, 1.26, -0.187, (SIGNAL, MOOS), abstand=0.04)
    tasten(r, 0.045, 1.215, -0.187, (PAPIER_MATT, PAPIER_MATT), abstand=0.04)
    r.kasten((-0.095, 0.095), (1.155, 1.175), (-0.19, -0.18), SIGNAL_DUNKEL, 0.004, "z+")
    for s in (-1, 1):
        r.rohr([(s * 0.11, 1.18, -0.15), (s * 0.19, 1.14, -0.17), (s * 0.23, 1.2, -0.05), (s * 0.2, 1.24, 0.14)], 0.018, TINTE_RAND, 8, None)
        r.kasten(sorted((s * 0.13, s * 0.175)), (1.0, 1.4), (-0.15, -0.115), TINTE_HELL, 0.01)
    if haengt:
        # Der Halsring, darin der Bügel mit seinem Haken
        r.drehkoerper([(0.13, 1.45), (0.155, 1.45), (0.155, 1.5), (0.125, 1.5), (0.125, 1.46)], (0, 0, 0), STAHL, 16)
        r.drehkoerper([(0.125, 1.475), (0, 1.475)], (0, 0, 0), TINTE, 16)
        r.rohr([(-0.1, 1.49, 0), (0, 1.55, 0), (0.1, 1.49, 0)], 0.012, HOLZ_HELL, 6, None)
        r.rohr([(0, 1.55, 0), (0, 1.63, 0)], 0.006, STAHL, 6, None)
        return r
    # Tornister
    r.kasten((-0.17, 0.17), (0.98, 1.46), (0.13, 0.29), ANZUG_MATT, 0.035)
    r.kasten((-0.175, 0.175), (1.12, 1.17), (0.125, 0.298), TINTE_RAND, 0.012)
    r.kasten((-0.175, 0.175), (1.33, 1.38), (0.125, 0.298), TINTE_RAND, 0.012)
    r.kasten((-0.07, 0.07), (1.19, 1.31), (0.285, 0.302), STREIFEN, 0.008)
    r.zylinder((-0.12, 1.45, 0.2), 0.012, 0.3, STAHL, 6, 0.002)
    r.zylinder((-0.12, 1.75, 0.2), 0.02, 0.03, STREIFEN, 8, 0.004)
    return figurform(r) if frau else r


def figurform(r):
    """Macht aus der Figur eine Frau: Jede Höhe wird ein Stück schmaler oder breiter. Der Hals bleibt, damit der Helm passt."""
    hoch = [0, 0.4, 0.82, 0.92, 1.04, 1.12, 1.24, 1.38, 1.46, 3]
    breit = [0.86, 0.88, 1.0, 1.04, 0.8, 0.83, 0.88, 0.86, 1, 1]
    tief = [0.9, 0.92, 1.02, 1.04, 0.86, 0.92, 1.04, 0.95, 1, 1]
    for e in r.ecken:
        y = e[..., 1].copy()
        # Der Tornister ist nur ein Gerät und behält seine Form.
        koerper = e[..., 2] < 0.127
        e[..., 0] *= np.where(koerper, np.interp(y, hoch, breit), 0.92)
        e[..., 2] *= np.where(koerper, np.interp(y, hoch, tief), 1.0)
    return r


# --- Kopf -------------------------------------------------------------------------------------------------------

HAUT, LIPPE = "#d9a583", "#b9705f"


def schale(r, ringe, farbe, mitte, ab=0, bis=None):
    """Verbindet waagerechte Ringe zu einer Haut aus Vierecken. ab und bis nennen die Ecken, zwischen denen sie offen ist."""
    n = len(ringe[0])
    for u, o in zip(ringe[:-1], ringe[1:]):
        for i in range(ab, n if bis is None else bis):
            k = (i + 1) % n
            r.dazu(nach_aussen(np.array([[u[i], u[k], o[k]], [u[i], o[k], o[i]]]), mitte), farbe, fein=None)


def kopfring(y, breit, vorn, hinten, ecken=12):
    """Ein Ring um den Kopf. Ecke 0 liegt hinten, die Mitte der Liste vorn bei -z."""
    w = np.arange(ecken) * 2 * np.pi / ecken
    z = np.cos(w)
    return np.stack([np.sin(w) * breit, np.full(ecken, y), np.where(z > 0, z * hinten, z * vorn)], 1)


def kopf(frau=False):
    """Der Kopf unter dem Helm, an seiner Stelle auf der Figur. Man sieht ihn nur am Kleiderschrank, wenn der Helm ab ist."""
    r = Raum()
    mitte = np.array([0, 1.64, 0.0])
    kinn = 0.052 if frau else 0.068
    haar = "#7a4a34" if frau else "#4d3a33"
    r.zylinder((0, 1.44, 0.01), 0.058 if frau else 0.068, 0.12, HAUT, 10, 0.004)
    ringe = [kopfring(1.535, kinn, 0.092, 0.03), kopfring(1.572, kinn + 0.03, 0.11, 0.075), kopfring(1.625, 0.112, 0.118, 0.112),
             kopfring(1.69, 0.118, 0.12, 0.13), kopfring(1.755, 0.108, 0.108, 0.122), kopfring(1.8, 0.066, 0.066, 0.08)]
    schale(r, ringe, HAUT, mitte)
    for ring, s in ((ringe[0], -1), (ringe[-1], 1)):
        r.dazu(nach_aussen(np.array([[ring[0], ring[i], ring[i + 1]] for i in range(1, 11)]), mitte), HAUT, fein=None)
    for s in (-1, 1):
        # Augen: weiß, Iris, Pupille, ein Glanzpunkt, darüber Lid und Braue
        x = s * 0.044
        lage = (drehmatrix("y", -s * 14), (x, 1.665, -0.112))
        r.kasten((-0.022, 0.022), (-0.015, 0.015), (-0.008, 0.012), "#fbf6ee", 0.007, "z+", lage)
        r.kasten((-0.0125, 0.0125), (-0.0135, 0.0125), (-0.0105, 0), AUGE, 0.004, "z+", lage)
        r.kasten((-0.0055, 0.0055), (-0.006, 0.006), (-0.0122, 0), TINTE, 0.002, "z+", lage)
        r.kasten((0.002, 0.0055), (0.002, 0.0055), (-0.0132, 0), "#ffffff", 0, "z+", lage)
        r.kasten((-0.024, 0.024), (0.013, 0.0185 if frau else 0.017), (-0.012, 0.012), haar if frau else HAUT, 0.003, "z+", lage)
        r.kasten((-0.024, 0.024), (0.03, 0.036 if frau else 0.041), (-0.01, 0.012), haar, 0.003, "z+", (drehmatrix("y", -s * 14) @ drehmatrix("z", s * (8 if frau else 3)), (x, 1.665, -0.112)))
        r.kasten(sorted((s * 0.112, s * 0.13)), (1.635, 1.685), (-0.012, 0.024), HAUT, 0.008)
    r.koerper([(-0.012, 1.672, -0.112), (0.012, 1.672, -0.112), (0.016, 1.625, -0.112), (-0.016, 1.625, -0.112)],
              [(-0.005, 1.668, -0.122), (0.005, 1.668, -0.122), (0.01, 1.63, -0.14), (-0.01, 1.63, -0.14)], HAUT, None)
    r.kasten((-0.026, 0.026), (1.59, 1.603 if frau else 1.599), (-0.117, -0.1), LIPPE, 0.005, "z+")
    # Haare: eine Schale über Hinterkopf und Seiten, oben zu, vorn ein Pony
    unten = 1.56 if frau else 1.625
    haarringe = [kopfring(unten, 0.118 if frau else 0.112, 0.1, 0.135), kopfring(1.7, 0.128, 0.13, 0.146), kopfring(1.77, 0.12, 0.124, 0.138), kopfring(1.825, 0.076, 0.078, 0.092)]
    schale(r, haarringe[:2], haar, mitte, 0, 4)
    schale(r, haarringe[:2], haar, mitte, 8, 12)
    # Die Schnittkante an den Schläfen
    for i, s in ((4, 1), (8, -1)):
        u, o = haarringe[0][i], haarringe[1][i]
        r.viereck([u, o, o * [0.86, 1, 0.86], u * [0.86, 1, 0.86]], haar, zu=np.array([0, u[1], -2.0]))
    stirn = [q.copy() for q in haarringe]
    # Vorn beginnt das Haar erst über der Stirn.
    stirn[1][5:8, 1] = 1.738
    schale(r, stirn[1:], haar, mitte)
    for i in range(4, 8):
        u, o = stirn[1][i], stirn[1][i + 1]
        r.viereck([u, o, o * [0.85, 1, 0.85], u * [0.85, 1, 0.85]], haar, zu=np.array([0, 0, -1.0]))
    r.dazu(nach_aussen(np.array([[haarringe[-1][0], haarringe[-1][i], haarringe[-1][i + 1]] for i in range(1, 11)]), mitte), haar, fein=None)
    if frau:
        r.zylinder((0, 1.755, 0.145), 0.03, 0.02, SIGNAL, 8, 0.004, achse="z")
        r.koerper([(-0.032, 1.79, 0.15), (0.032, 1.79, 0.15), (0.032, 1.73, 0.15), (-0.032, 1.73, 0.15)], [(-0.045, 1.72, 0.2), (0.045, 1.72, 0.2), (0.04, 1.68, 0.165), (-0.04, 1.68, 0.165)], haar, None)
        r.koerper([(-0.045, 1.72, 0.2), (0.045, 1.72, 0.2), (0.04, 1.68, 0.165), (-0.04, 1.68, 0.165)], [(-0.012, 1.53, 0.19), (0.012, 1.53, 0.19), (0.012, 1.53, 0.165), (-0.012, 1.53, 0.165)], haar, None)
    else:
        r.koerper([(-0.09, 1.795, -0.09), (0.085, 1.79, -0.095), (0.075, 1.8, 0.06), (-0.08, 1.8, 0.06)], [(-0.075, 1.845, -0.105), (0.07, 1.828, -0.1), (0.055, 1.835, 0.03), (-0.06, 1.842, 0.03)], haar, None)
    return r


def begleiter():
    """Der Begleiter: ein kleiner weißer Geist aus wenigen ebenen Flächen. Er schaut nach -z, seine Mitte ist der Nullpunkt."""
    r = Raum()
    kante = abgewetzt(GEIST, 0.1)
    r.drehkoerper([(0.0, -0.62), (0.07, -0.47), (0.15, -0.3), (0.215, -0.13)], (0, 0, 0), [GEIST_MATT, GEIST_MATT, GEIST], 8)
    r.drehkoerper([(0.215, -0.13), (0.236, -0.12), (0.236, -0.075), (0.225, -0.065)], (0, 0, 0), GEIST_RING, 8)
    r.drehkoerper([(0.225, -0.065), (0.245, 0.04), (0.2, 0.17), (0.1, 0.245), (0, 0.262)], (0, 0, 0), [GEIST, GEIST, kante, kante], 8)
    # Das dunkle Gesicht, darauf sitzen im Spiel die Augen
    r.kasten((-0.15, 0.15), (-0.045, 0.125), (-0.236, -0.15), TINTE, 0.03)
    for s in (-1, 1):
        r.kasten(sorted((s * 0.215, s * 0.262)), (-0.02, 0.09), (-0.045, 0.045), GEIST_LICHT, 0.014)
    return r


# --- Hände ------------------------------------------------------------------------------------------------------

def finger(r, glieder, dicke, farbe):
    """Ein Finger aus Gliedern. glieder sind die Gelenke im Raum, jedes Glied ist ein Stück dünner als das davor."""
    p = np.array(glieder, float)
    for i, (a, b) in enumerate(zip(p[:-1], p[1:])):
        d = dicke * (1 - 0.1 * i)
        vor = (b - a) / np.linalg.norm(b - a)
        quer = np.cross(vor, [0, 1, 0]) if abs(vor[1]) < 0.9 else np.cross(vor, [0, 0, 1])
        quer /= np.linalg.norm(quer)
        lage = (np.stack([quer, np.cross(vor, quer), vor], 1), (a + b) / 2)
        lang = np.linalg.norm(b - a) / 2 + d * 0.28
        r.kasten((-d / 2, d / 2), (-d / 2, d / 2), (-lang, lang), farbe if i else abgewetzt(farbe, 0.1), d * 0.28, lage=lage, fein=None)


def linke_hand():
    """Die offene Hand mit der Handfläche nach oben, der Unterarm zeigt schräg nach hinten unten (+z)."""
    r = Raum()
    schraeg = (drehmatrix("x", 20), (0, -0.05, 0.16))
    # Ärmel mit Falten und Bund
    for z, w in ((0.02, 0.064), (0.12, 0.069), (0.22, 0.074), (0.32, 0.079)):
        r.kasten((-w, w), (-w * 0.86, w * 0.86), (z, z + 0.095), ANZUG, 0.022, lage=schraeg)
    r.kasten((-0.074, 0.074), (-0.062, 0.062), (-0.035, 0.025), TINTE_RAND, 0.016, lage=schraeg)
    r.kasten((-0.08, 0.08), (-0.068, 0.068), (-0.018, 0.004), STREIFEN, 0.012, lage=schraeg)
    r.kasten((-0.03, 0.03), (0.058, 0.075), (0.09, 0.19), TINTE, 0.008, lage=schraeg)
    r.kasten((-0.022, 0.022), (0.074, 0.08), (0.1, 0.18), LUFT_TIEF, 0, "y-", schraeg, (0, 1.0))
    # Handfläche mit Polster
    r.kasten((-0.072, 0.072), (-0.03, 0.018), (-0.075, 0.105), HANDSCHUH, 0.018)
    r.kasten((-0.055, 0.055), (0.014, 0.024), (-0.05, 0.07), STOFF, 0.008, "y-")
    for i in range(4):
        x = -0.054 + i * 0.036
        lang = (0.88, 1.0, 1.0, 0.82)[i]
        finger(r, [(x, -0.004, -0.07), (x * 1.06, 0.004, -0.07 - 0.052 * lang), (x * 1.1, 0.022, -0.07 - 0.092 * lang), (x * 1.12, 0.046, -0.07 - 0.12 * lang)], 0.033, HANDSCHUH)
    finger(r, [(0.062, -0.002, 0.045), (0.108, 0.012, 0.005), (0.125, 0.034, -0.035)], 0.037, HANDSCHUH)
    return r


def rechte_hand():
    """Eine Faust um einen Stiel, der senkrecht durch den Nullpunkt geht. Der Unterarm zeigt nach hinten unten (+z)."""
    r = Raum()
    schraeg = (drehmatrix("x", 38), (0.012, -0.03, 0.085))
    for z, w in ((0.03, 0.05), (0.115, 0.054), (0.2, 0.058), (0.285, 0.062)):
        r.kasten((-w, w), (-w * 0.9, w * 0.9), (z, z + 0.08), ANZUG, 0.018, lage=schraeg)
    r.kasten((-0.055, 0.055), (-0.048, 0.048), (-0.02, 0.035), TINTE_RAND, 0.014, lage=schraeg)
    r.kasten((-0.057, 0.057), (-0.05, 0.05), (-0.004, 0.014), STREIFEN, 0.01, lage=schraeg)
    # Handrücken rechts vom Stiel, die Finger greifen vorn herum
    r.kasten((0.014, 0.05), (-0.055, 0.055), (-0.035, 0.075), HANDSCHUH, 0.014)
    for i in range(4):
        y = 0.041 - i * 0.027
        finger(r, [(0.036, y, -0.028), (0.012, y, -0.047), (-0.024, y, -0.036), (-0.031, y, 0.0)], 0.0265, HANDSCHUH)
    finger(r, [(0.03, 0.045, 0.045), (-0.006, 0.05, 0.037), (-0.034, 0.045, 0.012)], 0.028, HANDSCHUH)
    return r


# --- Anbauten ---------------------------------------------------------------------------------------------------
# Was man nach einer Verbesserung am Gerät sieht (skripte/anbauten.gd). Der Nullpunkt liegt in der Mitte.

def mittig(teil, hoehe):
    return Raum().einfuegen(teil, 0, (0, -hoehe / 2, 0))


def anbau_kiste():
    k = Raum().einfuegen(kiste(0.46, 0.32, 0.56, HOLZ_HELL, TINTE_RAND), 0, (0, 0, 0.28))
    return mittig(k, 0.33)


def anbau_rippen():
    """Ein Wärmetauscher für den Generator: Er spart Holz."""
    r = Raum()
    r.kasten((-0.085, 0.085), (-0.1, -0.05), (-0.2, 0.2), TINTE_RAND, 0.012)
    for k in range(6):
        z = -0.165 + k * 0.066
        r.kasten((-0.095, 0.095), (-0.06, 0.09), (z - 0.018, z + 0.018), MOOS, 0.008)
    r.zylinder((0, 0.03, -0.215), 0.03, 0.43, STAHL, 8, 0.006, achse="z")
    return r


def anbau_filter():
    r = Raum()
    r.kasten((-0.05, 0.06), (-0.11, 0.11), (-0.48, 0.48), TINTE_RAND, 0.015)
    r.tafel([(0.06, -0.09, -0.45), (0.06, -0.09, 0.45), (0.06, 0.09, 0.45), (0.06, 0.09, -0.45)], LUFT, 6, 1, 0.008, 0.016, 0.01, None, zu=(9, 0, 0))
    return r


def anbau_duenger():
    r = Raum()
    r.zylinder((0, -0.27, 0), 0.128, 0.46, MOOS, 12, 0.03)
    ringe(r, (0, 0, 0), 0.136, (-0.18, 0.1), 0.04, TINTE_RAND, 12, "y")
    r.zylinder((0, 0.18, 0), 0.06, 0.05, STAHL, 10, 0.01)
    r.zylinder((0, 0.22, 0), 0.045, 0.05, SIGNAL, 8, 0.01)
    for s in (-1, 1):
        r.kasten((-0.06, 0.06), (-0.12, 0.02), sorted((s * 0.134, s * 0.11)), PAPIER, 0.006, "z+" if s < 0 else "z-")
    return r


def anbau_energiezelle():
    """Eine Energiezelle mit leuchtendem Kern. Sie steht auf dem Bord hinter der Kanzel."""
    r = Raum()
    r.drehkoerper([(0.055, -0.58), (0.068, -0.56), (0.068, -0.44), (0.045, -0.42)], (0, 0, 0), [TINTE_RAND, PAPIER, TINTE_RAND], 8)
    r.drehkoerper([(0.045, -0.42), (0.045, -0.12)], (0, 0, 0), LUFT, 8, leuchten=(1.6, 0))
    r.drehkoerper([(0.045, -0.12), (0.068, -0.1), (0.068, 0.02), (0.04, 0.06), (0, 0.06)], (0, 0, 0), [TINTE_RAND, PAPIER, SIGNAL, SIGNAL], 8)
    for k in range(4):
        a = np.radians(45 + k * 90)
        r.rohr([(np.cos(a) * 0.058, -0.45, np.sin(a) * 0.058), (np.cos(a) * 0.058, -0.09, np.sin(a) * 0.058)], 0.009, TINTE_RAND, 5, None)
    return r


def anbau_druck():
    """Ein Druckspeicher für den Kohleverdichter. Der Nullpunkt liegt unten, wo er auf dem Balken steht."""
    r = Raum()
    r.zylinder((0, -0.01, 0), 0.075, 0.05, TINTE_RAND, 12, 0.012)
    r.drehkoerper([(0.062, 0.03), (0.07, 0.05), (0.07, 0.25), (0.05, 0.3), (0.022, 0.31), (0.022, 0.34), (0, 0.34)], (0, 0, 0), [MOOS, MOOS, MOOS, MOOS, STAHL, STAHL], 12)
    ringe(r, (0, 0, 0), 0.074, (0.1, 0.21), 0.02, STAHL, 12, "y")
    r.kasten((-0.035, 0.035), (0.33, 0.36), (-0.014, 0.014), SIGNAL, 0.006)
    return r


def anbau_ring():
    r = Raum()
    r.drehkoerper([(0.66, -0.02), (0.72, -0.035), (0.75, -0.01), (0.75, 0.01), (0.72, 0.035), (0.66, 0.02), (0.66, -0.02)], (0, 0, 0), [TINTE_RAND, STAHL, STAHL, STAHL, TINTE_RAND, TINTE_RAND], 24)
    r.drehkoerper([(0.751, -0.008), (0.758, 0), (0.751, 0.008)], (0, 0, 0), LUFT, 24, leuchten=(0, 2.4))
    for k in range(3):
        m = drehmatrix("y", k * 120 + 30)
        r.kasten((-0.05, 0.05), (-0.045, 0.045), (0.64, 0.765), SIGNAL, 0.014, lage=(m, (0, 0, 0)))
    return r


def anbau_speicher():
    r = Raum()
    r.kasten((-0.14, 0.14), (-0.2, 0.16), (-0.2, 0.2), PAPIER, 0.02)
    r.kasten((-0.15, 0.15), (0.13, 0.21), (-0.21, 0.21), SIGNAL, 0.02)
    r.kasten((-0.15, 0.15), (-0.21, -0.13), (-0.21, 0.21), STAHL, 0.015)
    for s in (-1, 1):
        r.kasten(sorted((s * 0.138, s * 0.152)), (-0.08, 0.08), (-0.13, 0.13), MOOS_TIEF, 0.008)
        r.kasten((-0.09, 0.09), (-0.08, 0.08), sorted((s * 0.198, s * 0.212)), MOOS_TIEF, 0.008)
    return r


def anbau_duese():
    r = Raum()
    r.zylinder((0, 0, -0.15), 0.042, 0.2, PAPIER, 10, 0.012, achse="z")
    r.zylinder((0, 0, 0.03), 0.034, 0.1, TINTE_RAND, 10, 0.006, 0.05, achse="z")
    r.drehkoerper([(0.04, 0), (0, 0.004)], (0, 0, 0.128), LUFT, 10, (drehmatrix("x", 90), (0, 0, 0)), (0, 2.4), None)
    r.zylinder((0, 0, -0.06), 0.047, 0.025, SIGNAL, 10, 0.005, achse="z")
    return r


def anbau_greifer():
    r = Raum()
    r.zylinder((0, 0, -0.02), 0.02, 0.19, STAHL, 8, 0.004, achse="z")
    r.zylinder((0, 0, -0.05), 0.028, 0.04, TINTE_RAND, 8, 0.006, achse="z")
    for s in (-1, 1):
        r.kasten((-0.009, 0.009), (-0.009, 0.009), (-0.07, 0.0), PAPIER, 0.004, lage=(drehmatrix("y", -s * 28), (s * 0.018, 0, -0.045)))
        r.kasten((-0.009, 0.009), (-0.009, 0.009), (-0.065, 0.0), SIGNAL, 0.004, lage=(drehmatrix("y", s * 24), (s * 0.05, 0, -0.104)))
    return r


def anbau_rucksack():
    r = Raum()
    r.kasten((-0.27, 0.27), (-0.08, 0.08), (-0.12, 0.12), STOFF, 0.035)
    r.kasten((-0.24, 0.24), (0.02, 0.085), (-0.03, 0.13), HOLZ, 0.02)
    for x in (-0.14, 0.14):
        r.kasten((x - 0.02, x + 0.02), (-0.085, 0.09), (-0.125, 0.135), TINTE_RAND, 0.008)
        r.kasten((x - 0.026, x + 0.026), (-0.02, 0.02), (0.128, 0.142), STAHL, 0.006)
    return r


def anbau_sohle():
    r = Raum()
    r.kasten((-0.108, 0.108), (-0.022, 0.022), (-0.178, 0.148), MOOS, 0.014)
    for k in range(5):
        r.kasten((-0.113, 0.113), (-0.012, 0.012), (-0.14 + k * 0.06, -0.12 + k * 0.06), MOOS_TIEF, 0.004)
    return r


def anbau_helmlampe():
    """Eine Lampe für den Helm. Sie leuchtet nach -z und ist links und rechts gleich, damit sie auf beide Seiten passt."""
    r = Raum()
    r.kasten((-0.022, 0.022), (-0.062, -0.02), (-0.028, 0.026), TINTE_RAND, 0.006)
    r.zylinder((0, 0, -0.06), 0.034, 0.1, TINTE_HELL, 12, 0.008, achse="z")
    ringe(r, (0, 0, 0), 0.037, (-0.02, 0.0, 0.02), 0.01, TINTE_RAND, 12, "z")
    r.zylinder((0, 0, -0.08), 0.044, 0.035, SIGNAL, 12, 0.008, achse="z")
    r.drehkoerper([(0.035, 0), (0, 0.008)], (0, 0, -0.0805), WARM, 12, (drehmatrix("x", -90), (0, 0, 0)), (2.4, 0), None)
    return r


def anbau_flasche():
    r = Raum()
    r.drehkoerper([(0, -0.17), (0.04, -0.17), (0.062, -0.145), (0.062, 0.09), (0.045, 0.125), (0.02, 0.135), (0.02, 0.15), (0, 0.15)], (0, 0, 0), [LUFT, LUFT, LUFT, LUFT, STAHL, STAHL, STAHL], 10)
    ringe(r, (0, 0, 0), 0.066, (-0.1, 0.05), 0.022, TINTE_RAND, 10, "y")
    r.kasten((-0.03, 0.03), (0.145, 0.17), (-0.012, 0.012), SIGNAL, 0.005)
    return r


# --- Alles ------------------------------------------------------------------------------------------------------

def gedreht(teil, grad):
    return Raum().einfuegen(teil, grad)


# Name: Funktion, Drehung beim Speichern, Höhe des Bodens darunter (None: schwebt)
MODELLE = {
    "wand": (wand, 90, 0), "tuerrahmen": (tuerrahmen, 90, 0), "boden": (boden, 0, None), "dach": (dach, 0, None),
    "wand_streben": (wand_streben, 90, 0), "wand_niedrig": (wand_niedrig, 90, 0), "durchgang": (durchgang, 90, 0),
    "fensterwand": (fensterwand, 90, 0), "panoramafenster": (panoramafenster, 90, 0), "tuerblatt": (tuerblatt, 0, 0),
    "schiebetuerblatt": (schiebetuerblatt, 0, 0), "dach_schraeg": (dach_schraeg, 0, None), "dach_glas": (dach_glas, 0, None),
    "farbroller": (farbroller, 0, None), "lichtschalter": (lichtschalter, 0, None), "lichtwippe": (lichtwippe, 0, None), "kabeltrommel": (kabeltrommel, 0, 0),
    "wegleuchte": (wegleuchte, 0, 0), "frachtstapel": (frachtstapel, 0, 0), "notlager": (notlager, 0, 0),
    "truemmer_a": (lambda: truemmer(0), 0, 0), "truemmer_b": (lambda: truemmer(1), 0, 0),
    "generator": (generator, 180, 0), "lager": (lager, 180, 0), "kraftfeldgenerator": (kraftfeldgenerator, 180, 0),
    "reinigungsmaschine": (reinigungsmaschine, 180, 0), "drohnenstation": (drohnenstation, 180, 0), "drohne": (drohne, 0, None),
    "kohleverdichter": (kohleverdichter, 180, 0), "kohleverdichter_stempel": (kohleverdichter_stempel, 180, None),
    "kohleverdichter_kohle": (kohleverdichter_kohle, 180, None), "kohleblock": (kohleblock, 0, 0),
    "fahrzeug": (fahrzeug, 0, 0), "fahrzeug_rad": (fahrzeug_rad, 0, None), "fahrzeug_lenkung": (fahrzeug_lenkung, 0, None),
    "kran_sockel": (kran_sockel, 0, 0), "kran_ausleger": (kran_ausleger, 0, None), "kran_haken": (kran_haken, 0, None),
    "holzaxt": (lambda: axt("holz"), 0, None), "steinaxt": (lambda: axt("stein"), 0, None), "eisenaxt": (lambda: axt("eisen"), 0, None),
    "holzspitzhacke": (lambda: spitzhacke("holz"), 0, None), "steinspitzhacke": (lambda: spitzhacke("stein"), 0, None),
    "eisenspitzhacke": (lambda: spitzhacke("eisen"), 0, None), "lasergeraet": (lasergeraet, 0, None),
    "linke_hand": (linke_hand, 0, None), "rechte_hand": (rechte_hand, 0, None), "astronaut": (astronaut, 0, 0), "astronautin": (lambda: astronaut(frau=True), 0, 0), "kopf_mann": (kopf, 0, None), "kopf_frau": (lambda: kopf(True), 0, None), "helm": (helm, 0, None), "helm_panorama": (lambda: helm("panorama"), 0, None), "helm_kamm": (lambda: helm("kamm"), 0, None),
    "begleiter": (begleiter, 0, None),
    "fundament_boden": (lambda: fundament(1.94, 1.94, 2.18, 0.0), 0, None), "fundament_wand": (lambda: fundament(2.0, 0.08, 0.8), 0, None),
    "fundament_generator": (lambda: fundament(1.72, 1.24, 0.8), 0, None), "fundament_lager": (lambda: fundament(1.7, 1.2, 0.8), 0, None),
    "fundament_kraftfeldgenerator": (lambda: fundament(2.1, 1.9, 0.8), 0, None),
    "fundament_reinigungsmaschine": (lambda: fundament(2.1, 2.1, 0.8), 0, None), "fundament_drohnenstation": (lambda: fundament(1.8, 1.8, 0.8), 0, None),
    "fundament_kohleverdichter": (lambda: fundament(1.8, 1.52, 0.8), 0, None),
    **{f.__name__: (f, 0, None) for f in (anbau_kiste, anbau_rippen, anbau_filter, anbau_duenger, anbau_energiezelle, anbau_ring, anbau_speicher, anbau_druck,
                                          anbau_duese, anbau_greifer, anbau_rucksack, anbau_sohle, anbau_flasche, anbau_helmlampe)},
}


def alles_bauen(namen):
    for name in namen or MODELLE:
        bauen, drehung, boden_ = MODELLE[name]
        teil = bauen()
        teil, glas = teil if isinstance(teil, tuple) else (teil, None)
        teil = gedreht(teil, drehung)
        flaechen = teil.nach_slots()
        fertig = backen(list(flaechen.values()), lampen=teil.lampen, strahlen=128, runden=2, boden=boden_, schmutz=0.3, nahbereich=0.12 if "hacke" in name or "axt" in name else 0.3, feinheit=1)
        speichern(name, *[(*f, stoff) for f, stoff in zip(fertig, flaechen)], *([glas] if glas else []))


if __name__ == "__main__":
    alles_bauen(sys.argv[1:])
