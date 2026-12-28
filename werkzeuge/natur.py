"""Baut Bäume, Steine, Erz und alle kleinen Pflanzen selbst.

Der Stil: klare, kantige Formen wie bei den Geräten, aber dicht belaubt. Ein Baum ist kein glatter Ballen, sondern hat
einen dunklen Kern und darauf Hunderte einzelne Blätter. Steine sind behauen, ihre Kanten sind heller, oben wächst Moos.
Wie viel Himmel jede Ecke sieht, ist eingerechnet, deshalb wird es unter den Zweigen und am Boden dunkler.

Jedes Modell hat mehrere Feinheitsstufen. Das Spiel nimmt in der Ferne von selbst die groben (Modelle.netz).

Aufruf: python3 natur.py [NAME ...]      Ohne Namen baut es alles neu.
Braucht numpy, embreex und scipy. Das Material ist spiel/szenen/material/natur.tres.

Bedeutung der Werte an jeder Ecke: Farbe, a = Himmelsanteil, UV.x = wie stark der Wind sie bewegt (0 bis 1),
UV.y = wie viel Sonne durchscheint (0 ist Holz oder Stein, 1 ein dünnes Blatt).
"""
import sys

import numpy as np

from formen import Lichtrechner, farbwert, schreiben

OBEN = np.array([0.0, 1.0, 0.0])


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


def fertig(name, stufen, hindernis=None, boden=0.0, dunkel=0.0):
    """Rechnet das Himmelslicht aus und speichert alle Stufen. dunkel ist der kleinste Himmelsanteil."""
    flaechen = []
    for netz in stufen:
        e, n, f, u = netz.alles()
        a = np.clip(himmel(e, n, hindernis, boden), dunkel, 1)
        flaechen.append(("natur", e, n, np.dstack([f, a]), u))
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


def laub(netz, ballen, farben, w, dichte, lang, breit, blaetter=3, aussen=0.88, haengen=0.25, falten=0.12, faecher=38, spitz=0.45, drehung=0.9, licht=1.0):
    """Setzt Blattbüschel auf alle Ballen. dichte ist die Zahl der Büschel pro Quadratmeter, farben sind (unten, oben)."""
    tief = min(m[1] - r[1] for m, r in ballen)
    hoch = max(m[1] + r[1] for m, r in ballen)
    for i, (m, r) in enumerate(ballen):
        m, r = np.asarray(m, float), np.asarray(r, float)
        flaeche = 4 * np.pi * ((r[0] * r[1]) ** 1.6 / 3 + (r[0] * r[2]) ** 1.6 / 3 + (r[1] * r[2]) ** 1.6 / 3) ** (1 / 1.6)
        d = norm(verteilt(max(6, round(flaeche * dichte))) + w.normal(0, 0.12, (max(6, round(flaeche * dichte)), 3)))
        orte = m + d * r * aussen
        n = norm(d / r)
        gut = ~steckt_in(orte + n * 0.12, ballen, i)
        orte, n = orte[gut], n[gut]
        k = len(orte)
        tangente = norm(np.cross(n, norm(w.normal(size=(k, 3)))))
        achse0 = norm(tangente * drehung + n * 0.5 - OBEN * haengen)
        seite0 = norm(np.cross(achse0, n))
        ton0 = w.uniform(0.86, 1.14, k)
        for b in range(blaetter):
            wink = np.radians((b - (blaetter - 1) / 2) * faecher + w.uniform(-9, 9, k))[:, None]
            achse = norm(achse0 * np.cos(wink) + seite0 * np.sin(wink) + n * w.uniform(-0.15, 0.2, (k, 1)))
            seite = norm(np.cross(achse, n))
            quer = np.cross(seite, achse)
            l = (lang * w.uniform(0.75, 1.2, k))[:, None]
            q = (breit * w.uniform(0.8, 1.15, k))[:, None] / 2
            fuss = orte + n * w.uniform(-0.05, 0.05, (k, 1))
            spitze = fuss + achse * l - OBEN * l * haengen * 0.35
            mitte = fuss + achse * l * spitz
            links, rechts = mitte + seite * q - quer * l * falten, mitte - seite * q - quer * l * falten
            e = np.concatenate([np.stack([fuss, rechts, spitze], 1), np.stack([fuss, spitze, links], 1)])
            # Weiche Richtung: fast wie die Oberfläche des Ballens, damit das Licht über die ganze Krone läuft.
            blatt = norm(np.where((quer * n).sum(1, keepdims=True) < 0, -quer, quer))
            rund = norm(n * 0.8 + blatt * 0.35 + OBEN * 0.15)
            hoehe = np.clip((spitze[:, 1] - tief) / (hoch - tief), 0, 1)[:, None]
            farbe = (farbwert(farben[0]) * (1 - hoehe) + farbwert(farben[1]) * hoehe) * (ton0 * w.uniform(0.92, 1.08, k))[:, None] * licht
            f_fuss, f_mitte, f_spitze = farbe * 0.52, farbe * 0.92, farbe * 1.12
            f = np.concatenate([np.stack([f_fuss, f_mitte, f_spitze], 1), np.stack([f_fuss, f_spitze, f_mitte * 0.94], 1)])
            weht = w.uniform(0.6, 1.0, k)
            u = np.concatenate([np.stack([weht * 0.45, weht * 0.75, weht], 1), np.stack([weht * 0.45, weht, weht * 0.75], 1)])
            netz.dazu(e, f, np.repeat(np.concatenate([rund, rund])[:, None], 3, 1), u, np.where(u > 0, 1.0, 1.0))
    return netz


