"""Sucht Stellen, an denen Möbel im Schiff durch Wände, Boden oder Decke stecken.

Jede Kante eines Möbels ist ein kurzer Strahl. Trifft er die Hülle, geht das Möbel dort hindurch.
Der Pilotensitz fährt auf seiner Schiene: Er darf vorn, in der Mitte und hinten weder die Hülle noch andere Möbel berühren.
Aufruf: python3 durchdringung.py      Zeigt je Stelle, wie weit das Möbel höchstens hinter der Wand herausschaut.
"""
import pathlib

import numpy as np
from embreex import rtcore_scene
from embreex.mesh_construction import TriangleMesh

from flaechen_pruefen import ecken_lesen
from schiff import SITZ_HINTEN, SITZ_NORMAL, SITZ_VORN

MODELLE = pathlib.Path(__file__).parent.parent / "spiel" / "modelle"


def suchen(huelle, moebel, tiefer_als=0.004):
    szene = rtcore_scene.EmbreeScene()
    TriangleMesh(szene, huelle.astype(np.float32))
    n = np.cross(huelle[:, 1] - huelle[:, 0], huelle[:, 2] - huelle[:, 0])
    n /= np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None]
    funde = {}
    for a, b in ((0, 1), (1, 2), (2, 0), (1, 0), (2, 1), (0, 2)):
        von, nach = moebel[:, a], moebel[:, b]
        r = nach - von
        lang = np.linalg.norm(r, axis=1)
        gut = lang > 1e-5
        von, nach, r = von[gut], nach[gut], r[gut] / lang[gut, None]
        antwort = szene.run(von.astype(np.float32), r.astype(np.float32), query="INTERSECT", output=True)
        k = antwort["primID"]
        trifft = (k >= 0) & (antwort["tfar"] < lang[gut])
        for i in np.flatnonzero(trifft):
            flaeche = n[k[i]]
            tiefe = -(nach[i] - huelle[k[i], 0]) @ flaeche  # so weit liegt das Ende hinter der Wand
            ort = von[i] + r[i] * antwort["tfar"][i]
            # Auf dem Boden stehen die Möbel auf, das zählt nicht.
            if tiefe > tiefer_als and r[i] @ flaeche < -0.01 and abs(ort[1]) > 0.004:
                schluessel = tuple((np.round(ort / 0.4) * 0.4).round(1).tolist())
                funde[schluessel] = max(funde.get(schluessel, (0, None)), (float(tiefe), tuple(np.round(ort, 3).tolist())))
    return funde


if __name__ == "__main__":
    huelle, moebel, sitz = (ecken_lesen(MODELLE / f"{name}.glb") for name in ("innen_huelle", "innen_einrichtung", "pilotensitz"))
    funde = suchen(huelle, moebel)
    for _, (tiefe, ort) in sorted(funde.items(), key=lambda x: -x[1][0]):
        print(f"{tiefe * 1000:6.0f} mm hinter der Wand bei {ort}")
    print(len(funde), "Stellen")
    # Beim Sitz zählt jede Berührung, und zwar in beide Richtungen: Auch eine Schraube am Boden darf ihn nicht streifen.
    fest = np.concatenate([huelle, moebel])
    fest = fest[(np.abs(fest.mean(1) - (0, 0.8, SITZ_NORMAL)) < (1.2, 1.2, 1.6)).all(1)]
    for name, z in (("vorn", SITZ_VORN), ("normal", SITZ_NORMAL), ("hinten", SITZ_HINTEN)):
        hier = sitz + (0, 0, z)
        funde = suchen(fest, hier, 0.0005) | suchen(hier, fest, 0.0005)
        print(f"Pilotensitz {name}: {len(funde)} Berührungen", *(ort for _, ort in funde.values()))
