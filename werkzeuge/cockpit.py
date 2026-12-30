"""Baut das Bedienpult im Cockpit und den Reparaturpunkt am Triebwerk (Nachtrag 3).

Das Pult steht im Schiff auf der vorderen Ablage, zwischen Frontscheibe und Steuerhorn. Es bekommt dort das Licht
der Brücke eingerechnet, deshalb rechnet dieses Skript den ganzen Innenraum mit, speichert ihn aber nicht.

Aufruf: python3 cockpit.py [grob]      Mit "grob" geht es schneller, dafür ist das Licht fleckig.

Der Nullpunkt des Pults ist die Mitte der vorderen Wand am Boden, genau wie bei pult() in schiff.py.
Dieselben Maße stehen in spiel/szenen/bedienpult.tscn und spiel/szenen/reparaturpunkt.tscn.
"""
import sys

import numpy as np

from formen import (
    BLECH, LUFT, LUFT_TIEF, MOOS, PAPIER, PAPIER_MATT, SIGNAL, SIGNAL_DUNKEL, STAHL, TINTE, TINTE_HELL, TINTE_RAND,
    backen, drehmatrix, normalen, speichern,
)
from geraete import gepresst, schraube
from schiff import BUG, Raum, einrichtung, heraus, hinein, huelle, rumpf

PLATZ_PULT = (0, (0, 0, BUG + 0.02))
# Das Profil von der Seite als (z, y): die Schräge mit dem Bildschirm und davor die flachere mit den Knöpfen.
OBEN, KNICK, VORN = (0.19, 1.18), (0.345, 0.95), (0.53, 0.86)
BREITE = 0.98
KNOPF = (0.206, 0.128)
# Die Bedienelemente links und rechts davon sitzen auf der schrägen Ablage aus pult() in schiff.py.
ABLAGE = (drehmatrix("x", 16), np.array([0, 0.76, 0.33]))
KIPPSCHALTER, DREHREGLER, SCHUBHEBEL = (-1.06, -0.9), 0.66, -0.66
REIHE = 0.25


def SEITENSCHIRM(s):
    """Lage des Monitors links (-1) oder rechts (1), +z zeigt aus ihm heraus."""
    return drehmatrix("y", -s * 22) @ drehmatrix("x", -24), np.array([s * 0.87, 1.045, 0.24])


KNOPFSTELLEN = (-0.348, -0.116, 0.116, 0.348)


def schraege(a, b):
    """Die Lage einer schrägen Fläche zwischen zwei Punkten des Profils: ihre Mitte, und +z zeigt aus ihr heraus."""
    dz, dy = b[0] - a[0], a[1] - b[1]
    return drehmatrix("x", -np.degrees(np.arctan2(dz, dy))), np.array([0, (a[1] + b[1]) / 2, (a[0] + b[0]) / 2])


SCHIRM, TASTEN = schraege(OBEN, KNICK), schraege(KNICK, VORN)


def auf(lage, x, y, z=0.0):
    """Ein Ort auf einer schrägen Fläche."""
    return lage[0], lage[1] + lage[0] @ [x, y, z]


