"""Prüft das Raumschiff auf Flächen, die flackern würden, auf Löcher und auf Möbel, die im Boden stecken.

Flächen flackern, wenn sie fast auf derselben Höhe liegen und sich überdecken.
Die Grafikkarte kann dann nicht entscheiden, welche vorn ist, und zeigt mal die eine und mal die andere (Z-Fighting).
Aufruf: python3 flaechen_pruefen.py [ORDNER]   (ohne Ordner: spiel/modelle)
        python3 flaechen_pruefen.py geraete    prüft statt des Schiffs alle Modelle aus geraete.py und den Reparaturpunkt
Gibt für jede gefundene Stelle Ort, Richtung, Abstand und Größe aus und endet mit Fehler, wenn es welche gibt.
"""
import json
import pathlib
import struct
import sys

import numpy as np

from formen import drehmatrix
from schiff import PLATZ_SCHRANK, PLATZ_SITZ, PLATZ_TUER, PLATZ_WERKBANK

# Diese Möbel sind eigene Modelle und stehen im Schiff an diesen Plätzen (Drehung und Ort).
EINZELN = {"werkbank": PLATZ_WERKBANK, "pilotensitz": PLATZ_SITZ, "kleiderschrank": PLATZ_SCHRANK, "schrankanzug": PLATZ_SCHRANK, "innen_tuer": PLATZ_TUER, **{f"schleuse_{o}_{s}": (0, (0, 0, 0)) for o in ("innen", "aussen") for s in ("rechts", "links", "rechts_innen", "links_innen")}}
# Näher als so viele Meter dürfen sich zwei gleich gerichtete Flächen nicht kommen.
ABSTAND = 0.004
# Kleinere Überdeckungen in Quadratmetern sieht man nicht.
KLEIN = 0.0004


def ecken_lesen(datei, glas=False):
    """Die Dreiecke einer GLB-Datei aus schiff.py oder geraete.py als (n, 3, 3), entweder alles Feste oder nur das Glas."""
    roh = datei.read_bytes()
    laenge = struct.unpack("<I", roh[12:16])[0]
    baum, daten = json.loads(roh[20:20 + laenge]), roh[28 + laenge:]
    alle = []
    for netz in baum["meshes"]:
        for teil in netz["primitives"]:
            if (baum["materials"][teil["material"]].get("name") == "glas" if "material" in teil else False) != glas:
                continue
            zugriff = baum["accessors"][teil["attributes"]["POSITION"]]
            sicht = baum["bufferViews"][zugriff["bufferView"]]
            punkte = np.frombuffer(daten, "<f4", zugriff["count"] * 3, sicht.get("byteOffset", 0)).reshape(-1, 3)
            if "indices" in teil:
                z = baum["accessors"][teil["indices"]]
                typ = {5123: "<u2", 5125: "<u4"}[z["componentType"]]
                punkte = punkte[np.frombuffer(daten, typ, z["count"], baum["bufferViews"][z["bufferView"]].get("byteOffset", 0))]
            alle.append(punkte.reshape(-1, 3, 3))
    return np.concatenate(alle).astype(float) if alle else np.zeros((0, 3, 3))


def ueberdeckung(a, b):
    """Die gemeinsame Fläche zweier Dreiecke in der Ebene (Sutherland-Hodgman)."""
    def drehsinn(p):
        return (p[1, 0] - p[0, 0]) * (p[2, 1] - p[0, 1]) - (p[1, 1] - p[0, 1]) * (p[2, 0] - p[0, 0])
    b = b if drehsinn(b) > 0 else b[::-1]
    form = list(a)
    for i in range(3):
        p, q = b[i], b[(i + 1) % 3]
        def seite(x):
            return (q[0] - p[0]) * (x[1] - p[1]) - (q[1] - p[1]) * (x[0] - p[0])
        neu = []
        for k, x in enumerate(form):
            y = form[(k + 1) % len(form)]
            sx, sy = seite(x), seite(y)
            if sx >= 0:
                neu.append(x)
            if (sx >= 0) != (sy >= 0):
                neu.append(x + (y - x) * sx / (sx - sy))
        form = neu
        if len(form) < 3:
            return 0.0
    form = np.array(form)
    x, y = form[:, 0], form[:, 1]
    return abs(np.dot(x, np.roll(y, -1)) - np.dot(y, np.roll(x, -1))) / 2


