"""Baut Bäume, Steine, Erz, Wolken und alle kleinen Pflanzen selbst.

Der Stil: wie aus Papier gefaltet. Jede Fläche ist eben und hat genau eine Farbe, die Farben sind weich und hell.
Baumkronen sind kantige Ballen, Steine große ebene Flächen. Wie viel Himmel jede Ecke sieht, ist eingerechnet, deshalb
wird es unter den Zweigen und am Boden etwas dunkler.

Jedes Modell hat mehrere Feinheitsstufen. Das Spiel nimmt in der Ferne von selbst die groben (Modelle.netz).

Aufruf: python3 natur.py [NAME ...]      Ohne Namen baut es alles neu.
Braucht numpy, embreex und scipy. Das Material ist spiel/szenen/material/natur.tres.

Bedeutung der Werte an jeder Ecke: Farbe, a = Himmelsanteil, UV.x = wie stark der Wind sie bewegt (0 bis 1),
UV.y = wie viel Sonne durchscheint (0 ist Holz oder Stein, 1 ein dünnes Blatt). Genau ERZ heißt: Erz, das schimmert etwas.
"""
import sys

import numpy as np

from formen import Lichtrechner, farbwert, linear, schirmwert, schreiben

OBEN = np.array([0.0, 1.0, 0.0])
# Dieser Wert in UV.y lässt Erz ein wenig heller wirken als den Stein darum (natur.gdshader).
ERZ = 0.03


def norm(v):
    v = np.asarray(v, float)
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


def mischen(a, b, t):
    return farbwert(a) * (1 - t) + farbwert(b) * t


class Netz:
    """Eine Feinheitsstufe: Dreiecke mit Richtung, Farbe, Wind und Durchlicht."""

    def __init__(self):
        self.e, self.n, self.f, self.u = [], [], [], []

    def dazu(self, ecken, farbe, richtung=None, wind=0.0, durch=0.0):
        """richtung, farbe, wind und durch gelten für alle Ecken oder stehen einzeln für jede Ecke da."""
        e = np.asarray(ecken, float).reshape(-1, 3, 3)
        if not len(e):
            return self
        if richtung is None:
            richtung = norm(np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]))[:, None]
        farbe = farbwert(farbe) if isinstance(farbe, str) else np.asarray(farbe, float)
        self.e.append(e)
        self.n.append(np.broadcast_to(richtung, e.shape).copy())
        self.f.append(np.broadcast_to(farbe, e.shape).copy())
        self.u.append(np.stack([np.broadcast_to(np.asarray(x, float), e.shape[:2]) for x in (wind, durch)], 2).copy())
        return self

    def alles(self):
        return [np.concatenate(x) for x in (self.e, self.n, self.f, self.u)]


def himmel(orte, richtung, hindernis, boden=0.0, strahlen=64):
    """Wie viel Himmel jede Ecke sieht. hindernis sind die Dreiecke, die ihn verdecken."""
    if hindernis is None or not len(hindernis):
        hindernis = np.array([[[0, -99, 0], [0, -99, 0.1], [0.1, -99, 0]]], float)
    k = len(hindernis)
    r = Lichtrechner(hindernis, np.zeros((k, 3, 3)), np.zeros((k, 3, 2)), [], [], strahlen, boden, 0.5)
    o, n = orte.reshape(-1, 3), norm(richtung.reshape(-1, 3))
    schluessel = np.round(np.concatenate([o * 500, n * 20], 1)).astype(np.int64)
    _, erste, zurueck = np.unique(schluessel, axis=0, return_index=True, return_inverse=True)
    frei = r.umschauen(o[erste] + n[erste] * 0.03, n[erste])[2][:, 0]
    return frei[zurueck.ravel()].reshape(orte.shape[:2])


def pastell(f):
    """Macht Farben heller und weicher und zieht sie ein wenig zum warmen Abendlicht."""
    f = schirmwert(np.clip(f, 0, 1))
    grau = f.mean(-1, keepdims=True)
    return linear((grau + (f - grau) * 0.8) * 0.72 + np.array([0.97, 0.86, 0.76]) * 0.28)


def fertig(name, stufen, hindernis=None, boden=0.0, dunkel=0.0, stoff="natur"):
    """Rechnet das Himmelslicht aus und speichert alle Stufen. dunkel ist der kleinste Himmelsanteil."""
    flaechen = []
    for netz in stufen:
        e, n, f, u = netz.alles()
        if name.startswith(("blume", "pilz", "farn", "schilf", "stumpf", "stamm")):
            f = pastell(f)
        a = np.clip(himmel(e, n, hindernis, boden), dunkel, 1)
        flaechen.append((stoff, e, n, np.dstack([f, a]), u))
    schreiben(name, flaechen)


# --- Grundformen ------------------------------------------------------------------------------------------------

def kugel(feinheit):
    """Eine Kugel aus Dreiecken: feinheit 0 hat 20, 1 hat 80, 2 hat 320."""
    t = (1 + 5 ** 0.5) / 2
    p = norm(np.array([(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]))
    d = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
         (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    e = p[np.array(d)]
    for _ in range(feinheit):
        m = norm((e + e[:, [1, 2, 0]]) / 2)
        e = np.concatenate([np.stack([e[:, 0], m[:, 0], m[:, 2]], 1), np.stack([m[:, 0], e[:, 1], m[:, 1]], 1), np.stack([m[:, 2], m[:, 1], e[:, 2]], 1), m])
    return e


def rauschen(orte, weite, samen):
    """Weiches Rauschen zwischen -1 und 1: ein paar Wellen in zufälligen Richtungen."""
    w = np.random.default_rng(samen)
    r, v = norm(w.normal(size=(7, 3))), w.uniform(0, 6.28, 7)
    s = w.uniform(0.6, 1.7, 7)
    return np.sin((orte @ r.T) * s / weite * 3.0 + v).mean(-1) * 1.6


def rohr(netz, punkte, radien, ecken, farbe, w, rillen=0.1, wind=(0.0, 0.0), streuung=0.12, deckel=False):
    """Ein Ast oder Stamm. farbe ist eine Farbe oder eine Funktion von (Ring, Ecke), wind geht von unten nach oben."""
    p, r = np.array(punkte, float), np.array(radien, float)
    richtung = norm(np.gradient(p, axis=0))
    a = norm(np.cross(richtung, np.where(np.abs(richtung[:, :1]) < 0.8, [[1.0, 0, 0]], [[0, 0, 1.0]])))
    b = np.cross(richtung, a)
    rille = 1 + w.uniform(-rillen, rillen, ecken)
    dreh = w.uniform(0, 6.28)
    winkel = dreh + np.arange(ecken) * 2 * np.pi / ecken
    ringe = p[:, None] + (a[:, None] * np.cos(winkel)[None, :, None] + b[:, None] * np.sin(winkel)[None, :, None]) * (r[:, None] * rille * (1 + w.uniform(-rillen, rillen, (len(p), ecken)) * 0.4))[..., None]
    weht = np.linspace(*wind, len(p))
    for i in range(len(p) - 1):
        for k in range(ecken):
            j = (k + 1) % ecken
            ton = farbe(i, k) if callable(farbe) else farbwert(farbe)
            ton = ton * (1 + w.uniform(-streuung, streuung))
            q = [ringe[i, k], ringe[i, j], ringe[i + 1, j], ringe[i + 1, k]]
            netz.dazu([[q[0], q[1], q[2]], [q[0], q[2], q[3]]], ton, wind=[[weht[i], weht[i], weht[i + 1]], [weht[i], weht[i + 1], weht[i + 1]]])
    if deckel:
        for k in range(ecken):
            netz.dazu([p[-1], ringe[-1, k], ringe[-1, (k + 1) % ecken]], farbwert(farbe(len(p) - 1, k) if callable(farbe) else farbe), wind=weht[-1])
    return netz


# --- Laubbäume --------------------------------------------------------------------------------------------------

def verteilt(anzahl):
    """Punkte gleichmäßig auf der Einheitskugel."""
    k = np.arange(anzahl) + 0.5
    y = 1 - 2 * k / anzahl
    w = k * 2.399963
    r = np.sqrt(1 - y * y)
    return np.stack([np.cos(w) * r, y, np.sin(w) * r], 1)


def steckt_in(orte, ballen, selbst, faktor=0.93):
    """Welche Punkte in einem anderen Ballen stecken und deshalb nie zu sehen sind."""
    drin = np.zeros(len(orte), bool)
    for i, (m, r) in enumerate(ballen):
        if i != selbst:
            drin |= (((orte - m) / (np.asarray(r) * faktor)) ** 2).sum(1) < 1
    return drin


def kerne(netz, ballen, faktor, farbe, samen, feinheit=1, buckel=0.1, wind=0.35, unten=0.62):
    """Das dunkle Innere der Krone. Dreiecke, die ganz in einem anderen Ballen stecken, fallen weg."""
    for i, (m, r) in enumerate(ballen):
        e = kugel(feinheit)
        e = e * (1 + rauschen(e, 0.7, samen + i)[..., None] * buckel)
        e = np.asarray(m) + e * np.asarray(r) * faktor
        weg = steckt_in(e.reshape(-1, 3), [(b, np.asarray(s) * faktor) for b, s in ballen], i, 0.98).reshape(-1, 3).all(1)
        e = e[~weg]
        hoch = np.clip((e[..., 1:2].mean(1, keepdims=True) - m[1]) / r[1] * 0.5 + 0.5, 0, 1)
        w = np.random.default_rng(samen + 50 + i)
        netz.dazu(e, farbwert(farbe) * (unten + (1.12 - unten) * hoch) * w.uniform(0.9, 1.1, (len(e), 1, 1)), wind=wind, durch=0.25)
    return netz


def krone(netz, ballen, farben, samen, feinheit=1, buckel=0.2, wind=0.35):
    """Kantige Ballen, jede Fläche in einer Farbe: unten dunkler, oben und nach außen hell. farben sind (unten, oben)."""
    tief, hoch = min(m[1] - r[1] for m, r in ballen), max(m[1] + r[1] for m, r in ballen)
    farben = [farbwert(f) for f in farben]
    # Die Abendsonne macht helles Grün gelb. Deshalb bekommt grünes Laub hier etwas weniger Rot.
    farben = [f * [0.8, 0.97, 1.12] if f[1] > f[0] * 0.95 else f for f in farben]
    for i, (m, r) in enumerate(ballen):
        m, r = np.asarray(m, float), np.asarray(r, float)
        e = kugel(feinheit)
        e = m + e * (1 + rauschen(e, 0.7, samen + i)[..., None] * buckel) * r
        weg = steckt_in(e.reshape(-1, 3), ballen, i, 0.86).reshape(-1, 3).all(1)
        e = e[~weg]
        n = norm(np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]))
        w = np.random.default_rng(samen + 50 + i)
        t = np.clip((e[..., 1].mean(1) - tief) / (hoch - tief) * 0.6 + n[:, 1] * 0.3 + 0.15 + w.uniform(-0.12, 0.12, len(e)), 0, 1)[:, None, None]
        netz.dazu(e, farben[0] * (1 - t) + farben[1] * t, wind=wind, durch=0.25)
    return netz