def stamm_mit_aesten(netz, hoehe, dick, ballen, rinde, w, ecken, ringe, biegung=0.15, aeste=True, wurzel=0.55, birke=False, gabel=0.6):
    """Ein Stamm mit Wurzelanlauf, der bis in die Krone reicht, und Äste zu den Ballen. Gibt die Mittellinie zurück."""
    t = np.linspace(0, 1, ringe)
    s = w.uniform(-1, 1, 2)
    linie = np.stack([np.sin(t * 2.6) * biegung * s[0], t * hoehe - 0.25 * (t == 0), np.sin(t * 2.1 + 0.4) * biegung * s[1] - np.sin(0.4) * biegung * s[1]], 1)
    radien = dick * (1 - 0.62 * t) * (1 + wurzel * np.exp(-linie[:, 1].clip(0) / (dick * 1.1)))
    if birke:
        flecken = w.random((ringe, ecken)) < 0.16
        farbe = lambda i, k: farbwert("#3a3733") if flecken[i, k] else mischen(rinde[0], rinde[1], w.uniform(0, 1))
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


def laubbaum(name, hoehe, dick, ballen, rinde, farben, samen, lang=0.42, breit=0.26, dichte=6.0, birke=False, haengen=0.25, blaetter=3, gabel=0.6, biegung=0.15, **mehr):
    """Drei Stufen: dichtes Laub, weniger und größere Blätter, nur noch kantige Ballen."""
    ballen = [(np.array(m, float), np.array(r if np.ndim(r) else (r, r * 0.85, r), float)) for m, r in ballen]
    kern = mischen(farben[0], "#1d2a1a", 0.45)
    oben = max(m[1] for m, r in ballen)
    stufen = []
    hindernis = Netz()
    kerne(hindernis, ballen, 0.8, kern, samen)
    stamm_mit_aesten(hindernis, oben, dick, ballen, rinde, np.random.default_rng(samen), 5, 6, biegung, gabel=gabel)
    for stufe in range(3):
        w = np.random.default_rng(samen)
        netz = Netz()
        stamm_mit_aesten(netz, oben, dick, ballen, rinde, np.random.default_rng(samen), (8, 6, 4)[stufe], (22 if birke else 9, 12 if birke else 5, 3)[stufe], biegung, stufe < 2, birke=birke, gabel=gabel)
        if stufe == 0:
            kerne(netz, ballen, 0.84, kern, samen)
            laub(netz, ballen, farben, w, dichte, lang, breit, blaetter, haengen=haengen, **mehr)
        elif stufe == 1:
            kerne(netz, ballen, 0.86, mischen(kern, farben[0], 0.35), samen)
            laub(netz, ballen, farben, w, dichte * 0.5, lang * 1.7, breit * 1.9, 1, haengen=haengen, **{**mehr, "falten": 0.05})
        else:
            kerne(netz, ballen, 1.0, mischen(farben[0], farben[1], 0.45), samen, 1 if len(ballen) < 6 else 0, 0.16, unten=0.6)
        stufen.append(netz)
    fertig(name, stufen, hindernis.alles()[0], dunkel=0.12)


EICHE, BUCHE, LINDE = ("#3f6f2c", "#7aa646"), ("#4d7f33", "#93b956"), ("#3b6b35", "#6f9f4b")
AHORN, AHORN_ROT, BIRKE = ("#5f8a34", "#a9bf55"), ("#8f4a26", "#d08a3c"), ("#6a9440", "#b4c868")
RINDE, RINDE_GRAU, RINDE_BIRKE = ("#4c3b2c", "#6d5540"), ("#6a655c", "#857f73"), ("#d9d4c7", "#bfb9ab")


def eiche():
    laubbaum("baum_eiche", 5.6, 0.3, [((0, 4.1, 0), (1.55, 1.15, 1.5)), ((1.35, 3.5, 0.35), 0.98), ((-1.2, 3.45, 0.75), 1.02), ((-0.65, 3.6, -1.25), 1.0), ((0.75, 3.7, -1.15), 0.9), ((0.35, 3.5, 1.35), 0.92)],
             RINDE, EICHE, 11, 0.4, 0.27, spitz=0.55)


def eiche_2():
    laubbaum("baum_eiche_2", 5.8, 0.32, [((0.2, 4.5, 0.1), (1.35, 0.95, 1.35)), ((1.65, 3.7, -0.2), (1.15, 0.72, 1.1)), ((-1.55, 3.95, 0.5), (1.2, 0.75, 1.1)), ((-0.35, 3.3, -1.5), (1.1, 0.7, 1.0)), ((0.35, 3.2, 1.55), (1.0, 0.65, 0.95))],
             RINDE, EICHE, 12, 0.4, 0.27, spitz=0.55)