def pruefen(ecken, herkunft):
    """Alle Paare von Dreiecken, die in dieselbe Richtung zeigen, fast auf einer Ebene liegen und sich überdecken."""
    senkrecht = np.cross(ecken[:, 1] - ecken[:, 0], ecken[:, 2] - ecken[:, 0])
    laenge = np.linalg.norm(senkrecht, axis=1)
    gut = laenge > 1e-7
    ecken, herkunft, senkrecht = ecken[gut], herkunft[gut], senkrecht[gut] / laenge[gut, None]
    funde = []
    # Gleiche Richtung zuerst zusammenfassen, dann nach der Tiefe sortieren.
    gruppen = {}
    for i, n in enumerate(np.round(senkrecht, 2)):
        gruppen.setdefault(tuple((n + 0.0).tolist()), []).append(i)
    for n, mitglieder in gruppen.items():
        m = np.array(mitglieder)
        # Die Tiefe ist der Abstand zum Nullpunkt in Richtung n, für alle mit demselben n gerechnet.
        tiefe = ecken[m].mean(1) @ np.array(n)
        reihe = np.argsort(tiefe)
        m, tiefe = m[reihe], tiefe[reihe]
        achse = np.argmax(np.abs(n))
        flach = np.delete(ecken[m], achse, axis=2)
        klein, gross = flach.min(1), flach.max(1)
        for i in range(len(m)):
            j = i + 1
            ende = np.searchsorted(tiefe, tiefe[i] + ABSTAND * 3, "right")
            if ende <= j:
                continue
            nah = np.arange(j, ende)
            nah = nah[(klein[nah] < gross[i] - 1e-6).all(1) & (gross[nah] > klein[i] + 1e-6).all(1)]
            for k in nah:
                # Wie weit die zweite Fläche dort wirklich von der ersten weg ist.
                abstand = abs((ecken[m[k]].mean(0) - ecken[m[i], 0]) @ senkrecht[m[i]])
                if abstand > ABSTAND:
                    continue
                f = ueberdeckung(flach[i], flach[k]) / abs(n[achse])
                if f > KLEIN:
                    mitte = (np.maximum(klein[i], klein[k]) + np.minimum(gross[i], gross[k])) / 2
                    ort = np.insert(mitte, achse, ecken[m[i]].mean(0)[achse])
                    funde.append((n, abstand, f, ort, herkunft[m[i]], herkunft[m[k]]))
    return funde


def durchblicke(ecken, namen):
    """Schaut von vielen Stellen im Schiff in alle Richtungen. Zählt, wo man die Rückseite einer Fläche oder ein Loch sieht."""
    from embreex import rtcore_scene
    from embreex.mesh_construction import TriangleMesh

    n = np.cross(ecken[:, 1] - ecken[:, 0], ecken[:, 2] - ecken[:, 0])
    # Blätter und Vorhänge bestehen aus zwei Flächen am selben Ort, Rücken an Rücken. Rückt jede Fläche ein kleines
    # Stück nach vorn, trifft ein Blick zuerst die richtige. Damit wird jeder Verdacht ein zweites Mal geprüft.
    vor = n / np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None] * 0.0004
    szene, gegenprobe = rtcore_scene.EmbreeScene(), rtcore_scene.EmbreeScene()
    TriangleMesh(szene, ecken.astype(np.float32))
    TriangleMesh(gegenprobe, (ecken + vor[:, None]).astype(np.float32))

    def blicke(wohin, auge, r):
        """Was jeder Blick trifft, wie weit es weg ist und ob es die Rückseite einer festen Fläche ist."""
        antwort = wohin.run(np.tile(np.array(auge), (len(r), 1)).astype(np.float32), r.astype(np.float32), query="INTERSECT", output=True)
        nummer = antwort["primID"]
        fest = (nummer >= 0) & (namen[nummer] != "glas")
        return nummer, antwort["tfar"], fest & (np.einsum("ij,ij->i", n[nummer], r) > 0)

    zufall = np.random.default_rng(1)
    augen = [(x, y, z) for z in np.arange(4.2, -12.0, -0.75) for x in (-0.6, 0, 0.6) for y in (0.9, 1.65)
             if not (x and 2.3 < z < 2.7)]  # dort steckte das Auge im Rahmen der Schleusentür
    augen += [(x, y, z) for x, z in ((-1.3, 3.1), (1.2, 4.1), (-1.7, -9.3), (1.7, -9.3), (-1.7, -7.2), (1.6, -7.5), (-1.7, -4.5), (1.4, -5.8), (-2.0, 0.2), (1.8, -0.9), (-1.8, 2.2),
                                     (1.6, 2.1), (-1.0, -13.2), (1.0, -13.2)) for y in (0.9, 1.65)]
    gesamt = loecher = hinten = 0
    stellen = {}
    for auge in augen:
        r = zufall.normal(size=(30000, 3))
        r /= np.linalg.norm(r, axis=1)[:, None]
        nummer, weite, zurueck = blicke(szene, auge, r)
        if zurueck.any():
            zurueck[zurueck] = blicke(gegenprobe, auge, r[zurueck])[2]
        gesamt, loecher, hinten = gesamt + len(r), loecher + (nummer < 0).sum(), hinten + zurueck.sum()
        for i in np.flatnonzero(zurueck | (nummer < 0)):
            ort = np.array(auge) + r[i] * min(weite[i], 9)
            schluessel = (str(namen[nummer[i]]) if zurueck[i] else "Loch", *(np.round(ort * 2) / 2).tolist())
            stellen[schluessel] = stellen.get(schluessel, 0) + 1
    print(f"{gesamt} Blicke aus {len(augen)} Stellen: {loecher} durch ein Loch, {hinten} auf eine Rückseite")
    for schluessel, zahl in sorted(stellen.items(), key=lambda x: -x[1])[:12]:
        print(f"  {zahl:5d} mal bei {schluessel}")
    # Ein Blick, der genau eine Kante trifft, darf danebengehen.
    return loecher + hinten > gesamt * 0.0001