def stamm_mit_aesten(netz, hoehe, dick, ballen, rinde, w, ecken, ringe, biegung=0.15, aeste=True, wurzel=0.55, birke=False, gabel=0.6):
    """Ein Stamm mit Wurzelanlauf, der bis in die Krone reicht, und Äste zu den Ballen. Gibt die Mittellinie zurück."""
    t = np.linspace(0, 1, ringe)
    s = w.uniform(-1, 1, 2)
    linie = np.stack([np.sin(t * 2.6) * biegung * s[0], t * hoehe - 0.25 * (t == 0), np.sin(t * 2.1 + 0.4) * biegung * s[1] - np.sin(0.4) * biegung * s[1]], 1)
    radien = dick * (1 - 0.62 * t) * (1 + wurzel * np.exp(-linie[:, 1].clip(0) / (dick * 1.1)))
    if birke:
        flecken = w.random((ringe, ecken)) < 0.16
        farbe = lambda i, k: farbwert("#6b5f5e") if flecken[i, k] else mischen(rinde[0], rinde[1], w.uniform(0, 1))
    else:
        farbe = lambda i, k: mischen(rinde[0], rinde[1], min(1, i / max(1, ringe - 1) * 0.8 + 0.2 * (k % 2)))
    rohr(netz, linie, radien, ecken, farbe, w, 0.14, (0, 0.3))
    for m, r in ballen if aeste else []:
        start = gabel * m[1] * w.uniform(0.75, 1.0)
        i = np.interp(start, linie[:, 1], np.arange(ringe))
        fuss = np.array([np.interp(i, np.arange(ringe), linie[:, a]) for a in range(3)])
        ziel = np.asarray(m, float) - OBEN * r[1] * 0.2
        if np.linalg.norm((ziel - fuss)[[0, 2]]) < 0.35:
            continue
        knick = fuss * 0.45 + ziel * 0.55 - OBEN * 0.12 * np.linalg.norm(ziel - fuss)
        d = np.interp(i, np.arange(ringe), radien)
        rohr(netz, [fuss, knick, ziel], [d * 0.62, d * 0.42, d * 0.2], max(4, ecken - 2), rinde[1], w, 0.1, (0.1, 0.3))
    return linie


def laubbaum(name, hoehe, dick, ballen, rinde, farben, samen, birke=False, gabel=0.6, biegung=0.15):
    """Drei Stufen: Stamm und Ballen werden in der Ferne einfacher."""
    ballen = [(np.array(m, float), np.array(r if np.ndim(r) else (r, r * 0.85, r), float)) for m, r in ballen]
    oben = max(m[1] for m, r in ballen)
    hindernis = Netz()
    kerne(hindernis, ballen, 0.8, farben[0], samen)
    stamm_mit_aesten(hindernis, oben, dick, ballen, rinde, np.random.default_rng(samen), 5, 6, biegung, gabel=gabel)
    stufen = []
    for stufe in range(3):
        netz = Netz()
        stamm_mit_aesten(netz, oben, dick, ballen, rinde, np.random.default_rng(samen), (7, 6, 4)[stufe], (12 if birke else 6, 8 if birke else 4, 3)[stufe], biegung, stufe < 2, birke=birke, gabel=gabel)
        krone(netz, ballen, farben, samen, (1, 1, 0)[stufe])
        stufen.append(netz)
    fertig(name, stufen, hindernis.alles()[0], dunkel=0.3)


EICHE, BUCHE, LINDE = ("#6f9468", "#adc27e"), ("#7ba276", "#c0ce8a"), ("#68907a", "#a0bf90")
AHORN, AHORN_ROT, BIRKE = ("#c98f5e", "#efc185"), ("#c97a62", "#f0a68a"), ("#a3b26c", "#ddd290")
RINDE, RINDE_GRAU, RINDE_BIRKE = ("#7a5f4e", "#9a7c66"), ("#8f8583", "#ada19c"), ("#f1e6da", "#d9c9bc")


def eiche():
    laubbaum("baum_eiche", 5.6, 0.3, [((0, 4.1, 0), (1.55, 1.15, 1.5)), ((1.35, 3.5, 0.35), 0.98), ((-1.2, 3.45, 0.75), 1.02), ((-0.65, 3.6, -1.25), 1.0), ((0.75, 3.7, -1.15), 0.9), ((0.35, 3.5, 1.35), 0.92)],
             RINDE, EICHE, 11)


def eiche_2():
    laubbaum("baum_eiche_2", 5.8, 0.32, [((0.2, 4.5, 0.1), (1.35, 0.95, 1.35)), ((1.65, 3.7, -0.2), (1.15, 0.72, 1.1)), ((-1.55, 3.95, 0.5), (1.2, 0.75, 1.1)), ((-0.35, 3.3, -1.5), (1.1, 0.7, 1.0)), ((0.35, 3.2, 1.55), (1.0, 0.65, 0.95))],
             RINDE, EICHE, 12)


def buche():
    laubbaum("baum_buche", 7.2, 0.24, [((0, 3.6, 0), (1.45, 1.15, 1.4)), ((0.15, 5.0, 0.1), (1.3, 1.15, 1.25)), ((-0.05, 6.25, 0), (0.85, 0.95, 0.85)), ((0.95, 4.2, -0.6), 0.75), ((-0.95, 4.4, 0.5), 0.78)],
             RINDE_GRAU, BUCHE, 13, gabel=0.7)


def buche_2():
    laubbaum("baum_buche_2", 8.0, 0.25, [((0.1, 3.7, 0), (1.15, 1.05, 1.15)), ((-0.15, 5.1, 0.1), (1.2, 1.1, 1.15)), ((0.1, 6.4, -0.05), (0.95, 0.95, 0.95)), ((0, 7.3, 0), (0.55, 0.7, 0.55)), ((0.8, 4.6, 0.55), 0.68), ((-0.75, 3.9, -0.6), 0.66)],
             RINDE_GRAU, BUCHE, 14, gabel=0.7)


def linde():
    laubbaum("baum_linde", 6.4, 0.28, [((0, 3.3, 0), (1.75, 1.3, 1.7)), ((0.1, 4.6, 0), (1.35, 1.1, 1.35)), ((0, 5.65, 0), (0.75, 0.8, 0.75)), ((1.15, 3.0, 0.95), 0.72), ((-1.2, 3.1, -0.8), 0.74)],
             RINDE, LINDE, 15)


def linde_2():
    laubbaum("baum_linde_2", 6.2, 0.26, [((0, 3.4, 0), (1.45, 1.35, 1.45)), ((0.35, 4.75, 0.2), (1.1, 1.0, 1.1)), ((-0.5, 4.9, -0.3), (0.95, 0.95, 0.95)), ((0, 5.65, 0), 0.6), ((-1.05, 3.0, 0.85), 0.7)],
             RINDE, LINDE, 16)


def ahorn():
    laubbaum("baum_ahorn", 5.4, 0.26, [((0, 3.6, 0), (1.6, 1.3, 1.6)), ((0.75, 4.35, 0.5), 0.9), ((-0.7, 4.4, -0.4), 0.88), ((1.05, 3.0, -0.9), 0.8), ((-1.1, 3.05, 0.9), 0.82)],
             RINDE, AHORN, 17)


def ahorn_2():
    laubbaum("baum_ahorn_2", 5.0, 0.24, [((0, 3.2, 0), (1.35, 1.2, 1.35)), ((0.45, 4.1, -0.25), 0.85), ((-0.8, 3.3, 0.75), 0.78), ((0.9, 2.8, 0.7), 0.72)],
             RINDE, AHORN_ROT, 18)


