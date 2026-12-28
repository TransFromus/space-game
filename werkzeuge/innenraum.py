"""Baut das Raumschiff von innen und außen und speichert es in spiel/modelle/.

Alles ist selbst gemacht, nur Antenne und Tank stammen aus dem Space Kit von Kenney.
In der Lobby und auf dem Planeten stehen dieselben Räume (szenen/innenraum.tscn) mit derselben Außenhaut.

Aufruf: python3 innenraum.py QUELLORDNER   (derselbe wie bei modelle.py)
Vorne ist -z, der Boden liegt bei y = 0, alle Maße in Metern. Aufteilung von vorn nach hinten:
Cockpit (z -8.5 bis -4.5), Wohnraum mit vier Betten (z -4.5 bis 2.5), darin hinten rechts die Küche
und hinten links die Toilette mit eigener Tür.
"""
import numpy as np

from modelle import eigenbau, hexfarbe, laden, quader, speichern, zylinder

HELL, WAND, GRAU, DUNKEL, ORANGE = "#d5dbe2", "#b9c1cb", "#7d8794", "#2b3038", "#e08a2e"
STOFF, KISSEN, HOLZ, WEISS, BLAU = "#3f6f8f", "#e9e4d8", "#a9825a", "#eef1f4", "#6fd0ff"
HOEHE = 2.6
# Die Luke hinten im Wohnraum: von, bis, unten, oben.
LUKE = (-0.6, 0.6, 0, 2.1)
DICKE = 0.16


def kasten(x, y, z, farbe):
    """Ein Quader aus drei Bereichen, zum Beispiel x = (0, 2)."""
    a = np.array([x, y, z], float)
    return quader(a.mean(1), a[:, 1] - a[:, 0], farbe)


def wand(achse, stelle, von, bis, loecher=(), farbe=WAND):
    """Eine Wand quer zur Achse ("x" oder "z") mit Fenstern und Türen als (von, bis, unten, oben)."""
    teile = []

    def stueck(a, b, unten, oben):
        if b - a > 0.01 and oben - unten > 0.01:
            dick, lang = (stelle - DICKE / 2, stelle + DICKE / 2), (a, b)
            x, z = (dick, lang) if achse == "x" else (lang, dick)
            # Unten läuft ein oranger Streifen um den ganzen Raum.
            for u, o, f in ((0, 0.12, DUNKEL), (0.12, 0.86, farbe), (0.86, 0.94, ORANGE), (0.94, HOEHE, farbe)):
                if min(o, oben) > max(u, unten):
                    teile.append(kasten(x, (max(u, unten), min(o, oben)), z, f))

    stelle_jetzt = von
    for a, b, unten, oben in sorted(loecher):
        stueck(stelle_jetzt, a, 0, HOEHE)
        stueck(a, b, 0, unten)
        stueck(a, b, oben, HOEHE)
        stelle_jetzt = b
    stueck(stelle_jetzt, bis, 0, HOEHE)
    return teile


def etagenbett(z):
    """Zwei Betten übereinander an der linken Wand, mit Leiter."""
    teile = []
    for y in (0.4, 1.5):
        teile += [
            kasten((-3.12, -2.12), (y - 0.12, y), (z, z + 2.0), GRAU),
            kasten((-3.08, -2.18), (y, y + 0.16), (z + 0.04, z + 1.96), WEISS),
            kasten((-3.1, -2.14), (y + 0.08, y + 0.2), (z + 0.6, z + 1.98), STOFF),
            kasten((-2.98, -2.28), (y + 0.16, y + 0.28), (z + 0.1, z + 0.5), KISSEN),
        ]
    for ecke in (z + 0.03, z + 1.97):
        teile += [kasten((x - 0.04, x + 0.04), (0, 2.0), (ecke - 0.04, ecke + 0.04), DUNKEL) for x in (-3.08, -2.12)]
    teile.append(kasten((-2.14, -2.1), (1.62, 1.86), (z + 0.7, z + 1.95), ORANGE))
    teile += [kasten((-2.08, -2.04), (h, h + 0.05), (z + 0.12, z + 0.52), ORANGE) for h in (0.35, 0.7, 1.05, 1.4)]
    teile += [kasten((-2.09, -2.03), (0, 1.75), (k - 0.03, k + 0.03), ORANGE) for k in (z + 0.12, z + 0.52)]
    return teile


