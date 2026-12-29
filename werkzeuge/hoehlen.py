"""Baut die Höhlen: Eingang aus großen Felsen, Gang, Kammern, Tropfsteine und den See.

Eine Höhle ist zuerst nur eine Rechenvorschrift: `Hoehle.luft` sagt für jeden Punkt, wie viele Meter es bis zur nächsten
Felswand sind, und im Fels ist die Zahl negativ. Kammern und Brocken sind darin Körper mit ebenen Flächen, wie mit dem
Meißel gehauen. `vernetzen` macht daraus ein lückenloses Netz, dessen Ecken genau auf den Kanten liegen
(das Verfahren heißt "dual contouring"). Danach rechnet `belichten` aus, wie weit das Tageslicht in die Höhle kommt.

Der Nullpunkt liegt im Eingang auf dem Boden. Nach -Z geht es in den Berg hinein, nach +Z ins Freie. Das Gelände hat an
jedem Eingang dieselbe Form (KLIPPE, siehe gelaende.gd), deshalb passt jede Höhle an jeden Platz.

Aufruf: python3 hoehlen.py [NAME ...]      Ohne Namen baut es alle vier und schreibt spiel/skripte/hoehlenplan.gd.
Braucht numpy, embreex und scipy. Das Material ist spiel/szenen/material/hoehle.tres.

Bedeutung der Werte an jeder Ecke: Farbe, a = Himmelsanteil, UV.x = Tageslicht, das bis hierher kommt,
UV.y und UV2 = Abstand zu den drei Kanten des Dreiecks in Metern, wenn es dort einen Grat gibt, sonst 9.
"""
import heapq
import pathlib
import sys

import numpy as np
from scipy.ndimage import label
from scipy.spatial import ConvexHull, cKDTree

from formen import farbwert, normalen, schreiben
from natur import ERDE, STEIN, STEIN_DUNKEL, brocken, mischen, norm, rauschen, verteilt

PLAN = pathlib.Path(__file__).parent.parent / "spiel" / "skripte" / "hoehlenplan.gd"

# So hoch ist das Gelände zwei Meter hinter der Schwelle, je nach Abstand zur Mitte (beides in Metern).
KLIPPE = ([0, 2, 4, 6, 8], [5.4, 5.0, 3.6, 1.8, 0.6])
# So breit ist ein Würfel im Raster, aus dem das Netz entsteht.
WEITE = 0.4
FERN = 9.0
# Halbe Breite, Höhe und Tiefe eines Lochs für Erz. natur.erzfuellung passt hinein.
NISCHE = (0.62, 0.5, 0.58)
# Loses Geröll trägt statt FERN diese Zahl. Daran erkennt hoehle.gd die Steinchen, über die niemand stolpern soll.
GEROELL = 10.0


class Baufehler(Exception):
    """Etwas an der Höhle stimmt nicht, zum Beispiel ein Loch im Fels."""


# --- Körper mit ebenen Flächen ------------------------------------------------------------------------------------

class Koerper:
    """Ein Körper aus Ebenen. abstand() ist außen positiv und innen negativ."""

    def __init__(self, richtung, weit, mitte, radius):
        self.n, self.d, self.mitte, self.radius = richtung, weit, np.asarray(mitte, float), radius

    def abstand(self, p):
        return (p @ self.n.T - self.d).max(1)


def gehauen(radien, ort, samen, schnitte=15, dreh=0.0, kippen=0.0, streuung=0.24, weite=(0.74, 1.0)):
    """Ein Körper wie natur.brocken: eine Kugel mit vielen Schnitten."""
    w = np.random.default_rng(samen)
    n = norm(verteilt(schnitte) + w.normal(0, streuung, (schnitte, 3)))
    d = w.uniform(*weite, schnitte)
    a, b = np.radians(dreh), np.radians(kippen)
    matrix = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]) @ np.array([[1, 0, 0], [0, np.cos(b), -np.sin(b)], [0, np.sin(b), np.cos(b)]])
    n = (n / np.asarray(radien, float)) @ matrix.T
    lang = np.linalg.norm(n, axis=1)
    n = n / lang[:, None]
    return Koerper(n, d / lang + n @ np.asarray(ort, float), ort, max(radien) * 1.5)


def aus_punkten(punkte):
    """Die straffe Hülle um ein paar Punkte."""
    p = np.asarray(punkte, float)
    ebenen = np.unique(ConvexHull(p, qhull_options="QJ").equations.round(6), axis=0)
    return Koerper(ebenen[:, :3], -ebenen[:, 3], p.mean(0), np.linalg.norm(p - p.mean(0), axis=1).max())


def gang(punkte, breit, hoch, samen):
    """Ein Gang entlang einer Linie. Der Querschnitt ist ein unregelmäßiges Achteck."""
    w = np.random.default_rng(samen)
    p = np.asarray(punkte, float)
    umriss = np.array([(-0.92, -0.2), (-1.0, 0.36), (-0.86, 0.72), (-0.42, 0.97), (0.3, 1.0), (0.82, 0.78), (1.0, 0.4), (0.92, -0.2)])
    weg = norm(np.gradient(p, axis=0))
    ringe = []
    for ort, r in zip(p, weg):
        quer = norm(np.cross(r, [0, 1, 0]))
        u = umriss * (1 + w.uniform(-0.05, 0.05, umriss.shape))
        ringe.append(ort + quer * u[:, :1] * breit / 2 + np.array([0, 1.0, 0]) * u[:, 1:] * hoch)
    # Die Stücke überlappen sich, sonst stünde dazwischen eine hauchdünne Wand.
    stueck = norm(p[1:] - p[:-1]) * 0.8
    return [aus_punkten(np.concatenate([a - s, b + s])) for a, b, s in zip(ringe[:-1], ringe[1:], stueck)]


def _vereint(koerper, p, nah=1.2):
    """Der kleinste Abstand zu mehreren Körpern. Weit weg genügt eine Schätzung, das spart viel Zeit."""
    d = np.full(len(p), 1e6)
    for k in koerper:
        grob = np.linalg.norm(p - k.mitte, axis=1) - k.radius
        d = np.minimum(d, np.maximum(grob, nah))
        hier = grob < nah
        if hier.any():
            d[hier] = np.minimum(d[hier], k.abstand(p[hier]))
    return d


# --- Netz ---------------------------------------------------------------------------------------------------------