def birke():
    laubbaum("baum_birke", 6.8, 0.15, [((0.1, 6.0, 0), (0.6, 0.85, 0.6)), ((-0.35, 4.9, 0.25), (0.85, 0.85, 0.8)), ((0.55, 4.4, -0.3), (0.85, 0.8, 0.8)), ((-0.2, 3.5, -0.4), (0.9, 0.75, 0.85)), ((0.35, 3.1, 0.55), (0.7, 0.6, 0.7))],
             RINDE_BIRKE, BIRKE, 19, birke=True, biegung=0.3, gabel=0.75)


def birke_2():
    laubbaum("baum_birke_2", 6.8, 0.14, [((-0.05, 6.1, 0.05), (0.5, 0.8, 0.5)), ((0.4, 5.1, 0.2), (0.72, 0.8, 0.7)), ((-0.45, 4.4, -0.2), (0.8, 0.8, 0.75)), ((0.3, 3.4, -0.4), (0.8, 0.7, 0.75))],
             RINDE_BIRKE, BIRKE, 20, birke=True, biegung=0.4, gabel=0.75)


# --- Nadelbäume -------------------------------------------------------------------------------------------------

def nadelbaum(name, hoehe, dick, weit, etagen, farben, samen, ab=0.13, form=0.9, rinde=RINDE):
    """Kantige Kegel übereinander, unten breit und oben schmal, mit Zacken am Rand."""
    def kegel(netz, faktor, ecken, stockwerke, zacken, w):
        y = np.linspace(ab * hoehe, hoehe * 0.97, stockwerke + 1)
        for i in range(stockwerke):
            r = weit * (1 - (y[i] / hoehe - ab) / (1 - ab)) ** form * faktor + 0.12
            k = np.arange(ecken * 2)
            wink = k * np.pi / ecken + i * 0.45 + w.uniform(-0.05, 0.05, ecken * 2)
            weite = np.where(k % 2, 1 - zacken, 1.0) * r * w.uniform(0.93, 1.07, ecken * 2)
            rand = np.stack([np.cos(wink) * weite, np.where(k % 2, 0.12, -0.10) * r + y[i], np.sin(wink) * weite], 1)
            spitze = np.array([0, y[i] + (y[i + 1] - y[i]) * 1.75 if i < stockwerke - 1 else hoehe, 0])
            innen = np.array([0, y[i] + 0.2 * r, 0])
            t = (i + 0.5) / stockwerke
            for j in k:
                ton = mischen(farben[0], farben[1], np.clip(t * 0.6 + 0.2 + w.uniform(-0.12, 0.2), 0, 1))
                a, b = rand[j], rand[(j + 1) % len(k)]
                netz.dazu([[spitze, b, a]], ton, wind=[[0.2, 0.4, 0.4]], durch=0.25)
                netz.dazu([[innen, a, b]], farbwert(farben[0]) * 0.8, wind=[[0.2, 0.4, 0.4]], durch=0.25)

    hindernis = Netz()
    kegel(hindernis, 0.6, 6, etagen, 0.2, np.random.default_rng(samen))
    stufen = []
    for stufe in range(3):
        w = np.random.default_rng(samen)
        netz = Netz()
        t = np.linspace(0, 1, (4, 3, 2)[stufe])
        linie = np.stack([t * 0, t * hoehe * (0.9, 0.9, 0.5)[stufe] - 0.25 * (t == 0), t * 0], 1)
        radien = dick * (1 - 0.88 * t * (1, 1, 0.5)[stufe]) * (1 + 0.6 * np.exp(-linie[:, 1].clip(0) / dick))
        rohr(netz, linie, radien, (6, 5, 4)[stufe], lambda i, k: mischen(rinde[0], rinde[1], w.uniform(0, 1)), w, 0.12, (0, 0.3))
        kegel(netz, 1.0, (7, 6, 4)[stufe], (etagen, etagen, max(3, etagen - 2))[stufe], 0.2, w)
        stufen.append(netz)
    fertig(name, stufen, hindernis.alles()[0], dunkel=0.4)


FICHTE, TANNE, KIEFER = ("#4c7a70", "#8bb096"), ("#55826f", "#9aba98"), ("#5f8a68", "#abc288")


def fichte():
    nadelbaum("baum_fichte", 7.5, 0.17, 1.6, 7, FICHTE, 31)


def fichte_2():
    nadelbaum("baum_fichte_2", 7.5, 0.16, 1.35, 8, FICHTE, 32, 0.07, 0.8)


def tanne():
    nadelbaum("baum_tanne", 8.5, 0.19, 1.95, 6, TANNE, 33, 0.14, 0.95)


def tanne_2():
    nadelbaum("baum_tanne_2", 8.5, 0.18, 1.7, 7, TANNE, 34, 0.1, 0.8)


def kiefer_bauen(name, hoehe, wolken, samen, biegung):
    """Ein hoher, oben rötlicher Stamm und flache, kantige Wolken aus Nadeln."""
    wolken = [(np.array(m, float), np.array(r, float)) for m, r in wolken]
    hindernis = Netz()
    kerne(hindernis, wolken, 0.8, KIEFER[0], samen)
    stufen = []
    for stufe in range(3):
        netz, w = Netz(), np.random.default_rng(samen)
        n = (12, 6, 3)[stufe]
        t = np.linspace(0, 1, n)
        linie = np.stack([np.sin(t * 2.4) * biegung, t * hoehe * 0.93 - 0.25 * (t == 0), np.sin(t * 3.1) * biegung * 0.5], 1)
        radien = 0.23 * (1 - 0.68 * t) * (1 + 0.5 * np.exp(-linie[:, 1].clip(0) / 0.25))
        rohr(netz, linie, radien, (8, 6, 4)[stufe], lambda i, k: mischen(mischen("#7d6456", "#96796a", w.uniform(0, 1)), "#cf9070", np.clip(i / (n - 1) * 2 - 0.7, 0, 0.9)), w, 0.14, (0, 0.3))
        if stufe < 2:
            for m, r in wolken[1:]:
                y = m[1] - 0.45 - 0.2 * np.linalg.norm(m[[0, 2]])
                fuss = np.array([np.interp(y, linie[:, 1], linie[:, a]) for a in range(3)])
                ziel = m - OBEN * r[1] * 0.3
                rohr(netz, [fuss, fuss * 0.4 + ziel * 0.6 - OBEN * 0.08, ziel], [0.075, 0.055, 0.03], (5, 4)[stufe], "#c48a6c", w, 0.1, (0.1, 0.3))
        krone(netz, wolken, KIEFER, samen, (1, 1, 0)[stufe])
        stufen.append(netz)
    fertig(name, stufen, hindernis.alles()[0], dunkel=0.3)


def kiefer():
    kiefer_bauen("baum_kiefer", 10.0, [((0.1, 9.45, 0), (1.05, 0.55, 1.0)), ((1.15, 8.45, 0.4), (1.0, 0.42, 0.9)), ((-1.1, 8.0, -0.3), (1.05, 0.45, 0.95)), ((0.1, 7.5, 1.2), (0.95, 0.4, 0.85)), ((0.35, 6.9, -1.2), (0.9, 0.38, 0.8))], 35, 0.35)


def kiefer_2():
    kiefer_bauen("baum_kiefer_2", 10.0, [((-0.1, 9.4, 0.05), (1.2, 0.6, 1.15)), ((-1.2, 8.35, 0.5), (0.95, 0.42, 0.9)), ((1.05, 8.1, -0.6), (1.0, 0.42, 0.9)), ((0.4, 7.2, 1.1), (0.8, 0.36, 0.75))], 36, -0.4)


# --- Steine -----------------------------------------------------------------------------------------------------

STEIN, STEIN_DUNKEL, KANTE = "#b8a8a2", "#93868b", "#dccdc2"
MOOS, MOOS_HELL, ERDE = "#8fa672", "#b3c088", "#a08672"
# Farben der Erzbrocken: zwei Töne für die Flächen und einer für die blanken Kanten.
ROST, KOHLE = ("#a9553a", "#d17a4a", "#eda271"), ("#2e3142", "#4a4f66", "#7b82a0")


def huelle(punkte):
    """Die konvexe Hülle als Dreiecke, alle nach außen."""
    from scipy.spatial import ConvexHull
    h = ConvexHull(punkte)
    e = punkte[h.simplices]
    n = np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0])
    falsch = (n * h.equations[:, :3]).sum(1) < 0
    e[falsch] = e[falsch][:, ::-1]
    return e, h.equations[:, :3]


def brocken(radien, ort, samen, schnitte=15, fase=0.06, dreh=0.0, kippen=0.0):
    """Ein Stein, aus einer Kugel mit vielen Schnitten gehauen. Gibt Dreiecke zurück und ob sie zu einer abgeschrägten Kante gehören."""
    from scipy.spatial import HalfspaceIntersection
    w = np.random.default_rng(samen)
    richtung = norm(verteilt(schnitte) + w.normal(0, 0.24, (schnitte, 3)))
    weit = w.uniform(0.74, 1.0, schnitte)
    p = HalfspaceIntersection(np.c_[richtung, -weit], np.zeros(3)).intersections
    # Jede Fläche ein Stück einrücken: Dazwischen entstehen die Schrägen.
    innen = []
    for n, d in zip(richtung, weit):
        q = p[np.abs(p @ n - d) < 1e-6]
        if len(q) >= 3:
            weg = q - q.mean(0)
            innen.append(q.mean(0) + weg * np.maximum(1 - fase / np.maximum(np.linalg.norm(weg, axis=1), 1e-6), 0.35)[:, None])
    e, n = huelle(np.concatenate(innen))
    flach = (n @ richtung.T).max(1) > 0.9999
    a, b = np.radians(dreh), np.radians(kippen)
    matrix = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]) @ np.array([[1, 0, 0], [0, np.cos(b), -np.sin(b)], [0, np.sin(b), np.cos(b)]])
    return (e * np.asarray(radien)) @ matrix.T + np.asarray(ort, float), ~flach


