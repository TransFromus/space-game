"""Baut, was sich am Pult im Cockpit bewegt, und den Reparaturpunkt am Triebwerk.

Schalter, Regler und Hebel bekommen das Licht der Brücke eingerechnet. Das macht schiff.py, zusammen mit dem Pult selbst.
Dieses Skript baut nur die Taste, die kleine Lampe und den Reparaturpunkt.

Aufruf: python3 cockpit.py

Dieselben Maße stehen in spiel/szenen/bedienpult.tscn und spiel/szenen/reparaturpunkt.tscn.
"""
import numpy as np

from formen import (
    BLECH, LUFT, LUFT_TIEF, MOOS, PAPIER, PAPIER_MATT, SIGNAL, SIGNAL_DUNKEL, STAHL, TINTE, TINTE_RAND,
    backen, drehmatrix, speichern,
)
from schiff import BUG, DREHREGLER, KIPPSCHALTER, REIHE, SCHUBHEBEL, Raum, ablage, heraus, hinein

# Der Nullpunkt des Pults ist die Mitte der vorderen Wand am Boden, genau wie bei pult() in schiff.py.
PLATZ_PULT = (0, (0, 0, BUG + 0.02))


def kippe():
    """Der Hebel eines Kippschalters. Er dreht sich um den Nullpunkt, der ein kleines Stück im Sockel liegt."""
    r = Raum()
    r.zylinder((0, -0.005, 0), 0.008, 0.045, STAHL, 8, 0.001)
    r.zylinder((0, 0.036, 0), 0.0125, 0.024, SIGNAL, 8, 0.005)
    return r


def drehknopf():
    r = Raum()
    r.drehkoerper([(0.046, 0), (0.046, 0.008), (0.036, 0.014), (0.034, 0.036), (0.028, 0.042), (0, 0.042)], (0, 0, 0), [TINTE_RAND, TINTE_RAND, TINTE, TINTE_RAND, TINTE_RAND], 12)
    r.kasten((-0.005, 0.005), (0.0425, 0.046), (-0.032, -0.006), SIGNAL, 0.001, "y-")
    return r


def schubhebel():
    """Der Hebel für das Tempo. Er dreht sich um den Nullpunkt unter dem Schlitz."""
    r = Raum()
    r.kasten((-0.009, 0.009), (0, 0.13), (-0.009, 0.009), STAHL, 0.002, "y-")
    r.kasten((-0.045, 0.045), (0.12, 0.152), (-0.016, 0.016), SIGNAL_DUNKEL, 0.008)
    return r


# Was sich am Pult bewegt, und an welchem Platz es sein Licht bekommt
BEWEGLICH = {"kippe": (kippe, ablage(KIPPSCHALTER[0], 0.012, REIHE)), "drehknopf": (drehknopf, ablage(DREHREGLER, 0.012, REIHE)),
             "schubhebel": (schubhebel, ablage(SCHUBHEBEL, -0.04, REIHE))}


def cockpitteile():
    """Alles Bewegliche vom Pult, jedes Stück an seinem Platz im Schiff."""
    teile = []
    for bauen, (dreh, ort) in BEWEGLICH.values():
        e, f, l, _ = bauen().alles()
        b = Raum()
        b.dazu(e @ dreh.T + ort, f, fein=None)
        teile.append(hinein(b, *PLATZ_PULT))
    return teile


def cockpitteile_speichern(fertig):
    """Speichert sie mit dem Licht aus schiff.py, wieder um ihren eigenen Nullpunkt herum."""
    for (name, (_, (dreh, ort))), ergebnis in zip(BEWEGLICH.items(), fertig):
        e, f, l = heraus(ergebnis, *PLATZ_PULT)
        speichern(name, ((e - ort) @ dreh, f, l, "innen_bruecke"))


def taste():
    """Eine flache Taste, 1 × 1 groß und 1 hoch. Wie groß jede wird und welche Farbe sie hat, sagt das Spiel (skripte/tastenplatte.gd).

    Die Schräge am Rand ist so gewählt, dass sie bei den kleinen Tasten auf dem Pult etwa drei Millimeter breit ist.
    """
    r = Raum()
    oben, unten = [(-0.42, 1, -0.42), (0.42, 1, -0.42), (0.42, 1, 0.42), (-0.42, 1, 0.42)], [(-0.5, 0.72, -0.5), (0.5, 0.72, -0.5), (0.5, 0.72, 0.5), (-0.5, 0.72, 0.5)]
    r.viereck(oben, "#ffffff", fein=None, zu=(0, 9, 0))
    for i in range(4):
        j = (i + 1) % 4
        a, b, c, d = oben[i], oben[j], unten[j], unten[i]
        weit = [9 * (a[k] + b[k]) for k in range(3)]
        r.viereck([a, b, c, d], "#e9e9e9", fein=None, zu=weit)
        r.viereck([d, c, (c[0], 0, c[2]), (d[0], 0, d[2])], "#c8c8c8", fein=None, zu=(weit[0], 0, weit[2]))
    return r