def buche():
    laubbaum("baum_buche", 7.2, 0.24, [((0, 3.6, 0), (1.45, 1.15, 1.4)), ((0.15, 5.0, 0.1), (1.3, 1.15, 1.25)), ((-0.05, 6.25, 0), (0.85, 0.95, 0.85)), ((0.95, 4.2, -0.6), 0.75), ((-0.95, 4.4, 0.5), 0.78)],
             RINDE_GRAU, BUCHE, 13, 0.38, 0.22, gabel=0.7)


def buche_2():
    laubbaum("baum_buche_2", 8.0, 0.25, [((0.1, 3.7, 0), (1.15, 1.05, 1.15)), ((-0.15, 5.1, 0.1), (1.2, 1.1, 1.15)), ((0.1, 6.4, -0.05), (0.95, 0.95, 0.95)), ((0, 7.3, 0), (0.55, 0.7, 0.55)), ((0.8, 4.6, 0.55), 0.68), ((-0.75, 3.9, -0.6), 0.66)],
             RINDE_GRAU, BUCHE, 14, 0.38, 0.22, gabel=0.7)


def linde():
    laubbaum("baum_linde", 6.4, 0.28, [((0, 3.3, 0), (1.75, 1.3, 1.7)), ((0.1, 4.6, 0), (1.35, 1.1, 1.35)), ((0, 5.65, 0), (0.75, 0.8, 0.75)), ((1.15, 3.0, 0.95), 0.72), ((-1.2, 3.1, -0.8), 0.74)],
             RINDE, LINDE, 15, 0.34, 0.3, spitz=0.6, dichte=6.5)


def linde_2():
    laubbaum("baum_linde_2", 6.2, 0.26, [((0, 3.4, 0), (1.45, 1.35, 1.45)), ((0.35, 4.75, 0.2), (1.1, 1.0, 1.1)), ((-0.5, 4.9, -0.3), (0.95, 0.95, 0.95)), ((0, 5.65, 0), 0.6), ((-1.05, 3.0, 0.85), 0.7)],
             RINDE, LINDE, 16, 0.34, 0.3, spitz=0.6, dichte=6.5)


def ahorn():
    laubbaum("baum_ahorn", 5.4, 0.26, [((0, 3.6, 0), (1.6, 1.3, 1.6)), ((0.75, 4.35, 0.5), 0.9), ((-0.7, 4.4, -0.4), 0.88), ((1.05, 3.0, -0.9), 0.8), ((-1.1, 3.05, 0.9), 0.82)],
             RINDE, AHORN, 17, 0.36, 0.2, blaetter=4, faecher=44, dichte=5.0)


def ahorn_2():
    laubbaum("baum_ahorn_2", 5.0, 0.24, [((0, 3.2, 0), (1.35, 1.2, 1.35)), ((0.45, 4.1, -0.25), 0.85), ((-0.8, 3.3, 0.75), 0.78), ((0.9, 2.8, 0.7), 0.72)],
             RINDE, AHORN_ROT, 18, 0.36, 0.2, blaetter=4, faecher=44, dichte=5.0)


def birke():
    laubbaum("baum_birke", 6.8, 0.15, [((0.1, 6.0, 0), (0.6, 0.85, 0.6)), ((-0.35, 4.9, 0.25), (0.85, 0.85, 0.8)), ((0.55, 4.4, -0.3), (0.85, 0.8, 0.8)), ((-0.2, 3.5, -0.4), (0.9, 0.75, 0.85)), ((0.35, 3.1, 0.55), (0.7, 0.6, 0.7))],
             RINDE_BIRKE, BIRKE, 19, 0.35, 0.2, birke=True, haengen=0.75, dichte=9.5, biegung=0.3, gabel=0.75)


def birke_2():
    laubbaum("baum_birke_2", 6.8, 0.14, [((-0.05, 6.1, 0.05), (0.5, 0.8, 0.5)), ((0.4, 5.1, 0.2), (0.72, 0.8, 0.7)), ((-0.45, 4.4, -0.2), (0.8, 0.8, 0.75)), ((0.3, 3.4, -0.4), (0.8, 0.7, 0.75))],
             RINDE_BIRKE, BIRKE, 20, 0.35, 0.2, birke=True, haengen=0.75, dichte=9.5, biegung=0.4, gabel=0.75)


# --- Nadelbäume -------------------------------------------------------------------------------------------------