def sitz(x, z):
    return [
        zylinder_stehend((x, 0.2, z), 0.12, 0.4, DUNKEL), kasten((x - 0.32, x + 0.32), (0.4, 0.54), (z - 0.32, z + 0.32), STOFF),
        kasten((x - 0.32, x + 0.32), (0.54, 1.35), (z + 0.24, z + 0.4), STOFF),
        kasten((x - 0.2, x + 0.2), (1.35, 1.62), (z + 0.26, z + 0.38), ORANGE),
        kasten((x - 0.42, x - 0.34), (0.54, 0.76), (z - 0.25, z + 0.3), GRAU), kasten((x + 0.34, x + 0.42), (0.54, 0.76), (z - 0.25, z + 0.3), GRAU),
    ]


def zylinder_stehend(mitte, radius, hoehe, farbe, ecken=12):
    e, f = zylinder((0, 0, 0), radius, hoehe, farbe, ecken)
    return np.stack([e[:, :, 1], e[:, :, 0], -e[:, :, 2]], 2) + np.array(mitte), f


def huelle():
    """Boden, Wände und Decke. Hinten ist das Loch für die Luke."""
    teile = [
        kasten((-2.4, 2.4), (-0.2, 0), (-8.6, -4.5), GRAU), kasten((-3.2, 3.2), (-0.2, 0), (-4.5, 2.6), GRAU),
        kasten((-2.5, 2.5), (HOEHE, HOEHE + 0.2), (-8.6, -4.5), HELL), kasten((-3.3, 3.3), (HOEHE, HOEHE + 0.2), (-4.5, 2.6), HELL),
        # Läufer auf dem Boden
        kasten((-0.7, 0.7), (0, 0.012), (-8.0, 2.4), "#8f99a6"),
    ]
    teile += wand("z", -8.5, -2.4, 2.4, [(-2.1, 2.1, 0.95, 2.35)])
    teile += [kasten((x - 0.05, x + 0.05), (0.95, 2.35), (-8.56, -8.44), DUNKEL) for x in (-0.95, 0.95)]
    teile += wand("x", -2.4, -8.5, -4.5, [(-7.9, -5.7, 1.0, 2.2)]) + wand("x", 2.4, -8.5, -4.5, [(-7.9, -5.7, 1.0, 2.2)])
    teile += wand("z", -4.5, -3.2, 3.2, [(-0.85, 0.85, 0, 2.2)])
    teile += wand("x", -3.2, -4.5, 2.5) + wand("x", 3.2, -4.5, 2.5, [(-3.9, -0.7, 0.95, 2.15)])
    teile += wand("z", 2.5, -3.2, 3.2, [LUKE])
    # Trennwände der Toilette
    teile += wand("z", 0.45, -3.2, -1.1) + wand("x", -1.1, 0.45, 2.5, [(1.0, 1.9, 0, 2.1)])
    return teile


def luke():
    """Die geschlossene Luke hinten im Wohnraum. Auf dem Planeten ist sie offen, dort ist hier der Eingang."""
    return [kasten((-0.6, 0.6), (0, 2.1), (2.36, 2.74), GRAU), kasten((-0.5, 0.5), (0.2, 2.0), (2.33, 2.37), DUNKEL),
            kasten((0.25, 0.4), (1.0, 1.2), (2.29, 2.34), ORANGE)]


