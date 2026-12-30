"""Baut das Raumschiff von innen und außen, rechnet das Licht seiner Lampen ein und speichert alles in spiel/modelle/.

Alles ist selbst gemacht. In der Lobby und auf dem Planeten stehen dieselben Räume (szenen/innenraum.tscn)
mit derselben Außenhaut.

Aufruf: python3 schiff.py [grob]      Mit "grob" geht es schneller, dafür ist das Licht fleckig.
        python3 schiff.py gurte       nur die Gurte
        python3 schiff.py schatten    nur die einfachen Formen, mit denen das Schiff Schatten wirft

Vorne ist -z, der Boden liegt bei y = 0, alle Maße in Metern. Ein gerader Gang führt von der Luke bis zur Brücke:
  Schleuse             z  4.6 bis   2.5   eine schmale, leere Kammer nur für den Druckausgleich
  Lager                z  2.5 bis  -2.4   links Regal und Fässer, rechts Generator und Werkbank
  Gemeinschaftsbereich z -2.4 bis  -6.6   links Küche, rechts der Tisch am großen Fenster, zum Lager hin offen
  Kabinen              z -6.6 bis -10.6   links Bad und Kabine, rechts Umkleide und Kabine
  Brücke               z -10.6 bis -14.4  Pilotensitz und zwei Stationen

Jeder Raum hat einen eigenen Stromkreis, einige einzelne Lampen auch. Das Licht jedes Kreises wird für sich ausgerechnet,
so kann das Spiel sie einzeln schalten, und nirgends ist Licht, zu dem es keine Lampe gibt (KREISE).
"""
import base64
import sys

import numpy as np

from formen import (
    BLECH, HOLZ, HOLZ_HELL, LUFT, LUFT_TIEF, MOOS, MOOS_TIEF, PAPIER, PAPIER_MATT, SIGNAL, SIGNAL_DUNKEL, RUMPF, RUMPF_HELL, RUMPF_TIEF, STAHL, STOFF,
    HELLSTES, TINTE, TINTE_HELL, TINTE_RAND, ZIEL, Bau, Stromkreise, abgewetzt, backen, drehmatrix, farbwert, lampe, normalen, nur_schatten, speichern, versetzen, wuerfel,
)

# Innen: halbe Breite hinten und auf der Brücke. Ab der Höhe KNICK wird die Wand schräg.
BREIT, SCHMAL, KNICK, DECKE, SCHRAEGE = 3.2, 2.5, 1.9, 2.8, 0.9
HECK, SCHLEUSE, LAGER, WOHNEN, KABINEN, BUG = 4.6, 2.5, -2.4, -6.6, -10.6, -14.4
# Die Schleuse ist schmaler als das Schiff.
KAMMER = 1.6
# Die Wand am Heck von außen. Alles, was hinten am Schiff sitzt, ist mit z = 2.72 für diese Wand gebaut und rückt um HINTEN weiter.
HECKWAND = HECK + 0.22
HINTEN = HECKWAND - 2.72
# Die Außenhaut liegt so weit außerhalb der Innenwand.
HAUT = 0.3
GANG = 0.95
# Die Trennwände der Kabinen: Die Längswände stehen bei x = -1 und 1, die Querwand zwischen den Kammern hier. Alle sind gleich dick.
QUERWAND, WANDDICKE = -8.25, 0.1
# Vier Punkte pro Fenster: hinten, vorn, unten, oben
FENSTER_WOHNEN, FENSTER_BRUECKE, FENSTER_KABINE = (-3.05, -5.95, 1.0, KNICK), (-11.5, -14.0, 1.0, KNICK), (-9.0, -9.85, 0.76, 1.2)
# Die Frontscheibe der Brücke, von vorn gesehen im Kreis
SCHEIBE = np.array([(2.1, 0.95), (2.1, 1.85), (1.5, 2.4), (-1.5, 2.4), (-2.1, 1.85), (-2.1, 0.95)])
LUKE = [(0.6, 0), (0.6, 1.8), (0.3, 2.1), (-0.3, 2.1), (-0.6, 1.8), (-0.6, 0)]
WARM = "#fff1d8"

# Die Stromkreise. Dieselbe Reihenfolge steht in spiel/skripte/raumlicht.gd. Die ersten neun sind die Räume.
K_SCHLEUSE, K_LAGER, K_WOHNEN, K_GANG, K_BAD, K_LINKS, K_UMKLEIDE, K_RECHTS, K_BRUECKE = range(9)
K_WERKBANK, K_KISSEN, K_SCHIRME, K_LUKE = 9, 10, 14, 15
KREISZAHL = 16


def raum(orte):
    """In welchem Raum diese Orte liegen."""
    x, z = orte[:, 0], orte[:, 2]
    hinten = z > QUERWAND
    kabine = np.select([np.abs(x) < 1.0, x < 0], [K_GANG, np.where(hinten, K_BAD, K_LINKS)], np.where(hinten, K_UMKLEIDE, K_RECHTS))
    return np.select([z > SCHLEUSE, z > LAGER, z > WOHNEN, z > KABINEN], [K_SCHLEUSE, K_LAGER, K_WOHNEN, kabine], K_BRUECKE)


KREISE = Stromkreise(KREISZAHL, K_SCHIRME, raum)


class Raum(Bau):
    """Ein Bau, der sich auch Lampen und einfache Kästen für die Kollision merkt."""

    def __init__(self):
        super().__init__()
        self.fest, self.lampen = Bau(), []

    def sperre(self, x, y, z):
        self.fest.kasten(x, y, z, PAPIER, 0, fein=None)
        return self

    def licht(self, ort, staerke, gruppe=0, groesse=(0.3, 0, 0.3), nach=(0, -1, 0), rundum=False):
        self.lampen.append(lampe(ort, staerke, gruppe, groesse, nach, rundum, self.kreis))
        return self

    def einfuegen(self, anderer, drehung=0.0, ort=(0, 0, 0), spiegeln=False):
        super().einfuegen(anderer, drehung, ort, spiegeln)
        if isinstance(anderer, Raum):
            self.fest.einfuegen(anderer.fest, drehung, ort, spiegeln)
            m = drehmatrix("y", drehung)
            for l in anderer.lampen:
                gespiegelt = l["ort"] * [-1, 1, 1] if spiegeln else l["ort"]
                nach = l["nach"] * [-1, 1, 1] if spiegeln else l["nach"]
                self.lampen.append({**l, "ort": m @ gespiegelt + ort, "nach": m @ nach, "groesse": np.abs(m @ l["groesse"]),
                                    "kreis": self.kreis if l["kreis"] is None else l["kreis"]})
        return self


def drei(punkte, z):
    """Aus (x, y)-Punkten werden Punkte im Raum bei z."""
    return np.array([(x, y, z) for x, y in punkte], float)


def umriss(halb, d=0.0):
    """Die Innenwand von rechts unten über die Decke nach links unten, um d nach innen gerückt."""
    k = d * 0.41421
    rechts = [(halb - d, 0), (halb - d, KNICK - k), (halb - SCHRAEGE - k, DECKE - d)]
    return rechts + [(-x, y) for x, y in rechts[::-1]]


def aussen(halb):
    """Die Außenhaut, von rechts unten gegen den Uhrzeiger. halb ist die Breite der Innenwand dahinter."""
    a = halb + HAUT
    rechts = [(a - 0.9, -0.62), (a, -0.12), (a, 1.98), (a - 1.1, 3.08)]
    return rechts + [(-x, y) for x, y in rechts[::-1]]


# --- Räume ------------------------------------------------------------------------------------------------------

def raumhaut(r, halb, hinten, vorn, zonenfarbe, kanaele=((-1.45, -1.05), (1.05, 1.45)), rechts=None, links=None, staerke=4.0):
    """Wände, Schrägen und Decke zwischen zwei Spanten. In den Kanälen der Decke sitzen Leuchten.

    rechts und links sind (Spalten, Zeilen, fehlende Felder), wenn eine Wand anders aussehen soll.
    """
    u, lang = umriss(halb), hinten - vorn
    mitte = (0, 1.2, (hinten + vorn) / 2)
    n = max(1, round(lang / 1.05))

    def feld(a, b):
        return [(*a, hinten), (*a, vorn), (*b, vorn), (*b, hinten)]

    for seite, ecken in ((rechts, (u[0], u[1])), (links, (u[5], u[4]))):
        spalten, zeilen, ohne = seite or (np.linspace(0, 1, n + 1), (0, 0.16, 0.92, 1.0, KNICK), ())
        toene = {0: TINTE_HELL, 1: STAHL, 2: zonenfarbe}
        r.tafel(feld(*ecken), lambda i, j: toene.get(j, PAPIER) if len(zeilen) == 5 else TINTE_HELL if j == 0 else PAPIER,
                spalten, np.array(zeilen) / KNICK, ohne=ohne, zu=mitte)
    r.tafel(feld(u[1], u[2]), PAPIER_MATT, n, 1, zu=mitte)
    r.tafel(feld(u[4], u[3]), PAPIER_MATT, n, 1, zu=mitte)
    h = halb - SCHRAEGE
    stellen = [h] + [x for a, b in sorted(kanaele, reverse=True) for x in (b, a)] + [-h]
    reihen = [(h - x) / (2 * h) for x in stellen]
    r.tafel(feld((h, DECKE), (-h, DECKE)), BLECH, n, reihen, ohne=[(i, j) for i in range(n) for j in range(1, len(reihen) - 1, 2)], zu=mitte)
    for a, b in kanaele:
        # Der Kanal ist nach oben offen eingelassen, darin liegt die Leuchte.
        o, drin = DECKE + 0.11, ((a + b) / 2, DECKE, mitte[2])
        r.viereck([(a, o, hinten), (b, o, hinten), (b, o, vorn), (a, o, vorn)], TINTE_RAND, zu=mitte)
        for x in (a, b):
            r.viereck([(x, DECKE, hinten), (x, DECKE, vorn), (x, o, vorn), (x, o, hinten)], TINTE_RAND, zu=drin)
        for z in (hinten, vorn):
            r.viereck([(a, DECKE, z), (b, DECKE, z), (b, o, z), (a, o, z)], TINTE_RAND, zu=drin)
        stueck = max(1, round((lang - 0.5) / 1.6))
        weite = (lang - 0.5) / stueck
        for k in range(stueck):
            z = hinten - 0.25 - (k + 0.5) * weite
            r.kasten((a + 0.1, b - 0.1), (DECKE + 0.03, o), (z - weite / 2 + 0.07, z + weite / 2 - 0.07), WARM, 0.012, "y+", leuchten=(2.6, 0))
            r.licht(((a + b) / 2, DECKE + 0.02, z), staerke * weite / 1.6, 0, (b - a - 0.2, 0, weite - 0.14))


def ring(r, innen, mitte, wand, z, breite, farbe, fase=0.02):
    """Ein Rahmen aus Balken entlang einer Linie. innen, mitte und wand sind dieselbe Linie, verschieden weit außen."""
    a, b = breite / 2 - fase, breite / 2
    hell = abgewetzt(farbe)
    for i in range(len(innen) - 1):
        p, q, w = (np.array([l[i], l[i + 1]]) for l in (innen, mitte, wand))
        zu = np.array([0, 1.1])
        # In der Mitte geteilt, denn dort beginnt der nächste Raum mit seinem eigenen Licht (nach_bereichen).
        for u, o in ((z - a, z), (z, z + a)):
            r.viereck([(*p[0], u), (*p[1], u), (*p[1], o), (*p[0], o)], farbe, zu=(*zu, (u + o) / 2))
        for s in (-1, 1):
            r.viereck([(*p[0], z + s * a), (*p[1], z + s * a), (*q[1], z + s * b), (*q[0], z + s * b)], hell, zu=(*zu, z + s))
            r.viereck([(*q[0], z + s * b), (*q[1], z + s * b), (*w[1], z + s * b), (*w[0], z + s * b)], farbe, zu=(*q.mean(0), z + s * 9))


def spant(r, halb, z, breite=0.2, tiefe=0.12, farbe=TINTE_RAND):
    """Eine Rippe des Rumpfes, die innen aus der Wand schaut."""
    ring(r, umriss(halb, tiefe), umriss(halb, tiefe - 0.02), umriss(halb), z, breite, farbe)


def warnstreifen(r):
    """An beiden Türen der Schleuse, damit man sieht, wo man steht."""
    for z, s in ((SCHLEUSE + 0.07, 1), (HECK - 0.02, -1)):
        for i in range(8):
            for seite in (-1, 1):
                y = 0.12 + i * 0.2
                r.kasten(sorted((seite * 0.76, seite * 0.86)), (y, y + 0.1), (z - 0.004, z + 0.036) if s > 0 else (z - 0.036, z + 0.004), SIGNAL if i % 2 else TINTE, 0, "z-" if s > 0 else "z+")


def schott(r, z, hinten, vorn, loch, farbe=STAHL, dicke=0.24, rahmen=SIGNAL):
    """Eine Wand quer durchs Schiff mit einem Durchgang. hinten und vorn sind die halben Breiten der Räume davor und dahinter."""
    for seite, halb in ((1, hinten), (-1, vorn)):
        if halb:
            zz, wand = z + seite * dicke / 2, umriss(halb)
            for i in range(5):
                q = [(*loch[i], zz), (*wand[i], zz), (*wand[i + 1], zz), (*loch[i + 1], zz)]
                teilung = ((0, 0.52, 1), (0, 0.5, 1)) if i in (0, 4) else ((0, 1), (0, 0.5, 1))
                r.tafel(q, lambda i_, j, ton=farbe: ton, *teilung, zu=(q[0][0], q[0][1], zz + seite * 9))
    aussen_, innen_ = [(x * 1.0, y) for x, y in loch], [(x - np.sign(x) * 0.05, y - (0.05 if y > 1 else 0)) for x, y in loch]
    mitte = [(x - np.sign(x) * 0.03, y - (0.03 if y > 1 else 0)) for x, y in loch]
    ring(r, innen_, mitte, [(x + np.sign(x) * 0.07, y + (0.07 if y > 1 else 0)) for x, y in aussen_], z, dicke + 0.07, rahmen)
    breite, hoch = loch[0][0], loch[2][1]
    weit = max(hinten or 0, vorn or 0)
    for s in (-1, 1):
        r.sperre((s * breite, s * weit), (0, DECKE), (z - dicke / 2, z + dicke / 2))
    r.sperre((-breite, breite), (hoch, DECKE), (z - dicke / 2, z + dicke / 2))


def bodenplatten(r, halb, hinten, vorn, seite=BLECH, gang=STAHL):
    """Platten mit Fugen. Zwei orange Linien zeigen den Weg durchs Schiff."""
    aussen_ = [halb, 2.1] if halb > 2.6 else [halb]
    x = [-v for v in aussen_] + [-1.0, -0.93, 0, 0.93, 1.0] + aussen_[::-1]
    toene = {len(aussen_) + 0: SIGNAL, len(aussen_) + 1: gang, len(aussen_) + 2: gang, len(aussen_) + 3: SIGNAL}
    n = max(1, round((hinten - vorn) / 1.05))
    r.tafel([(-halb, -0.02, hinten), (halb, -0.02, hinten), (halb, -0.02, vorn), (-halb, -0.02, vorn)],
            lambda i, j: toene.get(i, seite), [(v + halb) / (2 * halb) for v in x], n, dicke=0.02, fase=0.008, rand=0.006, zu=(0, 9, (hinten + vorn) / 2))
    # Die Fugen liegen tiefer als der Fuß der Wände. Ein schmaler Streifen ringsum schließt den Spalt.
    ecken = [(-halb, hinten), (halb, hinten), (halb, vorn), (-halb, vorn)]
    for (a, b), (c, d) in zip(ecken, ecken[1:] + ecken[:1]):
        r.viereck([(a, -0.02, b), (c, -0.02, d), (c, 0, d), (a, 0, b)], TINTE, fein=None, zu=(0, 0, (hinten + vorn) / 2))


def fensterrahmen(r, seite, halb, hinten, vorn, unten, oben, freistehend=True):
    """Die Laibung zwischen Innenwand und Außenhaut und ein Rahmen, der innen um das Fenster läuft.

    Sitzt das Fenster zwischen zwei Spanten, sind sie links und rechts schon der Rahmen.
    """
    a, b = seite * halb, seite * (halb + HAUT)
    mitte = ((a + b) / 2, (unten + oben) / 2, (hinten + vorn) / 2)
    for y in (unten, oben):
        r.viereck([(a, y, hinten), (b, y, hinten), (b, y, vorn), (a, y, vorn)], TINTE_RAND, zu=mitte)
    for z in (hinten, vorn):
        r.viereck([(a, unten, z), (b, unten, z), (b, oben, z), (a, oben, z)], TINTE_RAND, zu=mitte)
    innen = sorted((a, a - seite * 0.05))
    hinten_weg = "x+" if seite > 0 else "x-"
    for y, z in (((unten - 0.07, unten), (vorn - 0.07, hinten + 0.07) if freistehend else (vorn, hinten)), ((oben - 0.07, oben), (vorn, hinten))):
        r.kasten(innen, y, z, TINTE_RAND, 0.015, hinten_weg)
    for z in (hinten, vorn - 0.07) if freistehend else ():
        r.kasten(innen, (unten, oben), (z, z + 0.07), TINTE_RAND, 0.015, hinten_weg)
    r.sperre((halb * seite, (halb + 0.1) * seite), (unten - 0.1, oben + 0.1), (vorn, hinten))


def trennwand(r, achse, stelle, von, bis, loecher=(), farbe=PAPIER, dicke=0.1, hoch=DECKE, zone=LUFT, stoss=None):
    """Eine gerade Wand im Schiff, von beiden Seiten vertäfelt. loecher sind Durchgänge als (von, bis, Höhe).

    stoss ist (Seite, von, bis): Dort stößt eine andere Wand an. Die Tafeln hören davor auf, damit keine in zwei Räumen liegt."""
    lang = bis - von
    zeilen = (0, 0.16, 0.92, 1.0, 2.05, hoch)

    def ort(entlang, y, quer):
        return (quer, y, entlang) if achse == "x" else (entlang, y, quer)

    toene = {0: TINTE_HELL, 1: STAHL, 2: zone}
    for s in (-1, 1):
        q = stelle + s * dicke / 2
        leer = [(a, b, 4) for a, b, _ in loecher] + ([(*stoss[1:], 5)] if stoss and stoss[0] == s else [])
        stellen = sorted({von, bis, *[x for l in leer for x in l[:2]]})
        ohne = [(i, j) for i, x in enumerate(stellen[:-1]) for a, b, reihen in leer if a - 0.01 < x < b - 0.01 for j in range(reihen)]
        r.tafel([ort(von, 0, q), ort(bis, 0, q), ort(bis, hoch, q), ort(von, hoch, q)], lambda i, j: toene.get(j, farbe),
                [(x - von) / lang for x in stellen], np.array(zeilen) / hoch, ohne=ohne, zu=ort((von + bis) / 2, 1, stelle + s * 9))
    for a, b, oben in loecher:
        # Der Türrahmen. Er ist in der Mitte der Wand geteilt, denn dort beginnt der nächste Raum mit seinem eigenen Licht.
        for s in (-1, 1):
            hier = achse + ("+" if s < 0 else "-")
            for x in (a, b):
                innen = x + (0.04 if x == a else -0.04)
                k = (sorted((x - (0.05 if x == a else -0.05), innen)), (0, oben + 0.04), sorted((stelle, stelle + s * (dicke / 2 + 0.035))))
                r.kasten(*(k if achse == "z" else (k[2], k[1], k[0])), TINTE_RAND, 0.012, "y- " + hier)
            k = ((a - 0.06, b + 0.06), (oben, oben + 0.07), sorted((stelle, stelle + s * (dicke / 2 + 0.045))))
            r.kasten(*(k if achse == "z" else (k[2], k[1], k[0])), TINTE_RAND, 0.012, hier)
        k = ((a, b), (oben, hoch), (stelle - dicke / 2, stelle + dicke / 2))
        r.sperre(*(k if achse == "z" else (k[2], k[1], k[0])))
    jetzt = von
    for a, b, _ in sorted(loecher) + [(bis, bis, 0)]:
        if a - jetzt > 0.01:
            k = ((jetzt, a), (0, hoch), (stelle - dicke / 2, stelle + dicke / 2))
            r.sperre(*(k if achse == "z" else (k[2], k[1], k[0])))
        jetzt = b


def querwand(r, z, seite, innen, dicke=0.1):
    """Trennt zwei Kammern neben dem Gang. Außen folgt sie der schrägen Wand."""
    for s in (-1, 1):
        zz = z + s * dicke / 2
        toene = {0: TINTE_HELL, 1: STAHL, 2: LUFT}
        unten = [(seite * innen, 0, zz), (seite * BREIT, 0, zz), (seite * BREIT, KNICK, zz), (seite * innen, KNICK, zz)]
        oben = [(seite * innen, KNICK, zz), (seite * BREIT, KNICK, zz), (seite * (BREIT - SCHRAEGE), DECKE, zz), (seite * innen, DECKE, zz)]
        r.tafel(unten, lambda i, j: toene.get(j, PAPIER), 2, (0, 0.16 / KNICK, 0.92 / KNICK, 1 / KNICK, 1), zu=(seite * 2, 1, zz + s * 9))
        r.tafel(oben, PAPIER_MATT, 1, 1, zu=(seite * 2, 1, zz + s * 9))
    r.sperre((seite * innen, seite * BREIT), (0, DECKE), (z - dicke / 2, z + dicke / 2))


