"""Bereitet die freien Kenney-Modelle fürs Spiel vor und speichert sie in spiel/modelle/.

Jedes Modell bekommt die richtige Größe, seinen Nullpunkt unten in der Mitte und natürlichere
Farben. Die Farben stecken danach in den Eckpunkten, deshalb braucht kein Modell eine Textur.
Das Raumschiff wird außerdem in seine Einzelteile zerlegt.

Aufruf: python3 modelle.py QUELLORDNER   (Unterordner nature-kit, space-kit-remade, ...)
Braucht numpy, Pillow und shapely.
"""
import json
import pathlib
import struct
import sys

import numpy as np
import shapely
from PIL import Image

QUELLE = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
ZIEL = pathlib.Path(__file__).parent.parent / "spiel" / "modelle"

# Farben als #rrggbb. Die Namen sind die Materialnamen aus den Kenney-Dateien.
FARBEN = {
    "leafsGreen": "#5f9a3c", "leafsDark": "#3c6e3a", "grass": "#6ca043", "woodBark": "#6f5039",
    "woodBarkDark": "#54402f", "wood": "#a9825a", "woodInner": "#c9a679", "stone": "#8d8f8c", "dirt": "#7d6750",
    "colorRed": "#c4453a", "colorYellow": "#e8bd3f", "colorPurple": "#8b63b5", "colorTan": "#c79f6d",
    "metal": "#d5dbe2", "metalDark": "#98a2af", "metalRed": "#e08a2e", "dark": "#2b3038", "_defaultMat": "#8d8f8c",
}
# Name im Spiel, Kit, Original, Höhe in Metern, eigene Farben
LISTE = [
    ("baum_eiche", "nature-kit", "tree_oak", 5.6, {}),
    ("baum_buche", "nature-kit", "tree_default", 7.2, {"leafsGreen": "#6fa345"}),
    ("baum_linde", "nature-kit", "tree_detailed", 6.4, {"leafsGreen": "#548f3c"}),
    ("baum_ahorn", "nature-kit", "tree_fat", 5.4, {"leafsGreen": "#7dab48"}),
    ("baum_birke", "nature-kit", "tree_thin", 6.8, {"leafsGreen": "#8bb552", "woodBark": "#b9b3a6"}),
    ("baum_fichte", "nature-kit", "tree_pineRoundC", 7.5, {"leafsGreen": "#3a6b3c", "leafsDark": "#3a6b3c"}),
    ("baum_tanne", "nature-kit", "tree_pineDefaultA", 8.5, {"leafsGreen": "#457a42", "leafsDark": "#457a42"}),
    ("baum_kiefer", "nature-kit", "tree_pineTallC_detailed", 10.0, {"leafsGreen": "#4f8344", "leafsDark": "#4f8344"}),
    ("stein_a", "nature-kit", "stone_largeA", 1.0, {}),
    ("stein_b", "nature-kit", "stone_largeC", 1.0, {}),
    ("stein_c", "nature-kit", "stone_largeE", 1.0, {}),
    ("stein_d", "nature-kit", "stone_tallC", 1.6, {}),
    ("fels_a", "nature-kit", "stone_tallA", 7.0, {}),
    ("fels_b", "nature-kit", "stone_tallG", 6.0, {}),
    ("fels_c", "nature-kit", "stone_largeB", 4.0, {}),
    ("busch_a", "nature-kit", "plant_bushDetailed", 0.8, {}),
    ("busch_b", "nature-kit", "plant_bushLarge", 0.7, {"grass": "#558f3e", "leafsGreen": "#558f3e"}),
    ("farn", "nature-kit", "plant_flatTall", 0.7, {"grass": "#4b8a45", "leafsGreen": "#4b8a45"}),
    ("schilf", "nature-kit", "grass_large", 0.9, {"grass": "#93a852"}),
    ("blume_rot", "nature-kit", "flower_redA", 0.4, {}),
    ("blume_gelb", "nature-kit", "flower_yellowA", 0.36, {}),
    ("blume_lila", "nature-kit", "flower_purpleA", 0.4, {}),
    ("pilz_rot", "nature-kit", "mushroom_redGroup", 0.35, {}),
    ("pilz_braun", "nature-kit", "mushroom_tanGroup", 0.35, {}),
    ("stamm", "nature-kit", "log_large", 0.7, {}),
    ("stumpf", "nature-kit", "stump_roundDetailed", 0.55, {}),
    ("holzaxt", "survival-kit", "tool-axe", 0.55, {}),
    ("holzspitzhacke", "survival-kit", "tool-pickaxe", 0.55, {}),
    ("steinaxt", "survival-kit", "tool-axe", 0.55, {}),
    ("steinspitzhacke", "survival-kit", "tool-pickaxe", 0.55, {}),
    ("reinigungsmaschine", "space-kit-remade", "machine_barrelLarge", 1.7, {}),
    ("kraftfeldgenerator", "space-kit-remade", "machine_wirelessCable", 2.2, {}),
    ("generator", "space-kit-remade", "machine_generator", 0.95, {}),
    ("drohne", "space-kit-remade", "craft_miner", 0.36, {}),
    ("boden", "building-kit", "floor", 0.12, {}),
    ("wand", "building-kit", "wall", 2.5, {}),
    ("tuerrahmen", "building-kit", "wall-doorway-square", 2.5, {}),
    ("dach", "building-kit", "roof-flat-center", 0.2, {}),
]
SCHIFF_GROESSE = 2.4
# Das fertige Schiff wird noch einmal so viel größer, damit Cockpit, Wohnraum, Küche und Toilette hineinpassen.
SCHIFF_FAKTOR = 1.6