def verbinden(vorn, z_vorn, hinten, z_hinten, farbe):
    """Ein Körper zwischen zwei Umrissen aus gleich vielen (x, y)-Punkten, gegen den Uhrzeiger von hinten gesehen."""
    a = np.array([(x, y, z_vorn) for x, y in vorn], float)
    b = np.array([(x, y, z_hinten) for x, y in hinten], float)
    n, dreiecke = len(a), []
    for i in range(n):
        j = (i + 1) % n
        dreiecke += [[a[i], a[j], b[i]], [a[j], b[j], b[i]]]
    for i in range(1, n - 1):
        dreiecke += [[a[0], a[i + 1], a[i]], [b[0], b[i], b[i + 1]]]
    dreiecke = np.array(dreiecke)
    return dreiecke, np.tile(hexfarbe(farbe), (len(dreiecke), 3, 1))


def trapez(unten, oben, y_unten, y_oben):
    """Umriss mit halber Breite unten und oben."""
    return [(-unten, y_unten), (unten, y_unten), (oben, y_oben), (-oben, y_oben)]


def achteck(x, y, radius):
    winkel = np.pi / 8 + np.arange(8) * np.pi / 4
    return [(x + radius * np.cos(w), y + radius * np.sin(w)) for w in winkel]


def bug():
    """Die Nase vor der Cockpitscheibe. Man sieht sie auch vom Pilotensitz aus."""
    return [
        verbinden(trapez(1.0, 0.9, 0.0, 0.4), -11.8, trapez(2.68, 2.5, -0.5, 0.84), -8.7, HELL),
        verbinden(trapez(0.5, 0.45, 0.02, 0.43), -11.75, trapez(1.2, 1.1, 0.1, 0.88), -8.7, ORANGE),
        verbinden(trapez(0.9, 0.8, 0.05, 0.32), -12.0, trapez(1.02, 0.92, -0.02, 0.42), -11.7, DUNKEL),
    ]


def fluegel(seite):
    def umriss(von, bis, dicke):
        # Der Flügel läuft nach außen, deshalb wird er entlang z gebaut und danach gedreht.
        return [(von, 0.32 - dicke), (bis, 0.32 - dicke), (bis, 0.32 + dicke), (von, 0.32 + dicke)]

    teile = []
    for innen, aussen, a, b, farbe in ((3.46, 6.6, (-0.6, 2.4, 0.2), (0.9, 2.4, 0.1), HELL), (6.6, 7.0, (0.6, 2.7, 0.16), (0.8, 2.7, 0.13), ORANGE)):
        e, f = verbinden(umriss(*a), innen, umriss(*b), aussen, farbe)
        # (z, y, x) wird zu (x, y, z). Beim Tauschen dreht sich die Richtung der Dreiecke um.
        e = np.stack([e[:, :, 2] * seite, e[:, :, 1], e[:, :, 0]], 2)
        teile.append((e[:, ::-1] if seite > 0 else e, f))
    return teile