# --- Möbel und Geräte -------------------------------------------------------------------------------------------
# Alle stehen mit dem Rücken bei z = 0 und schauen nach vorn (-z). Die Mitte liegt bei x = 0.

def kiste(b, h, t, farbe, band=TINTE_RAND):
    k = Raum()
    k.kasten((-b / 2, b / 2), (0, h * 0.72), (-t, 0), farbe, 0.02, "y-")
    k.kasten((-b / 2 - 0.012, b / 2 + 0.012), (h * 0.72, h), (-t - 0.012, 0.012), abgewetzt(farbe, 0.25), 0.02)
    for s in (-1, 1):
        k.kasten((s * b * 0.32 - 0.03, s * b * 0.32 + 0.03), (0, h + 0.01), (-t - 0.024, 0.02), band, 0.008, "y-")
    k.kasten((-0.05, 0.05), (h * 0.6, h * 0.8), (-t - 0.035, -t - 0.005), PAPIER_MATT, 0.008)
    return k


def fass(farbe, hoehe=0.8, radius=0.25):
    k, r, h = Raum(), radius, hoehe
    profil = [(0, 0), (r - 0.02, 0), (r, 0.02), (r, h * 0.3), (r + 0.015, h * 0.32), (r + 0.015, h * 0.36), (r, h * 0.38),
              (r, h * 0.64), (r + 0.015, h * 0.66), (r + 0.015, h * 0.7), (r, h * 0.72), (r, h - 0.02), (r - 0.02, h), (r - 0.04, h - 0.025), (0, h - 0.025)]
    hell = abgewetzt(farbe)
    k.drehkoerper(profil, (0, 0, -r - 0.02), [farbe, hell, farbe, hell, hell, hell, farbe, hell, hell, hell, farbe, hell, hell, STAHL], 14)
    return k


def regal(laenge, hoehe=1.85, tiefe=0.6):
    """Ein Lagerregal mit Kisten, Fässern und Kanistern, jede Ladung mit einem Gurt gesichert."""
    r = Raum()
    felder = round(laenge / 1.3)
    x = np.linspace(-laenge / 2, laenge / 2, felder + 1)
    for s in x:
        for z in (-tiefe, -0.05):
            r.kasten((s - 0.03, s + 0.03), (0, hoehe), (z, z + 0.05), TINTE_RAND, 0.01, "y-")
        r.kasten((s - 0.02, s + 0.02), (hoehe - 0.07, hoehe - 0.02), (-tiefe + 0.05, -0.05), TINTE_RAND, 0.008, "z- z+")
    boeden = (0.1, 0.78, 1.34)
    for h in boeden:
        r.kasten((-laenge / 2 + 0.03, laenge / 2 - 0.03), (h - 0.05, h), (-tiefe + 0.01, -0.01), BLECH, 0.012)
        r.kasten((-laenge / 2 + 0.03, laenge / 2 - 0.03), (h - 0.03, h + 0.05), (-tiefe - 0.015, -tiefe - 0.003), SIGNAL if h > 0.5 else TINTE_RAND, 0.008)
    ladung = {
        (0, 0): lambda a: [(kiste(0.54, 0.44, 0.46, MOOS_TIEF), a + 0.36), (kiste(0.42, 0.34, 0.44, STAHL), a + 0.92)],
        (0, 1): lambda a: [(kiste(0.5, 0.4, 0.44, LUFT_TIEF), a + 0.34), (kiste(0.5, 0.36, 0.42, PAPIER_MATT, SIGNAL), a + 0.9)],
        (0, 2): lambda a: [(kiste(0.8, 0.34, 0.44, SIGNAL_DUNKEL), a + 0.62)],
        (1, 0): lambda a: [(fass(LUFT_TIEF, 0.56, 0.2), a + 0.28), (fass(SIGNAL_DUNKEL, 0.56, 0.2), a + 0.73), (kiste(0.2, 0.3, 0.36, STAHL), a + 1.07)],
        (1, 1): lambda a: [(kiste(0.84, 0.38, 0.46, BLECH, SIGNAL), a + 0.62)],
        (1, 2): lambda a: [(kiste(0.42, 0.3, 0.4, MOOS_TIEF), a + 0.3), (kiste(0.5, 0.36, 0.44, PAPIER_MATT), a + 0.88)],
    }
    for i in range(felder):
        for j, h in enumerate(boeden):
            for stueck, ort in ladung[(i % 2, j)](x[i]):
                # Fast gerade und dicht an der Rückseite. Stehen die Kisten schräger, stecken ihre Ecken in Gurt und Pfosten.
                r.einfuegen(stueck, wuerfel.uniform(-1.2, 1.2), (ort, h, -0.052))
            if j < 2:
                y = h + 0.24
                r.kasten((x[i] + 0.03, x[i + 1] - 0.03), (y, y + 0.035), (-tiefe + 0.004, -tiefe + 0.014), PAPIER_MATT, 0.003)
    r.sperre((-laenge / 2, laenge / 2), (0, hoehe), (-tiefe, 0))
    return r


def bildschirm(r, x, y, z, breite, hoehe, neigung=0.0, hell=1.6, drehung=0.0, bild=True):
    """Ein Bildschirm mit Rahmen und ein paar Zeilen darauf. Er schaut nach -z und kippt um neigung Grad nach oben.

    Ohne bild bleibt er dunkel, dann zeichnet das Spiel etwas darauf."""
    lage = (drehmatrix("y", drehung) @ drehmatrix("x", neigung), (x, y, z))
    r.kasten((-breite / 2, breite / 2), (-hoehe / 2, hoehe / 2), (0, 0.045), TINTE, 0.012, lage=lage)
    innen = (breite - 0.05, hoehe - 0.05)
    if bild:
        r.kasten((-innen[0] / 2, innen[0] / 2), (-innen[1] / 2, innen[1] / 2), (-0.006, 0), LUFT_TIEF, 0, "z+", lage, (0, hell * 0.55), 0.5)
    for k in range(4 if bild else 0):
        lang = innen[0] * wuerfel.uniform(0.25, 0.8)
        oben = innen[1] * (0.32 - k * 0.2)
        r.kasten((-innen[0] * 0.43, -innen[0] * 0.43 + lang), (oben - 0.012, oben + 0.012), (-0.012, -0.006), LUFT, 0, "z+", lage, (0, hell * 1.6), 0.5)
    ort = versetzen(np.array([0, 0, -0.03]), lage)
    r.licht(ort, breite * hoehe * hell * 1.6, 1, (breite * 0.6, hoehe * 0.6, 0), lage[0] @ np.array([0, 0, -1.0]))


def werkbank():
    """1,3 m breit, mit Schubladen, Schraubstock und Werkzeugwand."""
    r = Raum()
    r.kasten((-0.65, 0.65), (0.86, 0.93), (-0.62, 0), HOLZ_HELL, 0.015)
    r.kasten((-0.62, -0.1), (0.06, 0.86), (-0.56, -0.02), BLECH, 0.012, "y- y+")
    r.kasten((-0.6, -0.12), (0, 0.06), (-0.5, -0.04), TINTE, 0, "y- y+")
    for i, (a, b) in enumerate(((0.09, 0.36), (0.38, 0.6), (0.62, 0.84))):
        r.kasten((-0.6, -0.12), (a, b), (-0.585, -0.55), SIGNAL if i == 2 else STAHL, 0.012, "z+")
        r.kasten((-0.46, -0.26), ((a + b) / 2 - 0.012, (a + b) / 2 + 0.012), (-0.61, -0.58), TINTE_RAND, 0.006, "z+")
    for x in (0.56, 0.62):
        r.kasten((x - 0.03, x), (0, 0.86), (-0.58 if x > 0.6 else -0.1, -0.52 if x > 0.6 else -0.04), TINTE_RAND, 0.008, "y- y+")
    r.kasten((-0.1, 0.6), (0.2, 0.24), (-0.56, -0.04), BLECH, 0.01)
    r.einfuegen(kiste(0.42, 0.3, 0.4, SIGNAL_DUNKEL), 3, (0.24, 0.24, -0.08))
    # Rückwand mit Lochblech, Werkzeug und Lampe
    r.kasten((-0.65, 0.65), (0.93, 1.74), (-0.05, 0), TINTE_HELL, 0.01, "y-")
    r.tafel([(0.6, 0.98, -0.05), (-0.6, 0.98, -0.05), (-0.6, 1.68, -0.05), (0.6, 1.68, -0.05)], BLECH, 2, 1, dicke=0.012, fuge=None, zu=(0, 1.3, -5))
    # Schraubstock
    r.kasten((-0.52, -0.3), (0.93, 0.97), (-0.5, -0.3), TINTE_RAND, 0.01, "y-")
    r.kasten((-0.48, -0.34), (0.97, 1.08), (-0.39, -0.31), LUFT_TIEF, 0.015, "y-")
    r.kasten((-0.48, -0.34), (0.99, 1.08), (-0.53, -0.46), LUFT_TIEF, 0.015)
    r.zylinder((-0.41, 1.02, -0.66), 0.012, 0.3, STAHL, 8, 0.002, achse="z")
    r.zylinder((-0.47, 1.02, -0.64), 0.008, 0.12, STAHL, 6, 0.002, achse="x")
    # Das Gerät, an dem man gerade bastelt, dazu Dosen
    r.kasten((0.12, 0.42), (0.935, 1.0), (-0.42, -0.18), TINTE_RAND, 0.012)
    r.kasten((0.16, 0.38), (1.0, 1.05), (-0.38, -0.22), SIGNAL, 0.012, "y-")
    r.zylinder((0.24, 1.05, -0.3), 0.04, 0.05, LUFT, 10, 0.008, leuchten=(0, 1.4))
    r.zylinder((0.55, 0.93, -0.14), 0.05, 0.12, PAPIER, 10)
    r.zylinder((0.53, 0.93, -0.28), 0.035, 0.08, SIGNAL, 10)
    r.kasten((-0.5, 0.5), (1.72, 1.78), (-0.3, -0.02), TINTE_RAND, 0.012)
    r.kreis = K_WERKBANK
    r.kasten((-0.46, 0.46), (1.705, 1.72), (-0.27, -0.2), WARM, 0, "y+", leuchten=(2.6, 0))
    r.licht((0, 1.69, -0.24), 0.9, 0, (0.9, 0, 0.05))
    r.kreis = None
    return r


def werkzeugwand():
    """Das Werkzeug an der Lochwand. Es hängt an Haken einen Zentimeter vor dem Blech.

    Es bekommt sein Licht für sich (alles_bauen). Sonst rechnet es weiche dunkle Flecken auf das Blech dahinter.
    """
    r = Raum()
    # Hammer, Schraubenschlüssel, Säge, Zange
    r.kasten((-0.5, -0.465), (1.12, 1.5), (-0.1, -0.07), HOLZ, 0.008)
    r.kasten((-0.56, -0.4), (1.46, 1.54), (-0.115, -0.06), STAHL, 0.012)
    for x, h, ton in ((-0.31, 0.34, STAHL), (-0.23, 0.28, STAHL), (-0.15, 0.22, STAHL)):
        r.kasten((x - 0.012, x + 0.012), (1.52 - h, 1.52), (-0.085, -0.065), ton, 0.004)
        r.drehkoerper([(0.016, 0), (0.035, 0), (0.035, 0.018), (0.016, 0.018), (0.016, 0)], (x, 1.54, -0.066), ton, 8, (drehmatrix("x", -90), (0, 0, 0)))
    r.kasten((0.06, 0.4), (1.42, 1.5), (-0.08, -0.068), PAPIER_MATT, 0.004)
    r.kasten((0.38, 0.5), (1.38, 1.54), (-0.095, -0.06), SIGNAL, 0.012)
    r.kasten((0.06, 0.09), (1.08, 1.32), (-0.09, -0.065), SIGNAL, 0.006)
    r.kasten((0.13, 0.16), (1.08, 1.32), (-0.09, -0.065), SIGNAL, 0.006)
    r.kasten((0.08, 0.14), (1.28, 1.38), (-0.095, -0.06), STAHL, 0.01)
    r.ecken = [e - [0, 0, 0.014] for e in r.ecken]
    for x, y in ((-0.48, 1.43), (-0.31, 1.545), (-0.23, 1.545), (-0.15, 1.545), (0.2, 1.47), (0.44, 1.45), (0.11, 1.33)):
        r.zylinder((x, y, -0.085), 0.008, 0.027, TINTE_RAND, 6, 0.001, achse="z")
    return r


def kleiderschrank():
    """Links hängt der Raumanzug (schrankanzug), der Helm liegt im Spiel oben auf dem Brett (szenen/innenraum.tscn).
    Die Türen sind eigene Modelle, damit sie aufgehen."""
    r = Raum()
    r.kasten((-0.6, 0.6), (0, 0.1), (-0.52, 0), TINTE_HELL, 0.01, "y-")
    r.kasten((-0.62, 0.62), (2.04, 2.14), (-0.56, 0), TINTE_RAND, 0.015)
    for s in (-1, 1):
        r.kasten((s * 0.6, s * 0.55), (0.1, 2.04), (-0.52, 0), PAPIER_MATT, 0.01, "y- y+")
    r.kasten((-0.55, 0.55), (0.1, 2.04), (-0.05, 0), BLECH, 0, "y- y+ x- x+")
    # Oben ist die Rückwand dicker, dahinter beginnt die Schräge der Schiffswand.
    r.kasten((-0.55, 0.55), (1.6, 2.04), (-0.15, -0.05), BLECH, 0, "y- y+ x- x+ z+")
    r.kasten((-0.55, 0.55), (1.56, 1.6), (-0.5, -0.05), STAHL, 0.01, "x- x+ z+")
    r.zylinder((-0.55, 1.5, -0.27), 0.014, 0.77, STAHL, 8, 0.002, achse="x")
    r.kasten((-0.5, 0.5), (2.015, 2.04), (-0.46, -0.38), WARM, 0, "y+", leuchten=(2.2, 0))
    r.licht((0, 2.0, -0.42), 0.22, 0, (0.9, 0, 0.06))
    # Eine schmale Leuchte unter dem Brett, damit auch der Anzug Licht bekommt
    r.kasten((-0.5, 0.18), (1.54, 1.56), (-0.47, -0.43), WARM, 0, "y+", leuchten=(2.2, 0))
    r.licht((-0.16, 1.52, -0.47), 0.12, 0, (0.6, 0, 0.03))
    # Rechts Fächer mit Wäsche
    r.kasten((0.22, 0.25), (0.1, 1.56), (-0.5, -0.05), STAHL, 0.008, "y- y+ z+")
    for h in (0.55, 1.03):
        r.kasten((0.25, 0.55), (h, h + 0.03), (-0.49, -0.05), STAHL, 0.008, "x- x+ z+")
    for h, ton in ((0.1, TINTE_RAND), (0.175, STOFF), (0.25, TINTE_RAND), (0.58, PAPIER), (0.655, STOFF), (0.73, PAPIER_MATT), (1.06, LUFT_TIEF), (1.135, SIGNAL_DUNKEL)):
        r.kasten((0.275, 0.525), (h, h + 0.075), (-0.42, -0.12), ton, 0.02, "y-")
    r.kasten((0.15, 0.47), (1.6, 1.82), (-0.42, -0.14), MOOS_TIEF, 0.04, "y-")
    return r


def schrankanzug():
    """Der leere Raumanzug auf dem Bügel. Seine Farben kann man im Spiel ändern."""
    from geraete import astronaut

    r = astronaut(haengt=True)
    r.ecken = [e * 0.9 + [-0.165, 0.103, -0.27] for e in r.ecken]
    return r


def schranktuer(s=1):
    """Die linke Tür, mit s=-1 die rechte. Ihr Scharnier ist der Nullpunkt, die linke reicht von dort nach rechts (+x)."""
    r = Raum()
    r.kasten((0, 0.592), (0.1, 2.03), (-0.03, 0), PAPIER_MATT, 0.01)
    r.tafel([(0.55, 0.16, -0.03), (0.04, 0.16, -0.03), (0.04, 1.97, -0.03), (0.55, 1.97, -0.03)], lambda i, j: LUFT_TIEF if j == 1 else PAPIER,
            1, (0, 0.42, 0.5, 1), dicke=0.012, fuge=None, zu=(0.3, 1, -9))
    r.kasten((0.5, 0.54), (0.95, 1.2), (-0.09, -0.04), SIGNAL, 0.01)
    if s > 0:
        # Die Schlagleiste deckt den Spalt zwischen den beiden Türen ab.
        r.kasten((0.576, 0.624), (0.1, 2.03), (-0.045, -0.0305), PAPIER_MATT, 0.005)
    return Raum().einfuegen(r, spiegeln=s < 0)


def generator():
    """Das Kraftwerk des Schiffs: ein leuchtender Kern hinter Stäben, darum Spulen und Rohre."""
    r = Raum()
    m = (0, 0, -0.75)
    acht = [(0.0, 0), (0.7, 0), (0.7, 0.12), (0.66, 0.16), (0.46, 0.16), (0.42, 0.22), (0.42, 0.5), (0.36, 0.58), (0.0, 0.58)]
    r.drehkoerper(acht, m, [TINTE, TINTE_HELL, abgewetzt(TINTE_HELL), TINTE_HELL, BLECH, BLECH, abgewetzt(BLECH), BLECH], 8)
    r.drehkoerper([(0.2, 0.58), (0.23, 0.75), (0.17, 1.02), (0.23, 1.3), (0.2, 1.46)], m, LUFT, 10, leuchten=(0, 2.4))
    r.drehkoerper([(0.0, 1.46), (0.36, 1.46), (0.42, 1.54), (0.42, 1.78), (0.34, 1.9), (0.2, 1.98), (0.2, DECKE + 0.02)], m,
                  [TINTE_HELL, abgewetzt(BLECH), BLECH, abgewetzt(BLECH), BLECH, STAHL], 8)
    for h in (0.86, 1.18):
        r.drehkoerper([(0.33, h), (0.38, h), (0.38, h + 0.05), (0.33, h + 0.05), (0.33, h)], m, SIGNAL, 8)
    for k in range(8):
        w = np.pi / 8 + k * np.pi / 4
        r.zylinder((np.cos(w) * 0.355, 0.56, m[2] - np.sin(w) * 0.355), 0.022, 0.92, TINTE_RAND, 6, 0.002)
    r.licht((0, 1.02, m[2]), 1.5, 1, (0.1, 0.8, 0.1), rundum=True)
    # Schaltkasten mit Bildschirm, davon ein Kabel zum Kern
    r.kasten((0.82, 1.27), (0, 1.2), (-0.32, 0), BLECH, 0.02, "y-")
    r.kasten((0.86, 1.23), (0.12, 0.62), (-0.345, -0.32), STAHL, 0.012, "z+")
    bildschirm(r, 1.045, 0.92, -0.37, 0.38, 0.3, 0)
    r.kasten((0.95, 1.17), (1.2, 1.24), (-0.25, -0.05), SIGNAL, 0.012, "y-")
    r.rohr([(1.06, 1.24, -0.12), (1.06, 1.45, -0.12), (0.62, 1.45, -0.12), (0.62, 1.68, -0.12), (0.3, 1.68, -0.5)], 0.03, TINTE)
    for s, ton in ((-1, SIGNAL_DUNKEL), (1, STAHL)):
        r.rohr([(s * 0.36, 0.36, -0.6), (s * 0.55, 0.36, -0.42), (s * 0.55, 0.36, -0.1), (s * 0.55, 1.75, -0.1)], 0.055, ton)
        r.drehkoerper([(0.056, 0), (0.09, 0), (0.09, 0.05), (0.056, 0.05)], (s * 0.55, 0.95, -0.1), TINTE_RAND, 8)
    r.sperre((-0.62, 0.62), (0, 2.0), (-1.4, 0))
    r.sperre((0.82, 1.27), (0, 1.24), (-0.34, 0))
    return r


def becken(r, x, z, oben, tiefe, farbe, rand):
    """Ein eingelassenes Becken: vier Wände und ein Boden, von oben gesehen, dazu ein flacher Rand."""
    mitte = (sum(x) / 2, oben, sum(z) / 2)
    u = oben - tiefe
    r.viereck([(x[0], u, z[0]), (x[1], u, z[0]), (x[1], u, z[1]), (x[0], u, z[1])], farbe, zu=mitte)
    # Oben schließt der Rand an, deshalb hören die Wände etwas früher auf.
    w = oben - 0.02
    for a in x:
        r.viereck([(a, u, z[0]), (a, u, z[1]), (a, w, z[1]), (a, w, z[0])], farbe, zu=mitte)
    for b in z:
        r.viereck([(x[0], u, b), (x[1], u, b), (x[1], w, b), (x[0], w, b)], farbe, zu=mitte)
    for a, b, c, d in ((x[0] - 0.03, x[0], z[0] - 0.03, z[1] + 0.03), (x[1], x[1] + 0.03, z[0] - 0.03, z[1] + 0.03), (x[0], x[1], z[0] - 0.03, z[0]), (x[0], x[1], z[1], z[1] + 0.03)):
        r.kasten((a, b), (oben - 0.02, oben + 0.012), (c, d), rand, 0.005, "y-")