def bedienpult():
    r = Raum()
    gepresst(r, [KNICK, VORN, (0.54, 0.82), (0.525, 0.725), (0.155, 0.83), (0.155, 1.165), OBEN], BREITE, TINTE_HELL, 0.014, 0.2)
    # Rahmen um den Bildschirm. Das Bild selbst zeichnet das Spiel.
    lang, hoch = 0.955, 0.262
    for s in (-1, 1):
        r.kasten((-lang / 2, lang / 2), sorted((s * hoch / 2, s * (hoch / 2 - 0.014))), (0, 0.016), TINTE_RAND, 0.005, "z-", SCHIRM)
        r.kasten(sorted((s * lang / 2, s * (lang / 2 - 0.014))), (-hoch / 2 + 0.014, hoch / 2 - 0.014), (0, 0.016), TINTE_RAND, 0.005, "z- y- y+", SCHIRM)
    r.kasten((-lang / 2 + 0.014, lang / 2 - 0.014), (-hoch / 2 + 0.014, hoch / 2 - 0.014), (0, 0.006), TINTE, 0, "z-", SCHIRM)
    # Vier Mulden für die Knöpfe
    b, h = KNOPF[0] / 2 + 0.009, KNOPF[1] / 2 + 0.009
    for x in KNOPFSTELLEN:
        for s in (-1, 1):
            r.kasten((x - b, x + b), sorted((s * h, s * (h - 0.007))), (0, 0.014), STAHL, 0.003, "z-", TASTEN)
            r.kasten(sorted((x + s * b, x + s * (b - 0.007))), (-h + 0.007, h - 0.007), (0, 0.014), STAHL, 0.003, "z- y- y+", TASTEN)
        r.kasten((x - b + 0.007, x + b - 0.007), (-h + 0.007, h - 0.007), (0, 0.006), TINTE, 0, "z-", TASTEN)
    # Seitenwangen, die das Pult auf der Ablage halten
    for s in (-1, 1):
        aussen = s * (BREITE / 2 + 0.007)
        gepresst(r, [(0.335, 0.93), (0.51, 0.843), (0.505, 0.73), (0.175, 0.83), (0.175, 1.145), (0.19, 1.15)], 0.022, STAHL, 0.006, 0.2, aussen)
        for z, y in ((0.215, 1.05), (0.215, 0.87), (0.47, 0.81)):
            m = Raum()
            schraube(m, (0, 0, 0), "x", 0.011, TINTE_RAND)
            r.einfuegen(m, 0 if s > 0 else 180, (aussen + s * 0.011, y, z))
    return r


def ablage(x, y, z):
    return ABLAGE[0], ABLAGE[1] + ABLAGE[0] @ [x, 0.03 + y, z]


def sockel():
    """Die festen Teile der Bedienelemente: Platten, Schlitze und Skalen. Die beweglichen Teile kommen im Spiel dazu."""
    r = Raum()
    for x in KIPPSCHALTER:
        l = ablage(x, 0, REIHE)
        r.kasten((-0.045, 0.045), (0, 0.012), (-0.06, 0.06), STAHL, 0.005, "y-", l)
        r.kasten((-0.016, 0.016), (0.012, 0.018), (-0.03, 0.03), TINTE, 0, "y-", l)
    l = ablage(DREHREGLER, 0, REIHE)
    r.kasten((-0.085, 0.085), (0, 0.012), (-0.075, 0.075), STAHL, 0.006, "y-", l)
    for k in range(3):
        w = np.radians(-50 + k * 50)
        x, z = np.sin(w) * 0.064, -np.cos(w) * 0.064
        r.kasten((x - 0.006, x + 0.006), (0.012, 0.018), (z - 0.006, z + 0.006), PAPIER, 0, "y-", l, (0.5 + k * 0.4, 0))
    l = ablage(SCHUBHEBEL, 0, REIHE)
    r.kasten((-0.06, 0.06), (0, 0.02), (-0.11, 0.11), STAHL, 0.006, "y-", l)
    r.kasten((-0.012, 0.012), (0.02, 0.026), (-0.09, 0.09), TINTE, 0, "y-", l)
    for k in range(3):
        for s in (-1, 1):
            r.kasten(sorted((s * 0.026, s * 0.048)), (0.02, 0.026), (0.06 - k * 0.06 - 0.005, 0.06 - k * 0.06 + 0.005), (LUFT, PAPIER, SIGNAL)[k], 0, "y-", l)
    return r


def seitenschirm(s):
    """Der Monitor links (-1) oder rechts (1) vom Pult. Er schaut zum Pilotensitz. Das Bild zeichnet das Spiel."""
    r = Raum()
    fuss = ABLAGE[0], ABLAGE[1] + ABLAGE[0] @ [s * 0.86, 0.03, -0.085]
    r.kasten((-0.37, 0.37), (0, 0.042), (-0.21, 0.21), TINTE_HELL, 0.01, "y-", fuss)
    dreh, ort = SEITENSCHIRM(s)
    r.kasten((-0.32, 0.32), (-0.175, 0.175), (-0.04, -0.002), TINTE_RAND, 0.01, lage=(dreh, ort))
    r.kasten((-0.304, 0.304), (-0.159, 0.159), (-0.002, 0.004), TINTE, 0, "z-", (dreh, ort))
    hinten = ort + dreh @ [0, -0.02, -0.04]
    r.rohr([(s * 0.86, 0.8, 0.13), (s * 0.86, 0.95, 0.1), hinten], 0.028, STAHL)
    return r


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