def aussenhaut():
    fenster_vorn, fenster_seite, fenster_wohnen = (-2.1, 2.1, 0.95, 2.35), (-7.9, -5.7, 1.0, 2.2), (-3.9, -0.7, 0.95, 2.15)
    teile = bug()
    teile += wand("z", -8.66, -2.68, 2.68, [fenster_vorn], HELL)
    teile += wand("x", -2.6, -8.7, -4.6, [fenster_seite], HELL) + wand("x", 2.6, -8.7, -4.6, [fenster_seite], HELL)
    teile += wand("z", -4.66, -3.48, -2.5, (), HELL) + wand("z", -4.66, 2.5, 3.48, (), HELL)
    teile += wand("x", -3.4, -4.7, 2.7, (), HELL) + wand("x", 3.4, -4.7, 2.7, [fenster_wohnen], HELL)
    teile += wand("z", 2.66, -3.48, 3.48, [LUKE], HELL)
    teile += [
        # Dach mit schrägen Kanten, unten eine dunkle Wanne
        verbinden(trapez(2.68, 1.7, 2.6, 2.75), -8.95, trapez(2.68, 1.9, 2.6, 3.1), -7.6, HELL),
        verbinden(trapez(2.68, 1.9, 2.6, 3.1), -7.6, trapez(2.68, 1.9, 2.6, 3.1), -4.7, HELL),
        verbinden(trapez(3.48, 2.4, 2.6, 3.25), -4.74, trapez(3.48, 2.4, 2.6, 3.25), 2.74, HELL),
        verbinden(trapez(0.5, 0.45, 3.0, 3.31), -4.9, trapez(0.5, 0.45, 3.0, 3.31), 2.76, ORANGE),
        verbinden(trapez(1.9, 2.68, -0.55, 0.0), -8.74, trapez(1.9, 2.68, -0.55, 0.0), -4.7, DUNKEL),
        verbinden(trapez(2.6, 3.48, -0.55, 0.0), -4.74, trapez(2.6, 3.48, -0.55, 0.0), 2.74, DUNKEL),
        # Vordach über dem Eingang und die dunklen Anschlüsse für Tank und Triebwerk
        kasten((-0.85, 0.85), (2.3, 2.45), (2.7, 3.5), ORANGE),
        verbinden(achteck(-2.1, 1.35, 0.85), 2.7, achteck(-2.1, 1.35, 0.85), 2.86, DUNKEL),
        verbinden(achteck(2.1, 1.35, 1.05), 2.7, achteck(2.1, 1.35, 1.05), 2.9, DUNKEL),
        kasten((-2.4, -1.8), (0.1, 0.45), (2.7, 4.6), GRAU),
        # Sockel für Antenne und Heckflosse
        kasten((-1.5, -0.7), (3.2, 3.34), (-3.4, -2.6), GRAU), kasten((-0.2, 0.2), (3.28, 3.4), (0.4, 2.5), GRAU),
    ]
    return teile + fluegel(-1)


def raumschiff():
    """Die Außenhaut und die sechs Teile, die beim Absturz abreißen. Alle haben ihren Platz am Schiff."""
    eigenbau("schiff_rumpf", *aussenhaut())
    eigenbau("schiff_luke", *luke())
    # Die Rampe zum Eingang. Beim Fliegen ist sie eingefahren.
    rampe = [kasten((-0.75, 0.75), (-0.1, 0), (0, 2.5), GRAU)]
    rampe += [kasten((-0.75, 0.75), (0, 0.015), (z, z + 0.12), ORANGE) for z in (0.3, 0.9, 1.5, 2.1)]
    e, f = (np.concatenate(x) for x in zip(*rampe))
    e[:, :, 1] -= e[:, :, 2] * 0.28
    speichern("schiff_rampe", e + [0, 0, 2.7], f, True)
    eigenbau("schiff_tragflaeche", *fluegel(1))
    eigenbau(
        "schiff_triebwerk", verbinden(achteck(2.1, 1.35, 0.98), 2.92, achteck(2.1, 1.35, 1.05), 3.5, HELL),
        verbinden(achteck(2.1, 1.35, 1.09), 3.5, achteck(2.1, 1.35, 1.09), 3.85, ORANGE),
        verbinden(achteck(2.1, 1.35, 1.0), 3.85, achteck(2.1, 1.35, 0.75), 4.7, GRAU),
        verbinden(achteck(2.1, 1.35, 0.7), 4.7, achteck(2.1, 1.35, 0.95), 5.3, DUNKEL),
        verbinden(achteck(2.1, 1.35, 0.8), 5.3, achteck(2.1, 1.35, 0.8), 5.32, BLAU))
    e, f = verbinden(trapez(0.1, 0.1, 3.4, 5.1), 0, trapez(0.1, 0.1, 3.4, 5.1), 1.9, ORANGE)
    # Nach oben wird die Flosse schmaler und zeigt nach hinten.
    hoch = (e[:, :, 1] - 3.4) / 1.7
    e[:, :, 2] = 0.5 + hoch * 1.3 + e[:, :, 2] * (1 - 0.5 * hoch)
    eigenbau("schiff_heckflosse", (e, f), kasten((-0.14, 0.14), (5.08, 5.24), (1.75, 2.85), HELL))
    # Die Scheibe hat einen festen Rahmen und durchsichtiges Glas.
    rahmen = [kasten((-2.1, 2.1), y, (-8.72, -8.6), GRAU) for y in ((0.95, 1.03), (2.27, 2.35))]
    rahmen += [kasten((x - 0.05, x + 0.05), (0.95, 2.35), (-8.72, -8.6), GRAU) for x in (-2.05, -0.95, 0.95, 2.05)]
    glas = kasten((-2.05, 2.05), (1.0, 2.3), (-8.67, -8.65), BLAU)
    deckkraft = [1.0] * len(rahmen) + [0.3]
    e = np.concatenate([x[0] for x in rahmen + [glas]])
    f = np.concatenate([np.dstack([x[1], np.full(x[1].shape[:2], d)]) for x, d in zip(rahmen + [glas], deckkraft)])
    speichern("schiff_cockpitscheibe", e, f, True)

    e, f, _ = laden("space-kit-remade", "barrel", {})
    e = e - (e.reshape(-1, 3).min(0) + e.reshape(-1, 3).max(0)) / 2
    e = e / np.ptp(e[:, :, 1]) * 1.9
    speichern("schiff_treibstofftank", np.stack([e[:, :, 0], -e[:, :, 2], e[:, :, 1]], 2) + [-2.1, 1.35, 3.83], f)
    e, f, _ = laden("space-kit-remade", "satelliteDish", {})
    p = e.reshape(-1, 3)
    e = (e - [(p[:, 0].min() + p[:, 0].max()) / 2, p[:, 1].min(), (p[:, 2].min() + p[:, 2].max()) / 2]) * 2.2
    speichern("schiff_antenne", e + [-1.1, 3.34, -3.0], f)