def tasse(r, x, y, z, farbe):
    r.drehkoerper([(0, 0), (0.032, 0), (0.038, 0.01), (0.038, 0.085), (0.032, 0.085), (0.03, 0.02), (0, 0.02)], (x, y, z), farbe, 10)
    r.kasten((x + 0.036, x + 0.062), (y + 0.025, y + 0.065), (z - 0.006, z + 0.006), farbe, 0.004)


def kueche():
    """Eine Zeile von 2,68 m, genau zwischen zwei Spanten: Kühlschrank, Arbeitsfläche mit Spüle und Herd, darüber Schränke mit Licht."""
    r = Raum()
    a, b, t = -1.34, 0.74, -0.6
    r.kasten((a, b), (0, 0.1), (t + 0.05, -0.01), TINTE, 0, "y- y+")
    r.kasten((a, b), (0.1, 0.86), (t, -0.01), PAPIER_MATT, 0.01, "y- y+")
    x = np.linspace(a, b, 5)
    for i in range(4):
        zwei = i == 1
        for u, o in (((0.12, 0.46), (0.48, 0.84)) if zwei else ((0.12, 0.84),)):
            r.kasten((x[i] + 0.012, x[i + 1] - 0.012), (u, o), (t - 0.025, t + 0.01), MOOS_TIEF if i != 2 else TINTE_HELL, 0.012, "z+")
            r.kasten((x[i] + 0.16, x[i + 1] - 0.16), (o - 0.09, o - 0.07), (t - 0.05, t - 0.02), PAPIER_MATT, 0.006, "z+")
    # Arbeitsplatte mit Aussparung für das Becken
    s, f = (-1.24, -0.8, -0.5, -0.16), 0.01
    for k in (((a, s[0] - f), (t - 0.04, 0)), ((s[1] + f, b), (t - 0.04, 0)), ((s[0] - f, s[1] + f), (t - 0.04, s[2] - f)), ((s[0] - f, s[1] + f), (s[3] + f, 0))):
        r.kasten(k[0], (0.86, 0.915), k[1], HOLZ_HELL, 0.006)
    becken(r, s[:2], s[2:], 0.915, 0.17, BLECH, STAHL)
    r.rohr([(-1.02, 0.915, -0.09), (-1.02, 1.18, -0.09), (-1.02, 1.24, -0.13), (-1.02, 1.24, -0.27), (-1.02, 1.19, -0.3)], 0.016, STAHL)
    # Herd
    r.kasten((-0.28, 0.32), (0.915, 0.93), (-0.53, -0.08), TINTE, 0.006, "y-")
    for i, (px, pz, w) in enumerate(((-0.14, -0.4, 0.08), (0.16, -0.4, 0.065), (-0.14, -0.2, 0.065), (0.16, -0.2, 0.08))):
        r.drehkoerper([(w * 0.6, 0), (w, 0), (w, 0.007), (w * 0.6, 0.007)], (px, 0.93, pz), SIGNAL if i == 0 else TINTE_RAND, 12, leuchten=(0.8, 0) if i == 0 else (0, 0))
    r.drehkoerper([(0, 0), (0.09, 0), (0.105, 0.02), (0.1, 0.13), (0.06, 0.17), (0.02, 0.175), (0.02, 0.2), (0, 0.2)], (-0.14, 0.94, -0.4), [STAHL, STAHL, STAHL, STAHL, STAHL, SIGNAL, SIGNAL], 12)
    r.rohr([(-0.14, 1.09, -0.32), (-0.14, 1.2, -0.34), (-0.14, 1.2, -0.46), (-0.14, 1.09, -0.48)], 0.01, TINTE)
    # Fliesen, Bord und Oberschränke
    r.tafel([(b, 0.92, -0.004), (a, 0.92, -0.004), (a, 1.5, -0.004), (b, 1.5, -0.004)], lambda i, j: MOOS if (i * 7 + j * 3) % 5 else PAPIER_MATT, 12, 3,
            dicke=0.008, fase=0.004, rand=0.004, fuge=TINTE_RAND, zu=(0, 1.2, -9), streuung=0.12)
    r.kasten((a, b), (1.5, KNICK - 0.01), (-0.34, 0), PAPIER_MATT, 0.01, "z+")
    for i in range(4):
        r.kasten((x[i] + 0.012, x[i + 1] - 0.012), (1.515, KNICK - 0.025), (-0.365, -0.33), PAPIER if i % 2 else STAHL, 0.012, "z+")
        r.kasten((x[i] + 0.2, x[i + 1] - 0.2), (1.54, 1.555), (-0.385, -0.36), TINTE_RAND, 0.005, "z+")
    r.kasten((a + 0.1, b - 0.1), (1.485, 1.5), (-0.3, -0.24), WARM, 0, "y+", leuchten=(2.6, 0))
    r.licht((-0.3, 1.47, -0.27), 1.5, 0, (1.9, 0, 0.05))
    # Kleinkram: Brett, Dosen, Tassen
    r.kasten((0.4, 0.68), (0.915, 0.935), (-0.45, -0.22), HOLZ, 0.008, "y-")
    for k, ton in enumerate((SIGNAL, PAPIER, LUFT_TIEF)):
        r.zylinder((0.42 + k * 0.12, 0.915, -0.09), 0.045, 0.13 - k * 0.02, ton, 10, 0.008)
    tasse(r, -0.5, 0.915, -0.2, PAPIER)
    tasse(r, -0.42, 0.915, -0.28, SIGNAL)
    # Kühlschrank
    r.kasten((b + 0.02, 1.34), (0.04, KNICK - 0.01), (-0.64, 0), STAHL, 0.02, "z+")
    r.kasten((b + 0.05, 1.31), (0, 0.04), (-0.58, -0.02), TINTE, 0, "y- y+")
    r.kasten((b + 0.035, 1.325), (0.08, 0.66), (-0.67, -0.63), PAPIER, 0.018, "z+")
    r.kasten((b + 0.035, 1.325), (0.68, KNICK - 0.03), (-0.67, -0.63), PAPIER, 0.018, "z+")
    for u, o in ((0.45, 0.62), (0.74, 1.1)):
        r.kasten((b + 0.07, b + 0.1), (u, o), (-0.71, -0.665), TINTE_RAND, 0.008, "z+")
    for px, py, ton in ((1.06, 1.5, SIGNAL), (1.16, 1.38, MOOS), (1.0, 1.34, LUFT)):
        r.kasten((px, px + 0.08), (py, py + 0.1), (-0.676, -0.67), ton, 0, "z+")
    r.sperre((a, b), (0, 0.93), (t - 0.03, 0))
    r.sperre((a, b), (1.5, KNICK), (-0.36, 0))
    r.sperre((b, 1.34), (0, KNICK), (-0.67, 0))
    return r


def essplatz():
    """Bank am Fenster, Tisch und zwei Hocker. Über dem Tisch hängt eine Lampe.

    Die Bank hat vier Plätze (BANKPLAETZE) und links am Ende eine Ablage. Darauf liegt das Kissen."""
    r = Raum()
    r.kasten((-1.32, 1.32), (0, 0.38), (-0.56, 0), TINTE_HELL, 0.015, "y- z+")
    for a, b in [(-1.32, -0.92)] + [(x - 0.28, x + 0.28) for x in BANKPLAETZE]:
        r.kasten((a + 0.03, b - 0.03), (0.05, 0.33), (-0.58, -0.55), BLECH, 0.012, "z+")
        r.kasten((a + 0.012, b - 0.012), (0.38, 0.49), (-0.6, -0.1), STOFF, 0.035, "y-")
        r.kasten((a + 0.012, b - 0.012), (0.47, 0.9), (-0.12, 0), STOFF, 0.035, "z+", BANKLEHNE)
    # Das Kissen liegt flach auf der Ablage, etwas verdreht.
    r.kasten((-0.165, 0.165), (0, 0.105), (-0.165, 0.165), SIGNAL, 0.045, "y-", (drehmatrix("y", 9), (-1.12, 0.489, -0.345)))
    # Tisch
    r.kasten((-0.85, 0.85), (0.72, 0.77), (-1.52, -0.74), HOLZ_HELL, 0.018)
    r.kasten((-0.7, 0.7), (0.66, 0.72), (-1.2, -1.06), TINTE_RAND, 0.012, "y+")
    for x in (-0.55, 0.55):
        r.kasten((x - 0.05, x + 0.05), (0.04, 0.68), (-1.19, -1.07), TINTE_RAND, 0.015, "y- y+")
        r.kasten((x - 0.07, x + 0.07), (0, 0.045), (-1.43, -0.83), TINTE_RAND, 0.015, "y-")
    # Auf dem Tisch: Sternenkarte, Tassen, Schale mit Früchten
    r.kasten((-0.3, 0.12), (0.77, 0.785), (-1.32, -1.02), TINTE, 0.005, "y-", (drehmatrix("y", 8), (0.1, 0, 0.05)))
    r.kasten((-0.27, 0.09), (0.785, 0.79), (-1.29, -1.05), LUFT_TIEF, 0, "y-", (drehmatrix("y", 8), (0.1, 0, 0.05)), (0, 0.7))
    r.licht((-0.0, 0.81, -1.12), 0.1, 1, (0.3, 0, 0.2), (0, 1, 0))
    tasse(r, 0.42, 0.77, -1.28, PAPIER)
    tasse(r, -0.5, 0.77, -0.95, SIGNAL)
    r.drehkoerper([(0, 0), (0.07, 0), (0.16, 0.07), (0.15, 0.07), (0.07, 0.015), (0, 0.015)], (0.48, 0.77, -0.95), PAPIER_MATT, 12)
    for dx, dz, ton in ((-0.04, 0.02, SIGNAL), (0.05, 0.03, MOOS), (0.0, -0.05, SIGNAL)):
        r.drehkoerper([(0, 0), (0.03, 0.008), (0.042, 0.035), (0.03, 0.065), (0, 0.075)], (0.48 + dx, 0.79, -0.95 + dz), ton, 8)
    for x in (-0.42, 0.42):
        r.drehkoerper([(0, 0), (0.17, 0), (0.17, 0.025), (0.045, 0.05), (0.045, 0.4), (0.15, 0.42), (0.19, 0.45), (0.19, 0.49), (0.16, 0.515), (0, 0.515)], (x, 0, -1.78),
                      [TINTE_RAND, TINTE_RAND, TINTE_RAND, STAHL, TINTE_RAND, SIGNAL, SIGNAL, SIGNAL, SIGNAL], 12)
        r.sperre((x - 0.17, x + 0.17), (0, 0.5), (-1.95, -1.61))
    # Hängelampe
    r.zylinder((0, 2.12, -1.13), 0.012, DECKE - 2.12, TINTE, 6, 0.001)
    r.drehkoerper([(0.24, 0), (0.25, 0.015), (0.1, 0.15), (0.03, 0.18), (0, 0.18)], (0, 1.96, -1.13), SIGNAL, 14)
    r.drehkoerper([(0, 0.13), (0.09, 0.13), (0.24, -0.003)], (0, 1.963, -1.13), PAPIER, 14)
    r.drehkoerper([(0, 0), (0.05, 0.015), (0.055, 0.05), (0, 0.1)], (0, 1.997, -1.13), WARM, 10, leuchten=(3.0, 0))
    r.licht((0, 1.95, -1.13), 1.6, 0, (0.2, 0, 0.2))
    r.sperre((-1.32, 1.32), (0, 0.49), (-0.6, 0))
    r.sperre((-0.85, 0.85), (0, 0.77), (-1.52, -0.74))
    return r


# Die Mitten der vier Plätze auf der Bank und wie schräg ihre Lehne steht
BANKPLAETZE = (-0.64, -0.08, 0.48, 1.04)
BANKLEHNE = (drehmatrix("x", 6), np.array([0, 0.0, -0.09]))


def vorhang(r, x, y, z, farbe, falten=7):
    """Ein Vorhang in Falten, von vorn und hinten zu sehen."""
    stellen = np.linspace(x[0], x[1], falten * 2 + 1)
    tiefe = z + np.where(np.arange(len(stellen)) % 2, 0.03, -0.03)
    for i in range(len(stellen) - 1):
        q = np.array([(stellen[i], y[0], tiefe[i]), (stellen[i + 1], y[0], tiefe[i + 1]), (stellen[i + 1], y[1], tiefe[i + 1]), (stellen[i], y[1], tiefe[i])])
        ton = farbwert(farbe) * (1.08 if i % 2 else 0.9)
        r.viereck(q, ton, zu=(stellen[i], 1, z - 9))
        r.viereck(q, ton, zu=(stellen[i], 1, z + 9))


def bord(r, x, y, buecher):
    """Ein Brett an der Wand mit Büchern darauf. Zwei Winkel tragen es, mit je zwei Schrauben an der Wand fest.

    buecher sind Farbe, Dicke und Höhe. Sie lehnen links an der Seitenwand, eine Stütze hält sie. Bei z = 0,003 beginnt die Wand."""
    links, rechts = x
    oben, wand = y + 0.025, 0.003
    r.kasten(x, (y, oben), (-0.2, wand), HOLZ, 0.006, "x- z+")
    for mitte in (links + 0.1, rechts - 0.07):
        breit = (mitte - 0.015, mitte + 0.015)
        r.kasten(breit, (y - 0.135, y), (-0.011, wand), STAHL, 0.003, "y+ z+")
        r.kasten(breit, (y - 0.011, y), (-0.17, -0.011), STAHL, 0.003, "y+ z+")
        r.rohr([(mitte, y - 0.105, -0.009), (mitte, y - 0.009, -0.13)], 0.0065, STAHL, 6)
        for hoch in (0.122, 0.035):
            r.zylinder((mitte, y - hoch, -0.016), 0.007, 0.006, TINTE_RAND, 6, 0.002, achse="z")
    # Eine dünne Reling, damit beim Start nichts herunterfällt
    r.rohr([(links, oben + 0.034, -0.192), (rechts - 0.012, oben + 0.034, -0.192)], 0.005, STAHL, 6)
    r.zylinder((rechts - 0.012, oben, -0.192), 0.006, 0.042, STAHL, 6, 0.001)
    hier = links + 0.004
    for farbe, dicke, hoehe in buecher:
        # Der Rücken zeigt ins Zimmer. Oben läuft ein heller Streifen darum.
        streifen = PAPIER if farbe != PAPIER else SIGNAL
        for u, o, ton, ohne in ((0, 0.7, farbe, "y- y+"), (0.7, 0.8, streifen, "y- y+"), (0.8, 1, farbe, "y-")):
            r.kasten((hier, hier + dicke), (oben + u * hoehe, oben + o * hoehe), (-0.18, -0.07), ton, 0.004, ohne)
        hier += dicke + 0.002
    r.kasten((hier, hier + 0.005), (oben, oben + 0.1), (-0.17, -0.08), STAHL, 0.001, "y-")
    r.kasten((hier + 0.005, hier + 0.06), (oben, oben + 0.005), (-0.17, -0.08), STAHL, 0.001, "y- x-")
    # Daneben liegen zwei übereinander.
    quer = (rechts - 0.215, rechts - 0.045)
    r.kasten(quer, (oben, oben + 0.032), (-0.178, -0.058), buecher[-1][0], 0.004, "y-")
    r.kasten((-0.075, 0.075), (0, 0.026), (-0.052, 0.052), buecher[0][0], 0.004, "y-", (drehmatrix("y", 9), np.array([sum(quer) / 2, oben + 0.032, -0.118])))


def kojen(decke=LUFT_TIEF, stoff=SIGNAL_DUNKEL, kreis=K_KISSEN):
    """Zwei Betten übereinander in einer Nische, 2,1 m lang, mit Vorhang, Leiter und einer Lampe über jedem Kopfkissen.

    kreis ist der Stromkreis der unteren Lampe, die obere hat den nächsten."""
    r = Raum()
    t = -0.9
    for x in (-1.05, 1.05):
        # Am Kopfende sitzen die Lampen dicht davor, dort braucht das Licht ein feineres Netz.
        netz = 0.12 if x > 0 else 0.35
        r.kasten((x - 0.04, x + 0.04), (0, 2.05), (t - 0.03, -0.32), STAHL, 0.015, "y- z+", fein=netz)
        r.kasten((x - 0.04, x + 0.04), (0, KNICK - 0.03), (-0.32, 0), STAHL, 0, "y- z- z+", fein=netz)
    r.kasten((-1.01, 1.01), (0, 0.3), (t, 0), TINTE_HELL, 0, "x- x+ y- z+")
    for i in range(3):
        a = -1.0 + i * 0.667
        r.kasten((a + 0.02, a + 0.647), (0.05, 0.27), (t - 0.02, t + 0.01), BLECH, 0.012, "z+")
        r.kasten((a + 0.24, a + 0.43), (0.15, 0.17), (t - 0.045, t - 0.015), TINTE_RAND, 0.006, "z+")
    r.kasten((-1.01, 1.01), (1.28, 1.36), (t, 0), BLECH, 0.012, "x- x+ z+")
    for k, (y, farbe) in enumerate(((0.3, decke), (1.36, stoff))):
        r.kasten((-1.0, 1.0), (y, y + 0.15), (t + 0.03, -0.02), PAPIER_MATT, 0.03, "y-")
        r.kasten((-0.97, 0.42), (y + 0.08, y + 0.19), (t + 0.015, -0.03), farbe, 0.035, "y-")
        r.kasten((0.3, 0.44), (y + 0.1, y + 0.205), (t + 0.01, -0.035), abgewetzt(farbe, 0.7), 0.03, "y-")
        r.kasten((0.62, 0.96), (y + 0.15, y + 0.26), (t + 0.16, -0.14), PAPIER, 0.045, "y-")
        r.kasten((-1.01, 1.01), (y - 0.01, y + 0.1), (t - 0.03, t + 0.012), STAHL, 0.012, "x- x+")
        # Die Lampe über dem Kopfkissen
        oben = y + 0.62
        r.kreis = kreis + k
        r.kasten((0.93, 1.01), (oben, oben + 0.05), (-0.62, -0.28), TINTE_RAND, 0.01, "x+")
        r.kasten((0.94, 1.0), (oben - 0.012, oben), (-0.6, -0.3), WARM, 0, "y+", leuchten=(2.6, 0))
        r.licht((0.95, oben - 0.03, -0.45), 0.42, 0, (0.03, 0, 0.25), (-0.4, -1, 0))
        r.kreis = None
        # Das Bord hängt am Fußende in der Ecke. Unten hört es vor dem Fensterrahmen auf, oben sitzt es unter der schrägen Wand.
        toene = (SIGNAL, PAPIER, LUFT_TIEF, MOOS, TINTE_RAND)[k:]
        bord(r, (-1.01, -0.5 if k == 0 else -0.42), y + (0.55 if k == 0 else 0.38), [(ton, wuerfel.uniform(0.025, 0.045), wuerfel.uniform(0.13, 0.19 if k == 0 else 0.16)) for ton in toene])
    r.zylinder((-1.01, 1.24, t + 0.01), 0.012, 2.02, STAHL, 6, 0.001, achse="x")
    vorhang(r, (-0.98, -0.5), (0.505, 1.235), t + 0.01, stoff)
    # Leiter am Fußende
    for x in (-0.92, -0.58):
        r.zylinder((x, 0, t - 0.09), 0.018, 1.75, SIGNAL, 8, 0.004)
        r.zylinder((x, 1.42, t - 0.09), 0.014, 0.1, SIGNAL, 6, 0.001, achse="z")
    for h in np.arange(0.25, 1.7, 0.28):
        r.zylinder((-0.92, h, t - 0.09), 0.014, 0.34, STAHL, 6, 0.001, achse="x")
    r.sperre((-1.09, 1.09), (0, 0.5), (t - 0.03, 0))
    r.sperre((-1.09, 1.09), (1.27, 1.55), (t - 0.03, 0))
    for x in (-1.05, 1.05):
        r.sperre((x - 0.04, x + 0.04), (0, 2.05), (t - 0.03, 0))
    # So passt das Bett genau zwischen die beiden Wände der Kabine.
    for bau in (r, r.fest):
        bau.ecken = [e * [0.972, 1, 1] for e in bau.ecken]
    return r


def spind(farbe=LUFT_TIEF, breite=0.6):
    """Ein schmaler Schrank für die Kabine, oben drauf ein paar Sachen."""
    r = Raum()
    b = breite / 2
    r.kasten((-b, b), (0, 1.5), (-0.42, 0), PAPIER_MATT, 0.015, "y- z+")
    r.kasten((-b + 0.02, b - 0.02), (0.06, 0.66), (-0.445, -0.41), farbe, 0.015, "z+")
    r.kasten((-b + 0.02, b - 0.02), (0.68, 1.46), (-0.445, -0.41), PAPIER, 0.015, "z+")
    for u, o in ((0.42, 0.58), (0.78, 0.96)):
        r.kasten((b - 0.1, b - 0.07), (u, o), (-0.48, -0.44), TINTE_RAND, 0.006, "z+")
    r.einfuegen(kiste(0.3, 0.2, 0.26, SIGNAL_DUNKEL), 8, (-b + 0.2, 1.5, -0.08))
    r.sperre((-b, b), (0, 1.5), (-0.44, 0))
    return r