def oberflaeche(e, von, richtung):
    """Wo ein Strahl von innen nach außen die Dreiecke zuletzt trifft, mit der Richtung der getroffenen Fläche."""
    r = norm(np.asarray(richtung, float))
    k1, k2 = e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]
    h = np.cross(r, k2)
    det = (k1 * h).sum(1)
    det = np.where(np.abs(det) < 1e-9, 1e-9, det)
    s = von - e[:, 0]
    u = (s * h).sum(1) / det
    q = np.cross(s, k1)
    v = (q @ r) / det
    t = (k2 * q).sum(1) / det
    t = np.where((u >= 0) & (v >= 0) & (u + v <= 1) & (t > 0), t, -1)
    i = int(t.argmax())
    n = norm(np.cross(k1[i], k2[i]))
    return von + r * t[i], n * np.sign(n @ r)


def gestein(netz, teile, samen, ton=STEIN):
    """Färbt Brocken ein: eine Farbe für alle, jede Fläche eine Spur anders, was nach oben zeigt und die Kanten sind heller."""
    w = np.random.default_rng(samen)
    for e, kante in teile:
        n = norm(np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]))
        # Dreiecke, die zu derselben ebenen Fläche gehören, bekommen dieselbe Farbe.
        _, flaeche = np.unique(np.round(n, 3), axis=0, return_inverse=True)
        hell = np.clip(0.55 + n[:, 1] * 0.35, 0, 1) + w.uniform(-0.1, 0.1, flaeche.max() + 1)[flaeche.ravel()]
        hell = np.clip(hell, 0, 1)[:, None, None]
        farbe = mischen(STEIN_DUNKEL, ton, 0.25) * (1 - hell) + farbwert(ton) * hell
        rand = np.where(kante, 0.45, 0.0)[:, None, None]
        netz.dazu(e, farbe * (1 - rand) + farbwert(KANTE) * rand)


def stein(name, teile, samen, erz=(), fase=0.06, erzfarben=ROST, ton=STEIN):
    """teile sind (Radien, Ort, Drehung, Kippen), erz sind (Richtung, Größe) von der Mitte des ersten Brockens aus."""
    stufen, hindernis = [], []
    mitte = np.asarray(teile[0][1], float)
    for stufe in range(2):
        netz, w = Netz(), np.random.default_rng(samen + 5)
        stuecke = [brocken(r, o, samen + 17 * i, 15 if stufe == 0 else 9, fase if stufe == 0 else 0.0001, d, k) for i, (r, o, d, k) in enumerate(teile)]
        e = np.concatenate([x for x, _ in stuecke])
        if stufe == 0:
            hindernis = e
        gestein(netz, [(x, k & (stufe == 0)) for x, k in stuecke], samen, ton)
        for i, (r, gross) in enumerate(erz):
            ort, n = oberflaeche(e, mitte, r)
            x, kante = brocken((gross, gross * 0.75, gross * 0.85), ort - n * gross * 0.25, samen + 300 + i, 9 if stufe == 0 else 7, 0.1 if stufe == 0 else 0.0001, i * 40)
            grund = mischen(erzfarben[0], erzfarben[1], w.uniform(0, 1))
            netz.dazu(x, np.where((kante & (stufe == 0))[:, None, None], farbwert(erzfarben[2]), grund) * w.uniform(0.92, 1.08, (len(x), 1, 1)), durch=ERZ)
        stufen.append(netz)
    fertig(name, stufen, hindernis, 0.0, 0.3)


def stein_a():
    stein("stein_a", [((0.95, 0.72, 0.78), (0, 0.32, 0), 10, 6), ((0.4, 0.34, 0.38), (0.82, 0.1, 0.45), 60, 0)], 51)


def stein_b():
    stein("stein_b", [((0.74, 0.74, 0.88), (-0.1, 0.36, 0), 30, -8), ((0.5, 0.44, 0.52), (0.62, 0.16, -0.35), 5, 14), ((0.26, 0.22, 0.3), (0.55, 0.04, 0.6), 80, 0)], 52)


def stein_c():
    stein("stein_c", [((1.05, 0.55, 0.85), (0, 0.24, 0), -20, 5), ((0.6, 0.4, 0.55), (-0.25, 0.68, -0.05), 25, -6)], 53)


def stein_d():
    stein("stein_d", [((0.6, 1.02, 0.58), (0, 0.6, 0), 15, 9), ((0.46, 0.5, 0.48), (-0.5, 0.2, 0.25), 70, -10), ((0.3, 0.28, 0.32), (0.48, 0.06, 0.42), 0, 0)], 54)


def erzfuellung(name, samen, farben, gross):
    """Erzbrocken, die ein Loch im Fels ausfüllen und ein Stück herausschauen. Vorn ist +z, der Nullpunkt liegt in der
    Mitte der Öffnung. Dasselbe Modell sitzt in den Höhlenwänden (hoehlen.NISCHE) und in erzfels_a und erzfels_b."""
    stufen, hindernis = [], []
    w = np.random.default_rng(samen)
    plan = [((0.36, 0.31, 0.33), (0.02, -0.02, -0.12))]
    for i in range(gross):
        a = i * 2 * np.pi / gross + w.uniform(-0.2, 0.2)
        r = w.uniform(0.17, 0.25)
        plan.append(((r, r * w.uniform(0.8, 1.0), r * 1.1), (np.cos(a) * 0.36, np.sin(a) * 0.27, w.uniform(-0.14, -0.03))))
    for stufe in range(2):
        netz, z = Netz(), np.random.default_rng(samen + 1)
        for i, (r, o) in enumerate(plan):
            e, kante = brocken(r, o, samen + i, 11 if stufe == 0 else 7, 0.055 if stufe == 0 else 0.0001, i * 50, i * 23)
            n = norm(np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]))
            _, flaeche = np.unique(np.round(n, 3), axis=0, return_inverse=True)
            t = np.clip(0.4 + n[:, 1] * 0.25 + z.uniform(-0.35, 0.35, flaeche.max() + 1)[flaeche.ravel()], 0, 1)[:, None, None]
            grund = farbwert(farben[0]) * (1 - t) + farbwert(farben[1]) * t
            netz.dazu(e, np.where((kante & (stufe == 0))[:, None, None], farbwert(farben[2]), grund), durch=ERZ)
            if stufe == 0:
                hindernis.append(e)
        stufen.append(netz)
    fertig(name, stufen, np.concatenate(hindernis), -9.0, 0.45)


def eisenerz_a():
    erzfuellung("eisenerz_a", 61, ROST, 6)


def eisenerz_b():
    erzfuellung("eisenerz_b", 62, ROST, 7)


def kohle_a():
    erzfuellung("kohle_a", 64, KOHLE, 6)


def kohle_b():
    erzfuellung("kohle_b", 65, KOHLE, 7)


# Hier sitzt das Erz in den beiden Felsen: Mitte der Öffnung. insel.gd kennt dieselben Zahlen.
ERZPLATZ = {"erzfels_a": (0.0, 0.88, 0.86), "erzfels_b": (0.05, 0.98, 0.8)}


def erzfels(name, teile, samen):
    """Ein großer Stein mit einem Loch, in dem Erz sitzt. Ist das Erz abgebaut, bleibt das Loch."""
    # hoehlen.py benutzt diese Datei, deshalb erst hier laden.
    from hoehlen import NISCHE, _vereint, gehauen, vernetzen
    koerper = [gehauen(r, o, samen + 17 * i, 15, d, k) for i, (r, o, d, k) in enumerate(teile)]
    # Vorn ist der Stein flach abgeschlagen, damit das Loch eine klare Kante hat.
    platz = np.array(ERZPLATZ[name])
    koerper[0].n = np.concatenate([koerper[0].n, [norm([0, 0.12, 1])]])
    koerper[0].d = np.append(koerper[0].d, norm([0, 0.12, 1]) @ platz)
    loch = gehauen(NISCHE, platz - [0, 0, 0.02], samen + 5, 12, 0, 0, 0.12, (0.9, 1.0))

    def luft(p):
        return np.maximum(_vereint(koerper, p), -loch.abstand(p))

    stufen = []
    for weite in (0.2, 0.34):
        netz, w = Netz(), np.random.default_rng(samen)
        punkte, dreiecke = vernetzen(luft, (-2.1, -0.7, -1.9), (2.1, 2.6, 1.9), weite)
        e = punkte[dreiecke]
        n = norm(np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]))
        _, flaeche = np.unique(np.round(n * 4), axis=0, return_inverse=True)
        hell = np.clip(0.55 + n[:, 1] * 0.35 + w.uniform(-0.1, 0.1, flaeche.max() + 1)[flaeche.ravel()], 0, 1)[:, None, None]
        drin = (loch.abstand(e.mean(1)) < 0.05)[:, None, None]
        farbe = mischen(STEIN_DUNKEL, "#a39590", 0.25) * (1 - hell) + farbwert("#a39590") * hell
        netz.dazu(e, np.where(drin, farbe * 0.62, farbe))
        stufen.append(netz)
    fertig(name, stufen, stufen[0].alles()[0], 0.0, 0.18)