def werkbank():
    """Die Vorderseite zeigt nach vorn (-z)."""
    return [
        kasten((-0.65, 0.65), (0.84, 0.92), (-0.32, 0.3), HOLZ), kasten((-0.62, 0.62), (0, 0.84), (-0.1, 0.28), GRAU),
        kasten((-0.62, -0.5), (0, 0.84), (-0.3, -0.2), DUNKEL), kasten((0.5, 0.62), (0, 0.84), (-0.3, -0.2), DUNKEL),
        kasten((-0.65, 0.65), (0.92, 1.75), (0.22, 0.28), DUNKEL),
        kasten((-0.5, -0.44), (1.2, 1.6), (0.16, 0.22), HOLZ), kasten((-0.58, -0.36), (1.5, 1.62), (0.14, 0.22), GRAU),
        kasten((-0.2, 0.2), (1.25, 1.6), (0.19, 0.22), BLAU),
        kasten((0.35, 0.41), (1.15, 1.6), (0.16, 0.22), ORANGE), kasten((0.48, 0.54), (1.25, 1.6), (0.16, 0.22), GRAU),
        kasten((0.2, 0.5), (0.92, 1.06), (-0.2, 0.05), ORANGE), zylinder_stehend((-0.3, 0.96, -0.1), 0.12, 0.08, GRAU),
    ]