def vernetzen(f, von, bis, weite=WEITE):
    """Das Netz an der Grenze zwischen Fels (f < 0) und Luft. Gibt Punkte und Dreiecke zurück, die in die Luft zeigen."""
    achsen = [np.arange(a, b + weite / 2, weite) for a, b in zip(von, bis)]
    gitter = np.stack(np.meshgrid(*achsen, indexing="ij"), -1)
    form = np.array(gitter.shape[:3])
    werte = f(gitter.reshape(-1, 3)).reshape(form)
    zellen = form - 1
    summe_a, summe_b = np.zeros((zellen.prod(), 3, 3)), np.zeros((zellen.prod(), 3))
    mitte, zahl = np.zeros((zellen.prod(), 3)), np.zeros(zellen.prod())
    vierecke = []
    for achse in range(3):
        schritt = np.eye(3, dtype=int)[achse]
        vorn = tuple(slice(None, -1) if i == achse else slice(None) for i in range(3))
        hinten = tuple(slice(1, None) if i == achse else slice(None) for i in range(3))
        a, b = werte[vorn], werte[hinten]
        ort = np.argwhere((a < 0) != (b < 0))
        # Kanten am Rand des Rasters haben nicht vier Nachbarzellen.
        b1, b2 = [i for i in range(3) if i != achse]
        ort = ort[(ort[:, b1] > 0) & (ort[:, b2] > 0) & (ort[:, b1] < zellen[b1]) & (ort[:, b2] < zellen[b2])]
        if not len(ort):
            continue
        i = tuple(ort.T)
        wa, wb = a[i], b[i]
        start = gitter[i]
        t0, t1 = np.zeros(len(ort)), np.full(len(ort), weite)
        # Die Grenze auf der Kante genau suchen.
        for _ in range(5):
            t = t0 + (t1 - t0) * np.clip(wa / (wa - wb), 0.05, 0.95)
            w = f(start + t[:, None] * schritt)
            links = (w < 0) == (wa < 0)
            t0, wa = np.where(links, t, t0), np.where(links, w, wa)
            t1, wb = np.where(links, t1, t), np.where(links, wb, w)
        p = start + (t0 + (t1 - t0) * np.clip(wa / (wa - wb), 0, 1))[:, None] * schritt
        e = 0.02
        n = norm(np.stack([f(p + np.eye(3)[k] * e) - f(p - np.eye(3)[k] * e) for k in range(3)], 1))
        ecken = []
        for u, v in ((-1, -1), (0, -1), (0, 0), (-1, 0)):
            z = ort.copy()
            z[:, b1] += u
            z[:, b2] += v
            nummer = np.ravel_multi_index(tuple(z.T), zellen)
            np.add.at(summe_a, nummer, n[:, :, None] * n[:, None, :])
            np.add.at(summe_b, nummer, n * (n * p).sum(1, keepdims=True))
            np.add.at(mitte, nummer, p)
            np.add.at(zahl, nummer, 1)
            ecken.append(nummer)
        ecken = np.stack(ecken, 1)
        # Liegt der Fels am Anfang der Kante, zeigt die Fläche in Richtung der Achse.
        andersherum = (a[i] < 0) == (achse == 1)
        vierecke.append(np.where(andersherum[:, None], ecken[:, ::-1], ecken))
    vierecke = np.concatenate(vierecke)
    benutzt, vierecke = np.unique(vierecke, return_inverse=True)
    vierecke = vierecke.reshape(-1, 4)
    m = mitte[benutzt] / zahl[benutzt, None]
    # Der Punkt jeder Zelle liegt möglichst nah an allen Ebenen, die durch sie gehen. So sitzt er genau auf der Kante.
    zug = 0.04
    x = np.linalg.solve(summe_a[benutzt] + np.eye(3) * zug, (summe_b[benutzt] + m * zug)[..., None])[..., 0]
    unten = np.stack(np.unravel_index(benutzt, zellen), 1) * weite + np.array([k[0] for k in achsen])
    x = np.clip(x, unten - weite * 0.02, unten + weite * 1.02)
    # An spitzen Ecken trifft das nicht immer. Wer noch daneben liegt, rutscht auf kürzestem Weg zum Fels.
    for _ in range(6):
        w = f(x)
        weg = np.abs(w) > 0.03
        hin = np.stack([f(x[weg] + s) - f(x[weg] - s) for s in np.eye(3) * 0.01], 1) / 0.02
        x[weg] -= hin * (0.8 * w[weg] / np.maximum((hin ** 2).sum(1), 0.2))[:, None]
    # Jedes Viereck so teilen, dass der Knick zum Fels passt.
    quer = [np.abs(f((x[vierecke[:, i]] + x[vierecke[:, i + 2]]) / 2)) for i in (0, 1)]
    q = np.where((quer[0] <= quer[1])[:, None], vierecke, np.roll(vierecke, -1, 1))
    dreiecke = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    _, laenge = normalen(x[dreiecke])
    return x, dreiecke[laenge > 1e-5]


def grate(punkte, dreiecke, ab=32.0):
    """Für jede Ecke der Abstand zu den drei Kanten ihres Dreiecks, wenn dort ein Grat ist, sonst FERN."""
    e = punkte[dreiecke]
    n, doppelt = normalen(e)
    kante = np.concatenate([dreiecke[:, [0, 1]], dreiecke[:, [1, 2]], dreiecke[:, [2, 0]]])
    _, nummer = np.unique(np.sort(kante, 1), axis=0, return_inverse=True)
    nummer = nummer.ravel()
    ordnung = np.argsort(nummer, kind="stable")
    gleich = nummer[ordnung][1:] == nummer[ordnung][:-1]
    a, b = ordnung[:-1][gleich], ordnung[1:][gleich]
    von, nach = a % len(dreiecke), b % len(dreiecke)
    knick = (n[von] * n[nach]).sum(1) < np.cos(np.radians(ab))
    # Nach außen gewölbt ist der Fels dort, wo der Nachbar hinter der eigenen Fläche liegt.
    aussen = ((e[nach].mean(1) - e[von].mean(1)) * n[von]).sum(1) < 0
    grat = np.zeros(len(kante), bool)
    grat[a] = grat[b] = knick & aussen
    grat = grat.reshape(3, -1).T
    lang = np.linalg.norm(e[:, [1, 2, 0]] - e, axis=2)
    hoch = doppelt[:, None] / np.maximum(lang, 1e-6)
    ergebnis = np.full((len(dreiecke), 3, 3), FERN)
    for k in range(3):
        ergebnis[grat[:, k], :, k] = 0.0
        ergebnis[grat[:, k], (k + 2) % 3, k] = hoch[grat[:, k], k]
    return ergebnis


# --- Eine Höhle ---------------------------------------------------------------------------------------------------

def klippe(x, z):
    """Die Höhe des Geländes am Eingang, so wie gelaende.gd es dort formt. Hinter den Felsen des Tors steigt es nur noch."""
    return np.interp(np.abs(x), *KLIPPE) * np.clip(-z / 2, 0, 1) + np.clip(-2 - z, 0, 2.6) * 0.3 + np.maximum(-4.6 - z, 0) * 3.0


# Die acht Richtungen für den Weg nach draußen (x, z). Dieselbe Reihenfolge steht in hoehle.gd.
SEITEN = [(0, 1), (1, 1), (1, 0), (1, -1), (0, -1), (-1, -1), (-1, 0), (-1, 1)]


def von_draussen(x, z, offen):
    """Welche Felder der Karte man vom Eingang aus erreicht, ohne ein Feld zu betreten, das nicht offen ist."""
    nummern, _ = label(offen)
    eingang = nummern[np.abs(x).argmin(), np.abs(z - 1.0).argmin()]
    return (nummern == eingang) & (eingang > 0)