def erzfels_a():
    erzfels("erzfels_a", [((1.3, 1.25, 1.1), (0, 0.72, 0), 12, 5), ((0.62, 0.6, 0.6), (1.15, 0.2, 0.35), 40, -12), ((0.4, 0.36, 0.42), (-1.15, 0.1, 0.55), 70, 0)], 81)


def erzfels_b():
    erzfels("erzfels_b", [((1.1, 1.5, 1.05), (0, 0.9, 0), -15, 4), ((0.8, 0.75, 0.75), (-0.95, 0.28, -0.3), 20, 0), ((0.42, 0.4, 0.4), (0.95, 0.12, 0.6), 0, 0)], 82)


def strandstein_a():
    stein("strandstein_a", [((0.42, 0.26, 0.34), (0, 0.08, 0), 10, 6), ((0.22, 0.15, 0.2), (0.42, 0.03, 0.2), 60, 0), ((0.13, 0.09, 0.12), (-0.3, 0.02, 0.33), 0, 0)], 57, ton="#cbb6a6")


def strandstein_b():
    stein("strandstein_b", [((0.2, 0.12, 0.17), (0, 0.03, 0), 30, 0), ((0.12, 0.08, 0.1), (0.32, 0.02, -0.12), 5, 0), ((0.09, 0.06, 0.08), (-0.2, 0.01, -0.22), 80, 0)], 58, ton="#d6c0ae")


def geroell_a():
    """Was vom Fels gefallen ist: ein größerer Brocken mit Splittern. Liegt in den Übergängen zwischen Fels und Wiese."""
    stein("geroell_a", [((0.2, 0.13, 0.16), (0, 0.04, 0), 25, 8), ((0.1, 0.07, 0.085), (0.31, 0.02, 0.12), 70, 0), ((0.075, 0.05, 0.065), (-0.24, 0.015, 0.27), 10, 0), ((0.06, 0.045, 0.05), (0.1, 0.01, -0.38), 45, 0),
                        ((0.05, 0.035, 0.045), (0.52, 0.01, -0.16), 0, 0)], 61, ton="#bcaca3")


def geroell_b():
    stein("geroell_b", [((0.095, 0.065, 0.08), (0, 0.02, 0), 0, 5), ((0.08, 0.06, 0.07), (-0.36, 0.015, 0.1), 40, 0), ((0.06, 0.045, 0.055), (0.22, 0.01, 0.33), 80, 0), ((0.05, 0.035, 0.04), (0.3, 0.01, -0.27), 20, 0),
                        ((0.045, 0.03, 0.04), (-0.12, 0.01, -0.42), 60, 0)], 62, ton="#c4b4aa")


def fels_a():
    stein("fels_a", [((2.2, 3.7, 2.0), (0, 2.4, 0), 20, 7), ((1.6, 2.5, 1.5), (1.7, 1.4, 0.7), 50, -9), ((1.4, 1.8, 1.5), (-1.6, 0.8, 1.0), -10, 10), ((1.0, 1.1, 1.1), (0.6, 0.45, 2.1), 30, 0), ((0.7, 0.6, 0.8), (-0.9, 0.25, -2.0), 0, 0)], 71, fase=0.04)


def fels_b():
    stein("fels_b", [((2.6, 2.5, 1.9), (0, 1.7, 0), -15, 5), ((1.7, 1.9, 1.6), (-0.5, 3.9, -0.2), 40, -8), ((1.5, 1.5, 1.4), (2.0, 0.7, 0.9), 10, 12), ((1.2, 1.0, 1.3), (-2.0, 0.45, 0.8), 70, 0)], 72, fase=0.04)


def fels_c():
    stein("fels_c", [((2.7, 1.6, 2.2), (0, 0.95, 0), 25, 4), ((1.7, 1.3, 1.5), (0.6, 2.35, -0.3), -20, -7), ((1.2, 1.0, 1.1), (-2.0, 0.45, 1.0), 45, 0)], 73, fase=0.045)


# --- Himmel: Wolken und schwebende Felsen -----------------------------------------------------------------------------

def wolke(name, samen, anzahl):
    """Kantige Ballen nebeneinander, unten flach. Etwa 2 m breit, das Spiel vergrößert sie (himmelsdeko.gd)."""
    w = np.random.default_rng(samen)
    netz = Netz()
    for i in range(anzahl):
        x = (i / (anzahl - 1) - 0.5) * 2.2
        r = (0.62 - 0.36 * abs(x)) * w.uniform(0.8, 1.15)
        e = kugel(1)
        e = e * (1 + rauschen(e, 0.7, samen + i)[..., None] * 0.22) * np.array([r * 1.15, r * 0.85, r]) + [x, r * 0.35, w.uniform(-0.22, 0.22)]
        e[..., 1] = np.maximum(e[..., 1], -0.05 - 0.04 * np.sin(e[..., 0] * 5))
        n = np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0])
        e, n = e[np.linalg.norm(n, axis=1) > 1e-6], norm(n[np.linalg.norm(n, axis=1) > 1e-6])
        t = np.clip(n[:, 1] * 0.5 + 0.55 + w.uniform(-0.08, 0.08, len(e)), 0, 1)[:, None, None]
        netz.dazu(e, farbwert("#efbfb4") * (1 - t) + farbwert("#fff4e8") * t)
    fertig(name, [netz], None, -9.0, 1.0, "fern")


def wolke_a():
    wolke("wolke_a", 151, 6)


def wolke_b():
    wolke("wolke_b", 152, 8)


def wolke_c():
    wolke("wolke_c", 153, 5)


def schwebefels(name, samen, teile):
    """Ein Fels, der oben fast eben ist und nach unten spitz zuläuft, mit einer hellen Sandkappe. Etwa 2 m breit."""
    netz = Netz()
    for i, (r, ort, dreh) in enumerate(teile):
        e, _ = brocken((r, r * 1.5, r), (0, 0, 0), samen + i, 17, 0.0001, dreh)
        # Unten schmaler, oben abgeflacht.
        y = e[..., 1:2] / r
        e = e * np.where(y < 0, np.clip(1 + y * 0.52, 0.12, 1), 1) ** np.array([1, 0, 1])
        e[..., 1] = np.minimum(e[..., 1], r * (0.42 + 0.06 * np.sin(e[..., 0] * 3)))
        flaeche = np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0])
        gut = np.linalg.norm(flaeche, axis=1) > 1e-6
        e, n = e[gut] + np.asarray(ort, float), norm(flaeche[gut])
        w = np.random.default_rng(samen + 9 + i)
        t = np.clip(n[:, 1] * 0.4 + 0.5 + w.uniform(-0.15, 0.15, len(e)), 0, 1)[:, None, None]
        stein_ = farbwert("#8b7f8a") * (1 - t) + farbwert("#c4b0aa") * t
        netz.dazu(e, np.where((n[:, 1] > 0.75)[:, None, None], farbwert("#ecd0a8"), stein_))
    fertig(name, [netz], None, -9.0, 1.0, "fern")


def schwebefels_a():
    schwebefels("schwebefels_a", 161, [(0.9, (0, 0, 0), 0), (0.42, (0.85, -0.22, 0.25), 40), (0.2, (-0.9, -0.75, 0.2), 10)])


def schwebefels_b():
    schwebefels("schwebefels_b", 171, [(0.75, (0, 0, 0), 20), (0.6, (-0.62, 0.18, -0.2), 70), (0.17, (0.75, -0.7, -0.3), 0), (0.12, (0.3, -1.25, 0.4), 0)])


def fernland(name, samen, laenge, gipfel):
    """Land am Horizont: ein flacher Strand, dahinter Hügel und Berge. Etwa 2 m lang und 0,3 m hoch, das Spiel
    vergrößert es auf mehrere hundert Meter (himmelsdeko.gd). Vorn ist +z."""
    w = np.random.default_rng(samen)
    nx, nz = 34, 9
    x, z = np.linspace(-1, 1, nx), np.linspace(-0.32, 0.32, nz)
    gx, gz = np.meshgrid(x, z, indexing="ij")
    innen = (np.arange(nx) > 0) & (np.arange(nx) < nx - 1)
    gx[innen] += w.uniform(-0.018, 0.018, (innen.sum(), nz))
    gz[:, 1:-1] += w.uniform(-0.022, 0.022, (nx, nz - 2))
    p = np.stack([gx, gx * 0, gz], -1)
    rand = np.clip(1 - (np.abs(gx) / laenge) ** 2.4 - (np.abs(gz) / 0.32) ** 2, 0, 1) ** 0.6
    h = 0.05 + rauschen(p, 0.35, samen)[...] * 0.03 + w.uniform(-0.008, 0.008, gx.shape)
    for ort, breit, hoch in gipfel:
        h = h + hoch * np.exp(-((gx - ort) / breit) ** 2 - (gz / 0.2) ** 2) * (1 + 0.35 * rauschen(p, 0.12, samen + 3))
    p[..., 1] = np.where(rand > 0, h * rand, 0) - 0.012
    netz = Netz()
    for i in range(nx - 1):
        for k in range(nz - 1):
            q = [p[i, k], p[i, k + 1], p[i + 1, k + 1], p[i + 1, k]]
            for d in ([[q[0], q[1], q[2]], [q[0], q[2], q[3]]] if (i + k) % 2 else [[q[0], q[1], q[3]], [q[1], q[2], q[3]]]):
                d = np.array(d)
                y, n = d[:, 1].mean(), norm(np.cross(d[1] - d[0], d[2] - d[0]))
                if d[:, 1].max() < -0.011:
                    continue
                ton = "#ecd0a8" if y < 0.006 else "#a9b487" if y < 0.05 and n[1] > 0.6 else "#8fa37f" if y < 0.085 and n[1] > 0.45 else "#a8929a" if y < 0.2 else "#dcc6c4"
                netz.dazu([d], farbwert(ton) * w.uniform(0.92, 1.08) * (0.8 + 0.25 * n[1]))
    fertig(name, [netz], None, -9.0, 1.0, "fern")