def knopf(farbe):
    """Eine Knopfkappe. Der Nullpunkt liegt hinten in der Mitte, sie zeigt nach +z."""
    r = Raum()
    b, h = KNOPF[0] / 2, KNOPF[1] / 2
    r.kasten((-b, b), (-h, h), (0, 0.026), farbe, 0.006, "z-")
    return r


def beleuchtet(bau, hell):
    """Wie ein Leuchtknopf von innen: vorn am hellsten, an den Seiten dunkler."""
    e, f, _, _ = bau.alles()
    vorn = np.clip(normalen(e)[0][:, 2], 0, 1)
    l = np.zeros((*e.shape[:2], 2))
    l[..., 0] = (hell * (0.45 + 0.55 * vorn))[:, None]
    return e, np.dstack([f, np.ones(f.shape[:2])]), l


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


def alles_bauen(strahlen):
    innen, moebel, haut = huelle(), einrichtung(), rumpf()
    mitte = TASTEN[1] + TASTEN[0] @ [KNOPFSTELLEN[1], 0, 0.004]
    kappe = Raum()
    e, f, _, _ = knopf(PAPIER).alles()
    kappe.dazu(e @ TASTEN[0].T + mitte, f, fein=0.1)
    # Die beweglichen Teile, jedes an seinem Platz, damit es das richtige Licht bekommt.
    teile = {"kippe": (kippe(), ablage(KIPPSCHALTER[0], 0.012, REIHE)), "drehknopf": (drehknopf(), ablage(DREHREGLER, 0.012, REIHE)),
             "schubhebel": (schubhebel(), ablage(SCHUBHEBEL, -0.04, REIHE))}
    beweglich = []
    for bau, (dreh, ort) in teile.values():
        e, f, l, _ = bau.alles()
        b = Raum()
        b.dazu(e @ dreh.T + ort, f, fein=None)
        beweglich.append(hinein(b, *PLATZ_PULT))
    fest = bedienpult()
    for bau in (sockel(), seitenschirm(-1), seitenschirm(1)):
        fest.einfuegen(bau)
    ziele = [hinein(fest, *PLATZ_PULT), hinein(kappe, *PLATZ_PULT), innen, moebel, *beweglich]
    lampen = [l for z in ziele + [haut] for l in z.lampen]
    fertig = backen(ziele, [haut], lampen, strahlen, boden=-0.75, feinheit=1)
    speichern("bedienpult", heraus(fertig[0], *PLATZ_PULT))
    # Der ausgeschaltete Knopf bekommt das Licht der Brücke, die beiden anderen leuchten selbst.
    e, f, l = heraus(fertig[1], *PLATZ_PULT)
    # Welche Farbe ein Knopf hat, stellt das Spiel ein (skripte/cockpitknopf.gd). Gebaut sind sie alle hell.
    speichern("knopf_aus", ((e - mitte) @ TASTEN[0], f, l, "wandfarbe"))
    speichern("knopf_an", (*beleuchtet(knopf(PAPIER), 1.35), "wandfarbe"))
    for (name, (_, (dreh, ort))), ergebnis in zip(teile.items(), fertig[4:]):
        e, f, l = heraus(ergebnis, *PLATZ_PULT)
        speichern(name, ((e - ort) @ dreh, f, l))
    for name, bau in (("reparaturpunkt", reparaturpunkt()), ("triebwerksteil", triebwerksteil())):
        speichern(name, backen([bau], strahlen=strahlen)[0])


if __name__ == "__main__":
    for s in (-1, 1):
        d, o = SEITENSCHIRM(s)
        print("Seitenschirm:", d.round(5).ravel().tolist(), (o + d @ [0, 0, 0.0045]).round(5).tolist())
    print("Bildschirm:", SCHIRM[1].round(4), "Knöpfe:", TASTEN[1].round(4))
    alles_bauen(20 if "grob" in sys.argv else 64)