def bad():
    """Waschbecken mit Spiegel. Die Toilette ist ein eigenes Stück."""
    r = Raum()
    r.kasten((-0.42, 0.42), (0.62, 0.8), (-0.46, 0), PAPIER, 0.04, "z+ y+")
    for k in (((-0.426, -0.28), (-0.466, 0)), ((0.28, 0.426), (-0.466, 0)), ((-0.28, 0.28), (-0.466, -0.41)), ((-0.28, 0.28), (-0.11, 0))):
        r.kasten(k[0], (0.79, 0.82), k[1], PAPIER, 0.006, "y- z+" if k[1][1] == 0 else "y-")
    becken(r, (-0.27, 0.27), (-0.4, -0.12), 0.815, 0.12, PAPIER_MATT, PAPIER)
    r.kasten((-0.36, 0.36), (0.12, 0.62), (-0.36, 0), TINTE_HELL, 0.012, "z+ y+")
    r.kasten((-0.34, 0.34), (0.15, 0.59), (-0.385, -0.35), LUFT_TIEF, 0.012, "z+")
    r.rohr([(0, 0.82, -0.06), (0, 0.98, -0.06), (0, 1.0, -0.09), (0, 1.0, -0.2)], 0.014, STAHL)
    r.kasten((-0.4, 0.4), (1.12, 1.78), (-0.045, 0), TINTE_RAND, 0.012, "z+")
    r.kasten((-0.36, 0.36), (1.16, 1.74), (-0.052, -0.045), "#a9c3cd", 0, "z+")
    r.kasten((-0.36, 0.36), (1.8, 1.86), (-0.12, 0), TINTE_RAND, 0.01, "z+")
    r.kasten((-0.33, 0.33), (1.788, 1.8), (-0.11, -0.05), WARM, 0, "y+", leuchten=(2.8, 0))
    r.licht((0, 1.77, -0.09), 0.9, 0, (0.6, 0, 0.05), (0, -1, -0.5))
    r.zylinder((0.33, 0.82, -0.08), 0.03, 0.1, SIGNAL, 8, 0.006)
    r.zylinder((-0.33, 0.82, -0.09), 0.035, 0.09, LUFT, 10, 0.006)
    r.sperre((-0.42, 0.42), (0, 0.82), (-0.46, 0))
    return r


def toilette():
    r = Raum()
    r.kasten((-0.22, 0.22), (0.38, 0.9), (-0.18, 0), PAPIER, 0.03, "z+")
    r.kasten((-0.235, 0.235), (0.9, 0.94), (-0.195, 0), PAPIER_MATT, 0.012, "z+")
    r.kasten((-0.05, 0.05), (0.94, 0.955), (-0.12, -0.06), STAHL, 0.004, "y-")
    r.drehkoerper([(0, 0), (0.15, 0), (0.13, 0.1), (0.16, 0.24), (0.21, 0.36), (0.21, 0.4), (0.15, 0.4), (0.12, 0.3), (0, 0.24)], (0, 0, -0.38), PAPIER, 14)
    r.drehkoerper([(0.13, 0.405), (0.22, 0.405), (0.22, 0.43), (0.13, 0.43), (0.13, 0.405)], (0, 0, -0.38), LUFT_TIEF, 14)
    r.kasten((-0.12, 0.12), (0, 0.38), (-0.3, 0), PAPIER, 0.02, "y- z+ y+")
    # Papierrolle auf einem Halter, der an der Wand sitzt
    r.kasten((0.355, 0.415), (0.68, 0.76), (-0.018, 0), TINTE_RAND, 0.004, "z+")
    r.rohr([(0.385, 0.72, -0.018), (0.385, 0.72, -0.12), (0.485, 0.72, -0.12)], 0.01, STAHL, 6)
    r.zylinder((0.4, 0.72, -0.12), 0.055, 0.08, PAPIER_MATT, 10, 0.008, achse="x")
    r.sperre((-0.23, 0.23), (0, 0.94), (-0.6, 0))
    return r


def sitz(farbe=SIGNAL_DUNKEL, auf_schiene=False):
    """Ein Sitz auf der Brücke. Nullpunkt ist der Boden unter seiner Mitte. Die Gurte sind eigene Modelle (gurt_sitz).

    An den Seiten steht er auf einem runden Fuß, der Pilotensitz auf einem Schlitten (sitzschiene)."""
    r = Raum()
    if auf_schiene:
        schlitten(r)
    else:
        r.drehkoerper([(0, 0), (0.26, 0), (0.26, 0.03), (0.09, 0.06), (0.09, 0.36), (0.18, 0.4), (0, 0.4)], (0, 0, 0), [TINTE_RAND] * 3 + [STAHL] + [TINTE_RAND] * 2, 10)
    r.kasten((-0.29, 0.29), (0.38, 0.45), (-0.3, 0.28), TINTE_RAND, 0.02)
    r.kasten((-0.27, 0.27), (0.45, 0.55), (-0.32, 0.22), STOFF, 0.035, "y-")
    lehne = SITZLEHNE
    r.kasten((-0.27, 0.27), (0.0, 0.82), (0.05, 0.12), TINTE_RAND, 0.02, lage=lehne)
    r.kasten((-0.24, 0.24), (0.02, 0.42), (-0.05, 0.06), STOFF, 0.035, lage=lehne)
    r.kasten((-0.24, 0.24), (0.44, 0.78), (-0.04, 0.06), STOFF, 0.035, lage=lehne)
    r.kasten((-0.16, 0.16), (0.84, 1.06), (-0.03, 0.08), farbe, 0.035, lage=lehne)
    for s in (-1, 1):
        r.kasten((s * 0.27, s * 0.31), (0.45, 0.68), (0.02, 0.12), TINTE_RAND, 0.01)
        r.kasten((s * 0.25, s * 0.34), (0.68, 0.72), (-0.24, 0.16), TINTE_RAND, 0.015)
        # Zwei Stangen halten die Kopfstütze.
        r.kasten((s * 0.08 - 0.014, s * 0.08 + 0.014), (0.8, 0.86), (0.03, 0.058), STAHL, 0.004, "y- y+", lehne)
        # Zwei Scharniere tragen die Lehne.
        r.kasten((s * 0.19 - 0.03, s * 0.19 + 0.03), (0.4, 0.57), (0.24, 0.345), STAHL, 0.012)
    return r


# Wie schräg die Lehne des Pilotensitzes steht
SITZLEHNE = (drehmatrix("x", 10), np.array([0, 0.5, 0.24]))

# Der Pilotensitz fährt auf zwei Schienen vor und zurück. Dieselben drei Stellen stehen in spiel/skripte/pilotensitz.gd.
SITZ_VORN, SITZ_NORMAL, SITZ_HINTEN = -12.8, -12.6, -12.15
PLATZ_SITZ = (0, (0, 0, SITZ_NORMAL))
# Wie weit die Schienen neben der Mitte liegen, und von wo bis wo der Schlitten unter dem Sitz reicht
SPUR, SCHLITTEN = 0.17, (-0.22, 0.24)


def schlitten(r):
    """Worauf der Pilotensitz fährt: vier Schuhe, die um die Schienen greifen, darauf eine Platte mit der Säule."""
    for s in (-1, 1):
        for z in (SCHLITTEN[0] + 0.07, SCHLITTEN[1] - 0.07):
            r.kasten((s * SPUR - 0.042, s * SPUR + 0.042), (0.038, 0.058), (z - 0.055, z + 0.055), STAHL, 0.004, "y+")
            for k in (-1, 1):
                r.kasten(sorted((s * SPUR + k * 0.028, s * SPUR + k * 0.042)), (0.014, 0.038), (z - 0.055, z + 0.055), STAHL, 0.003, "y+")
    r.kasten((-0.25, 0.25), (0.058, 0.082), SCHLITTEN, TINTE_RAND, 0.01)
    r.drehkoerper([(0.13, 0.082), (0.09, 0.11), (0.09, 0.36), (0.18, 0.4), (0, 0.4)], (0, 0, 0), [TINTE_RAND, STAHL, TINTE_RAND, TINTE_RAND], 10)
    # Vorn unter dem Polster der Griff, mit dem man ihn löst
    r.rohr([(-0.15, 0.36, -0.2), (-0.15, 0.355, -0.35), (0.15, 0.355, -0.35), (0.15, 0.36, -0.2)], 0.009, STAHL, 6)
    r.zylinder((-0.08, 0.355, -0.35), 0.018, 0.16, SIGNAL, 8, 0.005, achse="x")


def sitzschiene():
    """Die zwei Schienen am Boden, an jedem Ende mit einem Anschlag. Dazwischen liegt eine Leiste mit Zähnen, in die der Sitz einrastet.

    Nullpunkt ist der Boden, wo der Sitz normalerweise steht."""
    r = Raum()
    # Bis hierher kommt der Schlitten, dahinter ist ein Zentimeter Luft.
    vorn, hinten = SITZ_VORN - SITZ_NORMAL + SCHLITTEN[0] - 0.01, SITZ_HINTEN - SITZ_NORMAL + SCHLITTEN[1] + 0.01
    lang = (vorn - 0.04, hinten + 0.04)
    for s in (-1, 1):
        x = s * SPUR
        r.kasten((x - 0.05, x + 0.05), (0, 0.008), lang, TINTE_RAND, 0.003, "y-")
        r.kasten((x - 0.01, x + 0.01), (0.008, 0.024), lang, TINTE_RAND, 0, "y- y+")
        r.kasten((x - 0.022, x + 0.022), (0.024, 0.034), lang, STAHL, 0.003)
        for z in ((vorn - 0.05, vorn), (hinten, hinten + 0.05)):
            r.kasten((x - 0.034, x + 0.034), (0, 0.066), z, SIGNAL, 0.01, "y-")
    r.kasten((-0.02, 0.02), (0, 0.012), (vorn + 0.02, hinten - 0.02), TINTE, 0.002, "y-")
    for z in np.arange(vorn + 0.05, hinten - 0.03, 0.05):
        r.kasten((-0.014, 0.014), (0.012, 0.02), (z - 0.009, z + 0.009), STAHL, 0.002, "y-")
    for z in (vorn + 0.05, (vorn + hinten) / 2, hinten - 0.05):
        for s in (-1, 1):
            r.kasten(sorted((s * 0.02, s * (SPUR - 0.05))), (0, 0.007), (z - 0.03, z + 0.03), TINTE_RAND, 0.002, "y- x- x+")
    return r


# --- Gurte ------------------------------------------------------------------------------------------------------
# Jeder Platz hat zwei Modelle: Der offene Gurt liegt auf dem Polster, der geschlossene liegt um den, der dort sitzt.
# Das Spiel zeigt immer nur eines davon (spiel/skripte/sitzplatz.gd). Der Nullpunkt ist der Boden unter der Mitte des Platzes,
# nach vorn geht es Richtung -z. Bei den Betten ist es die Mitte der Matratze, der Kopf liegt bei +x.

def band(r, punkte, breite=0.05, dicke=0.009, quer=None, farbe=SIGNAL):
    """Ein flaches Gurtband durch diese Punkte. quer ist die Richtung, in der es breit ist."""
    p = np.asarray(punkte, float)
    richtung = np.diff(p, axis=0)
    richtung /= np.linalg.norm(richtung, axis=1)[:, None]
    seite = np.tile(np.array(quer if quer is not None else (1, 0, 0), float), (len(p), 1))
    vor, nach = richtung[np.maximum(np.arange(len(p)) - 1, 0)], richtung[np.minimum(np.arange(len(p)), len(richtung) - 1)]
    laengs = vor + nach
    laengs /= np.linalg.norm(laengs, axis=1)[:, None]
    seite -= laengs * np.einsum("ij,ij->i", seite, laengs)[:, None]
    seite /= np.linalg.norm(seite, axis=1)[:, None]
    hoch = np.cross(seite, laengs)
    schnitte = [np.array([o - s * breite / 2 - h * dicke / 2, o + s * breite / 2 - h * dicke / 2, o + s * breite / 2 + h * dicke / 2, o - s * breite / 2 + h * dicke / 2])
                for o, s, h in zip(p, seite, hoch)]
    hell = abgewetzt(farbe, 0.3)
    for i, (a, b) in enumerate(zip(schnitte[:-1], schnitte[1:])):
        r.koerper(a, b, [farbe, hell, farbe, hell], None, deckel=False)
    for q in (schnitte[0], schnitte[-1]):
        r.dazu(np.array([[q[0], q[1], q[2]], [q[0], q[2], q[3]], [q[2], q[1], q[0]], [q[3], q[2], q[0]]]), hell, fein=None)
    return r


def schloss(r, ort, lage=None, breite=0.09):
    """Das Schloss in der Mitte: ein Kästchen aus Stahl mit einem Knopf."""
    l = (lage if lage is not None else np.eye(3), np.asarray(ort, float))
    r.kasten((-breite / 2, breite / 2), (-0.04, 0.04), (-0.026, 0), STAHL, 0.007, lage=l)
    r.kasten((-0.016, 0.016), (-0.016, 0.016), (-0.033, -0.026), LUFT_TIEF, 0.004, "z+", l)


def auf_lehne(lehne, x, y, z):
    return lehne[0] @ [x, y, z] + lehne[1]


def gurt_sitz(zu, bank=False):
    """Der Gurt im Pilotensitz, an den Seitenplätzen und auf der Bank: zwei Schultergurte und ein Beckengurt."""
    r = Raum()
    # Die Bank ist flacher und ihre Lehne niedriger. Ihre Lehne ist um den Punkt an der Wand gebaut, 35 cm hinter der Mitte des Platzes.
    lehne = (BANKLEHNE[0], BANKLEHNE[1] + [0, 0, 0.35]) if bank else SITZLEHNE
    sitzhoehe = 0.49 if bank else 0.55
    for s in (-1, 1):
        x = s * 0.13
        oben = [auf_lehne(lehne, x, 0.905, -0.03), auf_lehne(lehne, x, 0.905, -0.075)] if bank else [auf_lehne(lehne, x, 0.79, 0.05), auf_lehne(lehne, x, 0.79, -0.02)]
        if zu:
            # Über die Schulter, vor der Brust herunter und zum Schloss vor dem Bauch
            schulter = 1.13 if bank else 1.19
            brust = [(x, schulter, 0.02), (s * 0.125, schulter - 0.03, -0.07), (s * 0.1, sitzhoehe + 0.42, -0.135), (s * 0.045, sitzhoehe + 0.27, -0.165)]
            band(r, [*oben, *brust])
            band(r, [(s * 0.262, sitzhoehe + 0.02, 0.12), (s * 0.235, sitzhoehe + 0.13, 0.0), (s * 0.16, sitzhoehe + 0.2, -0.11), (s * 0.04, sitzhoehe + 0.22, -0.165)], quer=(0, 1, 0))
        else:
            # Von oben über die Lehne herunter, auf der Sitzfläche bis zum Schloss
            if bank:
                band(r, [*oben, auf_lehne(lehne, x, 0.87, -0.126), auf_lehne(lehne, x, 0.52, -0.126)])
            else:
                band(r, [*oben, auf_lehne(lehne, x, 0.785, -0.046), auf_lehne(lehne, x, 0.45, -0.046), auf_lehne(lehne, x, 0.405, -0.056), auf_lehne(lehne, x, 0.07, -0.056)])
            band(r, [(s * 0.258, sitzhoehe + 0.006, 0.005), (s * 0.035, sitzhoehe + 0.006, 0.005)], quer=(0, 0, 1))
    if zu:
        schloss(r, (0, sitzhoehe + 0.235, -0.16), drehmatrix("x", -12))
    else:
        schloss(r, (0, sitzhoehe - 0.002, 0.005), drehmatrix("x", 90))
    return r


def gurt_hocker(zu):
    """Ein Beckengurt für die Hocker, denn sie haben keine Lehne."""
    r = Raum()
    if zu:
        for s in (-1, 1):
            band(r, [(s * 0.196, 0.46, 0.02), (s * 0.215, 0.58, 0.0), (s * 0.16, 0.67, -0.11), (s * 0.04, 0.7, -0.165)], quer=(0, 1, 0))
        schloss(r, (0, 0.705, -0.16), drehmatrix("x", -8))
    else:
        for s in (-1, 1):
            band(r, [(s * 0.196, 0.455, 0), (s * 0.196, 0.5, 0), (s * 0.165, 0.521, 0), (s * 0.035, 0.521, 0)], quer=(0, 0, 1))
        schloss(r, (0, 0.513, 0), drehmatrix("x", 90))
    return r


# Die Decken der vier Betten: linke Kabine unten und oben, rechte Kabine unten und oben
BETTDECKEN = (LUFT_TIEF, SIGNAL_DUNKEL, MOOS_TIEF, STOFF)
# Wo die zwei Gurte über das Bett laufen, von der Mitte der Decke zum Kopf gemessen, und wie hoch sie über den Beinen und dem Bauch liegen
BETTGURTE = ((-0.42, 0.125), (0.12, 0.145))
# Wer im Bett liegt, wölbt die Decke. Der Reihe nach: Stelle, halbe Breite und Höhe, von der Brust bis zu den Füßen
WOELBUNG = ((0.3, 0.2, 0.0), (0.2, 0.22, 0.1), (0.05, 0.215, 0.125), (-0.1, 0.21, 0.12), (-0.42, 0.18, 0.1), (-0.66, 0.16, 0.08), (-0.78, 0.155, 0.14), (-0.88, 0.15, 0.13), (-0.94, 0.14, 0.0))


def gurt_bett(zu, decke=None):
    """Zwei Gurte quer über das Bett. Offen liegen ihre Hälften links und rechts auf der Decke. Nullpunkt ist die Mitte der Decke unten.

    Zum geschlossenen Gurt gehört die gewölbte Decke in der Farbe dieses Betts, denn dann liegt jemand darunter."""
    r = Raum()
    oben, halb = 0.19, 0.4275
    if zu:
        schnitte = [[(x, oben - 0.01 + max(h, 0.004) * hoch, s * w * breit) for s, breit, hoch in ((-1, 1.25, 0), (-1, 0.85, 0.72), (-1, 0.4, 1), (1, 0.4, 1), (1, 0.85, 0.72), (1, 1.25, 0))]
                    for x, w, h in WOELBUNG]
        for a, e in zip(schnitte[:-1], schnitte[1:]):
            r.koerper(a, e, decke, 0.12, deckel=False)
    for x, hoch in BETTGURTE:
        for s in (-1, 1):
            fuss = [(x, oben - 0.06, s * (halb + 0.006)), (x, oben - 0.015, s * (halb + 0.006)), (x, oben + 0.006, s * (halb - 0.03))]
            if zu:
                band(r, [*fuss, (x, oben + hoch * 0.5, s * 0.27), (x, oben + hoch * 0.95, s * 0.15), (x, oben + hoch * 1.07, s * 0.035)])
            else:
                band(r, [*fuss, (x, oben + 0.006, s * 0.17)])
                # Am Ende sitzt je eine Hälfte des Schlosses.
                r.kasten((x - 0.035, x + 0.035), (oben, oben + 0.02), sorted((s * 0.17, s * 0.1)), STAHL, 0.005, "y-")
        if zu:
            schloss(r, (x, oben + hoch * 1.05, 0), drehmatrix("x", 90) @ drehmatrix("z", 90))
    return r


def gurte_bauen(strahlen):
    """Alle Gurte, jeder offen und geschlossen. Zu jedem Bett gibt es einen geschlossenen mit seiner Decke."""
    alle = {}
    for name, gurt in (("gurt_sitz", gurt_sitz), ("gurt_bank", lambda zu: gurt_sitz(zu, True)), ("gurt_hocker", gurt_hocker)):
        alle[name + "_offen"], alle[name + "_zu"] = gurt(False), gurt(True)
    alle["gurt_bett_offen"] = gurt_bett(False)
    for i, decke in enumerate(BETTDECKEN):
        alle[f"gurt_bett_zu_{i + 1}"] = gurt_bett(True, decke)
    for name, bau in alle.items():
        speichern(name, backen([bau], strahlen=strahlen, feinheit=0, nahbereich=0.15)[0])


# Die schräge Platte des Pults. Alles, was darauf sitzt, ist von ihrer Mitte aus gemessen: x nach rechts, z zum Pilotensitz hin.
# Dieselben Zahlen stehen in spiel/szenen/bedienpult.tscn und spiel/skripte/bedienpult.gd.
ABLAGE = (drehmatrix("x", 16), np.array([0, 0.76, 0.33]))
SCHIRME, SCHIRMTIEFE = (-1.7, -0.86, 0.86, 1.7), -0.08
KARTENTISCH = -0.12
KIPPSCHALTER, DREHREGLER, SCHUBHEBEL, REIHE = (-1.06, -0.9), 0.66, -0.66, 0.25
# Auf diesen zwei Platten sitzen die flachen Tasten: Mitte in x und z, halbe Breite und halbe Tiefe
TASTENPLATTEN = ((-0.385, 0.205, 0.115, 0.115), (0.385, 0.205, 0.115, 0.115))


def ablage(x, y, z):
    """Die Lage von etwas auf der schrägen Platte des Pults."""
    return ABLAGE[0], ABLAGE[1] + ABLAGE[0] @ [x, 0.03 + y, z]