def fernland_a():
    fernland("fernland_a", 181, 0.98, [(-0.35, 0.16, 0.2), (-0.12, 0.12, 0.13), (0.42, 0.2, 0.1)])


def fernland_b():
    fernland("fernland_b", 182, 0.95, [(0.25, 0.13, 0.26), (0.5, 0.12, 0.12), (-0.5, 0.25, 0.06)])


def fernland_c():
    fernland("fernland_c", 183, 0.9, [(0.0, 0.3, 0.07), (-0.55, 0.12, 0.05)])


# --- Junge Bäume ------------------------------------------------------------------------------------------------
# So wächst ein Baum auf seinem Stumpf nach (rohstoff.gd): erst die Knospe, dann der Sprössling, dann der kleine Baum.

def blatt(netz, fuss, wink, lang, breit, auf, farben):
    """Ein gefaltetes Blatt aus vier Dreiecken. auf ist, wie steil es nach oben steht (0 bis 1)."""
    r, q = np.array([np.cos(wink), 0, np.sin(wink)]), np.array([-np.sin(wink), 0, np.cos(wink)])
    achse = norm(r * (1 - auf) + OBEN * auf)
    kiel, spitze = fuss + achse * lang * 0.5 - OBEN * lang * 0.05, fuss + achse * lang
    for s, ton in ((-1, farben[1]), (1, farben[0])):
        rand = fuss + achse * lang * 0.5 + q * s * breit / 2 + OBEN * lang * 0.06
        for d in ([fuss, kiel, rand], [kiel, spitze, rand]):
            netz.dazu([d, d[::-1]], ton, wind=0.3, durch=0.5)


def knospe():
    netz, w = Netz(), np.random.default_rng(171)
    rohr(netz, [[0, -0.03, 0], [0.005, 0.06, 0], [0, 0.13, 0]], [0.035, 0.022, 0.026], 5, mischen(RINDE[1], MOOS, 0.5), w, 0.08)
    e = kugel(1)
    schlank = 1 - 0.75 * np.clip(e[..., 1:2], 0, 1) ** 1.3
    e = np.concatenate([e[..., :1] * schlank * 0.07, e[..., 1:2] * np.where(e[..., 1:2] > 0, 0.17, 0.07) + 0.19, e[..., 2:] * schlank * 0.07], 2)
    ton = [mischen("#93bd7c", "#f0f0b0", np.clip((m - 0.13) / 0.2 + w.uniform(-0.12, 0.12), 0, 1)) for m in e[..., 1].mean(1)]
    netz.dazu(e, np.array(ton)[:, None], wind=0.1, durch=0.4)
    for k in range(3):
        blatt(netz, np.array([0, 0.12, 0]), k * 2.1 + 0.4, 0.17, 0.09, 0.42, ("#8fb478", "#b9cf8c"))
    fertig("knospe", [netz], None, -0.2, 0.8)


def sproessling_laub():
    netz, w = Netz(), np.random.default_rng(172)
    linie = [[0, -0.05, 0], [0.03, 0.3, 0.01], [-0.01, 0.62, 0.02], [0.02, 0.9, 0]]
    rohr(netz, linie, [0.032, 0.024, 0.017, 0.01], 5, mischen(RINDE[1], MOOS, 0.35), w, 0.08, (0, 0.3))
    for k in range(9):
        h = 0.28 + k * 0.075
        fuss = np.array([np.interp(h, [q[1] for q in linie], [q[a] for q in linie]) for a in range(3)])
        blatt(netz, fuss, k * 2.4, 0.3 - k * 0.012, 0.15, 0.35 + k * 0.05, LINDE if k % 2 else ("#83ad78", "#bccf8d"))
    fertig("sproessling_laub", [netz], None, -0.2, 0.8)


def sproessling_nadel():
    netz, w = Netz(), np.random.default_rng(173)
    rohr(netz, [[0, -0.05, 0], [0, 0.3, 0]], [0.035, 0.025], 5, RINDE[1], w, 0.08)
    for y, r, h in ((0.2, 0.27, 0.36), (0.4, 0.21, 0.32), (0.6, 0.14, 0.34)):
        wink = np.arange(10) * np.pi / 5 + y * 3
        rand = np.stack([np.cos(wink) * np.where(np.arange(10) % 2, 0.72, 1) * r, np.where(np.arange(10) % 2, 0.03, -0.02) + y, np.sin(wink) * np.where(np.arange(10) % 2, 0.72, 1) * r], 1)
        for j in range(10):
            a, b = rand[j], rand[(j + 1) % 10]
            netz.dazu([[[0, y + h, 0], b, a]], mischen(FICHTE[0], "#a9c9a0", w.uniform(0.3, 0.9)), wind=0.25, durch=0.25)
            netz.dazu([[[0, y + 0.05, 0], a, b]], farbwert(FICHTE[0]) * 0.85, wind=0.25, durch=0.25)
    fertig("sproessling_nadel", [netz], None, -0.2, 0.8)


# --- Baumstümpfe und Totholz ------------------------------------------------------------------------------------

def stumpf(name, hoehe, dick, ecken, samen, schnitt="glatt", wurzeln=4, moos=0.3):
    """schnitt: "glatt" ist gesägt, "schraeg" gefällt, "zackig" abgebrochen."""
    stufen, voll = [], None
    for stufe in range(2):
        w = np.random.default_rng(samen)
        n = ecken if stufe == 0 else 6
        wink = np.arange(n) * 2 * np.pi / n
        wurzel = 1 + 0.55 * np.clip(np.cos(wink * wurzeln + 0.6), 0, 1) ** 2
        rille = 1 + w.uniform(-0.07, 0.07, n)
        netz = Netz()
        profil = [(-0.12, 1.5), (0.02, 1.32), (0.12, 1.12), (0.45, 1.0), (1.0, 0.95)]
        ringe = []
        for h, r in profil:
            m = dick * r * rille * (wurzel if h < 0.1 else 1 + (wurzel - 1) * 0.35 if h < 0.2 else 1)
            y = np.full(n, h * hoehe)
            if h == 1.0:
                y = y + {"glatt": np.zeros(n), "schraeg": np.cos(wink + 0.5) * dick * 0.35 - np.clip(np.sin(wink), 0, 1) * dick * 0.12, "zackig": w.uniform(-0.12, 0.75, n) * hoehe * np.where(np.arange(n) % 2, 1, 0.15)}[schnitt]
            ringe.append(np.stack([np.cos(wink) * m, y, np.sin(wink) * m], 1))
        for i in range(len(ringe) - 1):
            for k in range(n):
                j = (k + 1) % n
                ton = mischen("#46372a", "#6f5742", w.uniform(0, 1)) * (0.8 + 0.25 * (k % 2))
                gruen = np.clip(np.cos(wink[k] - 2.2) * 1.2 - 0.6 + moos + w.uniform(-0.3, 0.3), 0, 0.85) if i < 3 else 0
                ton = ton * (1 - gruen) + mischen(MOOS, MOOS_HELL, w.uniform(0, 0.7)) * gruen
                q = [ringe[i][k], ringe[i + 1][k], ringe[i + 1][j], ringe[i][j]]
                netz.dazu([[q[0], q[1], q[2]], [q[0], q[2], q[3]]], ton)
        # Schnittfläche: Rinde, helles Holz, Jahresringe
        rand = ringe[-1]
        mitte = np.array([0, rand[:, 1].mean() - (0.1 * hoehe if schnitt == "zackig" else 0), 0])
        weiten, toene = [1.0, 0.88, 0.62, 0.36, 0.0], ["#5b4634", "#c9a06a", "#a97f4e", "#cda673"]
        for a, b, ton in zip(weiten[:-1], weiten[1:], toene):
            for k in range(n):
                j = (k + 1) % n
                p = [mitte + (rand[x] - mitte) * f for x, f in ((k, a), (k, b), (j, b), (j, a))]
                netz.dazu([[p[0], p[1], p[2]], [p[0], p[2], p[3]]] if b > 0 else [[p[0], p[1], p[3]]], farbwert(ton) * w.uniform(0.9, 1.1))
        if stufe == 0:
            voll = netz.alles()[0]
        stufen.append(netz)
    fertig(name, stufen, voll, 0.0, 0.1)


def stumpf_1():
    stumpf("stumpf_1", 0.4, 0.3, 12, 81)


def stumpf_2():
    stumpf("stumpf_2", 0.45, 0.32, 12, 82, "schraeg", 5, 0.5)


def stumpf_3():
    stumpf("stumpf_3", 0.4, 0.3, 14, 83, "zackig", 4, 0.7)