def zweig(netz, fuss, richtung, lang, breit, farben, w, kipp, haengen, stufe):
    """Ein Nadelzweig: eine Mittelrippe mit spitzen Seitentrieben, außen heller. Ab Stufe 1 nur noch ein Blatt aus zwei Dreiecken."""
    quer = norm(np.cross(OBEN, richtung))
    aussen = norm(richtung + OBEN * kipp)
    punkt = lambda t: fuss + aussen * lang * t - OBEN * lang * haengen * t * t
    innen, rand = farbwert(farben[0]) * w.uniform(0.85, 1.05), farbwert(farben[1]) * w.uniform(0.88, 1.14)
    ton = lambda t: innen * (1 - t) + rand * t
    ab = OBEN * breit * 0.28
    if stufe:
        m = punkt(0.5) - ab
        d = [[fuss, punkt(1), m + quer * breit / 2], [fuss, m - quer * breit / 2, punkt(1)]]
        f = [[innen, rand, ton(0.6)], [innen, ton(0.6), rand]]
        u = [[0.15, 0.9, 0.4], [0.15, 0.4, 0.9]]
    else:
        d, f, u = [], [], []
        stellen = np.linspace(0.12, 0.8, 4 if lang > 0.7 else 3)
        for i, t in enumerate(stellen):
            weite = breit * (0.62, 1.0, 0.82, 0.5)[i] / 2 * w.uniform(0.85, 1.15)
            t0, t1 = max(t - 0.12, 0), min(t + 0.22, 1)
            for s in (-1, 1):
                ende = punkt(min(t + 0.3, 1.04)) + quer * s * weite - ab * w.uniform(0.7, 1.3) * weite / breit * 2
                d.append([punkt(t0), punkt(t1), ende])
                f.append([ton(t0 * 0.7), ton(t1 * 0.8), ton(min(t + 0.35, 1))])
                u.append([t0 * 0.8, t1 * 0.8, t * 0.8 + 0.2])
        d.append([punkt(0.78) + quer * breit * 0.09, punkt(0.78) - quer * breit * 0.09, punkt(1.06)])
        f.append([ton(0.7), ton(0.7), rand])
        u.append([0.7, 0.7, 1.0])
    d = np.array(d)
    flach = norm(np.cross(d[:, 1] - d[:, 0], d[:, 2] - d[:, 0]))
    flach *= np.sign(flach[:, 1:2])
    netz.dazu(d, np.array(f), norm(flach * 0.6 + richtung * 0.4 + OBEN * 0.2)[:, None], np.array(u), 0.55)