def geraete_pruefen(ordner):
    """Jedes Gerät für sich, zusammen mit dem Fundament, auf dem es im Spiel steht."""
    from geraete import MODELLE

    schlecht = 0
    for name in [*MODELLE, "reparaturpunkt", "triebwerksteil"]:
        fundament = "fundament_" + {"tuerrahmen": "wand"}.get(name, name)
        teile = [name] + ([fundament] if fundament in MODELLE else [])
        listen = [ecken_lesen(ordner / f"{teil}.glb") for teil in teile]
        funde = pruefen(np.concatenate(listen), np.repeat(teile, [len(x) for x in listen]))
        schlecht += len(funde)
        for n, abstand, f, ort, a, b in sorted(funde, key=lambda x: -x[2])[:4]:
            print(f"  {name}: {len(funde)} Stellen, {f * 10000:.0f} cm2, Abstand {abstand * 1000:.1f} mm, Richtung {n}, bei {np.round(ort, 2).tolist()}, {a} / {b}")
    print(f"{len(MODELLE) + 2} Modelle, {schlecht} deckungsgleiche Stellen")
    sys.exit(1 if schlecht else 0)


def main():
    if sys.argv[1:] == ["geraete"]:
        geraete_pruefen(pathlib.Path(__file__).parent.parent / "spiel" / "modelle")
    ordner = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(__file__).parent.parent / "spiel" / "modelle"
    # Alle Modelle, die im Schiff an derselben Stelle stehen, zusammen und auf einmal.
    namen = sorted(p.stem for p in ordner.glob("*.glb") if (p.stem.startswith(("schiff_", "innen_")) or p.stem in EINZELN) and not p.stem.endswith(("rampe", "kollision")))
    listen = [ecken_lesen(ordner / f"{name}.glb") for name in namen]
    for i, name in enumerate(namen):
        if name in EINZELN:
            drehung, ort = EINZELN[name]
            listen[i] = listen[i] @ drehmatrix("y", drehung).T + ort
    ecken = np.concatenate(listen)
    herkunft = np.repeat(namen, [len(x) for x in listen])
    moebel = np.concatenate([x for x, name in zip(listen, namen) if name == "innen_einrichtung" or name in EINZELN])
    print(f"Möbel reichen von {moebel[..., 1].min() + 0.0:.3f} m bis {moebel[..., 1].max():.3f} m über dem Boden")
    glas = [ecken_lesen(ordner / f"{name}.glb", True) for name in namen]
    unsichtbar = durchblicke(np.concatenate([ecken] + glas), np.concatenate([herkunft, np.repeat("glas", sum(len(g) for g in glas))])) if ordner.name == "modelle" else 0
    funde = pruefen(ecken, herkunft)
    print(f"{len(ecken)} Dreiecke aus {len(namen)} Modellen, {len(funde)} deckungsgleiche Stellen")
    gruppen = {}
    for n, abstand, f, ort, a, b in funde:
        schluessel = (n, round(float(np.dot(n, ort)), 2), *sorted((str(a), str(b))))
        gruppen.setdefault(schluessel, []).append((f, abstand, ort))
    for (n, tiefe, a, b), liste in sorted(gruppen.items(), key=lambda x: -sum(y[0] for y in x[1]))[:40]:
        orte = np.array([x[2] for x in liste])
        print(f"  {sum(x[0] for x in liste):7.3f} m2, Abstand {max(x[1] for x in liste) * 1000:.1f} mm, Richtung {n}, "
              f"x {orte[:, 0].min():.1f}..{orte[:, 0].max():.1f} y {orte[:, 1].min():.2f}..{orte[:, 1].max():.2f} "
              f"z {orte[:, 2].min():.1f}..{orte[:, 2].max():.1f}: {a} / {b}")
    sys.exit(1 if funde or unsichtbar or moebel[..., 1].min() < -0.001 else 0)


if __name__ == "__main__":
    main()
