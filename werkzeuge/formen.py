"""Bausteine für alle selbst gebauten Modelle: Formen mit abgeschrägten Kanten, Lichtberechnung und Speichern.

Ein Modell ist hier ein `Bau`: eine Sammlung von Dreiecken mit Farbe. Kanten sind abgeschrägt und etwas heller,
so als wäre dort die Farbe abgewetzt. `backen` rechnet aus, wie viel Licht an jeder Ecke ankommt, und
`speichern` schreibt alles in eine GLB-Datei. Im Spiel zeigt das der Shader spiel/shader/lack.gdshader.

Braucht numpy, scipy und embreex (schnelle Strahlenberechnung): pip install numpy scipy embreex
"""
import json
import mmap
import multiprocessing
import os
import pathlib
import struct

import numpy as np

ZIEL = pathlib.Path(__file__).parent.parent / "spiel" / "modelle"

# Die Palette aus spiel/skripte/farben.gd und ihre Stufen
TINTE, TINTE_HELL, TINTE_RAND = "#2c3846", "#3d4c5e", "#5f7489"
PAPIER, PAPIER_MATT, STAHL, BLECH = "#f3e8d8", "#dccdbb", "#8791a0", "#667284"
SIGNAL, SIGNAL_DUNKEL, LUFT, LUFT_TIEF, MOOS, MOOS_TIEF = "#e98548", "#b8603c", "#56b5ad", "#347c80", "#93b47c", "#678a62"
HOLZ, HOLZ_HELL, STOFF = "#a07a5a", "#c9a47c", "#8a8f86"
# Wrack, Schiff von außen und Schiffsteile: dunkles Metall mit etwas Blau
RUMPF, RUMPF_HELL, RUMPF_TIEF = "#4b5768", "#5d6a7c", "#3a4452"


class Slotfarbe(str):
    """Eine Farbe, die man im Spiel am Kleiderschrank ändern kann.

    slot ist der Name des Farbslots und zugleich der Name des Materials in spiel/szenen/material/. Alles in dieser Farbe
    wird im Modell eine eigene Fläche mit diesem Material (nach_slots). Welche Farben es gibt, steht in spiel/skripte/kleidung.gd.
    """

    def __new__(cls, farbe, slot):
        neu = super().__new__(cls, farbe)
        neu.slot = slot
        return neu


# Raumanzug: Stoff, Handschuhe und Stiefel, Streifen, Visier (oben hell, unten dunkel)
ANZUG, ANZUG_MATT, STREIFEN = Slotfarbe("#f7f3ec", "anzug"), Slotfarbe("#ddd8d2", "anzug"), Slotfarbe(SIGNAL, "streifen")
HOSE, HOSE_MATT, HANDSCHUH, SCHUH = Slotfarbe("#f7f3ec", "hose"), Slotfarbe("#ddd8d2", "hose"), Slotfarbe("#ddd8d2", "handschuhe"), Slotfarbe("#ddd8d2", "schuhe")
AUGE = Slotfarbe("#7a4f35", "augen")
# Was man an Wänden streichen kann. Jede Wand hat ihre eigene Farbe (spiel/skripte/anstrich.gd).
WANDFARBE, WANDFARBE_TIEF = Slotfarbe(PAPIER, "wandfarbe"), Slotfarbe(STAHL, "wandfarbe")
VISIER, VISIER_TIEF = Slotfarbe(LUFT_TIEF, "visier"), Slotfarbe(TINTE, "visier")
# Begleiter: Körper, Ring und alles, was leuchtet
GEIST, GEIST_MATT, GEIST_RING, GEIST_LICHT = Slotfarbe("#f7f3ec", "geist"), Slotfarbe("#ddd8d2", "geist"), Slotfarbe(SIGNAL, "geist_ring"), Slotfarbe(LUFT, "geist_licht")

wuerfel = np.random.default_rng(7)


def linear(farbe):
    f = np.asarray(farbe, float)
    return np.where(f <= 0.04045, f / 12.92, ((f + 0.055) / 1.055) ** 2.4)


def schirmwert(farbe):
    """Das Gegenteil von linear()."""
    f = np.asarray(farbe, float)
    return np.where(f <= 0.0031308, f * 12.92, 1.055 * f ** (1 / 2.4) - 0.055)


class Farbzahlen(np.ndarray):
    """Drei Farbwerte, die sich ihren Farbslot merken, auch wenn man mit ihnen rechnet."""

    def __array_finalize__(self, quelle):
        self.slot = getattr(quelle, "slot", None)


def farbwert(text):
    """Aus "#rrggbb" wird eine lineare Farbe, so wie die Grafikkarte rechnet."""
    if not isinstance(text, str):
        return np.asanyarray(text, float)
    f = linear([int(text[i:i + 2], 16) / 255 for i in (1, 3, 5)]).view(Farbzahlen)
    f.slot = getattr(text, "slot", None)
    return f


def abgewetzt(farbe, wie_sehr=0.45):
    """Die Farbe einer Kante, an der man das blanke Blech ahnt."""
    f = farbwert(farbe)
    return f * (1 - wie_sehr) + (f * 0.5 + farbwert("#d8cdc4") * 0.5) * wie_sehr