def nadelbaum(name, hoehe, dick, weit, etagen, zweige, farben, samen, kipp=0.1, haengen=0.25, ab=0.13, form=0.9, breite=0.42, rinde=RINDE):
    """Zweige in Etagen um den Stamm, unten lang und oben kurz, innen ein dunkler Kegel."""
    def kegel(netz, faktor, ecken, stockwerke, farbe, zacken, w):
        y = np.linspace(ab * hoehe, hoehe * 0.97, stockwerke + 1)
        for i in range(stockwerke):
            r = weit * (1 - (y[i] / hoehe - ab) / (1 - ab)) ** form * faktor
            k = np.arange(ecken * 2)
            wink = k * np.pi / ecken + i * 0.4
            weite = np.where(k % 2, 1 - zacken, 1.0) * r
            rand = np.stack([np.cos(wink) * weite, np.where(k % 2, 0.1, -0.05) * r + y[i], np.sin(wink) * weite], 1)
            spitze = np.array([0, y[i] + (y[i + 1] - y[i]) * 1.65 if i < stockwerke - 1 else hoehe, 0])
            for j in k:
                netz.dazu([spitze, rand[(j + 1) % len(k)], rand[j]], np.array([farbwert(farbe) * 0.75, farbwert(farbe) * w.uniform(0.95, 1.2), farbwert(farbe) * w.uniform(0.95, 1.2)]), wind=[[0.2, 0.4, 0.4]], durch=0.3)

    hindernis = Netz()
    kegel(hindernis, 0.6, 6, etagen, farben[0], 0.2, np.random.default_rng(samen))
    stufen = []
    for stufe in range(3):
        w = np.random.default_rng(samen)
        netz = Netz()
        t = np.linspace(0, 1, (6, 4, 2)[stufe])
        linie = np.stack([t * 0, t * hoehe * (0.96, 0.96, 0.5)[stufe] - 0.25 * (t == 0), t * 0], 1)
        radien = dick * (1 - 0.88 * t * (1, 1, 0.5)[stufe]) * (1 + 0.6 * np.exp(-linie[:, 1].clip(0) / dick))
        rohr(netz, linie, radien, (7, 5, 4)[stufe], lambda i, k: mischen(rinde[0], rinde[1], w.uniform(0, 1)), w, 0.12, (0, 0.3))
        if stufe == 2:
            kegel(netz, 0.95, 5, max(4, etagen // 2), mischen(farben[0], farben[1], 0.45), 0.28, w)
        else:
            kegel(netz, 0.62, 6, etagen, mischen(farben[0], farben[1], 0.12), 0.3, w)
            for i in range(etagen):
                anteil = i / etagen
                y = hoehe * (ab + (1 - ab) * (1 - (1 - anteil) ** 1.3))
                lang = weit * (1 - (y / hoehe - ab) / (1 - ab)) ** form + 0.2
                n = max(6, round(zweige * (1 - anteil * 0.45) * (1, 0.75)[stufe]))
                for k in range(n):
                    wink = (k + 0.5 * (i % 2)) * 2 * np.pi / n + w.uniform(-0.14, 0.14)
                    r = np.array([np.cos(wink), 0, np.sin(wink)])
                    l = lang * w.uniform(0.82, 1.14)
                    fuss = np.array([0, y + w.uniform(-0.05, 0.09) * hoehe / etagen * 2, 0]) + r * dick * 0.3
                    zweig(netz, fuss, r, l, l * breite * (1.25, 1.3)[stufe] + 0.12, farben, w, kipp + anteil * 0.3, haengen, stufe)
            spitze = np.array([0, hoehe * 0.955, 0])
            for k in range(5):
                r = np.array([np.cos(k * 1.257), 0, np.sin(k * 1.257)])
                zweig(netz, spitze, r, 0.34, 0.16, farben, w, 1.6, 0.0, 1)
        stufen.append(netz)
    fertig(name, stufen, hindernis.alles()[0], dunkel=0.32)


FICHTE, TANNE, KIEFER = ("#1f4430", "#4c7a48"), ("#28503a", "#5f8f52"), ("#2f5a34", "#6f9a4e")


def fichte():
    nadelbaum("baum_fichte", 7.5, 0.17, 1.6, 13, 12, FICHTE, 31, 0.1, 0.4)


def fichte_2():
    nadelbaum("baum_fichte_2", 7.5, 0.16, 1.35, 15, 11, FICHTE, 32, 0.05, 0.48, 0.07, 0.8)


def tanne():
    nadelbaum("baum_tanne", 8.5, 0.19, 1.95, 13, 13, TANNE, 33, 0.25, 0.22, 0.14, 0.95, 0.44)


def tanne_2():
    nadelbaum("baum_tanne_2", 8.5, 0.18, 1.7, 14, 12, TANNE, 34, 0.3, 0.25, 0.1, 0.8, 0.44)


def kiefer_bauen(name, hoehe, wolken, samen, biegung):
    """Ein hoher, oben rötlicher Stamm und flache Wolken aus Nadelbüscheln."""
    wolken = [(np.array(m, float), np.array(r, float)) for m, r in wolken]
    kern = mischen(KIEFER[0], "#16211a", 0.4)
    hindernis = Netz()
    kerne(hindernis, wolken, 0.8, kern, samen)
    stufen = []
    for stufe in range(3):
        netz, w = Netz(), np.random.default_rng(samen)
        n = (12, 6, 3)[stufe]
        t = np.linspace(0, 1, n)
        linie = np.stack([np.sin(t * 2.4) * biegung, t * hoehe * 0.93 - 0.25 * (t == 0), np.sin(t * 3.1) * biegung * 0.5], 1)
        radien = 0.23 * (1 - 0.68 * t) * (1 + 0.5 * np.exp(-linie[:, 1].clip(0) / 0.25))
        rohr(netz, linie, radien, (8, 6, 4)[stufe], lambda i, k: mischen(mischen("#54443a", "#6b5546", w.uniform(0, 1)), "#b06b3f", np.clip(i / (n - 1) * 2 - 0.7, 0, 0.9)), w, 0.14, (0, 0.3))
        if stufe < 2:
            for m, r in wolken[1:]:
                y = m[1] - 0.45 - 0.2 * np.linalg.norm(m[[0, 2]])
                fuss = np.array([np.interp(y, linie[:, 1], linie[:, a]) for a in range(3)])
                ziel = m - OBEN * r[1] * 0.3
                rohr(netz, [fuss, fuss * 0.4 + ziel * 0.6 - OBEN * 0.08, ziel], [0.075, 0.055, 0.03], (5, 4)[stufe], "#a06340", w, 0.1, (0.1, 0.3))
        if stufe == 0:
            kerne(netz, wolken, 0.8, kern, samen)
            laub(netz, wolken, KIEFER, w, 7.0, 0.42, 0.1, 5, 0.82, -0.12, 0.05, 30, 0.35, 0.55)
        elif stufe == 1:
            kerne(netz, wolken, 0.86, mischen(kern, KIEFER[0], 0.4), samen)
            laub(netz, wolken, KIEFER, w, 4.5, 0.6, 0.42, 1, 0.85, -0.1, 0.05, 30, 0.4, 0.6)
        else:
            kerne(netz, wolken, 1.0, mischen(*KIEFER, 0.45), samen, 1 if len(wolken) < 6 else 0, 0.2, unten=0.55)
        stufen.append(netz)
    fertig(name, stufen, hindernis.alles()[0], dunkel=0.14)


def kiefer():
    kiefer_bauen("baum_kiefer", 10.0, [((0.1, 9.45, 0), (1.05, 0.55, 1.0)), ((1.15, 8.45, 0.4), (1.0, 0.42, 0.9)), ((-1.1, 8.0, -0.3), (1.05, 0.45, 0.95)), ((0.1, 7.5, 1.2), (0.95, 0.4, 0.85)), ((0.35, 6.9, -1.2), (0.9, 0.38, 0.8))], 35, 0.35)


def kiefer_2():
    kiefer_bauen("baum_kiefer_2", 10.0, [((-0.1, 9.4, 0.05), (1.2, 0.6, 1.15)), ((-1.2, 8.35, 0.5), (0.95, 0.42, 0.9)), ((1.05, 8.1, -0.6), (1.0, 0.42, 0.9)), ((0.4, 7.2, 1.1), (0.8, 0.36, 0.75))], 36, -0.4)


# --- Steine -----------------------------------------------------------------------------------------------------

STEIN, STEIN_DUNKEL, KANTE = "#83857f", "#5f625f", "#aeb0a6"
MOOS, MOOS_HELL, ERDE = "#48642f", "#74903f", "#54483a"
# Farben der Erzbrocken: zwei Töne für die Flächen und einer für die blanken Kanten.
ROST, KOHLE = ("#9c5530", "#b87846", "#cc956a"), ("#1b1c21", "#2b2d35", "#6d7687")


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


def teilen(e, werte, laenge):
    """Halbiert lange Kanten, bis alle kurz genug sind. Nachbarn teilen gleich, es entstehen keine Risse."""
    while True:
        kanten = np.linalg.norm(e[:, [1, 2, 0]] - e, axis=2)
        lang = kanten > laenge
        if not lang.any():
            return e, werte
        neu, w = [], []
        for d, k, wert in zip(e, lang, werte):
            m = (d + d[[1, 2, 0]]) / 2
            if k.sum() == 3:
                stuecke = [(d[0], m[0], m[2]), (m[0], d[1], m[1]), (m[2], m[1], d[2]), tuple(m)]
            elif k.sum() == 2:
                i = int(np.flatnonzero(~k)[0])
                x, y, z = d[i], d[(i + 1) % 3], d[(i + 2) % 3]
                stuecke = [(z, (z + x) / 2, (y + z) / 2), (x, y, (y + z) / 2), (x, (y + z) / 2, (z + x) / 2)]
            elif k.sum() == 1:
                i = int(np.flatnonzero(k)[0])
                x, y, z = d[i], d[(i + 1) % 3], d[(i + 2) % 3]
                stuecke = [(x, (x + y) / 2, z), ((x + y) / 2, y, z)]
            else:
                stuecke = [tuple(d)]
            neu += stuecke
            w += [wert] * len(stuecke)
        e, werte = np.array(neu), np.array(w)


def gestein(netz, teile, samen, fein, moos=0.5, ton=STEIN, fleck=None):
    """Färbt Brocken ein: dunkler zum Boden hin, abgewetzte Kanten, waagerechte Schichten und Moos auf dem, was nach oben zeigt."""
    w = np.random.default_rng(samen)
    for e, kante in teile:
        if fein:
            e, kante = teilen(e, kante, fein)
            # Leicht verbeulen. Es hängt nur vom Ort ab, deshalb reißt nichts auf.
            e = e + np.stack([rauschen(e, fein * 2.2, samen + 21 + i) for i in range(3)], -1) * fein * 0.09
        n = norm(np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]))
        hoehe = max(e[..., 1].max(), 0.3)
        grund = mischen(STEIN_DUNKEL, ton, w.uniform(0.6, 1.0))
        flaeche = rauschen(e.mean(1), 0.7, samen + 3)[:, None, None]
        farbe = grund * (1 + flaeche * 0.12 + 0.07 * np.sin(e[..., 1:2] * 14.0 / hoehe ** 0.5 + rauschen(e, 1.2, samen + 5)[..., None] * 2.5))
        abgewetzt = np.where(kante[:, None, None], np.clip(0.4 + rauschen(e.mean(1), 0.5, samen + 7)[:, None, None] * 0.8, 0, 0.75), 0)
        farbe = farbe * (1 - abgewetzt) + mischen(ton, KANTE, 0.7) * abgewetzt
        if fleck is not None:
            f = np.clip(rauschen(e, 0.35, samen + 13)[..., None] * 1.4 - 0.25, 0, 0.6)
            farbe = farbe * (1 - f) + farbwert(fleck) * f
        unten = np.clip(1 - e[..., 1:2] / (0.3 * hoehe), 0, 1) ** 1.5
        farbe = farbe * (1 - unten * 0.55) + farbwert(ERDE) * unten * 0.55
        bewachsen = np.clip((n[:, None, 1:2] - 0.5) * 9 + rauschen(e, 0.4 * hoehe ** 0.5, samen + 9)[..., None] * 7 - (1 - moos) * 10, 0, 1)
        gruen = farbwert(MOOS) + (farbwert(MOOS_HELL) - farbwert(MOOS)) * np.clip(rauschen(e, 0.18, samen + 11)[..., None] * 0.6 + 0.35, 0, 1)
        netz.dazu(e, farbe * (1 - bewachsen) + gruen * bewachsen)