def leuchte():
    """Eine kleine runde Lampe neben einem Schalter, 1 × 1 groß und 1 hoch wie die Taste: ein dunkler Ring und darin die Linse."""
    r = Raum()
    r.drehkoerper([(0.5, 0), (0.5, 0.5), (0.42, 0.62), (0.38, 0.5)], (0, 0, 0), ["#5a5a5a", "#6e6e6e", "#5a5a5a"], 12)
    r.drehkoerper([(0.38, 0.5), (0.3, 0.84), (0.14, 1), (0, 1)], (0, 0, 0), ["#e2e2e2", "#f4f4f4", "#ffffff"], 12)
    return r


def tuertaster():
    """Die Platte neben jeder Tür im Schiff. Der Nullpunkt liegt hinten in der Mitte, vorn ist -z. Darauf sitzt eine Taste (tuertaster.gd).

    Der kleine Strich leuchtet immer, damit man den Taster im Dunkeln findet.
    """
    r = Raum()
    r.kasten((-0.055, 0.055), (-0.08, 0.08), (-0.014, 0), STAHL, 0.005, "z+")
    r.kasten((-0.038, 0.038), (-0.038, 0.038), (-0.0175, -0.014), TINTE, 0, "z+")
    r.kasten((-0.02, 0.02), (0.054, 0.06), (-0.0175, -0.014), LUFT, 0, "z+", leuchten=(0, 2.0))
    return r


def reparaturpunkt():
    """Platzhalter: eine offene Wartungsklappe an der Seite des Triebwerks. Zwischen den zwei Anschlüssen fehlt das Teil.

    Der Nullpunkt ist die Mitte der Rückwand, offen ist sie nach +z. Der Sockel dahinter steckt im Triebwerk.
    """
    r = Raum()
    b, h, t = 0.34, 0.25, 0.22
    r.kasten((-b, b), (-h, h), (0, 0.03), TINTE, 0.006, "z-")
    # Der Sockel steckt im runden Triebwerk, sonst wäre an den Rändern ein Spalt.
    r.kasten((-b + 0.01, b - 0.01), (-h + 0.01, h - 0.01), (-0.3, 0.01), TINTE_RAND, 0.01, "z- z+")
    for s in (-1, 1):
        r.kasten(sorted((s * (b - 0.035), s * (b + 0.02))), (-h - 0.02, h + 0.02), (0, t), SIGNAL, 0.01, "z-")
        r.kasten((-b + 0.035, b - 0.035), sorted((s * (h - 0.03), s * (h + 0.02))), (0, t), SIGNAL, 0.01, "z- x- x+")
        # Die beiden Anschlüsse
        r.zylinder((s * 0.235 - 0.035, 0, 0.12), 0.085, 0.07, STAHL, 12, 0.01, achse="x")
        r.zylinder((s * 0.195 - 0.008, 0, 0.12), 0.05, 0.016, LUFT_TIEF, 10, 0.003, achse="x")
        # Lose Kabel, die ins Leere hängen
        r.rohr([(s * 0.26, 0.2, 0.07), (s * 0.18, 0.17, 0.09), (s * 0.12, 0.09, 0.12), (s * 0.1, 0.02, 0.1)], 0.013, SIGNAL_DUNKEL if s > 0 else LUFT, 6)
    for k in range(4):
        r.kasten((-0.27, 0.27), (-0.205 + k * 0.022, -0.193 + k * 0.022), (0.03, 0.05), BLECH, 0.003, "z-")
    # Die Klappe hängt unten an einem Scharnier und steht offen.
    lage = (drehmatrix("x", 118), (0, -h - 0.03, t - 0.01))
    r.kasten((-b, b), (0.012, 0.5), (-0.014, 0.014), PAPIER, 0.008, lage=lage)
    r.kasten((-b + 0.05, b - 0.05), (0.06, 0.45), (-0.02, -0.013), PAPIER_MATT, 0.004, lage=lage)
    r.zylinder((-b + 0.04, -h - 0.03, t - 0.01), 0.016, 2 * b - 0.08, TINTE_RAND, 8, 0.004, achse="x")
    return r


def triebwerksteil():
    """Das fehlende Teil. Es passt genau zwischen die Anschlüsse, sein Nullpunkt ist die Mitte."""
    r = Raum()
    r.zylinder((-0.18, 0, 0), 0.06, 0.36, STAHL, 12, 0.01, achse="x")
    r.zylinder((-0.12, 0, 0), 0.085, 0.24, PAPIER, 12, 0.014, achse="x")
    r.zylinder((-0.035, 0, 0), 0.094, 0.07, MOOS, 12, 0.008, achse="x")
    for x in (-0.095, 0.075):
        r.zylinder((x, 0, 0), 0.09, 0.02, TINTE_RAND, 12, 0.004, achse="x")
    return r


if __name__ == "__main__":
    for name, bau in (("taste", taste()), ("leuchte", leuchte())):
        e, f, l, _ = bau.alles()
        speichern(name, (e, np.dstack([f, np.ones(f.shape[:2])]), l, "taste"))
    for name, bau in (("tuertaster", tuertaster()), ("reparaturpunkt", reparaturpunkt()), ("triebwerksteil", triebwerksteil())):
        speichern(name, backen([bau], strahlen=64)[0])