class Bau:
    """Sammelt Dreiecke. Jede Ecke hat eine Farbe, eine Leuchtkraft (Lampe, Bildschirm) und eine Feinheit."""

    def __init__(self):
        self.ecken, self.farben, self.leuchten, self.fein, self.slots, self.kreise = [], [], [], [], [], []
        # Zu welchem Stromkreis Lampen gehören, die ab jetzt dazukommen. None heißt: zu dem Raum, in dem sie stehen (Stromkreise).
        self.kreis = None

    def dazu(self, ecken, farbe, leuchten=(0.0, 0.0), fein=0.35):
        """fein ist die längste erlaubte Kante. Größere Dreiecke werden geteilt, damit Schatten weich werden."""
        ecken = np.asarray(ecken, float).reshape(-1, 3, 3)
        farbe = farbwert(farbe)
        self.slots.append(getattr(farbe, "slot", None))
        self.kreise.append(self.kreis)
        self.ecken.append(ecken)
        self.farben.append(np.broadcast_to(np.asarray(farbe), (len(ecken), 3, 3)).copy())
        self.leuchten.append(np.tile(np.asarray(leuchten, float), (len(ecken), 3, 1)))
        self.fein.append(np.full(len(ecken), fein if fein else 1e9))
        return self

    def alles(self):
        return tuple(np.concatenate(x) for x in (self.ecken, self.farben, self.leuchten, self.fein))

    def nach_slots(self):
        """Teilt den Bau nach Farbslots auf: Name des Materials zu Bau. Alles ohne Slot steht unter "lack"."""
        teile = {}
        for e, f, l, n, slot, kreis in zip(self.ecken, self.farben, self.leuchten, self.fein, self.slots, self.kreise):
            teil = teile.setdefault(slot or "lack", Bau())
            for liste, wert in ((teil.ecken, e), (teil.farben, f), (teil.leuchten, l), (teil.fein, n), (teil.slots, slot), (teil.kreise, kreis)):
                liste.append(wert)
        return teile

    def einfuegen(self, anderer, drehung=0.0, ort=(0, 0, 0), spiegeln=False):
        """Setzt einen anderen Bau hinein, um die Hochachse gedreht (in Grad) und verschoben."""
        w = np.radians(drehung)
        matrix = np.array([[np.cos(w), 0, np.sin(w)], [0, 1, 0], [-np.sin(w), 0, np.cos(w)]])
        for e, f, l, n in zip(anderer.ecken, anderer.farben, anderer.leuchten, anderer.fein):
            e = e * [-1, 1, 1] if spiegeln else e
            e = e @ matrix.T + np.asarray(ort, float)
            if spiegeln:
                e, f, l = e[:, ::-1], f[:, ::-1], l[:, ::-1]
            self.ecken.append(e)
            self.farben.append(f.copy())
            self.leuchten.append(l.copy())
            self.fein.append(n.copy())
        self.slots += anderer.slots
        self.kreise += [self.kreis if k is None else k for k in anderer.kreise]
        return self

    def schneiden(self, achse, stelle, wo=None):
        """Teilt alle Dreiecke, die durch eine Ebene gehen: achse ist 0 bis 2, stelle ihr Abstand vom Nullpunkt.

        wo bekommt die Mitten der Dreiecke und sagt, welche dran sind."""
        for i, e in enumerate(self.ecken):
            d = e[:, :, achse] - stelle
            d[np.abs(d) < 1e-6] = 0
            quer = (d.min(1) < 0) & (d.max(1) > 0)
            if wo:
                quer &= wo(e.mean(1))
            if not quer.any():
                continue
            werte, d = np.concatenate([e, self.farben[i], self.leuchten[i]], 2)[quer], d[quer]
            # a ist die Ecke, die allein auf ihrer Seite liegt.
            allein = np.stack([(d[:, k] != 0) & (d[:, k] * d[:, k - 1] <= 0) & (d[:, k] * d[:, k - 2] <= 0) for k in range(3)], 1).argmax(1)
            zeile = np.arange(len(d))
            (a, da), (b, db), (c, dc) = ((werte[zeile, (allein + k) % 3], d[zeile, (allein + k) % 3]) for k in range(3))
            p = a + (b - a) * (da / (da - db))[:, None]
            q = a + (c - a) * (da / (da - dc))[:, None]
            stuecke = np.concatenate([np.stack(s, 1) for s in ((a, p, q), (p, b, c), (p, c, q))])
            flaeche = np.linalg.norm(np.cross(stuecke[:, 1, :3] - stuecke[:, 0, :3], stuecke[:, 2, :3] - stuecke[:, 0, :3]), axis=1)
            gut = flaeche > 1e-9
            stuecke, fein = stuecke[gut], np.tile(self.fein[i][quer], 3)[gut]
            self.ecken[i] = np.concatenate([e[~quer], stuecke[:, :, :3]])
            self.farben[i] = np.concatenate([self.farben[i][~quer], stuecke[:, :, 3:6]])
            self.leuchten[i] = np.concatenate([self.leuchten[i][~quer], stuecke[:, :, 6:]])
            self.fein[i] = np.concatenate([self.fein[i][~quer], fein])
        return self

    def weglassen(self, welche):
        """Nimmt Dreiecke heraus. welche bekommt ihre Mitten und sagt, welche wegkommen."""
        for i, e in enumerate(self.ecken):
            bleibt = ~welche(e.mean(1))
            for liste in (self.ecken, self.farben, self.leuchten, self.fein):
                liste[i] = liste[i][bleibt]
        return self

    # --- Formen ---------------------------------------------------------------------------------------------

    def viereck(self, p, farbe, leuchten=(0, 0), fein=0.35, zu=None):
        """Vier Punkte im Kreis. Man sieht die Fläche von dem Ort zu aus, ohne zu von dort, wo sie gegen den Uhrzeiger laufen."""
        p = np.asarray(p, float)
        if zu is not None and np.dot(np.cross(p[1] - p[0], p[2] - p[0]) + np.cross(p[2] - p[0], p[3] - p[0]), np.asarray(zu) - p.mean(0)) < 0:
            p = p[::-1]
        return self.dazu([[p[0], p[1], p[2]], [p[0], p[2], p[3]]], farbe, leuchten, fein)

    def kasten(self, x, y, z, farbe, fase=0.012, ohne="", lage=None, leuchten=(0, 0), fein=0.35, kante=0.45):
        """Ein Quader aus drei Bereichen, zum Beispiel x = (0, 2), mit abgeschrägten Kanten.

        ohne nennt Seiten, die man nie sieht ("y-" ist die Unterseite). Dort gibt es keine Fläche und keine Schräge.
        lage ist ein Paar aus Drehmatrix und Ort für schräge Kästen.
        """
        a = np.sort(np.array([x, y, z], float), axis=1)
        halb, mitte = (a[:, 1] - a[:, 0]) / 2, a.mean(1)
        weg = {s for s in ohne.split()}
        f = min(fase, halb.min() * 0.6)

        def ecke(vorz, flaeche):
            """Der Eckpunkt vorz auf der Fläche quer zur Achse flaeche, um die Schräge eingerückt."""
            p = np.array(vorz, float) * halb
            for achse in range(3):
                seite = "xyz"[achse] + ("+" if vorz[achse] > 0 else "-")
                if achse != flaeche and seite not in weg:
                    p[achse] -= vorz[achse] * f
            seite = "xyz"[flaeche] + ("+" if vorz[flaeche] > 0 else "-")
            return p if seite not in weg else np.array([p[i] if i == flaeche else vorz[i] * halb[i] for i in range(3)])

        flach, schraeg = [], []
        for achse in range(3):
            b, c = [i for i in range(3) if i != achse]
            for s in (-1, 1):
                if "xyz"[achse] + ("+" if s > 0 else "-") in weg:
                    continue
                punkte = []
                for sb, sc in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    v = [0, 0, 0]
                    v[achse], v[b], v[c] = s, sb, sc
                    punkte.append(ecke(v, achse))
                flach += [[punkte[0], punkte[1], punkte[2]], [punkte[0], punkte[2], punkte[3]]]
        if f > 0:
            for achse in range(3):
                b, c = [i for i in range(3) if i != achse]
                for sb in (-1, 1):
                    for sc in (-1, 1):
                        if {"xyz"[b] + ("+" if sb > 0 else "-"), "xyz"[c] + ("+" if sc > 0 else "-")} & weg:
                            continue
                        u, o = [0, 0, 0], [0, 0, 0]
                        u[achse], o[achse], u[b], o[b], u[c], o[c] = -1, 1, sb, sb, sc, sc
                        q = [ecke(u, b), ecke(o, b), ecke(o, c), ecke(u, c)]
                        schraeg += [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]
            for v in np.ndindex(2, 2, 2):
                v = [w * 2 - 1 for w in v]
                if not {"xyz"[i] + ("+" if v[i] > 0 else "-") for i in range(3)} & weg:
                    schraeg.append([ecke(v, 0), ecke(v, 1), ecke(v, 2)])
        for dreiecke, ton in ((flach, farbwert(farbe)), (schraeg, abgewetzt(farbe, kante) if max(leuchten) == 0 else farbwert(farbe))):
            if dreiecke:
                d = nach_aussen(np.array(dreiecke), np.zeros(3)) + mitte
                self.dazu(versetzen(d, lage), ton, leuchten, fein)
        return self

    def tafel(self, p, farbe, spalten=1, zeilen=1, rand=0.012, dicke=0.025, fase=0.012, fuge=TINTE, ohne=(), streuung=0.05, fein=0.35, kante=0.4, zu=None):
        """Belegt ein Viereck mit Blechtafeln. Man sieht sie von dem Ort zu aus (siehe viereck).

        spalten teilen die Strecke p0-p1, zeilen die Strecke p0-p3: eine Anzahl oder eine Liste von Stellen (0 bis 1).
        ohne sind ausgelassene Felder (Spalte, Zeile), zum Beispiel für ein Fenster. farbe darf auch eine Funktion
        sein, die für jedes Feld eine Farbe liefert.
        """
        p = np.asarray(p, float)
        us = np.linspace(0, 1, spalten + 1) if np.isscalar(spalten) else np.array(spalten)
        vs = np.linspace(0, 1, zeilen + 1) if np.isscalar(zeilen) else np.array(zeilen)
        n = np.cross(p[1] - p[0], p[3] - p[0]) + np.cross(p[2] - p[1], p[3] - p[2])
        n = n / np.linalg.norm(n)
        if zu is not None and np.dot(n, np.asarray(zu) - p.mean(0)) < 0:
            n = -n
        vor = p.mean(0) + n * 100

        def punkt(u, v):
            return (p[0] * (1 - u) + p[1] * u) * (1 - v) + (p[3] * (1 - u) + p[2] * u) * v

        for i in range(len(us) - 1):
            for j in range(len(vs) - 1):
                if (i, j) in ohne:
                    continue
                q = np.array([punkt(us[i], vs[j]), punkt(us[i + 1], vs[j]), punkt(us[i + 1], vs[j + 1]), punkt(us[i], vs[j + 1])])
                if fuge:
                    self.viereck(q, fuge, fein=0.7, zu=vor)
                ton = farbwert(farbe(i, j) if callable(farbe) else farbe) * (1 + wuerfel.uniform(-streuung, streuung))
                unten, oben = einruecken(q, rand), einruecken(q, rand + fase) + n * dicke
                self.viereck(oben, ton, fein=fein, zu=vor)
                mitte = oben.mean(0) - n
                for k in range(4):
                    m = (k + 1) % 4
                    seite = np.array([unten[k], unten[m], oben[m], oben[k]])
                    self.viereck(seite, abgewetzt(ton, kante), fein=fein, zu=seite.mean(0) * 2 - mitte)
        return self

    def drehkoerper(self, profil, ort, farbe, ecken=12, lage=None, leuchten=(0, 0), fein=0.35, start=None):
        """Eine Form, die rundherum gleich aussieht. profil sind (Radius, Höhe)-Punkte von unten nach oben.

        farbe darf eine Liste sein, eine Farbe pro Abschnitt.
        """
        w = (np.pi / ecken if start is None else start) + np.arange(ecken + 1) * 2 * np.pi / ecken
        ringe = [np.stack([np.cos(w) * r, np.full(ecken + 1, h), -np.sin(w) * r], 1) for r, h in profil]
        for k in range(len(profil) - 1):
            a, b = ringe[k], ringe[k + 1]
            d = np.concatenate([np.stack([a[:-1], a[1:], b[1:]], 1), np.stack([a[:-1], b[1:], b[:-1]], 1)])
            d = d[np.linalg.norm(np.cross(d[:, 1] - d[:, 0], d[:, 2] - d[:, 0]), axis=1) > 1e-9]
            ton = farbe[k] if isinstance(farbe, (list, tuple)) else farbe
            hell = leuchten[k] if isinstance(leuchten, list) else leuchten
            self.dazu(versetzen(d, lage) + np.asarray(ort, float), ton, hell, fein)
        return self

    def zylinder(self, ort, radius, hoehe, farbe, ecken=12, fase=0.012, oben=None, achse="y", leuchten=(0, 0), fein=0.35):
        """Steht mit der Unterseite auf ort. Mit achse "x" oder "z" liegt er."""
        o = radius if oben is None else oben
        f = min(fase, radius * 0.4, hoehe * 0.3)
        profil = [(0, 0), (radius - f, 0), (radius, f), (o, hoehe - f), (o - f, hoehe), (0, hoehe)]
        kante = abgewetzt(farbe) if max(leuchten) == 0 else farbe
        return self.drehkoerper(profil, ort, [farbe, kante, farbe, kante, farbe], ecken, (LIEGEN[achse], (0, 0, 0)), leuchten, fein)

    def rohr(self, punkte, radius, farbe, ecken=8, fein=0.5):
        """Ein Rohr oder Kabel entlang einer Linie aus Punkten."""
        p = np.asarray(punkte, float)
        richtung = np.diff(p, axis=0)
        richtung /= np.linalg.norm(richtung, axis=1)[:, None]
        w = np.arange(ecken) * 2 * np.pi / ecken + np.pi / ecken
        hilfe = np.array([0, 1, 0]) if abs(richtung[0][1]) < 0.9 else np.array([1, 0, 0])
        u = np.cross(richtung[0], hilfe)
        u /= np.linalg.norm(u)
        ringe = []
        for i in range(len(p)):
            vor, nach = richtung[max(i - 1, 0)], richtung[min(i, len(richtung) - 1)]
            # Der Ring steht am Knick genau zwischen beiden Richtungen.
            mitte = vor + nach
            mitte /= np.linalg.norm(mitte)
            v = np.cross(vor, u)
            kreis = np.outer(np.cos(w), u) * radius + np.outer(np.sin(w), v) * radius
            kreis = kreis - np.outer(kreis @ mitte / np.dot(vor, mitte), vor)
            ringe.append(kreis + p[i])
            # Den Ring in die neue Richtung mitdrehen: Das ist eine Spiegelung an der Mitte des Knicks.
            u = u - 2 * mitte * np.dot(u, mitte)
        d = []
        for a, b in zip(ringe[:-1], ringe[1:]):
            for i in range(ecken):
                j = (i + 1) % ecken
                d += [[a[i], a[j], b[j]], [a[i], b[j], b[i]]]
        for ring, s in ((ringe[0], -1), (ringe[-1], 1)):
            for i in range(1, ecken - 1):
                d.append([ring[0], ring[i], ring[i + 1]][::s])
        return self.dazu(d, farbe, fein=fein)

    def koerper(self, vorn, hinten, farbe, fein=0.5, deckel=True):
        """Verbindet zwei Umrisse aus gleich vielen Punkten im Raum zu einem Körper. farbe darf eine Liste pro Seite sein."""
        a, b = np.asarray(vorn, float), np.asarray(hinten, float)
        mitte = (a.mean(0) + b.mean(0)) / 2
        n = len(a)
        for i in range(n):
            j = (i + 1) % n
            ton = farbe[i] if isinstance(farbe, (list, tuple)) else farbe
            self.dazu(nach_aussen(np.array([[a[i], a[j], b[j]], [a[i], b[j], b[i]]]), mitte), ton, fein=fein)
        if deckel:
            for q in (a, b):
                d = np.array([[q[0], q[i], q[i + 1]] for i in range(1, n - 1)])
                self.dazu(nach_aussen(d, mitte), farbe[0] if isinstance(farbe, (list, tuple)) else farbe, fein=fein)
        return self