def stein(name, teile, samen, fein=0.3, moos=0.5, erz=(), polster=(), fase=0.06, erzfarben=ROST, **mehr):
    """teile sind (Radien, Ort, Drehung, Kippen), erz und polster sind (Richtung, Größe) von der Mitte des ersten Brockens aus."""
    stufen, hindernis = [], []
    mitte = np.asarray(teile[0][1], float)
    for stufe in range(2):
        netz, w = Netz(), np.random.default_rng(samen + 5)
        stuecke = [brocken(r, o, samen + 17 * i, 15 if stufe == 0 else 9, fase if stufe == 0 else 0.0001, d, k) for i, (r, o, d, k) in enumerate(teile)]
        e = np.concatenate([x for x, _ in stuecke])
        if stufe == 0:
            hindernis = e
        gestein(netz, [(x, k & (stufe == 0)) for x, k in stuecke], samen, fein if stufe == 0 else 0, moos, **mehr)
        for i, (r, gross) in enumerate(erz):
            ort, n = oberflaeche(e, mitte, r)
            x, kante = brocken((gross, gross * 0.75, gross * 0.85), ort - n * gross * 0.25, samen + 300 + i, 9 if stufe == 0 else 7, 0.1 if stufe == 0 else 0.0001, i * 40)
            ton = mischen(erzfarben[0], erzfarben[1], w.uniform(0, 0.6))
            netz.dazu(x, np.where((kante & (stufe == 0))[:, None, None], farbwert(erzfarben[2]), ton) * w.uniform(0.85, 1.12, (len(x), 1, 1)))
        for i, (r, gross) in enumerate(polster):
            ort, n = oberflaeche(e, mitte, r)
            k = kugel(1 if stufe == 0 else 0)
            quer = norm(np.cross(n, [0.3, 0.2, 1.0]))
            k = ort + (k[..., :1] * quer + k[..., 2:] * np.cross(quer, n)) * gross * (1 + rauschen(k * 1.0 + i * 3, 0.8, samen + 40 + i)[..., None] * 0.25) + k[..., 1:2] * n * gross * 0.3
            f = farbwert(MOOS) + (farbwert(MOOS_HELL) - farbwert(MOOS)) * np.clip(k[..., 1:2] * 0 + (norm(np.cross(k[:, 1] - k[:, 0], k[:, 2] - k[:, 0]))[:, None, 1:2]) * 0.6 + rauschen(k, 0.15, samen + 60)[..., None] * 0.4, 0, 1)
            netz.dazu(k[(k.mean(1) - ort) @ n > -gross * 0.12], f[(k.mean(1) - ort) @ n > -gross * 0.12])
        stufen.append(netz)
    fertig(name, stufen, hindernis, 0.0, 0.1)