def stumpf_4():
    stumpf("stumpf_4", 0.38, 0.28, 9, 84, "schraeg", 3, 0.1)


def stumpf_5():
    stumpf("stumpf_5", 0.45, 0.3, 12, 85, "glatt", 6, 0.8)


def stamm():
    """Ein umgestürzter, bemooster Stamm im Wald."""
    stufen, voll = [], None
    for stufe in range(2):
        w = np.random.default_rng(91)
        netz, n = Netz(), (10, 6)[stufe]
        x = np.linspace(-1.5, 1.5, (9, 4)[stufe])
        linie = np.stack([x, 0.24 + np.sin(x * 1.1) * 0.04, np.sin(x * 0.9) * 0.1], 1)
        roh = Netz()
        rohr(roh, linie, 0.27 * (1 - 0.1 * (x + 1.5) / 3) + 0 * x, n, lambda i, k: mischen("#4a3a2c", "#735a43", w.uniform(0, 1)), w, 0.12)
        e, r, f, _ = roh.alles()
        gruen = np.clip((r[..., 1:2] - 0.35) * 2 + rauschen(e, 0.35, 92)[..., None] * 0.9, 0, 0.95)
        netz.dazu(e, f * (1 - gruen) + mischen(MOOS, MOOS_HELL, 0.4) * gruen, r)
        # Beide Enden mit Jahresringen
        for ende, s in ((0, -1), (-1, 1)):
            m, d = linie[ende], 0.27 * (1.0 if s < 0 else 0.9)
            wink = np.arange(n) * 2 * np.pi / n
            for a, b, ton in ((1.0, 0.86, "#5b4634"), (0.86, 0.5, "#b78d5a"), (0.5, 0.0, "#caa06b")):
                for k in range(n):
                    j = (k + 1) % n
                    p = [m + np.array([s * 0.004, np.cos(wink[i]) * d * f * 0.98, np.sin(wink[i]) * d * f * 0.98]) for i, f in ((k, a), (k, b), (j, b), (j, a))]
                    q = np.array([[p[0], p[1], p[2]], [p[0], p[2], p[3]]] if b > 0 else [[p[0], p[1], p[3]]])
                    netz.dazu(q[:, ::-1] if s > 0 else q, farbwert(ton) * w.uniform(0.92, 1.08))
        rohr(netz, [[0.5, 0.4, 0.05], [0.62, 0.72, 0.18], [0.6, 0.95, 0.2]], [0.075, 0.05, 0.02], (6, 4)[stufe], "#5b4735", w, 0.1)
        rohr(netz, [[-0.7, 0.3, 0.2], [-0.85, 0.42, 0.55]], [0.06, 0.025], (6, 4)[stufe], "#5b4735", w, 0.1)
        if stufe == 0:
            voll = netz.alles()[0]
        stufen.append(netz)
    fertig("stamm", stufen, voll, 0.0, 0.1)


# --- Kleine Pflanzen --------------------------------------------------------------------------------------------

def busch(name, ballen, farben, samen):
    ballen = [(np.array(m, float), np.array(r, float)) for m, r in ballen]
    hindernis = Netz()
    kerne(hindernis, ballen, 0.75, farben[0], samen)
    stufen = [krone(Netz(), ballen, farben, samen, 1 - stufe, 0.25) for stufe in range(2)]
    fertig(name, stufen, hindernis.alles()[0], 0.0, 0.3)


def viele_ballen(breit, hoch, zahl, samen):
    """Kleine Ballen dicht beisammen, außen niedriger. So sieht ein Busch nicht aus wie ein Stein."""
    w = np.random.default_rng(samen)
    liste = [((0, hoch * 0.62, 0), (breit * 0.42, hoch * 0.4, breit * 0.42))]
    for i in range(zahl):
        r, wink = breit * w.uniform(0.5, 0.68), i * 6.283 / zahl + w.uniform(-0.25, 0.25)
        g = breit * w.uniform(0.28, 0.38)
        liste.append(((np.cos(wink) * r, g * 0.8 + hoch * w.uniform(0.0, 0.22), np.sin(wink) * r), (g, g * 1.05, g)))
    return liste


def busch_a():
    busch("busch_a", viele_ballen(0.95, 0.95, 7, 101), ("#5f8a62", "#a3c487"), 101)


def busch_b():
    busch("busch_b", viele_ballen(1.05, 0.7, 6, 102), ("#7f9c66", "#bccb8c"), 102)


def wedel(netz, wink, lang, hoch, farben, w, stufe, paare=8, breit=0.16):
    """Ein Farnwedel: ein Bogen nach außen mit immer kürzeren Blättchen."""
    r = np.array([np.cos(wink), 0, np.sin(wink)])
    q = np.cross(OBEN, r)
    t = np.linspace(0, 1, paare + 1)
    bogen = r * (t * lang)[:, None] + OBEN * (hoch * np.sin(t * 2.35) * (1.05 - 0.25 * t))[:, None]
    dunkel, hell = farbwert(farben[0]) * w.uniform(0.9, 1.1), farbwert(farben[1]) * w.uniform(0.9, 1.1)
    n = norm(OBEN * 0.85 + r * 0.35)
    if stufe:
        m = len(t) // 2
        for s in (-1, 1):
            netz.dazu([[bogen[0], bogen[-1], bogen[m] + q * s * breit * 1.1]], np.array([dunkel * 0.7, hell, (dunkel + hell) / 2]), n, [[0.05, 0.9, 0.5]], 0.9)
        return
    for i in range(paare):
        weit = breit * np.sin(np.pi * (0.18 + 0.82 * t[i])) ** 0.8 * (1.15 - 0.45 * t[i])
        vor = bogen[i + 1] - bogen[i]
        ton = dunkel * (1 - t[i]) + hell * t[i]
        for s in (-1, 1):
            spitze = bogen[i] + vor * 0.9 + q * s * weit - OBEN * weit * 0.35
            netz.dazu([[bogen[i], bogen[i + 1], spitze]], np.array([ton * 0.7, ton * 0.85, ton * 1.15]), norm(n + q * s * 0.3), [[t[i] * 0.7, t[i + 1] * 0.7, t[i + 1] * 0.7 + 0.2]], 0.9)


def farn():
    stufen = []
    for stufe in range(2):
        netz, w = Netz(), np.random.default_rng(111)
        for k in range(11):
            wedel(netz, k * 2.39996 + w.uniform(-0.15, 0.15), w.uniform(0.5, 0.78), w.uniform(0.38, 0.62), ("#2f5a30", "#7da54a"), w, stufe)
        stufen.append(netz)
    fertig("farn", stufen, None, 0.0, 0.35)


def halm(netz, fuss, richtung, hoehe, breit, farben, w, biegen=0.25, stuecke=3, durch=0.8):
    """Ein schmales, spitzes Blatt, das sich nach außen biegt."""
    q = norm(np.cross(OBEN, richtung)) * breit / 2
    t = np.linspace(0, 1, stuecke + 1)
    p = fuss + OBEN * (hoehe * t)[:, None] + richtung * (biegen * hoehe * t ** 2)[:, None] - OBEN * (biegen * hoehe * 0.35 * t ** 3)[:, None]
    dunkel, hell = farbwert(farben[0]), farbwert(farben[1]) * w.uniform(0.88, 1.12)
    n = norm(OBEN * 0.8 + richtung * 0.4)
    for i in range(stuecke):
        a, b = 1 - t[i] ** 1.5 * 0.85, 1 - t[i + 1] ** 1.5 * 0.85
        f = [dunkel * (1 - x) + hell * x for x in (t[i], t[i + 1])]
        u = [t[i] ** 1.5, t[i + 1] ** 1.5]
        if i == stuecke - 1:
            netz.dazu([[p[i] - q * a, p[i] + q * a, p[i + 1]]], np.array([f[0], f[0], f[1]]), n, [[u[0], u[0], u[1]]], durch)
        else:
            netz.dazu([[p[i] - q * a, p[i] + q * a, p[i + 1] + q * b], [p[i] - q * a, p[i + 1] + q * b, p[i + 1] - q * b]],
                      np.array([[f[0], f[0], f[1]], [f[0], f[1], f[1]]]), n, [[u[0], u[0], u[1]], [u[0], u[1], u[1]]], durch)


def schilf():
    stufen = []
    for stufe in range(2):
        netz, w = Netz(), np.random.default_rng(121)
        for k in range((20, 9)[stufe]):
            wink, r = w.uniform(0, 6.28), w.uniform(0.02, 0.3)
            richtung = np.array([np.cos(wink), 0, np.sin(wink)])
            halm(netz, richtung * r, richtung, w.uniform(0.6, 1.0), (0.035, 0.06)[stufe], ("#5c6b35", "#b3b765"), w, w.uniform(0.1, 0.35), (3, 1)[stufe])
        for k in range(4):
            wink = k * 1.7 + 0.4
            r = np.array([np.cos(wink), 0, np.sin(wink)])
            fuss, hoch = r * 0.12, w.uniform(0.85, 1.1)
            spitze = fuss + OBEN * hoch + r * 0.07
            rohr(netz, [fuss, fuss * 0.5 + spitze * 0.5, spitze], [0.009, 0.008, 0.007], 3, "#8d9450", w, 0, (0, 0.8))
            rohr(netz, [spitze - OBEN * 0.02, spitze + OBEN * 0.02, spitze + OBEN * 0.15, spitze + OBEN * 0.17], [0.006, 0.022, 0.02, 0.004], (6, 4)[stufe], "#6b452b", w, 0, (0.8, 0.9))
        stufen.append(netz)
    fertig("schilf", stufen, None, 0.0, 0.4)