def linear(farbe):
    f = np.asarray(farbe, float)
    return np.where(f <= 0.04045, f / 12.92, ((f + 0.055) / 1.055) ** 2.4)


def hexfarbe(text):
    return linear([int(text[i:i + 2], 16) / 255 for i in (1, 3, 5)])


def laden(kit, name, eigene):
    """Liest eine GLB-Datei: Dreiecke (n,3,3), Farbe je Eckpunkt (n,3,3), Materialname je Dreieck."""
    datei = QUELLE / kit / f"{name}.glb"
    roh = datei.read_bytes()
    laenge = struct.unpack("<I", roh[12:16])[0]
    baum, daten = json.loads(roh[20:20 + laenge]), roh[28 + laenge:]

    def werte(nummer):
        a = baum["accessors"][nummer]
        v = baum["bufferViews"][a["bufferView"]]
        typ = np.dtype({5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}[a["componentType"]])
        spalten = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
        start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        schritt = v.get("byteStride", typ.itemsize * spalten)
        return np.ndarray((a["count"], spalten), typ, daten, start, (schritt, typ.itemsize)).copy()

    ecken, farben, namen = [], [], []

    def besuchen(nummer, eltern):
        k = baum["nodes"][nummer]
        lage = np.eye(4)
        if "matrix" in k:
            lage = np.array(k["matrix"]).reshape(4, 4).T
        else:
            x, y, z, w = k.get("rotation", [0, 0, 0, 1])
            drehung = np.array([
                [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
            lage[:3, :3] = drehung * np.array(k.get("scale", [1, 1, 1]))
            lage[:3, 3] = k.get("translation", [0, 0, 0])
        lage = eltern @ lage
        for teil in baum["meshes"][k["mesh"]]["primitives"] if "mesh" in k else []:
            attribute = teil["attributes"]
            punkte = werte(attribute["POSITION"]) @ lage[:3, :3].T + lage[:3, 3]
            index = werte(teil["indices"]).ravel() if "indices" in teil else np.arange(len(punkte))
            material = baum["materials"][teil["material"]]
            pbr = material.get("pbrMetallicRoughness", {})
            if "baseColorTexture" in pbr:
                bild = np.asarray(Image.open(datei.parent / "Textures" / "colormap.png").convert("RGB")) / 255
                uv = werte(attribute["TEXCOORD_0"]) % 1.0
                farbe = linear(bild[(uv[:, 1] * (bild.shape[0] - 1)).astype(int), (uv[:, 0] * (bild.shape[1] - 1)).astype(int)])
            else:
                text = eigene.get(material["name"]) or FARBEN.get(material["name"])
                if text is None:
                    print("  unbekannte Farbe:", name, material["name"])
                farbe = np.tile(hexfarbe(text) if text else pbr.get("baseColorFactor", [1, 1, 1])[:3], (len(punkte), 1))
            ecken.append(punkte[index].reshape(-1, 3, 3))
            farben.append(farbe[index].reshape(-1, 3, 3))
            namen.extend([material["name"]] * (len(index) // 3))
        for kind in k.get("children", []):
            besuchen(kind, lage)

    for nummer in baum["scenes"][0]["nodes"]:
        besuchen(nummer, np.eye(4))
    return np.concatenate(ecken), np.concatenate(farben), np.array(namen)


def speichern(name, ecken, farben, doppelseitig=False):
    """Schreibt eine GLB-Datei mit kantigen Flächen (jedes Dreieck hat eine eigene Richtung)."""
    if name.startswith("schiff_"):
        ecken = ecken * SCHIFF_FAKTOR
    senkrecht = np.cross(ecken[:, 1] - ecken[:, 0], ecken[:, 2] - ecken[:, 0])
    laenge = np.linalg.norm(senkrecht, axis=1)
    gut = laenge > 1e-9
    ecken, farben = ecken[gut], farben[gut]
    normalen = np.repeat((senkrecht[gut] / laenge[gut, None])[:, None], 3, axis=1)
    felder = [x.reshape(-1, 3).astype("<f4") for x in (ecken, normalen, farben)]
    anzahl = len(felder[0])
    daten = b"".join(x.tobytes() for x in felder)
    zugriff = [{"bufferView": i, "componentType": 5126, "count": anzahl, "type": "VEC3"} for i in range(3)]
    zugriff[0]["min"], zugriff[0]["max"] = felder[0].min(0).tolist(), felder[0].max(0).tolist()
    baum = {
        "asset": {"version": "2.0", "generator": "werkzeuge/modelle.py"},
        "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"name": name, "mesh": 0}],
        "meshes": [{"name": name, "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "COLOR_0": 2}, "material": 0}]}],
        "materials": [{"name": "farbe", "doubleSided": doppelseitig, "pbrMetallicRoughness": {"metallicFactor": 0, "roughnessFactor": 0.85}}],
        "accessors": zugriff,
        "bufferViews": [{"buffer": 0, "byteOffset": i * anzahl * 12, "byteLength": anzahl * 12} for i in range(3)],
        "buffers": [{"byteLength": len(daten)}],
    }
    text = json.dumps(baum).encode()
    text += b" " * (-len(text) % 4)
    (ZIEL / f"{name}.glb").write_bytes(
        struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(daten))
        + struct.pack("<I4s", len(text), b"JSON") + text + struct.pack("<I4s", len(daten), b"BIN\0") + daten)
    print(f"{name}: {anzahl // 3} Dreiecke, {np.round(np.ptp(felder[0], axis=0), 2)} m")


def schneiden(ecken, farben, achse, stelle):
    """Schneidet ein Netz an einer Ebene und schließt die Schnittfläche dunkel. Gibt (kleiner, größer) zurück."""
    haelften = []
    for vorzeichen in (1, -1):
        e_neu, f_neu, kanten = [], [], []
        for e, f in zip(ecken, farben):
            d = (stelle - e[:, achse]) * vorzeichen
            ring, schnitt = [], []
            for i in range(3):
                j = (i + 1) % 3
                if d[i] >= 0:
                    ring.append((e[i], f[i]))
                if (d[i] > 0) != (d[j] > 0) and d[i] != d[j]:
                    t = d[i] / (d[i] - d[j])
                    if 0 < t < 1:
                        ring.append((e[i] + (e[j] - e[i]) * t, f[i] + (f[j] - f[i]) * t))
                        schnitt.append(ring[-1][0])
                    elif t == 0 or t == 1:
                        schnitt.append(e[i] if t == 0 else e[j])
            if len(schnitt) == 2 and np.linalg.norm(schnitt[0] - schnitt[1]) > 1e-4:
                kanten.append(np.array(schnitt))
            for i in range(1, len(ring) - 1):
                e_neu.append([ring[0][0], ring[i][0], ring[i + 1][0]])
                f_neu.append([ring[0][1], ring[i][1], ring[i + 1][1]])
        # Die Schnittlinien zu Flächen verbinden und in Dreiecke teilen.
        a, b = [k for k in range(3) if k != achse]
        linien = shapely.node(shapely.MultiLineString([np.round(k, 4)[:, [a, b]] for k in kanten]))
        for flaeche in shapely.get_parts(shapely.polygonize(shapely.get_parts(linien))):
            for dreieck in shapely.get_parts(shapely.constrained_delaunay_triangles(flaeche)):
                p = np.full((3, 3), float(stelle))
                p[:, [a, b]] = shapely.get_coordinates(dreieck)[:3]
                if np.cross(p[1] - p[0], p[2] - p[0])[achse] * vorzeichen < 0:
                    p = p[[0, 2, 1]]
                e_neu.append(p)
                f_neu.append(np.tile(hexfarbe("#3a322c"), (3, 1)))
        haelften.append((np.array(e_neu), np.array(f_neu)))
    return haelften


def quader(mitte, groesse, farbe, oben=1.0):
    """Ein Quader, dessen Oberseite in der Länge (z) schmaler sein darf."""
    p = np.array([[x, y, z] for y in (-1, 1) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], float)
    p[4:, 2] = np.where(p[4:, 2] < 0, 1 - 2 * oben, 1)
    p = p * np.array(groesse) / 2 + np.array(mitte)
    seiten = [(0, 1, 2, 3), (7, 6, 5, 4), (4, 5, 1, 0), (5, 6, 2, 1), (6, 7, 3, 2), (7, 4, 0, 3)]
    ecken = np.array([[p[s[0]], p[s[i]], p[s[i + 1]]] for s in seiten for i in (1, 2)])
    return ecken, np.tile(hexfarbe(farbe), (len(ecken), 3, 1))


def raumschiff():
    """Zerlegt das Schiff in den Rumpf und die sechs Teile. Alle behalten ihren Platz am Schiff."""
    ecken, farben, namen = laden("space-kit-remade", "craft_speederD", {})
    unten, oben = ecken.reshape(-1, 3).min(0), ecken.reshape(-1, 3).max(0)
    ecken = (ecken - [(unten[0] + oben[0]) / 2, unten[1], (unten[2] + oben[2]) / 2]) * SCHIFF_GROESSE
    s = SCHIFF_GROESSE

    # Die Cockpitscheibe ist alles Dunkle vorn. Darunter kommt ein dunkles Loch.
    glas = (namen == "dark") & (ecken[:, :, 2].max(1) < -0.35 * s) & (ecken[:, :, 1].max(1) > 0.4 * s)
    scheibe = ecken[glas], np.tile(hexfarbe("#3f6f8f"), (glas.sum(), 3, 1))
    loch = ecken[glas].copy()
    loch[:, :, 1] = 0.36 * s + (loch[:, :, 1] - 0.36 * s) * 0.35
    ecken = np.concatenate([ecken[~glas], loch])
    farben = np.concatenate([farben[~glas], np.tile(hexfarbe("#191b20"), (len(loch), 3, 1))])

    rest, fluegel = schneiden(ecken, farben, 0, 0.62 * s)
    vorn, hinten = schneiden(*rest, 2, 0.5 * s)
    links, triebwerk = schneiden(*hinten, 0, 0.2 * s)
    rumpf = tuple(np.concatenate([a, b]) for a, b in zip(vorn, links))
    # Halter, an denen Flosse, Tank und Antenne sitzen.
    for sockel in (quader((0, 1.86, 1.6), (0.3, 0.14, 1.0), "#98a2af"), quader((0, 1.0, 2.35), (0.7, 0.16, 0.5), "#98a2af")):
        rumpf = tuple(np.concatenate([a, b]) for a, b in zip(rumpf, sockel))
    speichern("schiff_rumpf", *rumpf, True)
    speichern("schiff_cockpitscheibe", scheibe[0] + [0, 0.004, 0], scheibe[1], True)
    speichern("schiff_tragflaeche", *fluegel)
    speichern("schiff_triebwerk", *triebwerk, True)

    flosse = [quader((0, 2.5, 1.65), (0.14, 1.2, 1.3), "#e08a2e", 0.55), quader((0, 3.14, 1.96), (0.2, 0.14, 0.76), "#d5dbe2")]
    speichern("schiff_heckflosse", *(np.concatenate(x) for x in zip(*flosse)))

    e, f, _ = laden("space-kit-remade", "barrel", {})
    e = (e - (e.reshape(-1, 3).min(0) + e.reshape(-1, 3).max(0)) / 2)
    e = e / np.ptp(e[:, :, 1]) * 1.3
    e = np.stack([e[:, :, 0], -e[:, :, 2], e[:, :, 1]], 2)
    speichern("schiff_treibstofftank", e + [0, 1.42, 2.45], f)

    e, f, _ = laden("space-kit-remade", "satelliteDish", {})
    p = e.reshape(-1, 3)
    e = (e - [(p[:, 0].min() + p[:, 0].max()) / 2, p[:, 1].min(), (p[:, 2].min() + p[:, 2].max()) / 2]) * 1.35
    speichern("schiff_antenne", e + [0, 2.13, -0.25], f)



def zylinder(mitte, radius, breite, farbe, ecken=12):
    """Ein liegender Zylinder entlang der x-Achse, zum Beispiel ein Reifen."""
    winkel = np.linspace(0, 2 * np.pi, ecken + 1)
    kreis = np.stack([np.zeros(ecken + 1), np.cos(winkel) * radius, np.sin(winkel) * radius], 1)
    a, b = kreis + [-breite / 2, 0, 0], kreis + [breite / 2, 0, 0]
    dreiecke = []
    for i in range(ecken):
        dreiecke += [[a[i], a[i + 1], b[i]], [a[i + 1], b[i + 1], b[i]]]
        dreiecke += [[[-breite / 2, 0, 0], a[i + 1], a[i]], [[breite / 2, 0, 0], b[i], b[i + 1]]]
    dreiecke = np.array(dreiecke, float) + np.array(mitte)
    return dreiecke, np.tile(hexfarbe(farbe), (len(dreiecke), 3, 1))


def eigenbau(name, *teile):
    speichern(name, *(np.concatenate(x) for x in zip(*teile)), True)


def fahrzeug():
    """Der Transporter ist selbst gebaut. Vorne ist -z, der Boden liegt bei y = 0."""
    hell, orange, dunkel, grau = "#d5dbe2", "#e08a2e", "#2b3038", "#98a2af"
    eigenbau(
        "fahrzeug",
        quader((0, 0.72, 0), (1.5, 0.22, 4.6), dunkel),
        quader((0, 1.2, -1.55), (2.0, 0.8, 1.4), hell), quader((0, 1.95, -1.4), (1.8, 0.75, 1.05), hell, 0.8),
        quader((0, 1.98, -1.68), (1.6, 0.5, 0.7), "#3f6f8f", 0.75),
        quader((0.0, 1.98, -1.38), (1.84, 0.42, 0.6), "#3f6f8f"),
        quader((0, 2.35, -1.3), (1.5, 0.08, 0.7), orange), quader((0, 0.78, -2.35), (2.0, 0.28, 0.16), orange),
        quader((-0.7, 1.15, -2.27), (0.32, 0.2, 0.06), "#fff1b8"), quader((0.7, 1.15, -2.27), (0.32, 0.2, 0.06), "#fff1b8"),
        # Ladefläche mit niedrigen Wänden
        quader((0, 0.92, 0.95), (2.1, 0.14, 2.7), grau),
        quader((-1.0, 1.1, 0.95), (0.1, 0.28, 2.7), orange), quader((1.0, 1.1, 0.95), (0.1, 0.28, 2.7), orange),
        quader((0, 1.1, 2.27), (2.1, 0.28, 0.1), orange),
    )
    eigenbau("fahrzeug_rad", zylinder((0, 0, 0), 0.46, 0.36, dunkel), zylinder((0, 0, 0), 0.24, 0.4, hell, 8))
    # Der Kran: Sockel mit Drehpunkt unten, Ausleger mit Drehpunkt an seinem hinteren Ende.
    eigenbau("kran_sockel", quader((0, 0.12, 0), (0.5, 0.24, 0.5), dunkel), quader((0, 0.75, 0), (0.26, 1.1, 0.26), orange))
    eigenbau("kran_ausleger", quader((0, 0, 1.0), (0.18, 0.2, 2.2), orange), quader((0, 0, 2.08), (0.24, 0.26, 0.2), dunkel))
    eigenbau("kran_haken", quader((0, 0.06, 0), (0.2, 0.12, 0.2), dunkel), quader((0, -0.06, 0), (0.07, 0.16, 0.07), grau))
    eigenbau(
        "lagerluke",
        quader((0, 0.45, 0), (1.3, 0.8, 0.9), hell), quader((0, 0.9, 0), (1.4, 0.14, 1.0), orange),
        quader((0, 0.62, 0.47), (0.36, 0.2, 0.06), dunkel),
        quader((-0.55, 0.45, 0.46), (0.1, 0.8, 0.04), grau), quader((0.55, 0.45, 0.46), (0.1, 0.8, 0.04), grau),
    )


def main():
    ZIEL.mkdir(exist_ok=True)
    for name, kit, original, hoehe, eigene in LISTE:
        e, f, _ = laden(kit, original, eigene)
        if name.startswith("holz"):
            # Bei den Holzwerkzeugen ist auch die Klinge aus Holz: Alles Graue wird braun.
            grau = np.ptp(f, axis=2, keepdims=True) < 0.12
            f = np.where(grau, hexfarbe("#a9825a") * (0.5 + f.mean(axis=2, keepdims=True)), f)
        if kit == "building-kit":
            # Das Original ist fliederfarben. Fast grau passt besser zum Raumschiff.
            f = f * 0.2 + f.mean(axis=2, keepdims=True) * 0.8 * np.array([1.0, 0.97, 0.92])
        p = e.reshape(-1, 3)
        unten, oben = p.min(0), p.max(0)
        masse = hoehe / (oben[1] - unten[1])
        faktor = np.array([1.0, masse, 1.0]) if kit == "building-kit" else masse
        speichern(name, (e - [(unten[0] + oben[0]) / 2, unten[1], (unten[2] + oben[2]) / 2]) * faktor, f)
    raumschiff()
    fahrzeug()


if __name__ == "__main__":
    main()