def stein_a():
    stein("stein_a", [((0.95, 0.72, 0.78), (0, 0.32, 0), 10, 6), ((0.4, 0.34, 0.38), (0.82, 0.1, 0.45), 60, 0)], 51, polster=[((0.25, 1, 0.3), 0.26), ((-0.2, 1, 0.15), 0.17)])


def stein_b():
    stein("stein_b", [((0.74, 0.74, 0.88), (-0.1, 0.36, 0), 30, -8), ((0.5, 0.44, 0.52), (0.62, 0.16, -0.35), 5, 14), ((0.26, 0.22, 0.3), (0.55, 0.04, 0.6), 80, 0)], 52, polster=[((-0.3, 1, -0.2), 0.24)])


def stein_c():
    stein("stein_c", [((1.05, 0.55, 0.85), (0, 0.24, 0), -20, 5), ((0.6, 0.4, 0.55), (-0.25, 0.68, -0.05), 25, -6)], 53, moos=0.6, polster=[((-0.4, 1, 0.1), 0.24), ((0.75, 0.5, 0.2), 0.2)])


def stein_d():
    stein("stein_d", [((0.6, 1.02, 0.58), (0, 0.6, 0), 15, 9), ((0.46, 0.5, 0.48), (-0.5, 0.2, 0.25), 70, -10), ((0.3, 0.28, 0.32), (0.48, 0.06, 0.42), 0, 0)], 54, polster=[((0.05, 1, 0.1), 0.2), ((-0.9, -0.15, 0.5), 0.17)])


def eisenerz_a():
    stein("eisenerz_a", [((0.86, 0.8, 0.8), (0, 0.38, 0), 12, 5), ((0.46, 0.5, 0.44), (0.62, 0.14, 0.42), 40, -12)], 61, moos=0.0, ton="#6f6a68", fleck="#7c4a30",
          erz=[((0.2, 1, 0.25), 0.27), ((-0.6, 0.6, 0.5), 0.25), ((0.25, 0.35, 1), 0.27), ((-0.3, 0.8, -0.6), 0.25), ((0.9, 0.5, -0.3), 0.23), ((-1, 0.1, -0.2), 0.23), ((0.9, 0.05, 0.7), 0.17), ((-0.35, 0.15, 1), 0.19), ((0.1, 0.3, -1), 0.24)])


def eisenerz_b():
    stein("eisenerz_b", [((0.64, 0.98, 0.62), (-0.1, 0.5, 0), -15, 8), ((0.56, 0.52, 0.56), (0.5, 0.2, -0.3), 20, 0), ((0.3, 0.32, 0.32), (-0.35, 0.08, 0.62), 0, 0)], 62, moos=0.0, ton="#6f6a68", fleck="#7c4a30",
          erz=[((0.05, 1, 0.1), 0.23), ((-0.8, 0.5, 0.6), 0.25), ((0.6, 0.6, 0.7), 0.24), ((0.05, -0.05, 1), 0.25), ((1, 0.25, -0.5), 0.22), ((-1, 0.2, -0.6), 0.24), ((1, -0.2, 0.3), 0.19), ((0.2, 0.7, -0.9), 0.22), ((-0.2, 0.05, -1), 0.22)])


def kohle_a():
    stein("kohle_a", [((0.9, 0.7, 0.8), (0, 0.34, 0), 24, -6), ((0.5, 0.56, 0.46), (-0.6, 0.2, 0.36), 60, 10)], 64, moos=0.0, ton="#64636a", fleck="#26262b", erzfarben=KOHLE,
          erz=[((0.1, 1, 0.1), 0.34), ((0.7, 0.7, 0.4), 0.3), ((-0.5, 0.8, -0.4), 0.29), ((0.3, 0.3, 1), 0.33), ((-0.75, 0.5, 0.8), 0.27), ((1, 0.1, -0.3), 0.3), ((-1, 0.2, -0.3), 0.29), ((0.2, 0.3, -1), 0.3), ((0.75, -0.05, 0.9), 0.2)])