def drehmatrix(achse, grad):
    w = np.radians(grad)
    c, s = np.cos(w), np.sin(w)
    return np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[achse])


LIEGEN = {"y": np.eye(3), "x": drehmatrix("z", -90), "z": drehmatrix("x", 90)}


def versetzen(ecken, lage):
    return ecken if lage is None else ecken @ np.asarray(lage[0]).T + np.asarray(lage[1], float)


def nach_aussen(dreiecke, mitte):
    """Dreht jedes Dreieck so, dass seine Vorderseite von der Mitte weg zeigt."""
    n = np.cross(dreiecke[:, 1] - dreiecke[:, 0], dreiecke[:, 2] - dreiecke[:, 0])
    falsch = np.einsum("ij,ij->i", n, dreiecke.mean(1) - mitte) < 0
    dreiecke[falsch] = dreiecke[falsch][:, ::-1]
    return dreiecke


def einruecken(q, weite):
    """Schiebt die vier Seiten eines Vierecks nach innen."""
    neu = []
    for k in range(4):
        a, b = q[(k + 1) % 4] - q[k], q[k - 1] - q[k]
        la, lb = np.linalg.norm(a), np.linalg.norm(b)
        a, b = a / la, b / lb
        sinus = max(np.linalg.norm(np.cross(a, b)), 0.2)
        # Bei sehr schmalen Vierecken bleibt immer ein Rest übrig.
        neu.append(q[k] + a * min(weite / sinus, la * 0.4) + b * min(weite / sinus, lb * 0.4))
    return np.array(neu)