def pult():
    """Das Pult unter der Frontscheibe, 4,6 m breit. Nullpunkt ist die Mitte an der vorderen Wand.

    Die Bilder auf den Schirmen und dem Kartentisch und die Tasten macht das Spiel, hier sind nur ihre Fassungen.
    """
    r = Raum()
    r.kasten((-2.35, 2.35), (0, 0.7), (0.008, 0.42), TINTE_HELL, 0.02, "y- z-")
    for i in range(6):
        a = -2.3 + i * 0.7667
        r.kasten((a + 0.03, a + 0.737), (0.08, 0.62), (0.4, 0.44), BLECH if i % 5 else STAHL, 0.012, "z-")
    r.kasten((-2.37, 2.37), (-0.05, 0.03), (-0.325, 0.4), TINTE_RAND, 0.02, lage=ABLAGE)
    r.kasten((-2.36, 2.36), (0.7, 0.86), (0.008, 0.06), TINTE_RAND, 0, "z- y-")
    for x in SCHIRME:
        l = ablage(x, 0, SCHIRMTIEFE)
        r.kasten((-0.36, 0.36), (0, 0.016), (-0.2, 0.2), TINTE, 0.008, "y-", l)
        r.licht(versetzen(np.array([0, 0.06, 0]), l), 0.55, 1, (0.5, 0, 0.25), ABLAGE[0] @ [0, 1.0, 0])
    # In der Mitte der runde Kartentisch
    l = ablage(0, 0, KARTENTISCH)
    r.drehkoerper([(0.21, 0), (0.21, 0.02), (0.17, 0.03), (0.17, 0.012), (0, 0.012)], (0, 0, 0), [TINTE, STAHL, TINTE, TINTE], 32, l)
    r.licht(versetzen(np.array([0, 0.08, 0]), l), 0.3, 1, (0.3, 0, 0.3), ABLAGE[0] @ [0, 1.0, 0])
    for x, z, b, h in TASTENPLATTEN:
        r.kasten((-b, b), (0, 0.006), (-h, h), TINTE, 0.004, "y-", ablage(x, 0, z))
    # Links zwei Kippschalter und der Hebel fürs Tempo, rechts der Drehregler: die festen Platten mit Schlitz und Skala.
    # Die kleinen Lampen daneben macht das Spiel (spiel/skripte/bedienpult.gd).
    for x in KIPPSCHALTER:
        l = ablage(x, 0, REIHE)
        r.kasten((-0.045, 0.045), (0, 0.012), (-0.06, 0.06), STAHL, 0.005, "y-", l)
        r.kasten((-0.016, 0.016), (0.012, 0.018), (-0.03, 0.03), TINTE, 0, "y-", l)
    l = ablage(DREHREGLER, 0, REIHE)
    r.kasten((-0.085, 0.085), (0, 0.012), (-0.075, 0.075), STAHL, 0.006, "y-", l)
    for k in range(3):
        w = np.radians(-50 + k * 50)
        x, z = np.sin(w) * 0.064, -np.cos(w) * 0.064
        r.kasten((x - 0.006, x + 0.006), (0.012, 0.018), (z - 0.006, z + 0.006), PAPIER, 0, "y-", l)
    l = ablage(SCHUBHEBEL, 0, REIHE)
    r.kasten((-0.06, 0.06), (0, 0.02), (-0.11, 0.11), STAHL, 0.006, "y-", l)
    r.kasten((-0.012, 0.012), (0.02, 0.026), (-0.09, 0.09), TINTE, 0, "y-", l)
    # Die Säule des Steuerhorns. Das Horn selbst ist ein eigenes Modell, damit es sich beim Fliegen bewegt.
    r.rohr([(0, 0.5, 0.42), (0, 0.62, 0.62), (0, 0.84, 0.72)], 0.03, TINTE_RAND)
    # Die Kollision folgt der schrägen Platte, sonst käme der Blick eines Stehenden nicht bis zu den Tasten.
    profil = [(0, 0), (0.86, 0), (0.86, 0.02), (0.68, 0.7), (0.62, 0.72), (0, 0.44)]
    r.fest.koerper([(-2.4, y, z) for y, z in profil], [(2.4, y, z) for y, z in profil], PAPIER, None)
    return r


def steuerhorn():
    """Der Griff, mit dem man lenkt. Der Nullpunkt sitzt oben auf der Säule am Pult.

    Er ist so schmal, dass er vom Sitz aus keine Taste verdeckt."""
    r = Raum()
    r.kasten((-0.16, 0.16), (-0.022, 0.024), (-0.024, 0.024), TINTE_RAND, 0.01)
    r.kasten((-0.045, 0.045), (-0.035, 0.037), (-0.036, 0.036), STAHL, 0.01)
    for s in (-1, 1):
        r.kasten((s * 0.145, s * 0.19), (-0.055, 0.115), (-0.026, 0.028), SIGNAL_DUNKEL, 0.014)
    return r


def station():
    """Ein Arbeitsplatz an der Seitenwand der Brücke, 2 m breit, mit drei Bildschirmen auf Armen, die an der Wand sitzen.

    Die Bilder darauf und die Tasten davor macht das Spiel."""
    r = Raum()
    b = 0.985
    r.kasten((-b + 0.02, b - 0.02), (0, 0.72), (-0.34, 0), TINTE_HELL, 0.02, "y- z+")
    for i in range(3):
        a = -b + 0.02 + i * 0.6433
        r.kasten((a + 0.03, a + 0.613), (0.08, 0.64), (-0.36, -0.33), BLECH, 0.012, "z+")
    r.kasten((-b, b), (0.72, 0.78), (-0.6, 0), TINTE_RAND, 0.02)
    for x, w in STATIONSSCHIRME:
        # Die Wandplatte sitzt unter dem Fenster, der Arm hält den Bildschirm davor. So steckt nichts mehr in der Wand.
        r.kasten((x - 0.08, x + 0.08), (0.79, 0.9), (-0.022, 0), STAHL, 0.006, "z+")
        r.rohr([(x, 0.85, -0.02), (x, 0.85, -0.12), (x, 0.96, -0.2)], 0.02, TINTE_RAND)
        bildschirm(r, x, 0.98, -0.25, 0.58, 0.3, 14, 1.5, w, False)
        r.kasten((x - 0.25, x + 0.25), (0.78, 0.8), (-0.53, -0.39), TINTE, 0.006, "y-")
    r.sperre((-b, b), (0, 0.78), (-0.6, 0))
    return r


# Die drei Bildschirme eines Seitenplatzes: wo sie stehen und wie weit sie gedreht sind. Darunter liegen je sechs Tasten,
# die macht das Spiel (spiel/skripte/seitenstation.gd).
STATIONSSCHIRME = ((-0.64, 12), (0, 0), (0.64, -12))


def tafel_oben():
    """Die Schalttafel an der Decke schräg über dem Pilotensitz. Ihre dreißig Tasten macht das Spiel (spiel/skripte/deckentafel.gd)."""
    r = Raum()
    r.kasten((-0.62, 0.62), (DECKE - 0.16, DECKE), (-0.38, 0.28), TINTE_RAND, 0.03, "y+")
    for reihe in range(3):
        z = -0.25 + reihe * 0.2
        r.kasten((-0.555, 0.555), (DECKE - 0.165, DECKE - 0.16), (z - 0.055, z + 0.055), TINTE, 0.003, "y+")
    return r


def rohrbuendel(r, hinten, vorn, seite, halb, toene=(STAHL, SIGNAL_DUNKEL, TINTE)):
    """Rohre, die oben an der schrägen Wand entlanglaufen."""
    for k, ton in enumerate(toene):
        x, y = halb - 0.108 - k * 0.11, KNICK + 0.012 + k * 0.11
        r.rohr([(seite * x, y, hinten), (seite * x, y, vorn)], 0.036 - k * 0.006, ton, 8, 0.7)
    for z in np.arange(vorn + 0.5, hinten - 0.2, 1.1):
        l = (drehmatrix("z", 45 * seite), (seite * (halb - 0.2), KNICK + 0.14, z))
        r.kasten((-0.012, 0.075), (-0.2, 0.2), (-0.03, 0.03), TINTE_RAND, 0.01, lage=l)


# --- Alles zusammen ---------------------------------------------------------------------------------------------

# Die Durchgänge in den zwei Längswänden am Gang, links und rechts: von, bis und Höhe
DURCHGAENGE = {-1: [(-9.95, -8.9, 2.05), (-7.85, -6.95, 2.05)], 1: [(-9.95, -8.9, 2.05), (-8.05, -6.85, 2.05)]}


def an_trennwaenden_teilen(r):
    """Boden, Decke, Außenwände und Schotten der Kabinen hören an den Trennwänden auf und gehen dahinter weiter.

    Sonst läge eine Platte in zwei Räumen und trüge das Licht vom einen in den anderen. In den Durchgängen läuft der Boden durch."""
    d = WANDDICKE / 2

    def kabinen(m):
        return (m[:, 2] > KABINEN) & (m[:, 2] < WOHNEN)

    for z in {QUERWAND - d, QUERWAND + d, *[z for l in DURCHGAENGE.values() for tuer_ in l for z in tuer_[:2]]}:
        r.schneiden(2, z)
    for x in (-1 - d, -1 + d, 1 - d, 1 + d):
        r.schneiden(0, x, kabinen)

    def in_der_wand(m):
        drin = (np.abs(m[:, 2] - QUERWAND) < d) & (np.abs(m[:, 0]) > 1)
        for s, tueren in DURCHGAENGE.items():
            offen = np.any([(m[:, 2] > a) & (m[:, 2] < b) & (m[:, 1] < hoch) for a, b, hoch in tueren], 0)
            drin |= (np.abs(m[:, 0] - s) < d) & (m[:, 2] > KABINEN + 0.12) & (m[:, 2] < WOHNEN - 0.12) & ~offen
        # Die Kanäle der Lampen liegen über den Wänden und behalten ihre Enden.
        return drin & (m[:, 1] < DECKE + 0.001)

    r.weglassen(in_der_wand)


def huelle():
    """Boden, Wände, Decke, Schotten und Trennwände."""
    r = Raum()
    # Schleuse: eine eigene schmale Kammer im Heck
    raumhaut(r, KAMMER, HECK, SCHLEUSE, SIGNAL, ((-0.5, -0.2), (0.2, 0.5)), staerke=2.6)
    bodenplatten(r, KAMMER, HECK, SCHLEUSE, STAHL, TINTE_RAND)
    schott(r, SCHLEUSE, KAMMER, BREIT, LUKE, dicke=0.14)
    warnstreifen(r)
    # Lager
    raumhaut(r, BREIT, SCHLEUSE, LAGER, SIGNAL_DUNKEL)
    bodenplatten(r, BREIT, SCHLEUSE, LAGER, TINTE_RAND)
    # Zum Wohnraum hin ist es offen. Nur eine Rippe des Rumpfs und eine flache Leiste im Boden zeigen, wo das Lager aufhört.
    spant(r, BREIT, LAGER)
    r.kasten((-BREIT + 0.12, BREIT - 0.12), (-0.02, 0.006), (LAGER - 0.05, LAGER + 0.05), TINTE_RAND, 0.005, "y- x- x+")
    # Gemeinschaftsbereich mit dem großen Fenster rechts
    h, v, u, o = FENSTER_WOHNEN
    raumhaut(r, BREIT, LAGER, h, MOOS)
    raumhaut(r, BREIT, h, v, MOOS, rechts=((0, 1), (0, 0.16, 0.92, u, o), ((0, 3),)))
    raumhaut(r, BREIT, v, WOHNEN, MOOS)
    fensterrahmen(r, 1, BREIT, h - 0.1, v + 0.1, u, o, False)
    bodenplatten(r, BREIT, LAGER, WOHNEN, BLECH)
    spant(r, BREIT, h)
    spant(r, BREIT, v)
    # Kabinen: Die Lampen hängen über dem Gang und in der Mitte jeder Kammer.
    kanal = ((-2.15, -1.8), (-0.2, 0.2), (1.8, 2.15))
    h, v, u, o = FENSTER_KABINE
    wand = ((0, (QUERWAND - h) / 2.35, (QUERWAND - v) / 2.35, 1), (0, 0.16, u, o, KNICK), ((1, 2),))
    raumhaut(r, BREIT, WOHNEN, QUERWAND, LUFT, kanal, staerke=3.0)
    raumhaut(r, BREIT, QUERWAND, KABINEN, LUFT, kanal, wand, wand, staerke=3.0)
    bodenplatten(r, BREIT, WOHNEN, KABINEN, BLECH)
    eng = [(0.95, 0), (0.95, 1.8), (0.6, 2.15), (-0.6, 2.15), (-0.95, 1.8), (-0.95, 0)]
    schott(r, WOHNEN, BREIT, BREIT, eng)
    schott(r, KABINEN, BREIT, SCHMAL, eng, rahmen=LUFT_TIEF)
    an_trennwaenden_teilen(r)
    for s in (-1, 1):
        fensterrahmen(r, s, BREIT, h, v, u, o)
        querwand(r, QUERWAND, s, 1 + WANDDICKE / 2, WANDDICKE)
        trennwand(r, "x", s, KABINEN + 0.12, WOHNEN - 0.12, DURCHGAENGE[s], dicke=WANDDICKE, stoss=(s, QUERWAND - WANDDICKE / 2, QUERWAND + WANDDICKE / 2))
    # Brücke
    h, v, u, o = FENSTER_BRUECKE
    schmal = ((-1.4, -1.1), (1.1, 1.4))
    raumhaut(r, SCHMAL, KABINEN, h, LUFT_TIEF, schmal, staerke=1.6)
    fenster = ((0, 1), (0, 0.16, 0.92, u, o), ((0, 3),))
    raumhaut(r, SCHMAL, h, v, LUFT_TIEF, schmal, fenster, fenster, staerke=1.6)
    raumhaut(r, SCHMAL, v, BUG, LUFT_TIEF, (), staerke=0)
    for s in (-1, 1):
        fensterrahmen(r, s, SCHMAL, h - 0.1, v + 0.1, u, o, False)
    bodenplatten(r, SCHMAL, KABINEN, BUG, TINTE_RAND)
    spant(r, SCHMAL, h)
    spant(r, SCHMAL, v)
    # Vordere Wand rund um die Scheibe
    w = umriss(SCHMAL)
    for i in range(5):
        q = [(*SCHEIBE[i], BUG), (*w[i], BUG), (*w[i + 1], BUG), (*SCHEIBE[i + 1], BUG)]
        r.tafel(q, TINTE_HELL, 1, 2 if i == 2 else 1, zu=(q[0][0], 1.5, 0))
    r.tafel([(*w[5], BUG), (*w[0], BUG), (*SCHEIBE[0], BUG), (*SCHEIBE[5], BUG)], TINTE_HELL, 4, 1, zu=(0, 0.5, 0))
    r.sperre((-SCHMAL, SCHMAL), (0, DECKE), (BUG - 0.16, BUG))
    # Das Schott am Heck
    schott(r, HECK, None, KAMMER, LUKE, dicke=0.04, rahmen=TINTE_RAND)
    # Schwelle und Laibung der äußeren Tür. Ab der Tür gehören sie zur Außenhaut (rumpf).
    r.kasten((-0.6, 0.6), (-0.16, 0), (HECK, AUSSENTUER), TINTE_RAND, 0, "x- x+ y- z- z+")
    for i in range(5):
        p, q = LUKE[i], LUKE[i + 1]
        r.viereck([(*p, HECK), (*q, HECK), (*q, AUSSENTUER), (*p, AUSSENTUER)], TINTE_RAND, zu=(0, 1, HECK))
    # Kollision: Boden, Wände, Decke
    r.sperre((-3.4, 3.4), (-0.3, 0), (BUG - 0.2, HECK + 0.2))
    r.sperre((-3.4, 3.4), (DECKE, DECKE + 0.2), (BUG - 0.2, HECK + 0.2))
    for s in (-1, 1):
        for halb, a, b in ((KAMMER, SCHLEUSE, HECK), (BREIT, KABINEN, SCHLEUSE), (SCHMAL, BUG, KABINEN)):
            r.sperre((s * halb, s * (halb + 0.2)), (0, DECKE), (a, b))
            schraege = [(s * halb, KNICK), (s * (halb + 0.2), KNICK), (s * (halb + 0.2), DECKE), (s * (halb - SCHRAEGE), DECKE)]
            r.fest.koerper(drei(schraege, a), drei(schraege, b), PAPIER, None)
        r.sperre((s * 0.6, s * BREIT), (0, DECKE), (HECK, HECK + 0.2))
    r.sperre((-0.6, 0.6), (2.1, DECKE), (HECK, HECK + 0.2))
    return r


LINKS, RECHTS = -90, 90


# Von der Wand der Schleuse bis zu dieser Stelle laufen Kabelkanal und Rohre an der Decke des Lagers. Dort enden sie im Verteiler.
ROHRE = (SCHLEUSE - 0.096, LAGER + 0.36)


def rohre():
    """Alle Rohre im Lager. Wo eines auf eine Wand trifft, sitzt eine Muffe.

    Wie das Werkzeug bekommen sie ihr Licht für sich, sonst liegen dunkle Flecken auf der Decke.
    """
    r = Raum()

    def muffe(x, y, z, seite, radius):
        r.drehkoerper([(radius + 0.022, 0), (radius + 0.022, 0.016), (radius + 0.016, 0.022), (0, 0.022)], (0, 0, 0), TINTE_RAND, 8, (drehmatrix("x", -90 * seite), (x, y, z)))

    hinten, vorn = ROHRE
    for x, ton in ((-0.42, STAHL), (-0.54, SIGNAL_DUNKEL), (0.42, STAHL), (0.54, TINTE)):
        y = DECKE - 0.082
        r.rohr([(x, y, hinten), (x, y, vorn)], 0.03, ton, 8, 0.7)
        muffe(x, y, hinten, 1, 0.03)
        muffe(x, y, vorn, -1, 0.03)
    # Schellen halten je zwei Rohre an der Decke.
    n = round((hinten - vorn) / 1.2)
    for i in range(n):
        z = hinten - (i + 0.5) * (hinten - vorn) / n + 0.2
        for s in (-1, 1):
            r.kasten(sorted((s * 0.37, s * 0.59)), (DECKE - 0.12, DECKE - 0.026), (z - 0.02, z + 0.02), TINTE_RAND, 0.006, "y+")
    # Links oben an der Schräge läuft ein Bündel bis zur Rippe.
    vorn = LAGER + 0.1
    rohrbuendel(r, hinten, vorn, -1, BREIT)
    for k in range(3):
        for z, seite in ((hinten, 1), (vorn, -1)):
            muffe(-(BREIT - 0.108 - k * 0.11), KNICK + 0.012 + k * 0.11, z, seite, 0.036 - k * 0.006)
    return r


def kammer():
    """Was in der Schleuse an den Wänden sitzt: Luftdüsen, zwei Sauerstoffflaschen und der Monitor für den Druck.

    Das Bild auf dem Monitor zeichnet das Spiel (skripte/druckanzeige.gd). In der Mitte bleibt alles frei.
    """
    r = Raum()
    wand = KAMMER - 0.025
    for s in (-1, 1):
        for z in DUESEN:
            aussen_ = "x+" if s > 0 else "x-"
            r.kasten(sorted((s * wand, s * (wand - 0.03))), (0.3, 0.54), (z - 0.1, z + 0.1), STAHL, 0.01, aussen_)
            r.drehkoerper([(0.055, 0), (0.05, 0.05), (0.032, 0.05), (0.028, 0.01), (0, 0.01)], (0, 0, 0), [TINTE_RAND, STAHL, TINTE_RAND, TINTE], 10,
                          (drehmatrix("z", 90 * s), (s * (wand - 0.03), 0.42, z)))
            x = wand - 0.045
            r.rohr([(s * x, 0.54, z), (s * x, KNICK + 0.02, z)], 0.022, SIGNAL_DUNKEL if z > 3.5 else STAHL, 8, 0.4)
            for y in (0.8, 1.5):
                r.kasten(sorted((s * wand, s * (x - 0.03))), (y - 0.02, y + 0.02), (z - 0.035, z + 0.035), TINTE_RAND, 0.006, aussen_)
    # Rechts hängen zwei Flaschen in einem Halter.
    m = (HECK + SCHLEUSE) / 2
    r.kasten((wand - 0.03, wand), (0.62, 1.5), (m - 0.26, m + 0.26), TINTE_HELL, 0.012, "x+")
    for z, ton in ((m - 0.12, LUFT_TIEF), (m + 0.12, PAPIER_MATT)):
        flasche = [(0, 0), (0.06, 0), (0.085, 0.025), (0.085, 0.62), (0.06, 0.68), (0.025, 0.7), (0.025, 0.75), (0.035, 0.75), (0.035, 0.78), (0, 0.78)]
        r.drehkoerper(flasche, (wand - 0.12, 0.66, z), [ton, abgewetzt(ton), ton, abgewetzt(ton), ton, STAHL, SIGNAL, SIGNAL, SIGNAL], 12)
    for y in (0.8, 1.16):
        r.kasten((wand - 0.213, wand - 0.03), (y, y + 0.045), (m - 0.225, m + 0.225), SIGNAL, 0.01, "x+")
    r.kasten((wand - 0.2, wand - 0.03), (0.62, 0.66), (m - 0.225, m + 0.225), TINTE_RAND, 0.01, "x+")
    r.sperre((wand - 0.22, KAMMER), (0.6, 1.5), (m - 0.26, m + 0.26))
    # Links der Monitor in einem flachen Kasten, darunter ein Handlauf
    b, h, (x, y, z) = MONITOR
    r.kasten((-wand, x - 0.012), (y - h / 2 - 0.05, y + h / 2 + 0.05), (z - b / 2 - 0.05, z + b / 2 + 0.05), TINTE_RAND, 0.012, "x-")
    r.kasten((x - 0.012, x - 0.004), (y - h / 2 - 0.012, y + h / 2 + 0.012), (z - b / 2 - 0.012, z + b / 2 + 0.012), TINTE, 0.003, "x-")
    r.rohr([(-wand, 0.98, z - 0.4), (-wand + 0.075, 0.98, z - 0.4), (-wand + 0.075, 0.98, z + 0.4), (-wand, 0.98, z + 0.4)], 0.018, SIGNAL, 8, 0.4)
    return r