def kohle_b():
    stein("kohle_b", [((0.7, 0.86, 0.66), (0.08, 0.44, 0), 35, 9), ((0.6, 0.46, 0.56), (-0.52, 0.16, -0.28), 10, 0), ((0.34, 0.34, 0.34), (0.5, 0.08, 0.55), 0, 0)], 65, moos=0.0, ton="#64636a", fleck="#26262b", erzfarben=KOHLE,
          erz=[((-0.05, 1, 0.15), 0.3), ((0.8, 0.5, 0.5), 0.31), ((-0.6, 0.6, 0.6), 0.29), ((0, 0.0, 1), 0.32), ((-1, 0.2, -0.4), 0.28), ((1, 0.15, -0.5), 0.28), ((-0.2, 0.7, -0.9), 0.29), ((0.4, -0.05, -1), 0.27)])


def fels_a():
    stein("fels_a", [((2.2, 3.7, 2.0), (0, 2.4, 0), 20, 7), ((1.6, 2.5, 1.5), (1.7, 1.4, 0.7), 50, -9), ((1.4, 1.8, 1.5), (-1.6, 0.8, 1.0), -10, 10), ((1.0, 1.1, 1.1), (0.6, 0.45, 2.1), 30, 0), ((0.7, 0.6, 0.8), (-0.9, 0.25, -2.0), 0, 0)], 71, 0.7, 0.55, fase=0.04,
          polster=[((0.1, 1, 0.1), 0.6), ((0.75, 0.45, 0.35), 0.5), ((-0.9, 0.1, 0.6), 0.5), ((0.3, -0.4, 1), 0.4)])


def fels_b():
    stein("fels_b", [((2.6, 2.5, 1.9), (0, 1.7, 0), -15, 5), ((1.7, 1.9, 1.6), (-0.5, 3.9, -0.2), 40, -8), ((1.5, 1.5, 1.4), (2.0, 0.7, 0.9), 10, 12), ((1.2, 1.0, 1.3), (-2.0, 0.45, 0.8), 70, 0)], 72, 0.7, 0.6, fase=0.04,
          polster=[((-0.15, 1, 0), 0.6), ((0.5, 1, 0.2), 0.55), ((0.9, 0, 0.4), 0.5), ((-1, -0.1, 0.4), 0.4)])


def fels_c():
    stein("fels_c", [((2.7, 1.6, 2.2), (0, 0.95, 0), 25, 4), ((1.7, 1.3, 1.5), (0.6, 2.35, -0.3), -20, -7), ((1.2, 1.0, 1.1), (-2.0, 0.45, 1.0), 45, 0)], 73, 0.65, 0.65, fase=0.045,
          polster=[((0.38, 1, -0.22), 0.5), ((-0.75, 0.6, 0.15), 0.5), ((-1, -0.05, 0.5), 0.35)])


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

def busch(name, ballen, farben, samen, lang, breit, dichte, **mehr):
    ballen = [(np.array(m, float), np.array(r, float)) for m, r in ballen]
    kern = mischen(farben[0], "#1a2618", 0.45)
    hindernis = Netz()
    kerne(hindernis, ballen, 0.75, kern, samen)
    stufen = []
    for stufe in range(3):
        netz, w = Netz(), np.random.default_rng(samen)
        if stufe == 2:
            kerne(netz, ballen, 1.0, mischen(*farben, 0.45), samen, 0, 0.2)
        else:
            kerne(netz, ballen, 0.8, kern, samen, 1 - stufe)
            laub(netz, ballen, farben, w, dichte * (1, 0.45)[stufe], lang * (1, 1.6)[stufe], breit * (1, 1.8)[stufe], (3, 1)[stufe], **mehr)
        stufen.append(netz)
    fertig(name, stufen, hindernis.alles()[0], 0.0, 0.1)


def busch_a():
    busch("busch_a", [((0, 0.42, 0), (0.62, 0.46, 0.58)), ((0.5, 0.3, 0.25), (0.42, 0.34, 0.4)), ((-0.45, 0.28, -0.2), (0.4, 0.32, 0.42))], ("#355f2c", "#7ea24a"), 101, 0.24, 0.13, 16.0, haengen=0.05)


def busch_b():
    busch("busch_b", [((0, 0.34, 0), (0.72, 0.4, 0.62)), ((-0.35, 0.42, 0.25), (0.4, 0.34, 0.38))], ("#4a6f33", "#9ab356"), 102, 0.3, 0.09, 15.0, haengen=-0.1, drehung=0.7)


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
REST = (stein_a, stein_b, stein_c, stein_d, eisenerz_a, eisenerz_b, kohle_a, kohle_b, fels_a, fels_b, fels_c, stumpf_1, stumpf_2, stumpf_3, stumpf_4, stumpf_5, stamm,
        busch_a, busch_b, farn, schilf, blume_rot, blume_gelb, blume_lila, pilz_rot, pilz_braun)
MODELLE = {"baum_" + f.__name__: f for f in BAEUME} | {f.__name__: f for f in REST}


if __name__ == "__main__":
    for name in sys.argv[1:] or MODELLE:
        MODELLE[name]()