def _spalten(werte, mitten, lang):
    """Halbiert die markierten Kanten. mitten sind die Werte in der Mitte jeder Kante, die erste läuft von Ecke 0 nach 1."""
    ganz = np.flatnonzero(~lang.any(1))
    neu, eltern = [werte[ganz]], [ganz]
    for muster in np.unique(lang[lang.any(1)], axis=0):
        hier = np.flatnonzero((lang == muster).all(1))
        anzahl = muster.sum()
        # So drehen, dass die geteilte Kante (oder die ungeteilte) immer an derselben Stelle liegt.
        k = int(np.argmax(muster)) if anzahl == 1 else int(np.argmin(muster)) if anzahl == 2 else 0
        a, b, c = (werte[hier, (k + i) % 3] for i in range(3))
        ab, bc, ca = (mitten[hier, (k + i) % 3] for i in range(3))
        stuecke = {1: [(a, ab, c), (ab, b, c)], 2: [(bc, c, ca), (a, b, bc), (a, bc, ca)], 3: [(a, ab, ca), (ab, b, bc), (ca, bc, c), (ab, bc, ca)]}[anzahl]
        neu += [np.stack(s, 1) for s in stuecke]
        eltern += [hier] * len(stuecke)
    return np.concatenate(neu), np.concatenate(eltern)


def _mitten(werte):
    return (werte + werte[:, [1, 2, 0]]) / 2


def teilen(ecken, farben, leuchten, fein):
    """Halbiert zu lange Kanten, bis alle kurz genug sind. Benachbarte Dreiecke werden dabei gleich geteilt."""
    werte = np.concatenate([ecken, farben, leuchten], axis=2)
    while True:
        lang = np.linalg.norm(werte[:, [1, 2, 0], :3] - werte[:, :, :3], axis=2) > fein[:, None] * 1.001
        if not lang.any():
            return werte[:, :, :3], werte[:, :, 3:6], werte[:, :, 6:]
        werte, eltern = _spalten(werte, _mitten(werte), lang)
        fein = fein[eltern]


def normalen(ecken):
    n = np.cross(ecken[:, 1] - ecken[:, 0], ecken[:, 2] - ecken[:, 0])
    laenge = np.linalg.norm(n, axis=1)
    return n / np.maximum(laenge, 1e-12)[:, None], laenge


# --- Licht ------------------------------------------------------------------------------------------------------

def lampe(ort, staerke, gruppe=0, groesse=(0.3, 0.0, 0.3), nach=(0, -1, 0), rundum=False, kreis=None):
    """Eine Lampe für backen(). gruppe 0 ist warmes Lampenlicht, gruppe 1 das blaue Licht von Bildschirmen."""
    return {"ort": np.array(ort, float), "staerke": staerke, "gruppe": gruppe, "groesse": np.array(groesse, float),
            "nach": np.array(nach, float) / np.linalg.norm(nach), "rundum": rundum, "kreis": kreis}


class Stromkreise:
    """Welche Lampen zusammen an- und ausgehen. Damit rechnet backen() das Licht jedes Kreises einzeln aus.

    anzahl ist die Zahl der Kreise, schirme der Kreis für alles blaue Licht. raum(orte) nennt zu Orten im Modell den Kreis,
    zu dem eine Lampe dort gehört, wenn sie keinen eigenen hat.
    """

    def __init__(self, anzahl, schirme, raum):
        self.anzahl, self.schirme, self.raum = anzahl, schirme, raum

    def lampen(self, lampen):
        """Dieselben Lampen, gruppe ist jetzt die Nummer des Kreises."""
        return [{**l, "gruppe": self.schirme if l["gruppe"] else l["kreis"] if l["kreis"] is not None else int(self.raum(l["ort"][None])[0])} for l in lampen]

    def leuchten(self, bau):
        """Die Leuchtkraft jeder Ecke, aufgeteilt auf die Kreise."""
        teile = []
        for e, l, kreis in zip(bau.ecken, bau.leuchten, bau.kreise):
            neu = np.zeros((len(e), 3, self.anzahl))
            if l.any():
                nummer = np.full(len(e), kreis) if kreis is not None else self.raum(e.mean(1))
                np.put_along_axis(neu, np.broadcast_to(nummer[:, None, None], (len(e), 3, 1)), l[..., :1], 2)
                neu[..., self.schirme] += l[..., 1]
            teile.append(neu)
        return np.concatenate(teile)


def _halbkugel(n, anzahl):
    """Richtungen, die sich gut verteilen und zur Fläche hin häufiger werden (Lambert).

    Alle Punkte einer ebenen Fläche schauen in dieselben Richtungen. Würfelte jeder für sich, wäre jeder ein bisschen
    anders falsch, und auf großen hellen Flächen sähe man Flecken.
    """
    k = np.arange(anzahl)
    u = (k + 0.5) / anzahl
    v = k * 0.61803398875 % 1.0
    r, w = np.sqrt(u)[None], 2 * np.pi * v[None]
    hilfe = np.where(np.abs(n[:, :1]) < 0.7, [[1.0, 0, 0]], [[0, 1.0, 0]])
    a = np.cross(n, hilfe)
    a /= np.linalg.norm(a, axis=1)[:, None]
    b = np.cross(n, a)
    return (a[:, None] * (r * np.cos(w))[..., None] + b[:, None] * (r * np.sin(w))[..., None]
            + n[:, None] * np.broadcast_to(np.sqrt(1 - u), w.shape)[..., None])