# In der Schleuse: wo die Luftdüsen sitzen (z) und das Bild des Monitors (Breite, Höhe, Mitte). Dieselben Zahlen stehen in szenen/innenraum.tscn.
DUESEN = (2.86, 4.24)
MONITOR = (0.52, 0.36, (-1.535, 1.5, 3.55))


def umkleide():
    """Die Verkleidung um den Kleiderschrank. Sie füllt die Nische zwischen den Wänden, so ist er eingebaut. Nullpunkt wie beim Schrank."""
    r = Raum()
    x, vorn = 0.714, (-0.5, -0.48)
    for s in (-1, 1):
        # Ein Stück in die Seitenwand des Schranks hinein, sonst bliebe daneben ein schwarzer Spalt.
        r.kasten((s * 0.59, s * x), (0, 2.14), vorn, PAPIER_MATT, 0.006, "y- y+ z+")
    r.kasten((-x, x), (2.14, 2.625), vorn, PAPIER_MATT, 0.006, "y- z+")
    r.sperre((-x, x), (0, DECKE), (-0.5, 0.29))
    return r


def haken():
    """Eine Leiste mit Haken, an zweien hängt ein Handtuch."""
    r = Raum()
    r.kasten((-0.22, 0.22), (1.6, 1.68), (-0.02, 0), HOLZ_HELL, 0.006, "z+")
    for i in range(4):
        x = -0.165 + i * 0.11
        r.zylinder((x, 1.635, -0.075), 0.009, 0.056, STAHL, 6, 0.001, achse="z")
        r.zylinder((x, 1.635, -0.085), 0.016, 0.012, STAHL, 8, 0.003, achse="z")
    r.kasten((-0.12, 0.0), (1.12, 1.63), (-0.062, -0.03), LUFT_TIEF, 0.012)
    r.kasten((-0.126, 0.006), (1.2, 1.24), (-0.068, -0.024), PAPIER_MATT, 0.004)
    return r


def einrichtung():
    r = Raum()
    r.einfuegen(kammer())
    # Lager: Mitte der Decke mit Kabelkanal, vorn endet er mit den Rohren im Verteiler
    hinten, vorn = ROHRE
    r.kasten((-0.3, 0.3), (DECKE - 0.14, DECKE), (vorn, hinten), TINTE_HELL, 0.03, "y+ z- z+")
    n = round((hinten - vorn) / 0.95)
    for i in range(n):
        z = hinten - (i + 0.5) * (hinten - vorn) / n
        r.kasten((-0.34, 0.34), (DECKE - 0.17, DECKE), (z - 0.05, z + 0.05), SIGNAL, 0.015, "y+")
    r.kasten((-0.66, 0.66), (DECKE - 0.2, DECKE), (LAGER + 0.13, vorn), TINTE_RAND, 0.025, "y+")
    for x in (-0.45, 0.0, 0.45):
        r.kasten((x - 0.15, x + 0.15), (DECKE - 0.212, DECKE - 0.198), (LAGER + 0.18, vorn - 0.05), BLECH, 0.006, "y+")
    r.einfuegen(regal(3.72), LINKS, (-BREIT + 0.05, 0, -0.355))
    r.einfuegen(fass(LUFT_TIEF, 0.86, 0.27), 0, (-BREIT + 0.335, 0, 2.4))
    r.einfuegen(fass(SIGNAL_DUNKEL, 0.7, 0.24), 0, (-BREIT + 0.87, 0, 2.39))
    r.sperre((-BREIT, -BREIT + 1.12), (0, 0.8), (1.83, 2.43))
    r.einfuegen(generator(), RECHTS, (BREIT - 0.05, 0, 1.69))
    # Neben der Werkbank ein paar Kisten
    r.einfuegen(kiste(0.6, 0.46, 0.5, MOOS_TIEF), RECHTS + 4, (BREIT - 0.08, 0, -0.28))
    r.einfuegen(kiste(0.42, 0.32, 0.4, PAPIER_MATT, SIGNAL), RECHTS - 7, (BREIT - 0.12, 0.47, -0.26))
    r.sperre((BREIT - 0.6, BREIT), (0, 0.8), (-0.6, 0.04))
    # Gemeinschaftsbereich
    r.einfuegen(kueche(), LINKS, (-BREIT + 0.03, 0, -4.5))
    r.einfuegen(essplatz(), RECHTS, (BREIT - 0.03, 0, -4.5))
    r.kasten((-0.62, 0.62), (0, 0.014), (-6.0, -3.0), STOFF, 0.006, "y-")
    for z in (-5.86, -3.14):
        r.kasten((-0.6, 0.6), (0.014, 0.019), (z - 0.03, z + 0.03), PAPIER_MATT, 0, "y-")
    # Kabinen
    for s, drehung, farben, kreis in ((-1, LINKS, BETTDECKEN[:2], K_KISSEN), (1, RECHTS, BETTDECKEN[2:], K_KISSEN + 2)):
        r.einfuegen(kojen(*farben, kreis), drehung, (s * (BREIT - 0.028), 0, -9.39), spiegeln=s < 0)
    r.einfuegen(spind(LUFT_TIEF), 180, (-1.62, 0, KABINEN + 0.15))
    r.einfuegen(spind(MOOS_TIEF), 180, (1.62, 0, KABINEN + 0.15))
    # Bad und Umkleide
    r.einfuegen(bad(), 180, (-1.78, 0, -8.172))
    r.einfuegen(toilette(), LINKS, (-BREIT + 0.028, 0, -7.25))
    r.einfuegen(umkleide(), *PLATZ_SCHRANK)
    r.einfuegen(haken(), 180, (1.6, 0, -8.175))
    # Brücke
    r.einfuegen(pult(), 0, (0, 0, BUG + 0.02))
    r.einfuegen(sitzschiene(), *PLATZ_SITZ)
    for s, drehung in ((-1, LINKS), (1, RECHTS)):
        r.einfuegen(station(), drehung, (s * (SCHMAL - 0.028), 0, -12.62))
        r.einfuegen(sitz(), drehung - s * 14, (s * 1.28, 0, -12.45))
        # Schmaler als der Sitz selbst. So kommt man zwischen den Sitzen hindurch bis nach vorn.
        r.sperre((s * 1.08, s * 1.5), (0, 1.0), (-12.67, -12.23))
    r.einfuegen(tafel_oben(), 0, (0, 0, -13.3))
    return r


# --- Außen ------------------------------------------------------------------------------------------------------