def strandgras():
    """Ein Büschel heller, breiter Halme, wie sie auf Dünen wachsen."""
    stufen = []
    for stufe in range(2):
        netz, w = Netz(), np.random.default_rng(125)
        for k in range((16, 7)[stufe]):
            wink = k * 2.39996
            richtung = np.array([np.cos(wink), 0, np.sin(wink)])
            halm(netz, richtung * 0.025 * np.sqrt(k), richtung, w.uniform(0.35, 0.62), (0.035, 0.06)[stufe], ("#a9a56c", "#e6d59a"), w, w.uniform(0.3, 0.7), (3, 1)[stufe])
        stufen.append(netz)
    fertig("strandgras", stufen, None, 0.0, 0.6)


def blume(name, samen, stiele, hoehe, gruen, bluete):
    """bluete(netz, ort, richtung, w, stufe) setzt die Blüte auf jeden Stiel."""
    stufen = []
    for stufe in range(2):
        netz, w = Netz(), np.random.default_rng(samen)
        for k in range(stiele):
            wink, r = k * 2.39996 + w.uniform(-0.3, 0.3), 0.03 + 0.05 * np.sqrt(k)
            richtung = np.array([np.cos(wink), 0, np.sin(wink)])
            fuss, hoch = richtung * r, hoehe * w.uniform(0.72, 1.08)
            spitze = fuss + OBEN * hoch + richtung * hoch * 0.18
            rohr(netz, [fuss, fuss * 0.5 + spitze * 0.5 - richtung * 0.012, spitze], [0.0075, 0.006, 0.005], 3, gruen[1], w, 0, (0, 0.7))
            if stufe == 0:
                for b in range(3):
                    q = wink + b * 2.1 + 0.5
                    halm(netz, fuss, np.array([np.cos(q), 0, np.sin(q)]), hoch * w.uniform(0.4, 0.62), 0.03, gruen, w, 0.5, 2)
            bluete(netz, spitze, norm(OBEN + richtung * 0.35 + w.normal(0, 0.12, 3)), w, stufe)
        stufen.append(netz)
    fertig(name, stufen, None, 0.0, 0.45)


def kranz(netz, ort, richtung, anzahl, lang, breit, farben, w, auf=0.4, dreh=0.0, spitz=0.6):
    """Ein Kranz aus Blütenblättern. auf ist, wie weit sie nach oben stehen."""
    a = norm(np.cross(richtung, [0.3, 0.1, 1.0]))
    b = np.cross(richtung, a)
    for k in range(anzahl):
        wink = k * 2 * np.pi / anzahl + dreh
        r = a * np.cos(wink) + b * np.sin(wink)
        q = np.cross(richtung, r)
        achse = norm(r + richtung * auf)
        fuss, spitze = ort + r * lang * 0.08, ort + achse * lang
        mitte = ort + achse * lang * spitz
        innen, aussen = farbwert(farben[0]), farbwert(farben[1]) * w.uniform(0.9, 1.1)
        netz.dazu([[fuss, mitte - q * breit / 2, spitze], [fuss, spitze, mitte + q * breit / 2]], np.array([[innen, aussen, aussen], [innen, aussen, aussen * 0.92]]), norm(richtung * 0.8 + r * 0.3), 0.85, 0.7)


def knopf(netz, ort, richtung, weit, farbe, wind=0.85):
    e = kugel(0) * weit
    netz.dazu(e[(e.mean(1) @ richtung) > -weit * 0.4] + ort + richtung * weit * 0.3, farbe, wind=wind)


def blume_rot():
    def bluete(netz, ort, r, w, stufe):
        kranz(netz, ort, r, 5 if stufe == 0 else 4, 0.075, 0.08, ("#5a1c1c", "#d2452f"), w, 0.55, 0.0, 0.7)
        if stufe == 0:
            kranz(netz, ort, r, 4, 0.06, 0.06, ("#3a1518", "#b8372a"), w, 1.1, 0.6, 0.7)
            knopf(netz, ort, r, 0.014, "#26211f")
    blume("blume_rot", 131, 5, 0.42, ("#3f6b34", "#6f9a48"), bluete)


def blume_gelb():
    def bluete(netz, ort, r, w, stufe):
        kranz(netz, ort, r, 9 if stufe == 0 else 5, 0.062, 0.026 if stufe == 0 else 0.05, ("#d9912b", "#f0c648"), w, 0.12)
        knopf(netz, ort, r, 0.017, "#8a5a2a")
    blume("blume_gelb", 132, 6, 0.36, ("#456f33", "#7fa24b"), bluete)


def blume_lila():
    def bluete(netz, ort, r, w, stufe):
        for k in range(5 if stufe == 0 else 2):
            wink = k * 2.4
            seite = np.array([np.cos(wink), 0, np.sin(wink)])
            stelle = ort - OBEN * (0.02 + 0.032 * k * (1 if stufe == 0 else 2.2)) + seite * 0.018
            kranz(netz, stelle, norm(seite * 0.9 + OBEN * 0.25), 5 if stufe == 0 else 4, 0.042 if stufe == 0 else 0.06, 0.034, ("#53327a", "#a07ad0"), w, 0.9, k * 0.5)
    blume("blume_lila", 133, 5, 0.42, ("#3d6638", "#6b9350"), bluete)


def pilze(name, samen, hut, rand, punkte, stellen):
    stufen, voll = [], None
    for stufe in range(2):
        netz, w = Netz(), np.random.default_rng(samen)
        for x, z, h, r in stellen:
            n = (10, 6)[stufe]
            wink = np.arange(n) * 2 * np.pi / n
            kippen = np.array([w.uniform(-0.12, 0.12), 0, w.uniform(-0.12, 0.12)])
            oben = np.array([x, h, z]) + kippen * h
            rohr(netz, [[x, -0.03, z], [x, h * 0.5, z] + kippen * h * 0.3, oben], [r * 0.34, r * 0.24, r * 0.22], (7, 4)[stufe], "#dccfb4", w, 0.05)
            profil = [(0.22, -0.02), (0.96, -0.06), (1.0, 0.02), (0.82, 0.34), (0.45, 0.56), (0.0, 0.62)]
            toene = ["#cbb994", rand, hut, hut, hut]
            for (r0, y0), (r1, y1), ton in zip(profil[:-1], profil[1:], toene):
                a = np.stack([np.cos(wink) * r * r0, np.full(n, r * y0), np.sin(wink) * r * r0], 1) + oben
                b = np.stack([np.cos(wink) * r * r1, np.full(n, r * y1), np.sin(wink) * r * r1], 1) + oben
                for k in range(n):
                    j = (k + 1) % n
                    netz.dazu([[a[k], b[k], b[j]], [a[k], b[j], a[j]]] if r1 > 0 else [[a[k], b[k], a[j]]], farbwert(ton) * w.uniform(0.9, 1.08))
            for k in range(7 if punkte and stufe == 0 else 0):
                t, wi = w.uniform(0.15, 0.8), w.uniform(0, 6.28)
                g = np.interp(t, [0, 0.45, 0.82, 1], [0.62, 0.56, 0.34, 0.02])
                d = norm(np.array([np.cos(wi) * t, 0.75, np.sin(wi) * t]))
                knopf(netz, oben + np.array([np.cos(wi) * t, g, np.sin(wi) * t]) * r - d * r * 0.045, d, r * 0.1, "#efe6d2", 0)
        if stufe == 0:
            voll = netz.alles()[0]
        stufen.append(netz)
    fertig(name, stufen, voll, 0.0, 0.15)


def pilz_rot():
    pilze("pilz_rot", 141, "#c23a2a", "#d9d0ba", True, [(0, 0, 0.22, 0.13), (0.16, 0.08, 0.14, 0.085), (-0.08, 0.15, 0.1, 0.06)])


def pilz_braun():
    pilze("pilz_braun", 142, "#9a6a3e", "#c9a775", False, [(0, 0, 0.15, 0.12), (-0.15, 0.06, 0.11, 0.085), (0.08, 0.14, 0.09, 0.065), (0.13, -0.09, 0.07, 0.05)])


BAEUME = (eiche, eiche_2, buche, buche_2, linde, linde_2, ahorn, ahorn_2, birke, birke_2, fichte, fichte_2, tanne, tanne_2, kiefer, kiefer_2)
REST = (stein_a, stein_b, stein_c, stein_d, strandstein_a, strandstein_b, geroell_a, geroell_b, eisenerz_a, eisenerz_b, kohle_a, kohle_b, erzfels_a, erzfels_b, fels_a, fels_b, fels_c, stumpf_1, stumpf_2, stumpf_3, stumpf_4, stumpf_5, stamm, knospe, sproessling_laub, sproessling_nadel,
        wolke_a, wolke_b, wolke_c, schwebefels_a, schwebefels_b, fernland_a, fernland_b, fernland_c, busch_a, busch_b, farn, schilf, strandgras, blume_rot, blume_gelb, blume_lila, pilz_rot, pilz_braun)
MODELLE = {"baum_" + f.__name__: f for f in BAEUME} | {f.__name__: f for f in REST}


if __name__ == "__main__":
    for name in sys.argv[1:] or MODELLE:
        MODELLE[name]()