def _geteilt(form, art):
    """Ein Feld, in das mehrere Prozesse gleichzeitig schreiben können."""
    zahl = int(np.prod(form))
    return np.frombuffer(mmap.mmap(-1, max(zahl * np.dtype(art).itemsize, 1)), art, zahl).reshape(form)


def _auf_allen_kernen(aufgabe, stuecke):
    """Ruft aufgabe für jedes Stück auf und verteilt sie auf alle Kerne. Ergebnisse schreibt sie in Felder aus _geteilt()."""
    stuecke = list(stuecke)
    kerne = min(os.cpu_count() or 1, len(stuecke))
    if kerne < 2 or "fork" not in multiprocessing.get_all_start_methods():
        for s in stuecke:
            aufgabe(s)
        return
    art = multiprocessing.get_context("fork")
    naechstes = art.Value("i", 0)

    def arbeiten():
        while True:
            with naechstes.get_lock():
                i = naechstes.value
                naechstes.value += 1
            if i >= len(stuecke):
                return
            aufgabe(stuecke[i])

    helfer = [art.Process(target=arbeiten) for _ in range(kerne)]
    for h in helfer:
        h.start()
    for h in helfer:
        h.join()
        if h.exitcode:
            raise RuntimeError("Beim Rechnen auf mehreren Kernen ist etwas schiefgegangen.")