def aussenhaut(r, halb, stellen, zeilen=(-0.12, 0.4, 0.5, 1.0, 1.9, 1.98), rechts=(), links=()):
    """Die Haut zwischen mehreren Stellen entlang z. rechts und links sind ausgelassene Felder (Spalte, Zeile) für Fenster."""
    p = aussen(halb)
    hinten, vorn = stellen[0], stellen[-1]
    s = [(hinten - z) / (hinten - vorn) for z in stellen]
    mitte = np.array([0, 1.2, (hinten + vorn) / 2])

    def flicken(ton):
        """Hier und da sitzt eine Platte in anderer Farbe, als wäre sie einmal ersetzt worden."""
        w = wuerfel.random()
        return RUMPF_HELL if w < 0.1 else RUMPF_TIEF if w < 0.35 else ton

    toene = [BLECH, SIGNAL] + [RUMPF] * (len(zeilen) - 4) + [TINTE_RAND]
    for i in range(8):
        a, b = p[i], p[(i + 1) % 8]
        weg = np.array([(a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 1.2, 0])
        q = [(*a, hinten), (*a, vorn), (*b, vorn), (*b, hinten)]
        zu = mitte + weg * 9
        if i in (1, 5):
            z = [(v + 0.12) / 2.1 for v in zeilen]
            if i == 5:
                q = [q[3], q[2], q[1], q[0]]
            r.tafel(q, lambda k, j: toene[j] if j < 2 or j == len(toene) - 1 else flicken(toene[j]), s, z, ohne=rechts if i == 1 else links, zu=zu)
        elif i in (0, 6, 7):
            r.tafel(q, TINTE_HELL, s, 1 if i != 7 else 3, zu=zu)
        else:
            r.tafel(q, lambda k, j: flicken(RUMPF), s, 1 if i != 3 else (0, 0.5 - 0.5 / (2 * p[2 + 1][0]) - 0.05, 0.5 + 0.5 / (2 * p[2 + 1][0]) + 0.05, 1), zu=zu)


def nase(r):
    """Der Bug vor der Frontscheibe. Man sieht ihn auch vom Pilotensitz aus."""
    def schnitt(z, halb, unten, tief, hoch, oben):
        rechts = [(halb * 0.68, unten), (halb, tief), (halb, hoch), (halb * 0.82, oben)]
        return drei(rechts + [(-x, y) for x, y in rechts[::-1]], z)

    s = [schnitt(BUG - 0.16, 2.8, -0.62, -0.12, 0.5, 0.88), schnitt(-15.75, 2.42, -0.54, -0.1, 0.42, 0.75),
         schnitt(-16.85, 1.75, -0.4, -0.05, 0.3, 0.55), schnitt(-17.6, 1.0, -0.22, 0.0, 0.2, 0.36)]
    for a, b in zip(s[:-1], s[1:]):
        mitte = (a.mean(0) + b.mean(0)) / 2
        for i in range(8):
            j = (i + 1) % 8
            q = [a[i], b[i], b[j], a[j]]
            zu = mitte + ((a[i] + a[j]) / 2 - a.mean(0)) * [9, 9, 0]
            ton, zeilen = (TINTE_HELL, 1) if i in (0, 6, 7) else (RUMPF, 1)
            if i == 3:
                zeilen = (0, 0.42, 0.58, 1)
            r.tafel(q, lambda k, n, ton=ton, i=i: SIGNAL if i == 3 and n == 1 else ton, 1, zeilen, zu=zu)
    # Die Spitze mit Sensoren
    r.koerper(s[-1], s[-1] * [0.8, 0.8, 1] + [0, 0.01, -0.16], TINTE_RAND)
    r.zylinder((0.35, 0.08, -17.92), 0.09, 0.2, RUMPF_HELL, 10, 0.02, achse="z")
    r.zylinder((-0.3, 0.1, -17.88), 0.13, 0.16, TINTE, 12, 0.02, achse="z")
    r.zylinder((-0.3, 0.1, -17.885), 0.09, 0.02, LUFT_TIEF, 12, 0.004, achse="z", leuchten=(0, 0.5))


def ans_heck(r):
    """Schiebt ein Teil, das für die alte Heckwand gebaut ist, an die neue (HINTEN)."""
    for bau in (r, r.fest):
        bau.ecken = [e + [0, 0, HINTEN] for e in bau.ecken]
    r.lampen = [{**l, "ort": l["ort"] + [0, 0, HINTEN]} for l in r.lampen]
    return r


def fluegel(farbe=RUMPF):
    """Der rechte Flügel mit einer hochgestellten Spitze."""
    r = Raum()

    def schnitt(x, vorn, hinten, dicke, y=0.32):
        return np.array([(x, y, vorn - 0.28), (x, y + dicke, vorn), (x, y + dicke, hinten), (x, y, hinten + 0.18), (x, y - dicke, hinten), (x, y - dicke, vorn)], float)

    stellen = [schnitt(3.46, -0.75, 2.35, 0.17), schnitt(4.6, -0.25, 2.4, 0.14), schnitt(5.7, 0.25, 2.45, 0.11), schnitt(6.72, 0.7, 2.5, 0.08)]
    for k, (a, b) in enumerate(zip(stellen[:-1], stellen[1:])):
        oben, unten = (0, 9, 0), (0, -9, 0)
        ton = lambda i, j, k=k: SIGNAL if k == 2 and i == 0 else TINTE_RAND if i == 2 else farbe
        r.tafel([a[1], a[2], b[2], b[1]], ton, (0, 0.3, 0.76, 1), 1, zu=(5, 9, 1))
        r.tafel([a[5], a[4], b[4], b[5]], lambda i, j: BLECH, (0, 0.3, 0.76, 1), 1, zu=(5, -9, 1))
        for i, j, s, f in ((0, 1, oben, RUMPF_HELL), (5, 0, unten, RUMPF_HELL), (2, 3, oben, TINTE_RAND), (3, 4, unten, TINTE_RAND)):
            r.viereck([a[i], a[j], b[j], b[i]], f, zu=(5, s[1], -9 if i in (0, 5) else 9))
    r.koerper([(6.72, 0.2, 0.55), (6.72, 0.45, 0.75), (6.72, 0.45, 2.45), (6.72, 0.2, 2.68)], [(6.82, 0.2, 0.55), (6.82, 0.45, 0.75), (6.82, 0.45, 2.45), (6.82, 0.2, 2.68)], TINTE_RAND)
    r.koerper([(6.735, 0.45, 1.0), (6.86, 0.45, 1.0), (6.86, 0.45, 2.5), (6.735, 0.45, 2.5)], [(6.84, 1.25, 1.75), (6.92, 1.25, 1.75), (6.92, 1.25, 2.72), (6.84, 1.25, 2.72)], SIGNAL)
    r.kasten((6.84, 6.92), (1.25, 1.29), (1.8, 2.7), RUMPF, 0.01, "y-")
    r.zylinder((6.83, 0.32, 0.62), 0.045, 0.1, SIGNAL, 8, 0.01, leuchten=(1.8, 0))
    # Zwei Klappengelenke unten
    for x in (4.3, 5.6):
        r.kasten((x - 0.05, x + 0.05), (0.1, 0.24), (1.75, 2.62), RUMPF_HELL, 0.02)
    return ans_heck(r)


def triebwerk():
    r = Raum()
    l = (drehmatrix("x", 90), (2.1, 1.35, 0))
    profil = [(0.0, 2.92), (0.9, 2.92), (0.98, 3.0), (1.04, 3.3), (1.06, 3.48), (1.1, 3.5), (1.1, 3.78), (1.06, 3.8), (0.98, 4.1), (0.8, 4.56), (0.8, 4.62), (0.86, 4.68), (0.98, 5.24), (0.96, 5.3), (0.9, 5.3), (0.74, 4.9), (0.0, 4.86)]
    toene = [TINTE_RAND, abgewetzt(RUMPF), RUMPF, RUMPF, abgewetzt(SIGNAL), SIGNAL, abgewetzt(SIGNAL), RUMPF_TIEF, RUMPF_HELL, TINTE_RAND, TINTE_RAND, BLECH, abgewetzt(BLECH), abgewetzt(BLECH), TINTE, TINTE]
    r.drehkoerper(profil, (0, 0, 0), toene, 16, l)
    r.drehkoerper([(0.5, 4.88), (0.34, 5.02), (0, 5.12)], (0, 0, 0), [LUFT_TIEF, LUFT], 12, l, (0, 0.9))
    for k in range(8):
        w = k * np.pi / 4 + np.pi / 16
        lage = (drehmatrix("z", np.degrees(w)), (2.1, 1.35, 0))
        r.kasten((0.88, 1.06), (-0.035, 0.035), (3.86, 4.5), TINTE_RAND, 0.015, lage=lage)
        r.kasten((0.86, 1.01), (-0.03, 0.03), (4.72, 5.2), TINTE_RAND, 0.012, lage=lage)
    for s in (-1, 1):
        r.rohr([(2.1 + s * 0.5, 2.3, 3.05), (2.1 + s * 0.52, 2.42, 3.3), (2.1 + s * 0.52, 2.42, 3.95), (2.1 + s * 0.4, 2.16, 4.4)], 0.045, SIGNAL_DUNKEL if s > 0 else RUMPF_HELL)
    r.kasten((1.75, 2.45), (2.36, 2.52), (3.4, 3.9), BLECH, 0.03)
    return ans_heck(r)


def tank():
    r = Raum()
    l = (drehmatrix("x", 90), (-2.1, 1.35, 0))
    profil = [(0.0, 2.88), (0.36, 2.9), (0.6, 3.0), (0.72, 3.16), (0.72, 3.4), (0.75, 3.42), (0.75, 3.5), (0.72, 3.52), (0.72, 4.14), (0.75, 4.16), (0.75, 4.24), (0.72, 4.26), (0.72, 4.5), (0.6, 4.66), (0.36, 4.76), (0.0, 4.78)]
    toene = [RUMPF_TIEF, RUMPF_TIEF, RUMPF_TIEF, RUMPF, abgewetzt(RUMPF_HELL), RUMPF_HELL, abgewetzt(RUMPF_HELL), LUFT_TIEF, abgewetzt(RUMPF_HELL), RUMPF_HELL, abgewetzt(RUMPF_HELL), RUMPF, RUMPF_TIEF, RUMPF_TIEF, RUMPF_TIEF]
    r.drehkoerper(profil, (0, 0, 0), toene, 16, l)
    r.zylinder((-2.1, 1.35, 4.76), 0.14, 0.12, SIGNAL, 10, 0.02, achse="z")
    r.zylinder((-2.1, 2.05, 3.83), 0.1, 0.12, TINTE_RAND, 10, 0.02)
    r.rohr([(-2.1, 2.16, 3.83), (-2.1, 2.3, 3.7), (-2.1, 2.3, 3.1), (-2.1, 2.1, 2.92)], 0.04, SIGNAL_DUNKEL)
    for s in (-1, 1):
        r.kasten((-2.1 + s * 0.3 - 0.05, -2.1 + s * 0.3 + 0.05), (0.52, 0.8), (3.2, 4.46), TINTE_RAND, 0.02)
    return ans_heck(r)


def antenne():
    r = Raum()
    x, y, z = -1.1, 3.34, -3.0
    r.zylinder((x, y, z), 0.3, 0.1, TINTE_RAND, 12, 0.02)
    r.zylinder((x, y + 0.1, z), 0.1, 0.42, RUMPF_HELL, 10, 0.015, 0.08)
    r.kasten((x - 0.16, x + 0.16), (y + 0.48, y + 0.66), (z - 0.12, z + 0.12), SIGNAL, 0.03)
    # Die Schüssel schaut schräg nach oben und hinten.
    l = (drehmatrix("y", 24) @ drehmatrix("x", 52), (x, y + 0.72, z))
    schale = [(0.1, 0.02), (0.36, 0.08), (0.62, 0.22), (0.8, 0.42)]
    r.drehkoerper([(0, 0.0)] + schale, (0, 0, 0), RUMPF_HELL, 18, l)
    r.drehkoerper([(a, h + 0.03) for a, h in schale[::-1]] + [(0, 0.05)], (0, 0, 0), RUMPF, 18, l)
    r.drehkoerper([(0.8, 0.42), (0.835, 0.43), (0.835, 0.46), (0.8, 0.45)], (0, 0, 0), SIGNAL, 18, l)
    for k in range(3):
        w = k * 2 * np.pi / 3
        r.rohr(versetzen(np.array([(np.cos(w) * 0.62, 0.25, np.sin(w) * 0.62), (0, 0.72, 0)]), l), 0.014, TINTE_RAND, 6)
    r.drehkoerper([(0, 0.68), (0.06, 0.7), (0.06, 0.78), (0, 0.82)], (0, 0, 0), SIGNAL, 10, l)
    return r


def heckflosse():
    r = Raum()
    unten, oben = [(0.5, 3.4), (2.5, 3.4)], [(1.75, 5.05), (2.78, 5.05)]
    dick = (0.11, 0.06)
    for s in (-1, 1):
        q = [(s * dick[0], unten[0][1], unten[0][0]), (s * dick[0], unten[1][1], unten[1][0]), (s * dick[1], oben[1][1], oben[1][0]), (s * dick[1], oben[0][1], oben[0][0])]
        r.tafel(q, lambda i, j: RUMPF_TIEF if i == 1 else SIGNAL if j < 2 else RUMPF, (0, 0.72, 1), (0, 0.36, 0.7, 1), dicke=0.015, zu=(s * 9, 4, 2))
    v = [np.array([(x, unten[k][1], unten[k][0]), (x, oben[k][1], oben[k][0])]) for k in (0, 1) for x in (0,)]
    for k, weg in ((0, -0.12), (1, 0.08)):
        for s in (-1, 1):
            r.viereck([(s * dick[0], unten[k][1], unten[k][0]), (s * dick[1], oben[k][1], oben[k][0]), v[k][1] + [0, 0, weg], v[k][0] + [0, 0, weg]], RUMPF_HELL if k == 0 else TINTE_RAND, zu=(s * 9, 4, -9 if k == 0 else 12))
    r.kasten((-0.12, 0.12), (5.03, 5.17), (1.62, 2.9), TINTE_RAND, 0.04)
    r.zylinder((0, 5.1, 2.88), 0.04, 0.09, SIGNAL, 8, 0.01, achse="z", leuchten=(1.8, 0))
    r.kasten((-0.17, 0.17), (3.36, 3.46), (0.42, 2.6), RUMPF_HELL, 0.025)
    return ans_heck(r)


def cockpitscheibe():
    """Der Rahmen und das Glas der Frontscheibe."""
    r, glas = Raum(), Bau()
    z = BUG - 0.17
    m = SCHEIBE.mean(0)
    innen = m + (SCHEIBE - m) * [0.955, 0.92]
    ring_ = lambda p: list(map(tuple, p)) + [tuple(p[0])]
    a, b, c = ring_(innen), ring_(m + (SCHEIBE - m) * [0.963, 0.935]), ring_(m + (SCHEIBE - m) * 0.998)
    ring(r, a, b, c, z, 0.12, TINTE_RAND, 0.015)
    for p, q in zip(np.array(c[:-1]), np.array(c[1:])):
        r.viereck([(*p, z - 0.06), (*q, z - 0.06), (*q, z + 0.06), (*p, z + 0.06)], TINTE_RAND, zu=(*(m + ((p + q) / 2 - m) * 20), z))
    for x in (-0.95, 0.95):
        r.kasten((x - 0.03, x + 0.03), (innen[0][1], innen[2][1] + 0.005), (z - 0.045, z + 0.045), TINTE_RAND, 0.012, "y- y+")
    scheibe(glas, [(*p, z) for p in innen])
    return r, glas


def scheibe(glas, punkte):
    """Eine dünne Glasfläche. Ihr Material ist von beiden Seiten zu sehen, deshalb reicht eine Lage."""
    p = np.array(punkte, float)
    glas.dazu([[p[0], p[i], p[i + 1]] for i in range(1, len(p) - 1)], LUFT, fein=None)


def fensterglas():
    glas = Bau()
    for seite, halb, (h, v, u, o) in ((1, BREIT, FENSTER_WOHNEN), (1, SCHMAL, FENSTER_BRUECKE), (-1, SCHMAL, FENSTER_BRUECKE), (1, BREIT, FENSTER_KABINE), (-1, BREIT, FENSTER_KABINE)):
        x = seite * (halb + 0.17)
        scheibe(glas, [(x, u, h), (x, u, v), (x, o, v), (x, o, h)])
    return glas


def klappe(seite, haelfte):
    """Eine Seite der äußeren Schleusentür, seite 1 ist rechts. Beide zusammen füllen den Durchgang LUKE, jede fährt zur Seite in die Wand.

    haelfte 1 ist die Hälfte, die man von außen sieht, -1 die innere. Sie bekommen verschiedenes Licht und sind deshalb eigene Modelle.
    """
    r = Raum()
    s, n = seite, haelfte
    z, zz = AUSSENTUER, AUSSENTUER + n * 0.045
    p = [(s * 0.004, -0.004), (s * 0.592, -0.004), (s * 0.592, 1.796), (s * 0.296, 2.088), (s * 0.004, 2.088)]
    r.koerper(drei(p, z), drei(p, zz), TINTE_RAND, 0.4, deckel=False)
    if s > 0:
        # Die Dichtung in der Mitte. Sie steckt in der linken Hälfte, so sieht man durch die Fuge nicht hinaus.
        r.kasten((-0.02, 0.01), (-0.004, 2.08), sorted((z, z + n * 0.012)), TINTE, 0, "z+" if n < 0 else "z-")
    zu = (s * 0.3, 1, zz + n * 9)
    for i in range(1, 4):
        d = np.array([[(*p[0], zz), (*p[i], zz), (*p[i + 1], zz)]])
        r.dazu(d if normalen(d)[0][0, 2] * n > 0 else d[:, ::-1], TINTE_RAND, fein=0.4)
    for u, o, ton in ((0.05, 0.62, RUMPF_HELL), (0.62, 0.8, SIGNAL), (0.8, 1.76, RUMPF_HELL)):
        r.tafel([(p[0][0], u, zz), (p[1][0], u, zz), (p[1][0], o, zz), (p[0][0], o, zz)], ton, 1, 1, rand=0.02, dicke=0.012, fuge=None, zu=zu)
    # Ein schmales Leuchtfeld, daneben der Griff. Innen brennt es zusammen mit der Lampe der Schleuse.
    weg = "z+" if n < 0 else "z-"
    r.kasten(sorted((s * 0.3, s * 0.44)), (1.1, 1.6), sorted((zz + n * 0.01, zz + n * 0.024)), LUFT_TIEF, 0.004, weg, leuchten=(0.9, 0) if n < 0 else (0, 0.7))
    r.kasten(sorted((s * 0.05, s * 0.09)), (0.95, 1.3), sorted((zz + n * 0.01, zz + n * 0.04)), SIGNAL, 0.008, weg)
    return r


# Hier steht die äußere Tür (z).
AUSSENTUER = SCHLEUSE + 2.21


def fensterklappe(seite, z, dicke, farbe, band):
    """Eine Hälfte der inneren Schleusentür. Durch ihr Fenster sieht man, wie es in der Schleuse steht. Gibt Tür und Glas zurück."""
    r, glas = Raum(), Bau()
    s = seite
    a, b, u, o = 0.2, 0.48, 1.16, 1.66
    v, h = z - dicke / 2, z + dicke / 2
    stuecke = [[(0.004, -0.004), (0.592, -0.004), (0.592, u), (0.004, u)], [(0.004, u), (a, u), (a, o), (0.004, o)], [(b, u), (0.592, u), (0.592, o), (b, o)],
               [(0.004, o), (0.592, o), (0.592, 1.796), (0.296, 2.088), (0.004, 2.088)]]
    for stueck in stuecke:
        punkte = [(s * x, y) for x, y in stueck]
        r.koerper(drei(punkte, v), drei(punkte, h), TINTE_RAND, 0.4)
    if s > 0:
        r.kasten((-0.02, 0.01), (-0.004, 2.08), (z - 0.012, z + 0.012), TINTE, 0)
    for zz, n in ((v, -1), (h, 1)):
        zu = (s * 0.3, 1, zz + n * 9)
        for unten, oben, ton in ((0.05, 0.62, farbe), (0.62, 0.8, band), (0.8, 1.08, farbe)):
            r.tafel([(s * 0.004, unten, zz), (s * 0.592, unten, zz), (s * 0.592, oben, zz), (s * 0.004, oben, zz)], ton, 1, 1, rand=0.02, dicke=0.012, fuge=None, zu=zu)
        # Rahmen um das Fenster und der Griff
        tiefe, weg = sorted((zz - n * 0.004, zz + n * 0.016)), "z+" if n < 0 else "z-"
        for x in ((a - 0.045, a + 0.006), (b - 0.006, b + 0.045)):
            r.kasten(sorted((s * x[0], s * x[1])), (u - 0.045, o + 0.045), tiefe, SIGNAL, 0.004, weg)
        for y in ((u - 0.045, u + 0.006), (o - 0.006, o + 0.045)):
            r.kasten(sorted((s * (a + 0.006), s * (b - 0.006))), y, tiefe, SIGNAL, 0.004, weg + " x- x+")
        r.kasten(sorted((s * 0.05, s * 0.09)), (0.95, 1.3), sorted((zz + n * 0.01, zz + n * 0.04)), TINTE_RAND, 0.008, weg)
    scheibe(glas, [(s * a, u, z), (s * b, u, z), (s * b, o, z), (s * a, o, z)])
    return r, glas


def tuer():
    """Die Schiebetür zum Bad. Ihre Mitte ist der Nullpunkt."""
    r = Raum()
    r.kasten((-0.025, 0.025), (0.01, 2.04), (-0.47, 0.47), STAHL, 0.012)
    for s in (-1, 1):
        r.tafel([(s * 0.025, 0.08, -0.42), (s * 0.025, 0.08, 0.42), (s * 0.025, 1.98, 0.42), (s * 0.025, 1.98, -0.42)],
                lambda i, j: LUFT_TIEF if j == 1 else PAPIER, 1, (0, 0.45, 0.52, 1), dicke=0.01, fase=0.008, fuge=None, zu=(s * 9, 1, 0))
        r.kasten(sorted((s * 0.03, s * 0.047)), (0.95, 1.2), (0.3, 0.34), SIGNAL, 0.004)
    return r


def rampe():
    r = Raum()
    r.kasten((-0.8, 0.8), (-0.12, -0.02), (0, 2.5), TINTE_RAND, 0.02, "z-")
    for s in (-1, 1):
        r.kasten((s * 0.72, s * 0.8), (-0.02, 0.05), (0.02, 2.42), SIGNAL, 0.015, "y-")
    r.tafel([(-0.7, -0.02, 0.03), (0.7, -0.02, 0.03), (0.7, -0.02, 2.46), (-0.7, -0.02, 2.46)], BLECH, 2, 5, dicke=0.018, fuge=TINTE, zu=(0, 9, 1))
    for k in range(10):
        z = 0.16 + k * 0.243
        for s in (-1, 1):
            r.kasten((s * 0.08, s * 0.6), (-0.002, 0.012), (z, z + 0.035), RUMPF_HELL, 0.005, "y-")
    r.sperre((-0.8, 0.8), (-0.12, 0), (0, 2.5))
    for b in (r, r.fest):
        for e in b.ecken:
            e[..., 1] -= e[..., 2] * 0.28
            e[..., 2] += HECKWAND - 0.01
    return r


def rumpf():
    """Alles, was beim Absturz am Schiff bleibt: Haut, Nase, linker Flügel, Kufen und Anschlüsse."""
    r = Raum()
    h, v = FENSTER_WOHNEN[0] - 0.1, FENSTER_WOHNEN[1] + 0.1
    kh, kv, ku, ko = FENSTER_KABINE
    aussenhaut(r, BREIT, [HECKWAND, 3.75, 2.65, 1.6, 0.5, -0.6, -1.5, -2.4, h, v, WOHNEN], rechts=((8, 3),))
    aussenhaut(r, BREIT, [WOHNEN, -7.8, kh, kv, KABINEN - 0.15], (-0.12, 0.4, 0.5, ku, ko, 1.9, 1.98), rechts=((2, 3),), links=((2, 3),))
    # Schulter zwischen dem breiten und dem schmalen Teil
    a, b = drei(aussen(BREIT), KABINEN - 0.15), drei(aussen(SCHMAL), -11.35)
    for i in range(8):
        j = (i + 1) % 8
        zu = a.mean(0) + ((a[i] + a[j]) / 2 - a.mean(0)) * [9, 9, 0]
        r.tafel([a[i], b[i], b[j], a[j]], TINTE_HELL if i in (0, 6, 7) else RUMPF_HELL if i in (1, 5) else RUMPF, 1, 1, zu=zu)
    h, v = FENSTER_BRUECKE[0] - 0.1, FENSTER_BRUECKE[1] + 0.1
    aussenhaut(r, SCHMAL, [-11.35, h, v, BUG - 0.16], rechts=((1, 3),), links=((1, 3),))
    nase(r)
    # Vordere Wand um die Scheibe und eine Blende darüber
    z = BUG - 0.16
    w = [(2.8, 0.5), (2.8, 1.98), (1.7, 3.08), (-1.7, 3.08), (-2.8, 1.98), (-2.8, 0.5)]
    for i in range(5):
        r.tafel([(*SCHEIBE[i], z), (*w[i], z), (*w[i + 1], z), (*SCHEIBE[i + 1], z)], RUMPF_HELL if i in (0, 4) else RUMPF, 1, 1 if i != 2 else 2, zu=(0, 1.5, -99))
    r.viereck([(*w[5], z), (*w[0], z), (*SCHEIBE[0], z), (*SCHEIBE[5], z)], TINTE_HELL, zu=(0, 1, -99))
    r.koerper([(-1.75, 3.02, z + 0.5), (1.75, 3.02, z + 0.5), (1.75, 3.14, z + 0.5), (-1.75, 3.14, z + 0.5)], [(-1.62, 2.74, z - 0.42), (1.62, 2.74, z - 0.42), (1.62, 2.82, z - 0.42), (-1.62, 2.82, z - 0.42)], TINTE_RAND)
    for i in range(5):
        p, q = SCHEIBE[i], SCHEIBE[i + 1]
        r.viereck([(*p, BUG), (*q, BUG), (*q, z), (*p, z)], TINTE_RAND, zu=(0, 1.5, z))
    r.viereck([(*SCHEIBE[5], BUG), (*SCHEIBE[0], BUG), (*SCHEIBE[0], z), (*SCHEIBE[5], z)], TINTE_RAND, zu=(0, 1.5, z))
    # Heck: Wand mit Luke, Vordach, Schwelle
    z = HECKWAND
    p = aussen(BREIT)
    r.tafel([(*p[7], z), (*p[0], z), (*p[1], z), (*p[6], z)], TINTE_HELL, 5, 1, zu=(0, 0, 99))
    for s in (-1, 1):
        f = lambda e: (e[0] * s, e[1], z)
        r.tafel([f((0.6, -0.12)), f((3.5, -0.12)), f((3.5, 1.98)), f((0.6, 1.8))], lambda i, j: BLECH if j == 0 else RUMPF_HELL if i else RUMPF, (0, 0.3, 1), (0, 0.28, 1), zu=(s, 1, 99))
        r.tafel([f((0.6, 1.8)), f((3.5, 1.98)), f((2.4, 3.08)), f((0.3, 2.1))], RUMPF, 1, 1, zu=(s, 1, 99))
    r.tafel([(0.3, 2.1, z), (2.4, 3.08, z), (-2.4, 3.08, z), (-0.3, 2.1, z)], RUMPF_TIEF, 1, 2, zu=(0, 1, 99))
    r.kasten((-0.6, 0.6), (-0.16, 0), (AUSSENTUER, z + 0.015), TINTE_RAND, 0.008, "z-")
    for i in range(5):
        p, q = LUKE[i], LUKE[i + 1]
        r.viereck([(*p, AUSSENTUER), (*q, AUSSENTUER), (*q, z - 0.06), (*p, z - 0.06)], TINTE_RAND, zu=(0, 1, z))
    k = [(x + np.sign(x) * 0.09, y + (0.09 if y > 1 else 0)) for x, y in LUKE]
    ring(r, LUKE, [(x + np.sign(x) * 0.02, y + (0.02 if y > 1 else 0)) for x, y in LUKE], k, z, 0.12, SIGNAL)
    for i in range(5):
        p, q = np.array(k[i]), np.array(k[i + 1])
        r.viereck([(*p, z), (*q, z), (*q, z + 0.06), (*p, z + 0.06)], SIGNAL, zu=(*((p + q) / 2 - [0, 1]) * 20, z))
    r.koerper([(-0.95, 2.3, z), (0.95, 2.3, z), (0.95, 2.44, z), (-0.95, 2.44, z)], [(-0.8, 2.34, z + 0.75), (0.8, 2.34, z + 0.75), (0.8, 2.4, z + 0.75), (-0.8, 2.4, z + 0.75)], TINTE_RAND)
    r.kasten((-0.4, 0.4), (2.305, 2.325), (z + 0.25, z + 0.33), WARM, 0, "y+", leuchten=(2.6, 0))
    r.licht((0, 2.29, z + 0.29), 1.6, 0, (0.7, 0, 0.06))
    # Anschlüsse für Tank und Triebwerk, dahinter Leitungen
    for x, radius in ((-2.1, 0.8), (2.1, 1.0)):
        r.drehkoerper([(radius + 0.06, 0), (radius + 0.06, 0.08), (radius, 0.12), (radius - 0.14, 0.12), (radius - 0.2, 0.04), (0, 0.04)], (0, 0, 0),
                      [RUMPF_HELL, abgewetzt(RUMPF_HELL), TINTE_RAND, TINTE_RAND, TINTE], 16, (drehmatrix("x", 90), (x, 1.35, z)))
        for k in range(5):
            w = k * 2 * np.pi / 5 + 0.3
            r.zylinder((x + np.cos(w) * radius * 0.45, 1.35 + np.sin(w) * radius * 0.45, z + 0.03), 0.07, 0.1, SIGNAL_DUNKEL if k % 2 else RUMPF_HELL, 8, 0.012, achse="z")
    r.kasten((-2.6, -1.6), (0.34, 0.5), (z, z + 1.78), RUMPF_HELL, 0.03, "z-")
    for x in (-2.5, -1.76):
        r.koerper([(x, 0.0, z), (x + 0.06, 0.0, z), (x + 0.06, 0.34, z), (x, 0.34, z)], [(x, 0.3, z + 1.58), (x + 0.06, 0.3, z + 1.58), (x + 0.06, 0.34, z + 1.58), (x, 0.34, z + 1.58)], TINTE_RAND)
    # Rücken: ein Grat mit Lüftern, Sockel für Antenne und Heckflosse
    grat = [(-0.5, 3.07), (0.5, 3.07), (0.4, 3.3), (-0.4, 3.3)]
    r.koerper(drei(grat, -10.2), drei(grat, 0.35 + HINTEN), [TINTE_RAND, RUMPF_HELL, RUMPF_TIEF, RUMPF_HELL])
    r.koerper(drei(grat, -10.2), drei([(-0.3, 3.07), (0.3, 3.07), (0.25, 3.12), (-0.25, 3.12)], -10.75), RUMPF_HELL)
    for z in np.arange(-9.6, 0.2 + HINTEN, 1.4):
        r.kasten((-0.52, 0.52), (3.08, 3.32), (z - 0.05, z + 0.05), SIGNAL, 0.02, "y-")
        if z < 1.0:
            for k in range(5):
                r.kasten((-0.26, 0.26), (3.3, 3.33), (z + 0.3 + k * 0.16, z + 0.38 + k * 0.16), TINTE, 0.01, "y-")
    r.kasten((-0.22, 0.22), (3.07, 3.37), (0.3 + HINTEN, 2.66 + HINTEN), RUMPF_HELL, 0.04, "y-")
    r.kasten((-1.5, -0.7), (3.08, 3.34), (-3.4, -2.6), TINTE_RAND, 0.05, "y-")
    # Luftschlitze, Griffe und Steuerdüsen an den Seiten
    for s in (-1, 1):
        for zz in (3.15, 0.55, -2.0) if s > 0 else (3.15, 0.55, -2.0, -4.5):
            r.kasten((s * 3.5, s * 3.55), (1.12, 1.78), (zz - 0.38, zz + 0.38), TINTE_RAND, 0.02, "x-" if s > 0 else "x+")
            for k in range(6):
                r.kasten((s * 3.545, s * 3.575), (1.19 + k * 0.095, 1.24 + k * 0.095), (zz - 0.31, zz + 0.31), BLECH, 0.01, "x-" if s > 0 else "x+")
        for zz in (-10.2, 2.35 + HINTEN):
            r.kasten((s * 2.98, s * 3.32), (2.3, 2.62), (zz - 0.18, zz + 0.18), TINTE_RAND, 0.04)
            for dz in (-1, 1):
                r.zylinder((s * 3.2, 2.46, zz + dz * 0.2 - 0.05), 0.07, 0.1, RUMPF_HELL, 8, 0.015, achse="z")
        # Tanks an den Flanken. Rechts enden sie unter dem großen Fenster.
        form = [(3.42, -0.1), (3.86, -0.06), (4.08, 0.16), (4.08, 0.5), (3.88, 0.74), (3.42, 0.8)]
        spitz = [(3.42, 0.12), (3.6, 0.14), (3.66, 0.24), (3.66, 0.42), (3.6, 0.5), (3.42, 0.52)]
        toene = [BLECH, RUMPF_HELL, RUMPF_TIEF, RUMPF_HELL, RUMPF_HELL, TINTE]
        m = lambda punkte: [(s * x, y) for x, y in punkte]
        r.koerper(drei(m(form), -9.3), drei(m(form), -2.2), toene, 0.7)
        r.koerper(drei(m(spitz), -10.3), drei(m(form), -9.3), RUMPF_HELL)
        r.koerper(drei(m(form), -2.2), drei(m(spitz), -1.5), RUMPF_HELL)
        for zz in (-8.9, -7.1, -4.4, -2.6):
            gurt = [(3.44, -0.14), (3.88, -0.1), (4.12, 0.14), (4.12, 0.52), (3.9, 0.78), (3.44, 0.84)]
            r.koerper(drei(m(gurt), zz - 0.07), drei(m(gurt), zz + 0.07), SIGNAL if zz in (-8.9, -2.6) else TINTE_RAND)
        for zz in (-6.6, -4.9):
            r.kasten((s * 4.07, s * 4.1), (0.2, 0.46), (zz - 0.5, zz + 0.5), SIGNAL_DUNKEL if zz < -6 else LUFT_TIEF, 0.01, "x-" if s > 0 else "x+")
        # Kufen, auf denen das Schiff liegt
        r.koerper(drei([(s * 1.75, -0.8), (s * 2.15, -0.8), (s * 2.1, -0.5), (s * 1.8, -0.5)], -9.6), drei([(s * 1.75, -0.8), (s * 2.15, -0.8), (s * 2.1, -0.5), (s * 1.8, -0.5)], 1.6 + HINTEN), BLECH)
        r.koerper(drei([(s * 1.75, -0.8), (s * 2.15, -0.8), (s * 2.1, -0.5), (s * 1.8, -0.5)], -9.6), drei([(s * 1.85, -0.56), (s * 2.05, -0.56), (s * 2.05, -0.5), (s * 1.85, -0.5)], -10.4), BLECH)
        for zz in (-8.4, -4.6, -0.8, 3.0):
            r.kasten((s * 1.7, s * 2.2), (-0.74, -0.55), (zz - 0.14, zz + 0.14), TINTE_RAND, 0.03)
    # Wurzel des rechten Flügels, sichtbar solange er fehlt
    wurzel = (-0.7 + HINTEN, 2.3 + HINTEN)
    r.kasten((3.44, 3.56), (0.1, 0.54), wurzel, TINTE_RAND, 0.03, "x-")
    for zz in (-0.4, 0.8, 2.0):
        r.kasten((3.54, 3.74), (0.24, 0.4), (zz + HINTEN - 0.08, zz + HINTEN + 0.08), RUMPF_HELL, 0.02, "x-")
    r.kasten((-3.56, -3.44), (0.1, 0.54), wurzel, TINTE_RAND, 0.03, "x+")
    r.einfuegen(fluegel(), spiegeln=True)
    return r


def rumpfform():
    """Eine einfache Form der Außenhaut für die Kollision."""
    f = Bau()
    for halb, a, b in ((BREIT, HECKWAND, KABINEN - 0.3), (SCHMAL, KABINEN - 0.3, BUG - 0.16)):
        p = np.array(aussen(halb))
        m = np.array([0, 1.2])
        for i in range(8):
            q = np.array([p[i], p[(i + 1) % 8], p[(i + 1) % 8] + (m - p[(i + 1) % 8]) * 0.05, p[i] + (m - p[i]) * 0.05])
            f.koerper(drei(q, a), drei(q, b), PAPIER, None)
    f.koerper(drei([(-2.8, -0.6), (2.8, -0.6), (2.6, 0.9), (-2.6, 0.9)], BUG - 0.16), drei([(-0.9, -0.2), (0.9, -0.2), (0.8, 0.4), (-0.8, 0.4)], -17.8), PAPIER, None)
    f.kasten((-0.5, 0.5), (3.0, 3.3), (-10.2, 2.66 + HINTEN), PAPIER, 0, fein=None)
    f.kasten((-1.5, -0.7), (3.0, 3.34), (-3.4, -2.6), PAPIER, 0, fein=None)
    f.kasten((-6.8, -3.4), (0.2, 0.46), (-0.4 + HINTEN, 2.5 + HINTEN), PAPIER, 0, fein=None)
    f.kasten((-0.95, 0.95), (2.3, 2.44), (2.7 + HINTEN, 3.45 + HINTEN), PAPIER, 0, fein=None)
    f.kasten((-2.6, -1.6), (0.0, 0.5), (2.7 + HINTEN, 4.5 + HINTEN), PAPIER, 0, fein=None)
    for x, w in ((-2.1, 0.8), (2.1, 1.0)):
        f.kasten((x - w, x + w), (1.35 - w, 1.35 + w), (2.6 + HINTEN, 2.84 + HINTEN), PAPIER, 0, fein=None)
    for s in (-1, 1):
        f.kasten((s * 1.75, s * 2.15), (-0.8, -0.5), (-10.2, 1.6 + HINTEN), PAPIER, 0, fein=None)
        f.kasten((s * 3.4, s * 4.08), (-0.1, 0.8), (-9.9, -1.7), PAPIER, 0, fein=None)
        f.koerper(drei([(s * 0.6, -0.3), (s * 3.5, -0.3), (s * 3.5, 1.98), (s * 0.6, 1.98)], HECKWAND - 0.06), drei([(s * 0.6, -0.3), (s * 3.5, -0.3), (s * 3.5, 1.98), (s * 0.6, 1.98)], HECKWAND), PAPIER, None)
    f.koerper(drei([(-3.5, 1.98), (3.5, 1.98), (2.4, 3.08), (-2.4, 3.08)], HECKWAND - 0.06), drei([(-3.5, 2.1), (3.5, 2.1), (2.4, 3.08), (-2.4, 3.08)], HECKWAND), PAPIER, None)
    f.kasten((-0.6, 0.6), (-0.3, 0), (HECK, HECKWAND), PAPIER, 0, fein=None)
    return f


def nur_form(name, bau):
    """Speichert eine Form, die man nie sieht. Im Spiel wird daraus eine Kollision."""
    e, f, l, _ = bau.alles()
    speichern(name, (e, np.dstack([f, np.ones(f.shape[:2])]), l))


def hinein(bau, drehung, ort):
    """Stellt ein einzelnes Möbel an seinen Platz im Schiff, damit es dort das richtige Licht bekommt."""
    return Raum().einfuegen(bau, drehung, ort)


def heraus(ergebnis, drehung, ort):
    """Holt es mit dem eingerechneten Licht wieder an den Nullpunkt. Was dahinter steht (das Material), bleibt."""
    e, *rest = ergebnis
    return ((e - np.asarray(ort, float)) @ drehmatrix("y", drehung), *rest)


def zusammen(*ergebnisse):
    """Macht aus mehreren fertig beleuchteten Teilen eines."""
    return tuple(np.concatenate(teile) for teile in zip(*ergebnisse))


def waehlen(ergebnis, welche):
    """Nur die Dreiecke, für die welche wahr ist."""
    return tuple(x[welche] for x in ergebnis)


# Was hinter einer Tür liegt, bekommt im Spiel ein eigenes Material: Ist die Tür zu, zählt dort kein Licht von der anderen Seite.
# Auch die Brücke hat eines, denn ihre Bildschirme kann man dunkler stellen. Alle vier liegen in spiel/szenen/material/.
BEREICHE = {"innen_schleuse": K_SCHLEUSE, "innen_bad": K_BAD, "innen_bruecke": K_BRUECKE}


def nach_bereichen(ergebnis):
    """Teilt ein beleuchtetes Stück so auf, dass jedes Dreieck das Material seines Bereichs bekommt."""
    hier = raum(ergebnis[0].mean(1))
    teile = {stoff: hier == nummer for stoff, nummer in BEREICHE.items()}
    teile["innen"] = ~np.isin(hier, list(BEREICHE.values()))
    return [(*waehlen(ergebnis, welche), stoff) for stoff, welche in teile.items() if welche.any()]


# Möbel mit eigenem Verhalten im Spiel. Dieselben Plätze stehen in szenen/innenraum.tscn.
PLATZ_WERKBANK, PLATZ_SCHRANK, PLATZ_TUER = (RECHTS, (BREIT - 0.05, 0, -1.42)), (RECHTS, (2.91, 0, -7.46)), (0, (-1.0, 0, -7.4))
PLATZ_HORN = (0, (0, 0.853, BUG + 0.02 + 0.722))

# So weit gehen die Schranktüren auf, in Grad. Dieselbe Zahl steht in skripte/kleiderschrank.gd.
SCHRANK_OFFEN = 92


# Das Lichtgitter: Alle GITTER Meter wird ausgerechnet, wie viel Licht in der Luft ankommt. Danach richtet sich im Spiel alles,
# was sich durch das Schiff bewegt (spiel/skripte/lichtgitter.gd).
GITTER = 0.5
GITTERANFANG, GITTERZAHL = np.array([-3.0, 0.3, -14.0]), (13, 5, 38)


def gitterorte():
    x, y, z = (np.arange(n) * GITTER + a for n, a in zip(GITTERZAHL, GITTERANFANG))
    return np.stack(np.meshgrid(x, y, z, indexing="ij"), -1).reshape(-1, 3)


def gitter_speichern(licht, frei, schrank):
    """Schreibt das Lichtgitter als Ressource für Godot. Jeder Wert ist eine Zahl von 0 bis 255, fein abgestuft im Dunkeln."""
    def zahlen(werte):
        return base64.b64encode(np.round(np.sqrt(np.clip(werte / HELLSTES, 0, 1)) * 255).astype(np.uint8).tobytes()).decode()

    # Der letzte Wert ist der Himmel, er reicht nur bis 1.
    licht, schrank = (np.concatenate([x[..., :-1], x[..., -1:] * HELLSTES], -1) for x in (licht, schrank))
    (ZIEL.parent / "modelle" / "innenlicht.tres").write_text(f"""[gd_resource type="Resource" script_class="Lichtgitter" format=4]

[ext_resource type="Script" path="res://skripte/lichtgitter.gd" id="1"]

[resource]
script = ExtResource("1")
anfang = Vector3({", ".join(f"{x:g}" for x in GITTERANFANG)})
schritt = {GITTER}
zahl = Vector3i({", ".join(map(str, GITTERZAHL))})
werte = PackedByteArray("{zahlen(licht)}")
frei = PackedByteArray("{base64.b64encode(frei.astype(np.uint8).tobytes()).decode()}")
schrank = PackedByteArray("{zahlen(schrank)}")
""")
    print(f"innenlicht: {len(licht)} Orte, {int(frei.sum())} davon frei")


# Der Pilotensitz fährt im Spiel, deshalb liegt sein weicher Schatten nicht im Boden, sondern auf einem eigenen Blatt darüber.
# Alle SCHATTENSCHRITT Meter wird gemessen, wie viel Licht dort mit und ohne Sitz ankommt. Höher als das Blatt sind nur die Anschläge.
SCHATTENSCHRITT, SCHATTENZAHL, SCHATTENHOEHE = 0.05, (17, 20), 0.038


def sitzschatten_orte():
    """Die Punkte des Blatts, von der Mitte des Sitzes aus gemessen."""
    x, z = (np.arange(-n, n + 1) * SCHATTENSCHRITT for n in SCHATTENZAHL)
    return np.stack([np.repeat(x, len(z)), np.full(len(x) * len(z), SCHATTENHOEHE), np.tile(z, len(x))], 1)


def sitzschatten_speichern(ohne, mit):
    """ohne und mit sind das Licht an diesen Punkten, ohne den Sitz und mit ihm, und ob der Punkt dabei frei ist."""
    form = [2 * n + 1 for n in SCHATTENZAHL]
    # Der letzte Wert ist der Himmel, davor stehen die Lampen aller Stromkreise.
    hell = [(licht[:, 0, :-1].sum(1) + licht[:, 0, -1] * 0.7).reshape(form) for licht, _ in (ohne, mit)]
    rest = np.where(mit[1].reshape(form), hell[1] / np.maximum(hell[0], 1e-6), 0.0)
    # Wo ein Anschlag der Schiene steht, zählt der Punkt daneben, der von der Mitte weiter weg ist.
    for i, k in np.argwhere(~ohne[1].reshape(form)):
        rest[i, k] = rest[i, k - 2 if k < form[1] // 2 else k + 2]
    am_rand = np.ones(form, bool)
    am_rand[2:-2, 2:-2] = False
    rest = np.clip(rest / np.median(rest[am_rand]), 0, 1)
    for achse in (0, 1):
        breit = np.pad(rest, [(1, 1) if a == achse else (0, 0) for a in (0, 1)], mode="edge")
        rest = (np.take(breit, range(form[achse]), achse) + 2 * rest + np.take(breit, range(2, form[achse] + 2), achse)) / 4
    # Zum Rand hin läuft er ganz aus, sonst sähe man das Ende des Blatts.
    weit = np.maximum(*np.meshgrid(*(np.abs(np.linspace(-1, 1, n)) for n in form), indexing="ij"))
    rest = 1 - (1 - rest) * np.clip((1 - weit) / 0.25, 0, 1)
    ort = sitzschatten_orte().reshape(*form, 3)
    a, b, c, d = (tuple(np.s_[i:n - 1 + i] for i, n in zip(ecke, form)) for ecke in ((0, 0), (0, 1), (1, 1), (1, 0)))
    ecken, werte = (np.concatenate([np.stack([x[a], x[b], x[c]], 2).reshape(-1, 3, x.shape[2]), np.stack([x[a], x[c], x[d]], 2).reshape(-1, 3, x.shape[2])]) for x in (ort, rest[..., None]))
    sichtbar = werte.min((1, 2)) < 0.995
    ecken, werte = ecken[sichtbar], werte[sichtbar]
    speichern("sitzschatten", (ecken, np.concatenate([np.ones(ecken.shape), werte], 2), np.zeros((len(ecken), 3, 2)), "bodenschatten"))


def schrank_backen(innen, moebel, draussen, zu, backen_innen):
    """Der Kleiderschrank bekommt sein Licht bei offenen Türen, denn nur dann sieht man hinein.

    Bei den Türen gilt das für die Innenseite und die Kanten. Ihre Außenseite sieht man vor allem, wenn sie zu sind. zu ist
    deshalb das Ergebnis der geschlossenen Türen. Gibt zurück, wie viel Licht beim Anzug und beim Helm ankommt.
    """
    schrank, anzug = hinein(kleiderschrank(), *PLATZ_SCHRANK), hinein(schrankanzug(), *PLATZ_SCHRANK)
    platz = [(s, (-s * 0.6, 0, -0.52)) for s in (1, -1)]
    offen = [hinein(Raum().einfuegen(schranktuer(s), s * SCHRANK_OFFEN, ort), *PLATZ_SCHRANK) for s, ort in platz]
    # Rund um den Anzug und über dem Brett, dort liegt der Helm
    orte = [(x, y, -0.53) for x in (-0.4, -0.1) for y in (0.5, 0.9, 1.3)] + [(x, 1.9, -0.45) for x in (-0.35, -0.05)]
    m = drehmatrix("y", PLATZ_SCHRANK[0])
    fertig, licht, _ = backen_innen([schrank, *offen, innen, moebel], [draussen, anzug], 2, [m @ o + PLATZ_SCHRANK[1] for o in np.array(orte)])
    speichern("kleiderschrank", (*heraus(fertig[0], *PLATZ_SCHRANK), "innen"))
    for (s, ort), aussen_, auf in zip(platz, zu, fertig[1:]):
        aussen_ = heraus(heraus(aussen_, *PLATZ_SCHRANK), 0, ort)
        auf = heraus(heraus(auf, *PLATZ_SCHRANK), s * SCHRANK_OFFEN, ort)
        vorn, hinten = normalen(aussen_[0])[0][:, 2] < -0.3, normalen(auf[0])[0][:, 2] >= -0.3
        speichern("schranktuer" if s > 0 else "schranktuer_rechts", (*zusammen(waehlen(aussen_, vorn), waehlen(auf, hinten)), "innen"))
    # Der Anzug kommt im Spiel wie alles Bewegliche zu seinem Licht. Eingerechnet sind nur seine eigenen Falten.
    flaechen = schrankanzug().nach_slots()
    speichern("schrankanzug", *[(*f, stoff) for f, stoff in zip(backen(list(flaechen.values()), strahlen=96, schmutz=0.3, nahbereich=0.3, feinheit=1), flaechen)])
    return np.stack([licht[:6].mean(0), licht[6:].mean(0)])


def schatten_bauen():
    """Was am Schiff feststeht, noch einmal in einfacher Form. Nur damit wirft es im Spiel Schatten."""
    nur_schatten("schatten_innen", huelle(), einrichtung(), rohre(), hinein(werkbank(), *PLATZ_WERKBANK), hinein(werkzeugwand(), *PLATZ_WERKBANK))
    nur_schatten("schatten_rumpf", rumpf())


def alles_bauen(strahlen):
    from cockpit import cockpitteile, cockpitteile_speichern

    grob = strahlen < 50
    innen, moebel, haut = huelle(), einrichtung(), rumpf()
    # Durch die äußere Tür kommt Licht nur, wenn sie offen ist (K_LUKE). Dann ist die innere zu, sie hat aber Fenster.
    tueren_drinnen, tueren_draussen = ([klappe(s, n) for s in (1, -1)] for n in (-1, 1))
    innentueren, glaeser = zip(*(fensterklappe(s, SCHLEUSE, 0.07, PAPIER, SIGNAL) for s in (1, -1)))
    draussen = Raum().einfuegen(haut)
    for t in tueren_draussen:
        draussen.einfuegen(t)
    offen = Raum().einfuegen(haut)
    for t in innentueren:
        offen.einfuegen(t)

    def backen_innen(ziele, umgebung, feinheit, gitter=None, strahlen=strahlen):
        lampen = [l for z in ziele for l in z.lampen]
        luke = (K_LUKE, [offen, *umgebung[1:]], lambda orte: orte[:, 2] > LAGER - 1)
        return backen(ziele, umgebung, lampen, strahlen, boden=-0.75, feinheit=1 if grob else feinheit, kreise=KREISE, himmelswurf=0.8, offen=luke, gitter=gitter)

    # Der Raum bekommt sein Licht bei geschlossenem Schrank. Die Türen im Schiff sind dabei offen: Ist eine zu, lässt das Spiel
    # das Licht von der anderen Seite weg (BEREICHE).
    einzeln = [hinein(werkbank(), *PLATZ_WERKBANK), hinein(kleiderschrank(), *PLATZ_SCHRANK)]
    einzeln += [hinein(Raum().einfuegen(schranktuer(s), 0, (-s * 0.6, 0, -0.52)), *PLATZ_SCHRANK) for s in (1, -1)]
    gitter, unterm_sitz = gitterorte(), sitzschatten_orte() + PLATZ_SITZ[1]
    fertig, licht, frei = backen_innen([innen, moebel, *einzeln], [draussen], 3, np.concatenate([gitter, unterm_sitz]))
    speichern("innen_huelle", *nach_bereichen(fertig[0]), fensterglas())
    fest_moebel, fest_werkbank = fertig[1], heraus(fertig[2], *PLATZ_WERKBANK)
    licht, frei, ohne_sitz = licht[:len(gitter)], frei[:len(gitter)], (licht[len(gitter):], frei[len(gitter):])
    gitter_speichern(licht, frei, schrank_backen(innen, moebel, draussen, fertig[4:6], backen_innen))

    # Alles, was sich bewegt oder keinen Schatten auf die Wand dahinter werfen soll, bekommt sein Licht erst danach.
    klappen = [hinein(tuer(), *PLATZ_TUER), hinein(steuerhorn(), *PLATZ_HORN), rohre(), hinein(werkzeugwand(), *PLATZ_WERKBANK), *innentueren]
    fuers_cockpit = [hinein(sitz(SIGNAL, True), *PLATZ_SITZ), *cockpitteile()]
    fertig, *mit_sitz = backen_innen([*klappen, *fuers_cockpit, innen, moebel], [draussen], 1, unterm_sitz, min(strahlen, 64))
    speichern("innen_tuer", *[heraus(x, *PLATZ_TUER) for x in nach_bereichen(fertig[0])])
    speichern("steuerhorn", (*heraus(fertig[1], *PLATZ_HORN), "innen_bruecke"))
    speichern("innen_einrichtung", *nach_bereichen(zusammen(fest_moebel, fertig[2])))
    speichern("werkbank", (*zusammen(fest_werkbank, heraus(fertig[3], *PLATZ_WERKBANK)), "innen"))
    for seite, ergebnis, glas in zip(("rechts", "links"), fertig[4:], glaeser):
        speichern(f"schleuse_innen_{seite}", *nach_bereichen(ergebnis), glas)
    speichern("pilotensitz", (*heraus(fertig[6], *PLATZ_SITZ), "innen_bruecke"))
    sitzschatten_speichern(ohne_sitz, mit_sitz)
    cockpitteile_speichern(fertig[7:6 + len(fuers_cockpit)])
    # Die äußere Tür gehört von innen zur Schleuse und von außen zum Rumpf. Beide Seiten sind eigene Modelle.
    drinnen = backen_innen([*tueren_drinnen, innen], [haut, *tueren_draussen], 1, strahlen=min(strahlen, 64))
    draussen_ = backen([*tueren_draussen, haut], [innen, *tueren_drinnen], haut.lampen, min(strahlen, 64), runden=1, boden=-0.75, feinheit=1)
    for seite, von_innen, von_aussen in zip(("rechts", "links"), drinnen, draussen_):
        speichern(f"schleuse_aussen_{seite}_innen", (*von_innen, "innen_schleuse"))
        speichern(f"schleuse_aussen_{seite}", von_aussen)

    gurte_bauen(min(strahlen, 64))
    schatten_bauen()
    fest = Raum()
    for z in (innen, moebel):
        fest.einfuegen(z.fest)
    nur_form("innen_kollision", fest)
    aussen_ = rampe()
    ergebnis = backen([haut, aussen_], [innen], haut.lampen, strahlen, runden=1, boden=-0.75, feinheit=1 if grob else 2)
    speichern("schiff_rumpf", ergebnis[0])
    speichern("schiff_rampe", ergebnis[1])
    form = rumpfform()
    form.einfuegen(aussen_.fest)
    nur_form("schiff_kollision", form)
    # Die sechs Teile, die beim Absturz abreißen. Alle haben ihren Platz am Schiff.
    rahmen, glas = cockpitscheibe()
    for name, bau, dazu in (("schiff_tragflaeche", fluegel(), []), ("schiff_triebwerk", triebwerk(), []), ("schiff_treibstofftank", tank(), []),
                            ("schiff_antenne", antenne(), []), ("schiff_heckflosse", heckflosse(), []), ("schiff_cockpitscheibe", rahmen, [glas])):
        speichern(name, backen([bau], strahlen=strahlen)[0], *dazu)


if __name__ == "__main__":
    # cockpit.py benutzt dieses Skript als Modul. Beide sollen dieselben Klassen kennen.
    from schiff import alles_bauen, gurte_bauen, schatten_bauen

    if "gurte" in sys.argv:
        gurte_bauen(64)
    elif "schatten" in sys.argv:
        schatten_bauen()
    else:
        alles_bauen(24 if "grob" in sys.argv else 192)