def kleiderschrank():
    """Innen hängt der Raumanzug, oben liegt der Helm. Die Türen sind ein eigenes Modell, damit sie aufgehen."""
    return [
        kasten((-0.6, 0.6), (0, 0.1), (-0.22, 0.28), GRAU), kasten((-0.6, 0.6), (2.0, 2.1), (-0.22, 0.28), HELL),
        kasten((-0.6, -0.54), (0.1, 2.0), (-0.22, 0.28), HELL), kasten((0.54, 0.6), (0.1, 2.0), (-0.22, 0.28), HELL),
        kasten((-0.54, 0.54), (0.1, 2.0), (0.24, 0.28), DUNKEL), kasten((-0.54, 0.54), (1.62, 1.66), (-0.2, 0.24), GRAU),
        kasten((-0.62, 0.62), (2.1, 2.16), (-0.25, 0.3), ORANGE), kasten((-0.54, 0.54), (1.5, 1.53), (0.0, 0.03), GRAU),
        # Der Anzug: Rumpf, Arme, Beine, Tornister, dazu Stiefel und Helm
        kasten((-0.42, 0.02), (0.92, 1.42), (-0.08, 0.12), HELL), kasten((-0.52, -0.43), (0.86, 1.4), (-0.06, 0.1), HELL),
        kasten((0.03, 0.12), (0.86, 1.4), (-0.06, 0.1), HELL), kasten((-0.41, -0.22), (0.3, 0.91), (-0.07, 0.11), HELL),
        kasten((-0.18, 0.01), (0.3, 0.91), (-0.07, 0.11), HELL), kasten((-0.36, -0.04), (1.0, 1.36), (0.12, 0.22), ORANGE),
        kasten((-0.3, -0.1), (1.14, 1.28), (-0.1, -0.08), DUNKEL), kasten((-0.42, 0.02), (0.9, 0.96), (-0.09, 0.13), ORANGE),
        kasten((-0.4, -0.22), (0.1, 0.28), (-0.14, 0.12), DUNKEL), kasten((-0.17, 0.01), (0.1, 0.28), (-0.14, 0.12), DUNKEL),
        zylinder_stehend((-0.25, 1.8, 0.0), 0.15, 0.26, HELL), kasten((-0.36, -0.14), (1.74, 1.9), (-0.16, -0.1), BLAU),
        # Rechts gefaltete Kleidung in Fächern
        kasten((0.16, 0.19), (0.1, 1.5), (-0.18, 0.24), GRAU), kasten((0.19, 0.54), (0.55, 0.58), (-0.18, 0.24), GRAU),
        kasten((0.19, 0.54), (1.02, 1.05), (-0.18, 0.24), GRAU),
        *[kasten((0.23, 0.5), (h, h + 0.07), (-0.12, 0.16), f) for h, f in ((0.1, DUNKEL), (0.18, STOFF), (0.58, KISSEN), (0.66, STOFF), (0.74, KISSEN), (1.05, STOFF), (1.13, DUNKEL))],
        kasten((0.15, 0.45), (1.66, 1.86), (-0.12, 0.14), STOFF),
    ]


def schranktuer():
    """Die linke Tür. Ihr Scharnier ist der Nullpunkt, sie reicht von dort nach rechts (+x)."""
    return [kasten((0, 0.585), (0.1, 2.0), (-0.03, 0), HELL), kasten((0.04, 0.54), (0.16, 1.94), (-0.045, -0.03), STOFF),
            kasten((0.48, 0.52), (0.95, 1.2), (-0.085, -0.045), ORANGE)]