class Lichtrechner:
    """Rechnet aus, wie viel Licht an einem Punkt ankommt: direkt von den Lampen und zurückgeworfen von den Flächen."""

    def __init__(self, ecken, farben, leuchten, fremde, lampen, strahlen, boden, nahbereich, kreise=2):
        from embreex import rtcore_scene
        from embreex.mesh_construction import TriangleMesh

        self.lampen, self.strahlen, self.nahbereich, self.anzahl, self.kreise = lampen, strahlen, nahbereich, len(ecken), kreise
        alle = np.concatenate([ecken] + fremde)
        # Lampengläser werfen selbst keinen Schatten.
        fest = np.concatenate([leuchten.max((1, 2)) == 0] + [np.ones(len(f), bool) for f in fremde])
        if boden is not None:
            g = 200.0
            alle = np.concatenate([alle, [[[-g, boden, -g], [-g, boden, g], [g, boden, g]], [[-g, boden, -g], [g, boden, g], [g, boden, -g]]]])
            fest = np.append(fest, [True, True])
        self.nummern = np.flatnonzero(fest)
        self.szene = rtcore_scene.EmbreeScene()
        TriangleMesh(self.szene, alle[fest].astype(np.float32))
        # Der erste Strahl baut den Suchbaum. Das muss fertig sein, bevor mehrere Prozesse damit rechnen.
        self.szene.run(np.zeros((1, 3), np.float32), np.array([[0, 1, 0]], np.float32), query="OCCLUDED")
        self.richtung, _ = normalen(alle)
        # Das Licht springt etwas heller zurück als in Wirklichkeit. So werden auch dunkle Ecken noch lesbar.
        self.wurf = np.sqrt(farben.mean(2)) * 0.88
        self.licht = np.zeros((len(ecken), 3, kreise))

    def direkt(self, start, n):
        """Wie viel Licht jede Lampe hierher schickt, nach Kreisen getrennt."""
        teile = _geteilt((len(self.lampen), len(start)), np.float32)

        def eine(nummer):
            l = self.lampen[nummer]
            punkte = l["ort"] + np.array([(a, b, c) for a in (-0.4, 0.0, 0.4) for b in (-0.3, 0.3) for c in (-0.4, 0.0, 0.4)]) * l["groesse"]
            punkte = np.unique(punkte.round(4), axis=0)
            for q in punkte:
                weg = q - start
                d = np.linalg.norm(weg, axis=1)
                r = weg / d[:, None]
                ab = 1.0 if l["rundum"] else np.maximum(-(r @ l["nach"]), 0)
                staerke = l["staerke"] * (np.maximum(np.einsum("ij,ij->i", r, n), 0) if n is not None else 0.25) * ab / np.maximum(d, 0.12) ** 2 / len(punkte)
                hell = np.flatnonzero(staerke > 0.0004)
                if len(hell):
                    treffer = self.szene.run(start[hell].astype(np.float32), r[hell].astype(np.float32), (d[hell] - 0.02).astype(np.float32), query="OCCLUDED")
                    teile[nummer, hell] += np.where(treffer < 0, staerke[hell], 0)

        ergebnis = np.zeros((len(start), self.kreise))
        if len(self.lampen):
            _auf_allen_kernen(eine, range(len(self.lampen)))
            for l, teil in zip(self.lampen, teile):
                ergebnis[:, l["gruppe"]] += teil
        return ergebnis

    def umschauen(self, start, n):
        """Schickt Strahlen in alle Richtungen. Gibt zurück, was sie treffen, wie viel Himmel, Enge und Rückseiten man sieht."""
        alle = len(start) * self.strahlen
        treffer, stellen, masse = _geteilt(alle, np.int32), _geteilt((alle, 3), np.float32), _geteilt((len(start), 3), np.float64)
        stueck = max(1, 400000 // self.strahlen)

        def eines(i):
            r = _halbkugel(n[i:i + stueck], self.strahlen).reshape(-1, 3)
            antwort = self.szene.run(np.repeat(start[i:i + stueck], self.strahlen, 0).astype(np.float32), r.astype(np.float32), query="INTERSECT", output=True)
            frei = antwort["primID"] < 0
            nummer = np.where(frei, 0, self.nummern[np.maximum(antwort["primID"], 0)])
            vorn = np.einsum("ij,ij->i", self.richtung[nummer], r) < 0
            eng = np.where(frei, 0, np.clip(1 - antwort["tfar"] / self.nahbereich, 0, 1))
            masse[i:i + stueck] = np.stack([x.reshape(-1, self.strahlen).mean(1) for x in (frei, eng, ~frei & ~vorn)], 1)
            j = slice(i * self.strahlen, i * self.strahlen + len(r))
            treffer[j] = np.where(~frei & vorn & (nummer < self.anzahl), nummer, -1)
            stellen[j] = np.stack([1 - antwort["u"] - antwort["v"], antwort["u"], antwort["v"]], 1)

        _auf_allen_kernen(eines, range(0, len(start), stueck))
        return treffer, stellen, masse

    def zurueckgeworfen(self, treffer, stellen):
        """Was von den Flächen hierher zurückspringt, wenn auf ihnen self.licht liegt."""
        from scipy.sparse import csr_matrix

        flaeche = (self.licht * self.wurf[:, :, None]).reshape(-1, self.licht.shape[2]).astype(np.float32)
        zahl = len(treffer) // self.strahlen
        an = _geteilt((zahl, flaeche.shape[1]), np.float64)
        stueck = max(1, 1500000 // self.strahlen)

        def eines(i):
            j = slice(i * self.strahlen, (i + stueck) * self.strahlen)
            gut = treffer[j] >= 0
            spalte = (treffer[j][gut][:, None] * 3 + np.arange(3, dtype=np.int32)).ravel()
            reihen = np.concatenate([[0], np.cumsum(gut.reshape(-1, self.strahlen).sum(1))]) * 3
            an[i:i + stueck] = csr_matrix((stellen[j][gut].ravel(), spalte, reihen), shape=(len(reihen) - 1, len(flaeche))) @ flaeche / self.strahlen

        _auf_allen_kernen(eines, range(0, zahl, stueck))
        return an


def _einmalig(orte, n, zur_mitte):
    """Gleiche Punkte mit gleicher Richtung nur einmal rechnen. Gibt Startpunkte, Richtungen und den Weg zurück."""
    schluessel = np.round(np.concatenate([orte * 2000, n * 200], 1)).astype(np.int64)
    _, erste, zurueck = np.unique(schluessel, axis=0, return_index=True, return_inverse=True)
    o, n, m = orte[erste], n[erste], zur_mitte[erste]
    # Ein kleines Stück zur Mitte des Dreiecks, damit der Punkt nicht in der Nachbarwand steckt.
    start = o + n * 0.003 + m * np.minimum(0.012 / np.maximum(np.linalg.norm(m, axis=1), 1e-9), 0.4)[:, None]
    return start, n, zurueck.ravel()


def _auffuellen(werte, begraben):
    """Ecken, die in einem anderen Teil stecken, sind ganz dunkel. Sie übernehmen das Licht ihrer Nachbarn."""
    for _ in range(6):
        if not begraben.any():
            break
        gut = ~begraben
        summe = np.einsum("ijk,ij->ik", werte, gut)
        zahl = gut.sum(1)
        neu = np.where((zahl > 0)[:, None], summe / np.maximum(zahl, 1)[:, None], 0)
        werte = np.where((begraben & (zahl > 0)[:, None])[..., None], neu[:, None], werte)
        begraben = begraben & (zahl == 0)[:, None]
    return werte


def _glaetten(werte, von, leuchtet, ab, runden=2, weit=0.25):
    """Mischt das Licht jeder Ecke mit dem ihrer Nachbarn auf derselben ebenen Fläche. Das nimmt Schatten die Zacken.

    leuchtet sind Lampengläser, sie bleiben, wie sie sind. Das Licht steht in werte ab der Spalte ab.
    """
    n, _ = normalen(werte[..., :3])
    schluessel = np.round(np.concatenate([werte[..., :3].reshape(-1, 3) * 4000, np.repeat(n, 3, 0) * 50, np.repeat(von, 3)[:, None]], 1)).astype(np.int64)
    _, punkt = np.unique(schluessel, axis=0, return_inverse=True)
    punkt = punkt.ravel()
    anzahl, spalten = punkt.max() + 1, range(ab, werte.shape[2])
    fest = np.bincount(punkt, leuchtet.ravel(), anzahl) > 0
    a = punkt.reshape(-1, 3)
    b, laenge = a[:, [1, 2, 0]], np.linalg.norm(werte[:, [1, 2, 0], :3] - werte[..., :3], axis=2).ravel()
    # Weit entfernte Nachbarn zählen nicht, nahe umso mehr.
    zahl = np.where(laenge < weit, 1 / np.maximum(laenge, 0.01), 0)
    von_, nach = np.concatenate([a.ravel(), b.ravel()]), np.concatenate([b.ravel(), a.ravel()])
    zahl = np.concatenate([zahl, zahl])
    summe = np.bincount(von_, zahl, anzahl)
    licht = np.stack([np.bincount(punkt, werte[..., k].ravel(), anzahl) for k in spalten], 1) / np.bincount(punkt)[:, None]
    for _ in range(runden):
        rund = np.stack([np.bincount(von_, zahl * licht[nach, k], anzahl) for k in range(len(spalten))], 1) / np.maximum(summe, 1e-9)[:, None]
        licht = np.where(((summe > 0) & ~fest)[:, None], (licht + rund) / 2, licht)
    werte[..., ab:] = licht[a]
    return werte


class _Licht:
    """Alles Licht, das an einem Punkt ankommt: von jedem Kreis und vom Himmel. Merkt sich, was die Strahlen von dort aus treffen.

    offen ist (Kreis, Lichtrechner, Bereich): Der Kreis ist das Himmelslicht, das zusätzlich hereinkommt, wenn eine Tür nach
    draußen offen ist. Der zweite Rechner kennt das Schiff mit offener Tür. Außerhalb des Bereichs zählt es nicht.
    """

    def __init__(self, rechner, offen, himmelswurf, start, n):
        self.rechner, self.offen, self.himmelswurf = rechner, offen, himmelswurf
        self.treffer, self.stellen, self.masse = rechner.umschauen(start, n)
        self.direkt = np.column_stack([rechner.direkt(start, n), self.masse[:, 0]])
        if offen:
            kreis, zweiter, bereich = offen
            self.hier = np.flatnonzero(bereich(start))
            if len(self.hier):
                self.dort = zweiter.umschauen(start[self.hier], n[self.hier])
                self.direkt[self.hier, kreis] = np.maximum(self.dort[2][:, 0] - self.masse[self.hier, 0], 0)

    def ankommen(self, licht):
        """licht liegt gerade auf allen Flächen. Gibt zurück, was danach an den Punkten ankommt."""
        self.rechner.licht = licht
        an = self.rechner.zurueckgeworfen(self.treffer, self.stellen)
        an[:, -1] *= self.himmelswurf
        if self.offen and len(self.hier):
            kreis, zweiter, _ = self.offen
            zweiter.licht = licht[..., kreis:kreis + 1]
            an[:, kreis] = 0
            an[self.hier, kreis] = zweiter.zurueckgeworfen(*self.dort[:2])[:, 0] * self.himmelswurf
        return self.direkt + an


def backen(ziele, umgebung=(), lampen=(), strahlen=96, runden=3, boden=None, schmutz=0.4, nahbereich=0.4, feinheit=3,
           kreise=None, himmelswurf=0.0, offen=None, gitter=None):
    """Rechnet für jede Ecke aus, wie viel Himmel sie sieht und wie viel Lampenlicht sie bekommt.

    ziele sind Bauten, die das Licht bekommen, umgebung wirft nur Schatten. Gibt pro Ziel zurück:
    Ecken, Farben mit Himmelsanteil als vierten Wert und Licht (Lampen, Bildschirme).
    boden ist die Höhe einer großen Fläche unter allem, zum Beispiel der Erdboden.
    Wo sich das Licht schnell ändert, werden die Dreiecke bis zu feinheit-mal weiter geteilt.

    Mit kreise (Stromkreise) hat das Licht für jeden Kreis einen eigenen Wert. himmelswurf sagt, wie viel vom Himmelslicht die
    Flächen weitergeben. offen ist (Kreis, Umgebung, Bereich) für eine Tür nach draußen, siehe _Licht.
    gitter sind Orte in der Luft. Für sie kommt am Ende dazu, wie viel Licht dort von oben, von den Seiten und von unten ankommt
    (Form: Orte, 3, Kreise und Himmel), und ob der Ort frei ist oder in etwas steckt.
    """
    k_ = kreise.anzahl if kreise else 2
    teile = []
    for z in ziele:
        e, f, l, n = z.alles()
        teile.append(teilen(e, f, kreise.leuchten(z) if kreise else l, n))
    lampen = kreise.lampen(lampen) if kreise else lampen
    von = np.repeat(np.arange(len(teile)), [len(t[0]) for t in teile])
    werte = np.concatenate([np.concatenate(t, 2) for t in teile])
    n, laenge = normalen(werte[..., :3])
    gut = laenge > 1e-9
    werte, von, n = werte[gut], von[gut], n[gut]
    ecken = werte[..., :3]

    def rechner_fuer(bauten, licht):
        return Lichtrechner(ecken, werte[..., 3:6], werte[..., 6:6 + k_], [teilen(*u.alles())[0] for u in bauten], licht, strahlen, boden, nahbereich, k_)

    rechner = rechner_fuer(umgebung, lampen)
    if offen:
        offen = (offen[0], rechner_fuer(offen[1], ()), offen[2])

    start, p, zurueck = _einmalig(ecken.reshape(-1, 3), np.repeat(n, 3, 0), (ecken.mean(1, keepdims=True) - ecken).reshape(-1, 3))
    punkte = _Licht(rechner, offen, himmelswurf, start, p)
    begraben = (punkte.masse[:, 2] > 0.3)[zurueck].reshape(-1, 3)

    def auf_flaechen(licht):
        return _auffuellen(licht[zurueck].reshape(-1, 3, licht.shape[1]), begraben)

    licht = punkte.direkt
    for _ in range(runden if len(lampen) else 0):
        licht = punkte.ankommen(auf_flaechen(licht))
    fertig = auf_flaechen(licht)
    # An jeder Ecke stehen jetzt: Ort, Farbe, Leuchtkraft je Kreis, Licht je Kreis, Himmel, Enge
    LICHT, HIMMEL, ENGE = slice(6 + k_, 6 + 2 * k_), 6 + 2 * k_, 7 + 2 * k_
    werte = np.concatenate([werte, fertig, _auffuellen(punkte.masse[zurueck, 1:2].reshape(-1, 3, 1), begraben)], 2)
    del punkte

    def helligkeit(w):
        """Wie hell die Stelle aussieht: mit allem Licht zusammen und mit jedem Kreis allein."""
        farbe = w[..., 3:6].mean(-1) * (1 - schmutz * np.clip(w[..., ENGE] * 1.6 - 0.12, 0, 1))
        alles = np.sqrt(farbe * (w[..., LICHT].sum(-1) + w[..., HIMMEL] * 0.7) + 1e-4)
        return np.concatenate([alles[..., None], np.sqrt(farbe[..., None] * w[..., LICHT] + 1e-3) * 0.6], -1) if kreise else alles[..., None]

    for _ in range(feinheit):
        n, _ = normalen(werte[..., :3])
        mitten = _mitten(werte)
        weite = np.linalg.norm(werte[:, [1, 2, 0], :3] - werte[..., :3], axis=2)
        i, k = np.nonzero((weite > 0.09) & (werte[..., 6:6 + k_].max((1, 2)) == 0)[:, None])
        if not len(i):
            break
        start, p, zurueck_ = _einmalig(mitten[i, k, :3], n[i], werte[i, :, :3].mean(1) - mitten[i, k, :3])
        neue = _Licht(rechner, offen, himmelswurf, start, p)
        genau = np.concatenate([neue.ankommen(fertig), neue.masse[:, 1:2]], 1)
        echt = (neue.masse[:, 2] <= 0.3)[zurueck_]
        i, k = i[echt], k[echt]
        geschaetzt = helligkeit(mitten[i, k])
        mitten[i, k, 6 + k_:] = genau[zurueck_[echt]]
        lang = np.zeros(weite.shape, bool)
        lang[i, k] = (np.abs(helligkeit(mitten[i, k]) - geschaetzt) > 0.028).any(-1)
        # Beide Dreiecke an einer Kante müssen gleich entscheiden, sonst entsteht dort ein feiner Riss.
        a, b = np.round(werte[..., :3] * 4000).astype(np.int64), np.round(werte[:, [1, 2, 0], :3] * 4000).astype(np.int64)
        tausch = (a[..., 0] * 7919 + a[..., 1] * 104729 + a[..., 2]) > (b[..., 0] * 7919 + b[..., 1] * 104729 + b[..., 2])
        kante = np.where(tausch[..., None], np.concatenate([b, a], 2), np.concatenate([a, b], 2)).reshape(-1, 6)
        _, gruppe = np.unique(kante, axis=0, return_inverse=True)
        gruppe = gruppe.ravel()
        lang = (np.bincount(gruppe, lang.ravel()) > 0)[gruppe].reshape(-1, 3)
        if not lang.any():
            break
        werte, eltern = _spalten(werte, mitten, lang)
        von = von[eltern]

    lampenglas = werte[..., 6:6 + k_].max(2) > 0
    werte = _glaetten(werte, von, lampenglas, 6 + k_)
    licht = np.where(lampenglas[..., None], werte[..., 6:6 + k_], werte[..., LICHT])
    # In Ecken sammelt sich Schmutz.
    dreck = np.where(lampenglas, 1.0, 1 - schmutz * np.clip(werte[..., ENGE] * 1.6 - 0.12, 0, 1))
    farben = np.dstack([werte[..., 3:6] * dreck[..., None], np.clip(werte[..., HIMMEL], 0, 1)])
    ergebnis = [(werte[von == i, :, :3], farben[von == i], licht[von == i]) for i in range(len(ziele))]
    if gitter is None:
        return ergebnis
    gitter = np.asarray(gitter, float)
    luft = _Licht(rechner, offen, himmelswurf, np.repeat(gitter, 6, 0), np.tile(np.concatenate([np.eye(3), -np.eye(3)]), (len(gitter), 1)))
    an = luft.ankommen(fertig).reshape(len(gitter), 6, -1)
    dreierlei = np.stack([an[:, 1], an[:, [0, 2, 3, 5]].mean(1), an[:, 4]], 1)
    return ergebnis, dreierlei, luft.masse[:, 2].reshape(-1, 6).max(1) < 0.3


# --- Datei ------------------------------------------------------------------------------------------------------

def speichern(name, *teile, ziel=ZIEL):
    """Speichert Teile mit kantigen Flächen. Jedes Teil ist (Ecken, Farben, Licht) aus backen() oder ein Bau aus Glas.
    Ein vierter Wert nennt das Material, wenn es nicht "lack" ist (siehe Bau.nach_slots).

    Farben hat vier Werte: Farbe und Himmelsanteil, bei Glas die Deckkraft. Im Spiel bekommen die Teile
    die Materialien aus szenen/material/ (lack.tres, glas.tres und die Farbslots), das regelt die .import-Datei neben dem Modell.
    """
    flaechen = []
    for teil in teile:
        if isinstance(teil, Bau):
            stoff, (ecken, farben, licht, _) = "glas", teil.alles()
            farben = np.dstack([farben, np.full(farben.shape[:2], 0.16)])
        else:
            ecken, farben, licht, stoff = teil if len(teil) == 4 else (*teil, "lack")
        n, laenge = normalen(ecken)
        gut = laenge > 1e-10
        flaechen.append((stoff, ecken[gut], np.repeat(n[gut][:, None], 3, 1), farben[gut], licht[gut]))
    schreiben(name, flaechen, ziel)


def nur_schatten(name, *bauten, ziel=ZIEL):
    """Eine Form, die nur Schatten wirft. Sie hat dieselben Flächen wie das sichtbare Modell, aber ohne die vielen kleinen Dreiecke,
    die dort das eingerechnete Licht brauchen (feinheit in backen)."""
    ecken = np.concatenate([b.alles()[0] for b in bauten])
    schreiben(name, [("lack", ecken[normalen(ecken)[1] > 1e-10])], ziel)


# Heller wird keine Stelle, wenn das Licht als ganze Zahl in der Datei steht. Dieselbe Zahl steht in spiel/shader/innenlicht.gdshaderinc.
HELLSTES = 4.0


def schreiben(name, flaechen, ziel=ZIEL):
    """Schreibt eine GLB-Datei. Jede Fläche ist (Material, Ecken, Normalen, Farben, UV), alles mit je drei Ecken pro Dreieck.

    UV hat zwei Werte pro Ecke. Sind es vier, landen die letzten beiden in UV2 (für die Höhlen, siehe hoehlen.py).
    Sind es mehr, kommen immer je zwei in ein weiteres UV. Godot macht aus UV3 bis UV8 die Felder CUSTOM0 bis CUSTOM2.
    Damit die Datei dabei klein bleibt, stehen Farben und Licht dann als ganze Zahlen darin, 65535 bedeutet beim Licht HELLSTES.
    Kommen nach dem Material nur Ecken, stehen auch nur Ecken in der Datei (siehe nur_schatten).
    """
    bloecke, teile, zugriff, zahlen, material = [], [], [], [], []
    for stoff, ecken, *aussehen in flaechen:
        alles = ecken
        if aussehen:
            # Dunkle Farben brauchen feine Stufen. Deshalb stehen die Farben so in der Datei, wie der Bildschirm sie zählt.
            richtung, farben, licht = aussehen
            farben = np.dstack([schirmwert(np.clip(farben[..., :3], 0, 1)), farben[..., 3]])
            alles = np.concatenate([ecken, richtung, farben, licht], 2)
        alles = alles.reshape(-1, alles.shape[2]).astype("<f4")
        _, erste, index = np.unique(np.round(alles * 4096).astype(np.int64), axis=0, return_index=True, return_inverse=True)
        alles, index = alles[erste], index.ravel().astype("<u4")
        a, viele = len(zugriff), alles.shape[1] > 14
        felder = {"POSITION": alles[:, 0:3]}
        if aussehen:
            felder |= {"NORMAL": alles[:, 3:6], "COLOR_0": alles[:, 6:10]}
        for i in range(10, alles.shape[1], 2):
            felder[f"TEXCOORD_{(i - 10) // 2}"] = alles[:, i:i + 2] / (HELLSTES if viele else 1)
        if viele:
            felder = {name_: f if name_ in ("POSITION", "NORMAL") else np.round(np.clip(f, 0, 1) * 65535).astype("<u2") for name_, f in felder.items()}
        zugriff += [{"bufferView": a + i, "componentType": 5123 if f.dtype == "<u2" else 5126, "count": len(alles), "type": f"VEC{f.shape[1]}",
                     **({"normalized": True} if f.dtype == "<u2" else {})} for i, f in enumerate(felder.values())]
        zugriff[a]["min"], zugriff[a]["max"] = alles[:, 0:3].min(0).tolist(), alles[:, 0:3].max(0).tolist()
        zugriff.append({"bufferView": a + len(felder), "componentType": 5125, "count": len(index), "type": "SCALAR"})
        bloecke += [np.ascontiguousarray(f).tobytes() for f in felder.values()] + [index.tobytes()]
        teile.append({"attributes": {name_: a + i for i, name_ in enumerate(felder)}, "indices": a + len(felder), "material": len(material)})
        material.append({"name": stoff, **({"alphaMode": "BLEND"} if stoff == "glas" else {}), "pbrMetallicRoughness": {"metallicFactor": 0}})
        zahlen.append(len(index) // 3)
    starts = np.cumsum([0] + [len(b) for b in bloecke])
    daten = b"".join(bloecke)
    baum = {
        "asset": {"version": "2.0", "generator": "werkzeuge/formen.py"},
        "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"name": name, "mesh": 0}],
        "meshes": [{"name": name, "primitives": teile}], "materials": material, "accessors": zugriff,
        "bufferViews": [{"buffer": 0, "byteOffset": int(starts[i]), "byteLength": len(b)} for i, b in enumerate(bloecke)],
        "buffers": [{"byteLength": len(daten)}],
    }
    text = json.dumps(baum).encode()
    text += b" " * (-len(text) % 4)
    (ziel / f"{name}.glb").write_bytes(
        struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(daten))
        + struct.pack("<I4s", len(text), b"JSON") + text + struct.pack("<I4s", len(daten), b"BIN\0") + daten)
    _import_einstellen(ziel / f"{name}.glb.import", {m["name"] for m in material})
    print(f"{name}: {' / '.join(map(str, zahlen))} Dreiecke")


def _import_einstellen(datei, stoffe):
    """Sagt Godot, welche Materialien das Modell bekommt, und dass es nichts vereinfachen soll."""
    text = datei.read_text() if datei.exists() else '[remap]\n\nimporter="scene"\nimporter_version=1\ntype="PackedScene"\n\n[params]\n'
    materialien = {s: {"use_external/enabled": True, "use_external/path": f"res://szenen/material/{s}.tres"} for s in sorted(stoffe)}
    for name, wert in {"_subresources": json.dumps({"materials": materialien}), "meshes/generate_lods": "false",
                       "meshes/ensure_tangents": "false", "meshes/force_disable_compression": "true"}.items():
        start = text.find(f"\n{name}=")
        start = len(text.rstrip("\n")) if start < 0 else start
        ende, tiefe = start + 1, 0
        # Ein Wert kann über mehrere Zeilen gehen, solange noch Klammern offen sind.
        while ende < len(text) and (tiefe or text[ende] != "\n"):
            tiefe += {"{": 1, "}": -1}.get(text[ende], 0)
            ende += 1
        text = text[:start] + f"\n{name}={wert}" + (text[ende:] or "\n")
    datei.write_text(text)