class Hoehle:
    """Sammelt Räume und Felsen. räume sind Hohlräume, felsen stehen darin, tor sind die großen Brocken am Eingang."""

    def __init__(self, name, samen, tiefen):
        self.name, self.samen = name, samen
        self.wuerfel = np.random.default_rng(samen)
        self.raeume, self.felsen, self.tor = [], [], []
        # Hängende und stehende Tropfsteine: Ort, Länge, Dicke und 1 (hängt) oder -1 (steht).
        self.tropfen = []
        # Punkte (x, z, Höhe), dazwischen verläuft der Boden weich.
        self.tiefen = np.array(tiefen, float)
        self.see = None
        self.spalt = None
        # Löcher in der Wand, in denen das Erz sitzt, mit Ort und Richtung in den Raum.
        self.nischen, self.nischenorte, self.nischenrichtungen = [], np.zeros((0, 3)), np.zeros((0, 3))

    def boden(self, x, z):
        d = (x[:, None] - self.tiefen[:, 0]) ** 2 + (z[:, None] - self.tiefen[:, 1]) ** 2 + 1.0
        g = d ** -2.0
        h = (g * self.tiefen[:, 2]).sum(1) / g.sum(1)
        p = np.stack([x, x * 0, z], 1)
        h = h + (rauschen(p, 2.6, self.samen + 1) * 0.07 + rauschen(p, 1.1, self.samen + 2) * 0.03) * np.clip(-z / 3, 0, 1)
        # An der Schwelle taucht der Boden unter die Wiese.
        h = h + np.where(z > -1.0, 0.03 - np.maximum(z, 0) * 0.16, 0.0)
        if self.see:
            cx, cz, rx, rz, tief = self.see[:5]
            r = np.sqrt(((x - cx) / rx) ** 2 + ((z - cz) / rz) ** 2) + rauschen(p, 2.2, self.samen + 4) * 0.08
            h = h - tief * (1 - np.clip(r, 0, 1) ** 2.2)
        return h

    def hohl(self, p):
        """Wie weit man in den Räumen von der Wand weg ist, ohne die Felsen darin."""
        return np.minimum(-_vereint(self.raeume, p), (p[:, 1] - self.boden(p[:, 0], p[:, 2])) * 0.97)

    def luft(self, p, mit_boden=True):
        """Meter bis zur nächsten Felswand, im Fels negativ. Ohne Boden zählen nur Wände, Decke und Brocken."""
        draussen = np.minimum((p[:, 1] - klippe(p[:, 0], p[:, 2]) + 0.3) * 0.4, p[:, 1] - self.boden(p[:, 0], p[:, 2]))
        draussen = np.minimum(draussen, _vereint(self.tor, p))
        innen = self.hohl(p) if mit_boden else -_vereint(self.raeume, p)
        # Die Brocken stehen in der Höhle. Was von ihnen durch den Hang nach draußen ragen würde, zählt nicht.
        luft = np.maximum(draussen, np.minimum(innen, _vereint(self.felsen, p)) if self.felsen else innen)
        return np.maximum(luft, -_vereint(self.nischen, p)) if self.nischen else luft

    def nischen_hauen(self):
        """Schlägt neben jeder Erzstelle ein Loch in die nächste Wand. Darin sitzt das Erz (natur.erzfuellung).

        Nach dem Abbauen bleibt das Loch als Lücke in der Wand zurück."""
        orte, richtungen, koerper = [], [], []
        winkel = np.linspace(0, 2 * np.pi, 48, endpoint=False)
        strahl = np.stack([np.cos(winkel), winkel * 0, np.sin(winkel)], 1)
        for i, stelle in enumerate(self.stellen):
            bestes = None
            for hoch in (0.95, 0.8, 1.15, 0.65):
                von = stelle + [0, hoch, 0]
                for t in np.arange(0.1, 2.6, 0.05):
                    d = self.luft(von + strahl * t, False)
                    if d.min() < 0:
                        break
                ort = von + strahl[d.argmin()] * t
                n = norm(np.array([self.luft((ort + e)[None], False)[0] - self.luft((ort - e)[None], False)[0] for e in np.eye(3) * 0.25]))
                # Die Wand soll möglichst senkrecht stehen und das Loch nicht in ein anderes übergehen.
                eng = min([np.linalg.norm(ort - o) for o in orte] or [9.0])
                guete = t + abs(n[1]) * 1.5 + (5.0 if eng < 1.3 else 0.0)
                if bestes is None or guete < bestes[0]:
                    bestes = (guete, ort, n)
            _, ort, n = bestes
            flach = norm(n * [1, 0, 1])
            dreh = np.degrees(np.arctan2(flach[0], flach[2]))
            koerper.append(gehauen(NISCHE, ort - flach * 0.02, self.samen * 7 + i, 12, dreh, 0, 0.12, (0.9, 1.0)))
            orte.append(ort)
            richtungen.append(flach)
        self.nischen, self.nischenorte, self.nischenrichtungen = koerper, np.array(orte), np.array(richtungen)

    def flaechenfrei(self, weite=0.25, mit_erz=False):
        """Eine Karte von oben: Höhe des Bodens und wie viele Meter Platz es dort bis zur nächsten Wand gibt.

        mit_erz zählt auch das Erz als Hindernis. Ein Brocken ist bis zu 90 cm weit von seiner Mitte."""
        x = np.arange(np.floor(self.von[0]), self.bis[0], weite)
        z = np.arange(np.floor(self.von[2]), 1.5, weite)
        gx, gz = np.meshgrid(x, z, indexing="ij")
        boden = self.boden(gx.ravel(), gz.ravel())
        frei = np.min([self.luft(np.c_[gx.ravel(), boden + hoch, gz.ravel()], False) for hoch in (0.45, 0.8, 1.2, 1.7)], axis=0)
        for ort, _, dick, hinauf in self.tropfen:
            if hinauf < 0:
                frei = np.minimum(frei, np.hypot(gx.ravel() - ort[0], gz.ravel() - ort[2]) - dick * 1.15)
        for ort in self.stellen if mit_erz else []:
            frei = np.minimum(frei, np.hypot(gx.ravel() - ort[0], gz.ravel() - ort[2]) - 0.9)
        return x, z, boden.reshape(gx.shape), frei.reshape(gx.shape)

    def nass(self, x, z):
        return self.boden(x, z) < self.see[5] if self.see else np.zeros(len(x), bool)

    def tor_bauen(self):
        """Große Brocken links, rechts und über dem Eingang. Sie verdecken den Rand des Lochs im Gelände."""
        w = self.wuerfel
        plan = []
        for s in (-1, 1):
            plan += [((1.3, 1.5, 1.35), (s * 2.95, 0.7, -0.4)), ((1.25, 1.35, 1.3), (s * 2.85, 2.35, -1.0)), ((1.5, 1.2, 1.3), (s * 2.3, 4.15, -1.7)),
                     ((1.1, 1.0, 1.0), (s * 4.3, 0.7, -0.9)), ((0.62, 0.5, 0.6), (s * w.uniform(2.6, 3.4), 0.15, w.uniform(1.0, 1.7)))]
        plan += [((2.2, 1.25, 1.35), (0.0, 4.5, -1.5)), ((1.5, 0.95, 1.2), (w.uniform(-0.9, 0.9), 5.5, -2.2))]
        for radien, ort in plan:
            ort = np.array(ort) + w.normal(0, 0.1, 3)
            self.tor.append(gehauen(np.array(radien) * w.uniform(0.95, 1.12, 3), ort, int(w.integers(1 << 30)), 15, w.uniform(0, 360) if radien[0] < 2 else w.uniform(-12, 12), w.uniform(-10, 10), weite=(0.8, 1.0)))
        # Der ganze Rand des Lochs muss im Fels stecken, sonst sieht man in den Berg hinein.
        t = np.linspace(0, 1, 30)[:, None]
        ecken = [np.array(p, float) for p in ((-2, 0, 0), (-2, 5.0, -2), (0, 5.4, -2), (2, 5.0, -2), (2, 0, 0))]
        rand = np.concatenate([a * (1 - t) + b * t for a, b in zip(ecken[:-1], ecken[1:])])
        for _ in range(20):
            offen = _vereint(self.tor, rand)
            if offen.max() < -0.12:
                break
            ort = rand[offen.argmax()]
            seite = np.sign(ort[0]) * min(abs(ort[0]) / 2, 1)
            self.tor.append(gehauen(w.uniform(0.75, 1.0, 3), ort + np.array([seite * 0.3, 0.1, 0.05]), int(w.integers(1 << 30)), 14, w.uniform(0, 360), 0, weite=(0.82, 1.0)))
        else:
            raise Baufehler(f"{self.name}: Der Rand am Eingang ist nicht dicht.")

    def rahmen(self, von, bis):
        self.von, self.bis = np.array(von, float), np.array(bis, float)

    def erzstellen(self, anzahl, ab=-10.0):
        """Freie Stellen vor den Wänden, möglichst weit voneinander entfernt. Hier wächst später Eisen oder Kohle.

        Eine Stelle, an der das Erz einen Durchgang versperren würde, kommt nicht infrage."""
        x, z, boden, frei = self.flaechenfrei()
        gx, gz = np.meshgrid(x, z, indexing="ij")
        schraeg = np.hypot(*np.gradient(boden, 0.25))
        gut = (frei > 0.75) & (frei < 1.05) & (gz < ab) & (schraeg < 0.25)
        if self.see:
            gut &= ~self.nass(gx.ravel(), gz.ravel() - 0.0).reshape(gut.shape) & (boden > self.see[5] + 0.06)
        p = np.stack([gx[gut], boden[gut], gz[gut]], 1)
        wahl = []
        da = von_draussen(x, z, frei > 0.6)
        while len(wahl) < anzahl and len(p):
            # Die erste Stelle liegt ganz hinten.
            weit = np.min([np.hypot(*(p - q)[:, [0, 2]].T) for q in wahl], axis=0) if wahl else -p[:, 2]
            if weit.max() < 1.9:
                break
            ort = p[weit.argmax()]
            p = np.delete(p, weit.argmax(), 0)
            abstand = np.hypot(gx - ort[0], gz - ort[2])
            mit_erz = np.minimum(frei, abstand - 0.9)
            noch_da = von_draussen(x, z, mit_erz > 0.6)
            if (da & ~noch_da & (abstand > 1.7)).sum() < 10:
                wahl.append(ort)
                frei, da = mit_erz, noch_da
        self.stellen = np.array(wahl)

    def einrichten(self, tropfen, geroell):
        """Füllt die Höhle und versucht es noch einmal anders, falls dabei ein Weg zu eng geworden ist.

        Kommt man nur an ein oder zwei Erzstellen nicht mehr heran, fallen die weg."""
        leer, alle = list(self.felsen), self.stellen
        for versuch in range(12):
            self.felsen, self.stellen = list(leer), alle
            self._einrichten(np.random.default_rng(self.samen * 100 + versuch), tropfen, geroell)
            erreicht = self.wege_suchen()
            if erreicht.mean() < 0.88:
                continue
            self.stellen = self.stellen[erreicht]
            if self.wege_suchen().all() and self.begehbar():
                return
        raise Baufehler(f"{self.name}: Man kommt nicht zu Fuß vor jede Erzstelle.")

    def _einrichten(self, w, tropfen, geroell, buckel=1.5):
        """Buckel an den Wänden, Brocken am Boden davor, Tropfsteine an der Decke und loses Geröll."""
        punkte, dreiecke = vernetzen(self.luft, self.von, self.bis, 0.8)
        e = punkte[dreiecke]
        n, doppelt = normalen(e)
        m = e.mean(1)
        innen = (m[:, 2] < -1.2) & (self.hohl(m) > -0.3)
        m, n, doppelt = m[innen], n[innen], doppelt[innen]
        self.tropfen, self.geroell = [], []
        gesetzt = []

        def frei(ort, weit):
            return all(np.linalg.norm(ort - o) > weit + r for o, r in gesetzt)

        def erz_weg(ort):
            return np.hypot(*(self.stellen - ort)[:, [0, 2]].T).min()

        for i in w.choice(len(m), len(m) * 3, p=doppelt / doppelt.sum()):
            ort, r = m[i], n[i]
            im_gang = ort[2] > -10.0 and abs(ort[0]) < 3.0
            if r[1] > 0.7:
                continue
            gross = w.uniform(0.7, 1.1) if im_gang else w.uniform(0.9, 1.9)
            if not frei(ort, gross * buckel * 0.55) or (ort[1] < 2.4 and erz_weg(ort) < gross + 0.95):
                continue
            if self.spalt and ort[1] > 3 and np.hypot(ort[0] - self.spalt[0], ort[2] - self.spalt[2]) < gross + self.spalt[3] * 1.2:
                continue
            # Im Gang bleibt es breit genug zum Laufen.
            vor = gross * (w.uniform(0.1, 0.22) if im_gang else w.uniform(0.18, 0.5))
            radien = gross * w.uniform(0.75, 1.15, 3)
            self.felsen.append(gehauen(radien, ort - r * (gross * 0.87 - vor), int(w.integers(1 << 30)), 14, w.uniform(0, 360), w.uniform(-20, 20)))
            gesetzt.append((ort, gross * buckel * 0.4))
        x, z, boden, platz = self.flaechenfrei()
        gx, gz = np.meshgrid(x, z, indexing="ij")
        # Brocken, die von der Wand gefallen sind.
        rand = np.argwhere((platz > -0.15) & (platz < 0.3) & (gz < -2.5))
        liegt = []
        for i, k in w.permutation(rand)[:900]:
            ort = np.array([gx[i, k], boden[i, k], gz[i, k]])
            gross = w.uniform(0.3, 0.45) if ort[2] > -7 else w.uniform(0.35, 0.85)
            if erz_weg(ort) < gross + 1.0 or any(np.hypot(*(ort - o)[[0, 2]]) < (gross + r) * 1.15 for o, r in liegt):
                continue
            liegt.append((ort, gross))
            self.felsen.append(gehauen(gross * np.array([1, 0.8, 0.9]) * w.uniform(0.8, 1.15, 3), ort + [0, gross * 0.2, 0], int(w.integers(1 << 30)), 14, w.uniform(0, 360), w.uniform(-15, 15)))
        # Tropfsteine hängen dort, wo die Decke flach und hoch genug ist.
        punkte, dreiecke = vernetzen(self.luft, self.von, self.bis, 0.6)
        e = punkte[dreiecke]
        n, doppelt = normalen(e)
        m = e.mean(1)
        decke = (n[:, 1] < -0.72) & (m[:, 2] < -7.5) & (m[:, 1] > 3.0)
        if self.spalt:
            decke &= np.hypot(m[:, 0] - self.spalt[0], m[:, 2] - self.spalt[2]) > 1.4
        m = m[decke]
        haufen = m[w.choice(len(m), max(tropfen // 5, 1), replace=False)] if len(m) else m
        for mitte in haufen:
            nah = m[np.linalg.norm(m - mitte, axis=1) < 1.5]
            for ort in nah[w.choice(len(nah), min(5, len(nah)), replace=False)]:
                unten = self.boden(ort[None, 0], ort[None, 2])[0]
                # Niemand soll sich den Kopf stoßen.
                laenge = min(w.gamma(3.0, 0.22) + 0.2, ort[1] - unten - 2.5)
                if laenge > 0.2:
                    self.tropfen.append((ort, laenge, w.uniform(0.07, 0.12) + laenge * 0.09, 1))
                if laenge > 0.7 and w.random() < 0.6 and erz_weg(ort) > 1.6 and not self.nass(ort[None, 0], ort[None, 2])[0]:
                    self.tropfen.append((np.array([ort[0], unten, ort[2]]), laenge * 0.45, 0.12 + laenge * 0.13, -1))
        offen = np.argwhere((platz > 0.05) & (gz < -0.8))
        for i, k in w.permutation(offen)[:geroell]:
            self.geroell.append((np.array([gx[i, k], boden[i, k], gz[i, k]]), w.uniform(0.05, 0.15)))

    def begehbar(self):
        """Wie viele Quadratmeter man zu Fuß von draußen erreicht. 0, wenn man nicht bis vor jede Erzstelle kommt."""
        x, z, boden, frei = self.flaechenfrei(0.2, True)
        da = von_draussen(x, z, frei > 0.42)
        if not da.any():
            return 0.0
        gx, gz = np.meshgrid(x, z, indexing="ij")
        weit = max(np.hypot(gx[da] - s[0], gz[da] - s[2]).min() for s in self.stellen)
        eng = self.luft(self.stellen + [0, 0.7, 0], False).min()
        return da.sum() * 0.04 if weit < 1.6 and eng > 0.5 else 0.0


    def wege_suchen(self):
        """Der kürzeste Weg hinaus: für jeden halben Meter die Richtung zum nächsten, als Nummer in SEITEN.

        Gibt für jede Erzstelle zurück, ob ein Weg zu ihr führt."""
        x, z, _, frei = self.flaechenfrei(0.25, True)

        def platz(a, b):
            i, k = round((a / 2 - x[0]) * 4), round((b / 2 - z[0]) * 4)
            return frei[i, k] if 0 <= i < len(x) and 0 <= k < len(z) else -1.0

        # Gerechnet wird in halben Metern, los geht es auf der Schwelle.
        weit, self.wege, offen = {(0, 0): 0.0}, {(0, 0): 0}, [(0.0, 0, 0)]
        while offen:
            d, a, b = heapq.heappop(offen)
            if d > weit[a, b]:
                continue
            for i, (sx, sz) in enumerate(SEITEN):
                da, db = a - sx, b - sz
                eng = min(platz(da, db), platz((a + da) / 2, (b + db) / 2))
                # Der Spieler braucht 35 cm nach jeder Seite. Dicht an der Wand zählt jeder Meter mehr, das hält den Weg in der Mitte.
                neu = d + np.hypot(sx, sz) * (1 + 4 * max(1.0 - eng, 0))
                if eng > 0.38 and db < 1 and neu < weit.get((da, db), 1e9):
                    weit[da, db], self.wege[da, db] = neu, i
                    heapq.heappush(offen, (neu, da, db))
        felder = np.array(list(self.wege)) / 2
        return np.array([np.hypot(*(felder - s[[0, 2]]).T).min() < 1.9 for s in self.stellen])


# --- Licht --------------------------------------------------------------------------------------------------------

class Strahlen:
    """Schnelle Strahlen gegen das Netz der Höhle und den Hang davor."""

    def __init__(self, ecken, hang):
        from embreex import rtcore_scene
        from embreex.mesh_construction import TriangleMesh
        self.anzahl = len(ecken)
        alle = np.concatenate([ecken, hang])
        self.richtung, _ = normalen(alle)
        self.szene = rtcore_scene.EmbreeScene()
        TriangleMesh(self.szene, alle.astype(np.float32))

    def werfen(self, start, r):
        a = self.szene.run(start.astype(np.float32), r.astype(np.float32), query="INTERSECT", output=True)
        nummer = a["primID"]
        vorn = (self.richtung[np.maximum(nummer, 0)] * r).sum(1) < 0
        return nummer, vorn, a["tfar"], np.stack([1 - a["u"] - a["v"], a["u"], a["v"]], 1)


def durch_den_eingang(start, r):
    """Welche Strahlen von innen einen Meter hinter der Schwelle noch im Gang sind. Von draußen dürfen alle hinaus."""
    t = np.where(r[:, 2] > 1e-6, (-1.0 - start[:, 2]) / np.maximum(r[:, 2], 1e-6), -1)
    schwelle = start + r * t[:, None]
    return (start[:, 2] > -2.0) | ((t > 0) & (np.abs(schwelle[:, 0]) < 2.4) & (schwelle[:, 1] < 3.8))


def _hang():
    """Der Hang rund um den Eingang, damit das Licht von draußen stimmt."""
    x = np.array([-60, -8, -6, -4, -2, 0, 2, 4, 6, 8, 60.0])
    z = np.array([60, 0, -2, -12, -40.0])
    h = np.stack([x * 0, x * 0, np.interp(np.abs(x), *KLIPPE), np.interp(np.abs(x), *KLIPPE) * 0.4 + 6, x * 0 + 18])
    d = []
    for i in range(len(z) - 1):
        for k in range(len(x) - 1):
            if i == 1 and abs(x[k] + x[k + 1]) < 4.1:
                continue
            q = [[x[k], h[i, k], z[i]], [x[k + 1], h[i, k + 1], z[i]], [x[k + 1], h[i + 1, k + 1], z[i + 1]], [x[k], h[i + 1, k], z[i + 1]]]
            d += [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]
    return np.array(d, float)


def belichten(ecken, farben, himmel, strahlen=160, runden=5, orte=None):
    """Tageslicht an jeder Ecke: direkt durch den Eingang und den Spalt und mehrmals vom Fels zurückgeworfen.

    himmel markiert Dreiecke, die selbst leuchten (oben im Spalt). Gibt pro Ecke Licht, Himmelsanteil und Enge zurück.
    orte sind weitere Punkte im Raum, für die nur das Licht gesucht ist.
    """
    wuerfel = np.random.default_rng(3)
    s = Strahlen(ecken, _hang())
    n, _ = normalen(ecken)
    o, r = ecken.reshape(-1, 3), np.repeat(n, 3, 0)
    zur_mitte = (ecken.mean(1, keepdims=True) - ecken).reshape(-1, 3)
    schluessel = np.round(np.concatenate([o * 200, r * 8], 1)).astype(np.int64)
    _, erste, zurueck = np.unique(schluessel, axis=0, return_index=True, return_inverse=True)
    zurueck = zurueck.ravel()
    start, r = o[erste] + r[erste] * 0.02 + zur_mitte[erste] * 0.12, r[erste]
    if orte is not None:
        start, r = np.concatenate([start, orte]), np.concatenate([r, np.zeros_like(orte)])
    k = np.arange(strahlen)
    u, v = (k + 0.5) / strahlen, k * 0.61803398875 % 1.0
    dreh = wuerfel.uniform(0, 1, len(start))[:, None]
    winkel = 2 * np.pi * (v[None] + dreh)
    hoch = np.sqrt(1 - u)[None]
    hilfe = np.where(np.abs(r[:, :1]) < 0.7, [[1.0, 0, 0]], [[0, 1.0, 0]])
    a = norm(np.cross(r, hilfe))
    b = np.cross(r, a)
    strahl = a[:, None] * (np.sqrt(u) * np.cos(winkel))[..., None] + b[:, None] * (np.sqrt(u) * np.sin(winkel))[..., None] + r[:, None] * hoch[..., None]
    if orte is not None:
        # Im freien Raum kommt das Licht aus allen Richtungen.
        y = 1 - 2 * u
        rund = np.sqrt(1 - y * y)[None]
        strahl[-len(orte):] = np.stack([rund * np.cos(winkel[-len(orte):]), np.broadcast_to(y, (len(orte), strahlen)), rund * np.sin(winkel[-len(orte):])], 2)
    # Das Licht springt heller zurück als in Wirklichkeit. So bleibt auch die zweite Kammer noch lesbar.
    wurf = np.where(himmel[:, None], 0.0, np.sqrt(farben.mean(2)) * 0.95)
    treffer, stelle, direkt, frei, enge, innen = [], [], [], [], [], []
    for i in range(0, len(start), 6000):
        st = np.repeat(start[i:i + 6000], strahlen, 0)
        weg = strahl[i:i + 6000].reshape(-1, 3)
        nummer, vorn, weit, bary = s.werfen(st, weg)
        verirrt = (nummer < 0) & ~durch_den_eingang(st, weg)
        fern = (nummer < 0) & ~verirrt
        hang = nummer >= s.anzahl
        fels = (nummer >= 0) & ~hang
        leuchtet = fels & himmel[np.where(fels, nummer, 0)]
        # Draußen: heller Himmel, die Wiese davor halb so hell. Im Spalt scheint die Sonne herein.
        direkt.append((fern * 1.0 + hang * 0.5 + leuchtet * 12.0).reshape(-1, strahlen).mean(1))
        frei.append(fern.reshape(-1, strahlen).mean(1))
        enge.append(np.where(fern, 0, np.clip(1 - weit / 0.55, 0, 1)).reshape(-1, strahlen).mean(1))
        innen.append((fels & ~vorn | verirrt).reshape(-1, strahlen).mean(1))
        treffer.append(np.where(fels & vorn, nummer, -1).astype(np.int32))
        stelle.append(bary.astype(np.float32))
    treffer, stelle, direkt = np.concatenate(treffer), np.concatenate(stelle), np.concatenate(direkt)
    frei, enge = np.concatenate(frei), np.concatenate(enge)
    # Der Fuß eines Tropfsteins steckt im Fels und sähe von dort lauter Rückseiten. Er übernimmt das Licht daneben.
    gut = np.concatenate(innen)[:len(erste)] < 0.15
    quelle = np.arange(len(erste))
    quelle[~gut] = np.flatnonzero(gut)[cKDTree(start[:len(erste)][gut]).query(start[:len(erste)][~gut])[1]]

    def je_ecke(werte):
        return werte[quelle][zurueck].reshape(-1, 3)

    licht = direkt.copy()
    for _ in range(runden):
        flaeche = je_ecke(licht) * wurf
        an = (flaeche[np.maximum(treffer, 0)] * stelle).sum(1) * (treffer >= 0)
        licht = direkt + an.reshape(-1, strahlen).mean(1)
    return je_ecke(licht), je_ecke(frei), je_ecke(enge), (licht[-len(orte):] if orte is not None else None)


# --- Farben und Kleinteile ----------------------------------------------------------------------------------------

def anmalen(h, e, n):
    """Fels in Schichten, unten Erde, am Wasser nass und dunkel. Das Moos am Eingang malt der Shader."""
    s = h.samen
    schwer = e.mean(1)
    grob = rauschen(schwer, 3.4, s + 11)[:, None, None]
    flaeche = rauschen(schwer, 0.9, s + 12)[:, None, None]
    warm = np.clip(rauschen(e, 5.0, s + 13)[..., None] * 0.5 + 0.35, 0, 1)
    fels = mischen(STEIN_DUNKEL, STEIN, 0.55) * (1 - warm) + mischen("#a48d83", STEIN, 0.35) * warm
    schichten = np.sin(e[..., 1:2] * 4.2 + rauschen(e, 3.0, s + 14)[..., None] * 1.6 + e[..., :1] * 0.25)
    farbe = fels * (1 + grob * 0.1 + flaeche * 0.1 + schichten * 0.05)
    boden = h.boden(e[..., 0].ravel(), e[..., 2].ravel()).reshape(e.shape[:2])[..., None]
    # Der Boden ist festgetretene Erde mit Steinen.
    unten = np.clip(1 - (e[..., 1:2] - boden) / 0.35, 0, 1) * np.clip(n[:, None, 1:2] * 2 - 0.6, 0, 1)
    erde = mischen(ERDE, "#b39a80", 0.35) * (1 + rauschen(e, 1.3, s + 15)[..., None] * 0.16)
    farbe = farbe * (1 - unten * 0.8) + erde * unten * 0.8
    if h.see:
        spiegel = h.see[5]
        nah = np.clip(1 - (e[..., 1:2] - spiegel) / 0.5, 0, 1) * np.clip(1.25 - np.hypot((e[..., :1] - h.see[0]) / h.see[2], (e[..., 2:] - h.see[1]) / h.see[3]), 0, 0.3) / 0.3
        farbe = farbe * (1 - nah * 0.5) * (1 - nah * [0.12, 0.0, -0.06])
    return farbe


def kegel(ort, laenge, dick, hinauf, samen):
    """Ein Tropfstein aus schiefen Ringen. hinauf ist 1 für hängend und spitz, -1 für stehend und stumpf."""
    w = np.random.default_rng(samen)
    ecken = int(w.integers(5, 8))
    winkel = w.uniform(0, 6.28) + (np.arange(ecken) + w.uniform(-0.25, 0.25, ecken)) * 2 * np.pi / ecken
    schief = w.normal(0, 0.06, 2) * laenge
    if hinauf > 0:
        profil = [(-0.12, 1.5), (0.03, 1.0), (0.2, 0.66), (0.42, 0.5), (0.7, 0.26)]
    else:
        profil = [(-0.12, 1.35), (0.05, 1.0), (0.28, 0.72), (0.55, 0.64), (0.82, 0.44)]
    ringe = []
    for t, r in profil:
        kreis = np.stack([np.cos(winkel), winkel * 0, np.sin(winkel)], 1) * dick * r * w.uniform(0.8, 1.2, (ecken, 1)) * w.uniform(0.9, 1.12)
        ringe.append(kreis + [schief[0] * t, -hinauf * laenge * t, schief[1] * t] + w.normal(0, 0.012, (ecken, 3)))
    spitze = np.array([schief[0], -hinauf * laenge, schief[1]])
    d = []
    for a, b in zip(ringe[:-1], ringe[1:]):
        for i in range(ecken):
            k = (i + 1) % ecken
            d += [[a[i], a[k], b[k]], [a[i], b[k], b[i]]]
    d += [[ringe[-1][i], ringe[-1][(i + 1) % ecken], spitze] for i in range(ecken)]
    d = np.array(d)
    return (d if hinauf > 0 else d[:, ::-1]) + ort


def einzeln(e):
    """Aus losen Dreiecken wieder Punkte und Nummern, damit grate() Nachbarn erkennt."""
    _, erste, nummer = np.unique(np.round(e.reshape(-1, 3) * 2000).astype(np.int64), axis=0, return_index=True, return_inverse=True)
    return e.reshape(-1, 3)[erste], nummer.reshape(-1, 3)


def seeflaeche(h):
    """Der Wasserspiegel. Die Farbe trägt in a, wie tief es ist."""
    cx, cz, rx, rz, _, spiegel = h.see
    schritt = 0.4
    x, z = np.arange(cx - rx * 1.2, cx + rx * 1.2, schritt), np.arange(cz - rz * 1.2, cz + rz * 1.2, schritt)
    gx, gz = np.meshgrid(x, z, indexing="ij")
    tief = spiegel - h.boden(gx.ravel(), gz.ravel()).reshape(gx.shape)
    p = np.stack([gx, gx * 0 + spiegel, gz], -1)
    nass = np.maximum.reduce([tief[:-1, :-1], tief[1:, :-1], tief[:-1, 1:], tief[1:, 1:]]) > -0.05
    i, k = np.nonzero(nass)
    ecken = [p[i, k], p[i, k + 1], p[i + 1, k + 1], p[i + 1, k]]
    t = [tief[i, k], tief[i, k + 1], tief[i + 1, k + 1], tief[i + 1, k]]
    e = np.concatenate([np.stack([ecken[0], ecken[1], ecken[2]], 1), np.stack([ecken[0], ecken[2], ecken[3]], 1)])
    t = np.concatenate([np.stack([t[0], t[1], t[2]], 1), np.stack([t[0], t[2], t[3]], 1)])
    return e, np.clip(t, 0, 1.5)


def lichtstrahl(h):
    """Der sichtbare Lichtkegel unter dem Spalt."""
    x, oben, z, weit = h.spalt
    unten = h.boden(np.array([x + 0.7]), np.array([z + 0.5]))[0]
    ecken = 14
    w = np.arange(ecken + 1) * 2 * np.pi / ecken
    kreis = np.stack([np.cos(w), w * 0, np.sin(w)], 1)
    a = kreis * [weit * 0.8, 0, weit * 0.5] + [x, oben, z]
    b = kreis * [weit * 1.7, 0, weit * 1.4] + [x + 0.7, unten + 0.1, z + 0.5]
    e = np.concatenate([np.stack([a[:-1], a[1:], b[1:]], 1), np.stack([a[:-1], b[1:], b[:-1]], 1)])
    n = np.concatenate([np.stack([kreis[:-1], kreis[1:], kreis[1:]], 1), np.stack([kreis[:-1], kreis[1:], kreis[:-1]], 1)])
    hell = np.concatenate([np.tile([1.0, 1.0, 0.0], (ecken, 1)), np.tile([1.0, 0.0, 0.0], (ecken, 1))])
    return e, n, hell


def dichtheit(h, e):
    """Aus der Höhle darf man nur durch den Eingang hinaussehen, und von draußen nie durch das Loch im Hang in die Leere.

    Gibt den Anteil der Strahlen zurück, die durch eine Lücke gehen."""
    w = np.random.default_rng(5)
    szene = Strahlen(e, _hang())
    x, z, boden, frei = h.flaechenfrei(0.5)
    i, k = np.nonzero((frei > 0.35) & (z[None] < -2.0))
    wahl = w.integers(len(i), size=300000)
    start = np.stack([x[i[wahl]], boden[i[wahl], k[wahl]] + w.uniform(0.3, 1.8, len(wahl)), z[k[wahl]]], 1)
    r = norm(w.normal(size=(len(wahl), 3)))
    nummer, _, weit, _ = szene.werfen(start, r)
    innen = ((nummer < 0) | (nummer >= len(e))) & ~durch_den_eingang(start, r)
    if innen.any():
        treffer = start + r * np.where(nummer < 0, 5.0, weit)[:, None]
        print(f"  undicht bei {np.unique(treffer[innen].round(0), axis=0)[:6].tolist()}")
    # Von draußen auf das Loch schauen, auch von schräg oben. Dort muss immer Fels sein, nie die Rückseite des Hangs.
    start = np.stack([w.uniform(-10, 10, 300000), w.uniform(0.5, 8, 300000), w.uniform(-1, 14, 300000)], 1)
    start = start[(start[:, 1] > klippe(start[:, 0], start[:, 2]) + 0.4) & (h.luft(start) > 0.3)]
    ziel = np.stack([w.uniform(-2.1, 2.1, len(start)), w.uniform(0, 1, len(start)), w.uniform(-2, 0, len(start))], 1)
    ziel[:, 1] *= klippe(ziel[:, 0], ziel[:, 2])
    r = norm(ziel - start)
    nummer, vorn, weit, _ = szene.werfen(start, r)
    aussen = (nummer < 0) | ((nummer >= len(e)) & ~vorn)
    if aussen.any():
        treffer = start + r * np.where(nummer < 0, np.linalg.norm(ziel - start, axis=1), weit)[:, None]
        orte, wie_oft = np.unique(treffer[aussen].round(0), axis=0, return_counts=True)
        print(f"  {h.name}: Lücke am Tor bei {orte[np.argsort(-wie_oft)][:6].tolist()} ({aussen.mean():.4%})")
    return max(innen.mean(), aussen.mean())


def bauen(h):
    """Baut das fertige Modell: das Tor (von weitem zu sehen), den Raum dahinter und das Wasser."""
    punkte, dreiecke = vernetzen(h.luft, h.von, h.bis)
    # Ein wenig verbeulen, damit große Flächen nicht wie poliert aussehen.
    punkte = punkte + np.stack([rauschen(punkte, 0.8, h.samen + 20 + i) for i in range(3)], -1) * [0.035, 0.018, 0.035] * np.clip(-punkte[:, 2:] - 0.5, 0, 1)
    m = punkte[dreiecke].mean(1)
    x, y, z = m.T
    # Wiese und Hang zeichnet das Gelände selbst. Was darunter liegt, sieht man nie.
    im_raum = (h.hohl(m) > -0.3) | (_vereint(h.nischen, m) < 0.1)
    tief = y - klippe(x, z)
    gelaende = (_vereint(h.tor, m) > 0.1) & ((tief < 0.15) | ((z > 0) & (y - h.boden(x, z) < 0.15)))
    sichtbar = im_raum | ((z > -4.6) & (tief > -1.0) & ~gelaende) | ((np.abs(x) < 2.4) & (z > -2.3) & (z < 0.6))
    sichtbar &= ~((z > 0.5) & (y < np.where(np.abs(x) < 2.6, -0.12, -0.7)))
    dreiecke = dreiecke[sichtbar]
    grat = grate(punkte, dreiecke)
    # Der Boden ist ausgetreten, dort gibt es keine hellen Kanten.
    am_boden = (y[sichtbar] - h.boden(x[sichtbar], z[sichtbar]) < 0.15) & (normalen(punkte[dreiecke])[0][:, 1] > 0.75)
    grat[am_boden] = FERN
    stuecke = [(punkte[dreiecke], grat)]
    for i, (ort, laenge, dick, hinauf) in enumerate(h.tropfen):
        e = kegel(ort, laenge, dick, hinauf, h.samen + 500 + i)
        stuecke.append((e, grate(*einzeln(e), 40)))
    for i, (ort, gross) in enumerate(h.geroell):
        e, _ = brocken((gross, gross * 0.6, gross * 0.85), ort + [0, gross * 0.12, 0], h.samen + 900 + i, 8, 0.0001, i * 50)
        e = e[e.mean(1)[:, 1] > ort[1] - gross * 0.2]
        stuecke.append((e, np.full((len(e), 3, 3), GEROELL)))
    e = np.concatenate([a for a, _ in stuecke])
    grat = np.concatenate([b for _, b in stuecke])
    offen = dichtheit(h, stuecke[0][0])
    if offen > 2e-5:
        raise Baufehler(f"{h.name}: {offen:.5%} der Blicke gehen durch ein Loch im Fels.")
    n, _ = normalen(e)
    himmel = np.zeros(len(e), bool)
    if h.spalt:
        m = e.mean(1)
        himmel = (m[:, 1] > h.spalt[1] - 0.12) & (np.hypot(m[:, 0] - h.spalt[0], m[:, 2] - h.spalt[2]) < 2.5) & (n[:, 1] < -0.5)
    farbe = anmalen(h, e, n)
    raster_x, raster_z = np.arange(np.floor(h.von[0]), h.bis[0] + 1), np.arange(np.floor(h.von[2]), 2)
    gx, gz = np.meshgrid(raster_x, raster_z, indexing="ij")
    orte = np.stack([gx.ravel(), h.boden(gx.ravel(), gz.ravel()) + 1.2, gz.ravel()], 1)
    licht, frei, enge, im_raum_licht = belichten(e, farbe, himmel, orte=orte)
    farbe = farbe * (1 - 0.55 * np.clip(enge * 1.5 - 0.15, 0, 1))[..., None]
    farbe[himmel] = [0.75, 0.88, 1.0]
    licht[himmel] = 2.2
    fertig = [("hoehle", e, np.repeat(n[:, None], 3, 1), np.dstack([farbe, frei]), np.dstack([licht, grat]))]
    vorn = e.mean(1)[:, 2] > -4.0
    schreiben(f"hoehle_{h.name}_tor", [(s, *(w[vorn] for w in rest)) for s, *rest in fertig])
    flaechen = [(s, *(w[~vorn] for w in rest)) for s, *rest in fertig]
    if h.see:
        we, t = seeflaeche(h)
        hell = np.interp(we[..., 0], raster_x, np.arange(len(raster_x))), np.interp(we[..., 2], raster_z, np.arange(len(raster_z)))
        hell = im_raum_licht.reshape(gx.shape)[np.round(hell[0]).astype(int), np.round(hell[1]).astype(int)]
        farben = np.dstack([np.ones((*t.shape, 3)), np.clip(t, 0, 1)])
        flaechen.append(("hoehlenwasser", we, np.broadcast_to([0, 1.0, 0], we.shape), farben, np.dstack([hell, hell * 0])))
    if h.spalt:
        le, ln, hell = lichtstrahl(h)
        flaechen.append(("lichtstrahl", le, ln, np.dstack([np.ones((*hell.shape, 3)), hell]), np.zeros((*hell.shape, 2))))
    schreiben(f"hoehle_{h.name}", flaechen)
    # Punkte im Fels übernehmen das Licht der nächsten freien Stelle.
    frei = h.luft(orte, False) > 0.1
    naechste = cKDTree(orte[frei]).query(orte)[1]
    return raster_x, raster_z, im_raum_licht[frei][naechste].reshape(gx.shape)


# --- Die vier Höhlen ----------------------------------------------------------------------------------------------

def _anfang(name, samen, knick, tiefen):
    """Tor und Gang sind bei allen gleich breit. knick verschiebt das Ende des Gangs zur Seite."""
    h = Hoehle(name, samen, [(0, 2, 0), (0, 0, 0), (0, -3, 0), *tiefen])
    h.raeume += gang([(0, 0, 1.6), (0, 0, -1.0), (knick * 0.35, 0, -3.6), (knick, 0, -6.4), (knick * 1.5, 0, -10.0)], 3.5, 3.2, samen + 1)
    h.tor_bauen()
    return h


def klein():
    h = _anfang("klein", 101, -0.6, [(-1, -11, -0.1)])
    h.raeume += [gehauen((5.6, 4.3, 5.2), (-1.0, 0.9, -11.2), 11, 26), gehauen((3.2, 3.4, 3.0), (3.2, 0.7, -13.4), 12, 20)]
    h.rahmen((-7.6, -1.2, -17.6), (7.2, 7.4, 2.8))
    h.erzstellen(9)
    h.einrichten(tropfen=20, geroell=45)
    return h


def mittel():
    h = _anfang("mittel", 202, 0.9, [(-3, -12, -0.2), (4, -19, -0.8), (0.5, -15.5, -0.5)])
    h.raeume += [gehauen((6.0, 4.6, 5.0), (-2.6, 0.9, -12.0), 21, 26), gehauen((6.0, 5.4, 5.2), (4.6, 0.5, -19.0), 22, 28), gehauen((3.6, 3.6, 3.4), (0.8, 0.6, -15.6), 23, 18)]
    h.spalt = (5.6, 6.9, -19.6, 1.0)
    h.raeume.append(aus_punkten([(5.6 + a * b, y, -19.6 + c * b) for y, b in ((2.5, 1.2), (6.9, 0.85)) for a, c in ((-1.1, -0.3), (-0.3, -0.7), (0.8, -0.6), (1.2, 0.2), (0.4, 0.6), (-0.8, 0.5))]))
    h.rahmen((-9.6, -2.2, -25.2), (11.6, 8.0, 2.8))
    h.erzstellen(15)
    h.einrichten(tropfen=36, geroell=80)
    return h


def gross():
    h = _anfang("gross", 303, -0.4, [(1, -15, -0.4), (-9, -21, 0.3), (8.5, -26, -1.2), (4, -20, -0.8)])
    h.raeume += [gehauen((8.4, 6.4, 7.4), (0.8, 0.8, -15.2), 31, 32), gehauen((5.0, 4.6, 5.0), (-9.0, 1.0, -21.0), 32, 24), gehauen((3.4, 3.4, 3.2), (-5.4, 0.9, -18.4), 33, 18),
                 gehauen((6.2, 5.6, 5.8), (8.2, 0.2, -26.0), 34, 28), gehauen((3.6, 3.8, 3.8), (4.8, 0.4, -20.8), 35, 18)]
    h.spalt = (1.6, 8.0, -15.8, 1.1)
    h.raeume.append(aus_punkten([(1.6 + a * b, y, -15.8 + c * b) for y, b in ((3.5, 1.3), (8.0, 0.9)) for a, c in ((-1.2, -0.2), (-0.4, -0.6), (0.9, -0.7), (1.2, 0.3), (0.3, 0.6), (-0.9, 0.5))]))
    for x, z, dick in ((-3.2, -13.2, 1.0), (5.2, -14.0, 0.8)):
        for i, y in enumerate((0.3, 2.1, 3.9, 5.6)):
            h.felsen.append(gehauen((dick * (1.3 - 0.25 * (i == 1) - 0.2 * (i == 2)), 1.35, dick * 1.15), (x + 0.15 * (-1) ** i, y, z), 340 + i + int(x), 14, i * 70, 6))
    h.rahmen((-15.2, -2.8, -33.0), (15.6, 9.2, 2.8))
    h.erzstellen(22)
    h.einrichten(tropfen=60, geroell=130)
    return h


def see():
    h = _anfang("see", 404, 0.5, [(-3.5, -11, -0.5), (0, -16, -0.7), (-5, -19, -0.6), (5, -20, -0.7)])
    h.raeume += [gehauen((8.6, 5.8, 7.0), (0.6, 0.4, -15.4), 41, 32), gehauen((4.4, 4.4, 4.2), (-5.2, 0.4, -19.4), 42, 22), gehauen((4.6, 4.2, 4.2), (-2.6, 0.5, -11.2), 43, 22)]
    h.see = (3.0, -15.8, 4.9, 4.6, 1.15, -0.78)
    h.spalt = (3.4, 7.2, -16.4, 1.0)
    h.raeume.append(aus_punkten([(3.4 + a * b, y, -16.4 + c * b) for y, b in ((3.0, 1.25), (7.2, 0.85)) for a, c in ((-1.0, -0.4), (-0.2, -0.7), (0.9, -0.5), (1.2, 0.3), (0.2, 0.7), (-0.9, 0.4))]))
    h.rahmen((-11.2, -2.8, -25.0), (10.8, 8.4, 2.8))
    h.erzstellen(13)
    h.einrichten(tropfen=50, geroell=80)
    return h


ALLE = [klein, mittel, gross, see]


# --- Plan für das Spiel -------------------------------------------------------------------------------------------

def _decke(h):
    """Wie hoch das Gelände an jedem Rasterpunkt (alle zwei Meter) mindestens sein muss, damit nichts herausschaut."""
    s = 0.5
    x, z, y = np.arange(h.von[0], h.bis[0] + s, s), np.arange(h.von[2], 0, s), np.arange(0, h.bis[1] + 0.3, 0.3)
    g = np.stack(np.meshgrid(x, z, y, indexing="ij"), -1)
    offen = h.hohl(g[..., [0, 2, 1]].reshape(-1, 3)).reshape(g.shape[:3]) > -0.2
    hoch = np.where(offen.any(2), (offen * y).max(2), -1)
    eintraege = []
    for rx in range(int(np.floor(h.von[0] / 2)) * 2 - 2, int(h.bis[0]) + 4, 2):
        for rz in range(int(np.floor(h.von[2] / 2)) * 2 - 2, -2, 2):
            nah = hoch[(np.abs(x - rx) < 2)][:, (np.abs(z - rz) < 2)]
            if nah.size and nah.max() > 0:
                eintraege.append((rx, rz, round(float(nah.max()) + 0.6, 1)))
    return eintraege


ZEICHEN = "0123456789abcdefghijklmnopqrstuvwxyz"


def plan_schreiben(daten):
    text = ['class_name Hoehlenplan', '## Maße der vier Höhlen. Diese Datei schreibt werkzeuge/hoehlen.py, bitte nicht von Hand ändern.', '##',
            '## stellen: Hier ist ein Loch in der Wand, in dem Eisen oder Kohle sitzt (Ort in der Höhle, in Metern).',
            '## richtungen: Dahin zeigt das Loch, als Drehung um die Hochachse in Radiant.',
            '## decke: So hoch über dem Eingang muss das Gelände an diesen Rasterpunkten mindestens sein (x, z, Höhe).',
            '## licht: Wie hell es in Brusthöhe ist, ein Zeichen je Quadratmeter von 0 (dunkel) bis z (Tageslicht), ab ecke.',
            '## weg: In welche Richtung es nach draußen geht (Nummer in Hoehle.SEITEN), ein Zeichen je halben Meter. Punkt heißt Fels.',
            '## see: Mitte (x, z), Halbmesser (x, z) und Höhe des Wasserspiegels.', '', 'const LISTE: Dictionary[String, Dictionary] = {']
    for h, (rx, rz, licht) in daten:
        text.append(f'\t"{h.name}": {{')
        text.append('\t\t"stellen": [' + ", ".join(f"Vector3({a:.2f}, {b:.2f}, {c:.2f})" for a, b, c in h.nischenorte) + "],")
        text.append('\t\t"richtungen": [' + ", ".join(f"{np.arctan2(a, c):.3f}" for a, _, c in h.nischenrichtungen) + "],")
        text.append('\t\t"decke": [' + ", ".join(f"Vector3({a}, {b}, {c})" for a, b, c in _decke(h)) + "],")
        if h.see:
            text.append('\t\t"see": {"mitte": Vector2(%s, %s), "weite": Vector2(%s, %s), "spiegel": %s},' % (h.see[0], h.see[1], h.see[2], h.see[3], h.see[5]))
        text.append(f'\t\t"ecke": Vector2i({int(rx[0])}, {int(rz[0])}),')
        text.append('\t\t"licht": [')
        for reihe in licht.T:
            stufen = np.clip(np.round(np.clip(reihe, 0, 1) ** 0.5 * 35), 0, 35).astype(int)
            text.append('\t\t\t"' + "".join(ZEICHEN[i] for i in stufen) + '",')
        spalten, zeilen = [range(int(r[0]) * 2, int(r[-1]) * 2 + 1) for r in (rx, rz)]
        reihen = ["".join(str(h.wege.get((a, b), ".")) for a in spalten) for b in zeilen]
        text += ['\t\t],', '\t\t"weg": [', *(f'\t\t\t"{reihe}",' for reihe in reihen), '\t\t],', '\t},']
    PLAN.write_text("\n".join(text + ["}", ""]))


def _eine(name):
    hoehle = globals()[name]()
    platz = hoehle.begehbar()
    hoehle.nischen_hauen()
    licht = bauen(hoehle)
    print(f"  {name}: {platz:.0f} m² Boden, {len(hoehle.stellen)} Erzstellen, {len(hoehle.felsen)} Felsen, {len(hoehle.tropfen)} Tropfsteine")
    return hoehle, licht


if __name__ == "__main__":
    from multiprocessing import Pool
    with Pool(4) as gruppe:
        daten = gruppe.map(_eine, sys.argv[1:] or [m.__name__ for m in ALLE])
    if len(sys.argv) == 1:
        plan_schreiben(daten)