def einrichtung():
    teile = etagenbett(-4.35) + etagenbett(-2.1)
    # Cockpit: Pult mit Bildschirmen und zwei Sitze. Der linke ist der Pilotensitz.
    teile += [kasten((-2.3, 2.3), (0, 0.72), (-8.42, -7.75), DUNKEL), quader((0, 0.82, -8.1), (4.6, 0.2, 0.66), GRAU, 0.7)]
    teile += [quader((x, 0.95, -8.12), (0.7, 0.1, 0.34), BLAU, 0.8) for x in (-1.75, -0.7, 0.7, 1.75)]
    for i, farbe in enumerate(["#e5483f", "#ffd34d", "#7be07b", BLAU] * 3):
        teile.append(kasten((-0.24 + 0.09 * (i % 4 * 1.4), -0.18 + 0.09 * (i % 4 * 1.4)), (0.9, 0.96), (-7.96 + 0.08 * (i // 4), -7.92 + 0.08 * (i // 4)), farbe))
    teile += sitz(0, -6.75) + sitz(1.55, -6.95) + sitz(-1.55, -6.95)
    # Steuerknüppel
    teile += [kasten((-0.03, 0.03), (0.5, 0.86), (-7.42, -7.36), GRAU), kasten((-0.05, 0.05), (0.84, 1.0), (-7.44, -7.34), ORANGE)]
    # Wohnraum: Tisch mit Bank und Hockern unter dem Fenster
    teile += [kasten((2.55, 3.1), (0, 0.45), (-3.9, -0.7), GRAU), kasten((2.55, 3.1), (0.45, 0.58), (-3.88, -0.72), STOFF),
              zylinder_stehend((1.85, 0.36, -2.3), 0.09, 0.72, DUNKEL), kasten((1.4, 2.3), (0.72, 0.78), (-3.1, -1.5), HOLZ),
              zylinder_stehend((1.7, 0.83, -2.6), 0.05, 0.11, ORANGE), zylinder_stehend((2.0, 0.83, -1.9), 0.05, 0.11, WEISS)]
    teile += [zylinder_stehend((1.05, 0.23, z), 0.2, 0.46, ORANGE) for z in (-2.75, -1.85)]
    # Küche: Zeile an der rechten Wand mit Spüle, Herd, Oberschrank und Kühlschrank
    teile += [kasten((2.5, 3.1), (0.1, 0.86), (-0.3, 1.7), HELL), kasten((2.55, 3.1), (0, 0.1), (-0.3, 1.7), DUNKEL),
              kasten((2.44, 3.12), (0.86, 0.92), (-0.34, 1.7), HOLZ),
              kasten((2.6, 3.0), (0.921, 0.93), (-0.1, 0.4), DUNKEL), kasten((2.96, 3.02), (0.92, 1.2), (0.12, 0.18), GRAU),
              kasten((2.8, 3.02), (1.16, 1.2), (0.12, 0.18), GRAU),
              kasten((2.52, 3.04), (0.921, 0.935), (0.75, 1.45), DUNKEL),
              kasten((2.75, 3.1), (1.55, 2.2), (-0.3, 1.7), HELL), kasten((2.44, 3.1), (0, 2.1), (1.75, 2.4), WEISS),
              kasten((2.41, 2.44), (1.0, 1.5), (1.82, 1.86), DUNKEL)]
    teile += [zylinder_stehend((x, 0.94, z), 0.1, 0.012, "#e5483f") for x in (2.66, 2.9) for z in (0.93, 1.27)]
    teile += [kasten((2.47, 2.5), (0.7, 0.74), (z, z + 0.4), DUNKEL) for z in (-0.2, 0.45, 1.1)]
    teile += [kasten((2.72, 2.75), (1.62, 1.66), (z, z + 0.4), DUNKEL) for z in (-0.2, 0.45, 1.1)]
    teile += [zylinder_stehend((2.78, 1.03, 1.1), 0.13, 0.18, GRAU), kasten((2.56, 2.66), (0.98, 1.1), (1.08, 1.12), DUNKEL)]
    # Toilette und Waschbecken
    teile += [zylinder_stehend((-2.6, 0.2, 1.75), 0.2, 0.4, WEISS), zylinder_stehend((-2.55, 0.42, 1.75), 0.25, 0.06, WEISS),
              zylinder_stehend((-2.55, 0.452, 1.75), 0.16, 0.012, DUNKEL), kasten((-3.1, -2.82), (0.35, 0.95), (1.5, 2.0), WEISS),
              kasten((-2.98, -2.9), (0.95, 0.98), (1.7, 1.8), GRAU),
              kasten((-2.4, -1.75), (0.7, 0.85), (0.55, 0.95), WEISS), kasten((-2.3, -1.85), (0.851, 0.86), (0.62, 0.88), GRAU),
              kasten((-2.1, -2.05), (0.85, 1.02), (0.56, 0.6), GRAU), kasten((-2.4, -1.75), (1.25, 1.95), (0.54, 0.56), "#9fc4d8"),
              zylinder_stehend((-1.35, 0.85, 2.3), 0.07, 0.14, KISSEN)]
    return teile


if __name__ == "__main__":
    raumschiff()
    eigenbau("werkbank", *werkbank())
    eigenbau("kleiderschrank", *kleiderschrank())
    eigenbau("schranktuer", *schranktuer())
    eigenbau("innen_huelle", *huelle())
    eigenbau("innen_einrichtung", *einrichtung())
    eigenbau("innen_tuer", kasten((-0.03, 0.03), (0, 2.1), (-0.45, 0.45), ORANGE), kasten((-0.045, 0.045), (1.0, 1.1), (0.25, 0.37), DUNKEL))
