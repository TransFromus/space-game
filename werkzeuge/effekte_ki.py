"""Macht aus rohen KI-Geräuschen die fertigen Effekte in spiel/assets/audio/effekte/ und trägt sie in LIZENZ.md ein.

Aufruf: python3 effekte_ki.py ROHORDNER
Im Rohordner liegen die WAV-Dateien so, wie sie aus dem KI-Werkzeug kommen. Die meisten sind nur eine Schicht:
Die tragenden Töne rechnet dieses Skript selbst dazu, passend zur Tonart der Musik (g-Moll).
Dauertöne haben Schwingungen, die genau in ihre Länge passen. Deshalb hört man die Stelle nicht, an der sie neu beginnen.
Braucht numpy und ffmpeg.
"""
import datetime
import pathlib
import subprocess
import sys

import numpy as np

RATE = 44100
WURZEL = pathlib.Path(__file__).parent.parent / "spiel"
ZIEL = WURZEL / "assets" / "audio" / "effekte"
ROH = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
WERKZEUG = "Higgsfield (Mirelo SFX 2.0), dazu selbst berechnete Töne"
TARIF = "Starter"
zufall = np.random.default_rng(7)


def laden(datei):
    befehl = ["ffmpeg", "-v", "error", "-i", str(datei), "-ac", "1", "-ar", str(RATE), "-f", "f32le", "-"]
    return np.frombuffer(subprocess.run(befehl, capture_output=True, check=True).stdout, "f4").astype(float)


def hoehe(ton, faktor):
    """Höher und kürzer (faktor über 1) oder tiefer und länger (unter 1)."""
    return np.interp(np.arange(0, len(ton) - 1, faktor), np.arange(len(ton)), ton)


def band(ton, tief, hoch):
    """Lässt nur einen Bereich von Tonhöhen durch, mit weichen Rändern. Eine Schleife bleibt dabei eine Schleife."""
    frequenz = np.fft.rfftfreq(len(ton), 1 / RATE)
    durch = 1 / (1 + (tief / np.maximum(frequenz, 1e-3)) ** 6) / (1 + (frequenz / hoch) ** 6)
    return np.fft.irfft(np.fft.rfft(ton) * durch, len(ton))


def laut(ton, mittel):
    return ton * mittel / max(np.sqrt((ton ** 2).mean()), 1e-6)


def schleife(ton, sekunden, blende=1.0):
    """Schneidet ein Stück heraus und blendet sein Ende in den Anfang über."""
    n, b = int(sekunden * RATE), int(blende * RATE)
    if len(ton) < n + b:
        raise SystemExit(f"Aufnahme zu kurz: {len(ton) / RATE:.1f} s, gebraucht {sekunden + blende:.1f} s")
    stueck, hoch = ton[:n].copy(), np.sin(np.linspace(0, np.pi / 2, b))
    stueck[:b] = stueck[:b] * hoch + ton[n:n + b] * hoch[::-1]
    return stueck


def zeit(sekunden):
    return np.arange(int(sekunden * RATE)) / RATE


def summen(sekunden, toene, obertoene=1, wackeln=0.0):
    """Töne als Paare (Frequenz, Stärke). Jede Frequenz wird so gerundet, dass sie genau in die Schleife passt."""
    t, summe = zeit(sekunden), 0
    for frequenz, staerke in toene:
        for n in range(1, obertoene + 1):
            f = round(frequenz * n * sekunden) / sekunden
            schwanken = wackeln * n * np.sin(2 * np.pi * t * round(3 * sekunden + n) / sekunden + frequenz)
            summe = summe + staerke / n ** 1.3 * np.sin(2 * np.pi * f * t + schwanken + zufall.uniform(0, 6.28))
    return summe


def atmen(sekunden, mal, tiefe):
    """Lautstärke, die in der Schleife so oft gleichmäßig an- und abschwillt."""
    return 1 - tiefe * (0.5 + 0.5 * np.cos(2 * np.pi * zeit(sekunden) * mal / sekunden))


def dazu(schicht, ton, start):
    """Legt einen kurzen Ton in eine Schleife. Was hinten übersteht, geht vorn weiter."""
    stelle = (int(start * RATE) + np.arange(len(ton))) % len(schicht)
    np.add.at(schicht, stelle, ton)


def rauschen(sekunden, tief, hoch):
    return laut(band(zufall.normal(size=int(sekunden * RATE)), tief, hoch), 1.0)


def ausklingen(ton, sekunden, rand=0.25):
    ton = ton[:int(sekunden * RATE)].copy()
    n = int(rand * RATE)
    ton[-n:] *= np.linspace(1, 0, n) ** 2
    return ton


def laser_stein():
    """Ein ruhiges Summen, darüber rückwärts gespielte Glöckchen: Die Zeit läuft zurück."""
    d = 6.0
    ton = laut(summen(d, [(98, .5), (196, 1), (196.5, .8), (293.7, .55), (392, .3), (392.7, .25)]) * atmen(d, 6, .35), 1.0)
    ton += laut(schleife(hoehe(laden(ROH / "laser_stein.wav"), 1.25), d, .8), 0.35)
    glocke = band(hoehe(laden(ROH / "geist_da2.wav"), 0.5)[::-1], 400, 5000)[int(1.6 * RATE):]
    for start in (0.2, 2.2, 4.2):
        dazu(ton, glocke / np.abs(glocke).max() * 0.9, start)
    return laut(band(ton, 90, 6000), 0.09)


def laser_holz():
    """Ein warmer Dreiklang, dazu raschelnde Blätter und leises Knarren."""
    d = 6.0
    ton = laut(summen(d, [(116.5, .8), (174.6, 1), (233.1, .8), (233.6, .6), (293.7, .4)], 3) * atmen(d, 3, .3), 1.0)
    ton += laut(schleife(hoehe(laden(ROH / "laser_holz2.wav"), 1.15), d, .7), 0.3)
    wind = np.zeros(int(d * RATE))
    for i in range(26):
        blatt = rauschen(0.35, 1800, 5200) * np.hanning(int(0.35 * RATE)) * zufall.uniform(.1, .4)
        dazu(wind, blatt, zufall.uniform(0, d))
    return laut(band(ton, 80, 5000) + wind, 0.09)


def drohne():
    """Vier kleine Rotoren, die nicht ganz gleich schnell drehen, und etwas Luft."""
    d = 5.0
    ton = laut(summen(d, [(171, 1), (176, .9), (183, .9), (189, .8)], 14, 0.25), 1.0)
    luft = laut(schleife(hoehe(laden(ROH / "drohne2.wav"), 0.42), d, 1.0), 0.35)
    return laut(band(ton, 150, 2600) + band(luft, 900, 4500), 0.08)


def schiffsraum():
    """Das Brummen eines alten Schiffs mit etwas Lüftung. Auf kleinen Lautsprechern hört man nur die obere Schicht."""
    d = 14.0
    ton = laut(schleife(laden(ROH / "schiffsraum.wav"), d, 2.0), 1.0)
    ton += laut(summen(d, [(98, 1), (98.4, .8), (146.8, .5), (196, .2)]) * atmen(d, 3, .25), 0.55)
    ton += rauschen(d, 250, 1100) * atmen(d, 2, .4) * 0.12
    return laut(band(ton, 45, 3000), 0.08)


def teil_hoch():
    ton = laden(ROH / "teil_hoch2.wav")
    metall = laden(WURZEL / "klaenge" / "teil.ogg")
    summe = np.zeros(max(len(ton), len(metall)))
    summe[:len(ton)] += ton / np.abs(ton).max()
    summe[:len(metall)] += metall / np.abs(metall).max() * 0.5
    return ausklingen(summe / np.abs(summe).max() * 0.55, 1.2)


def teil_ab():
    ton = laden(ROH / "teil_ab.wav")
    metall = hoehe(laden(WURZEL / "klaenge" / "teil.ogg"), 0.7)
    summe = ton / np.abs(ton).max()
    summe[:len(metall)] += (metall / np.abs(metall).max() * 0.35)[:len(summe)]
    return ausklingen(summe / np.abs(summe).max() * 0.6, 1.3)


def begleiter_da():
    ton = band(hoehe(laden(ROH / "geist_da2.wav"), 0.55), 350, 7000)
    return ausklingen(ton / np.abs(ton).max() * 0.3, 1.9, 0.9)


def geschafft():
    ton = laden(ROH / "geschafft.wav")
    return ausklingen(ton / np.abs(ton).max() * 0.45, 1.9, 0.5)


def main():
    ZIEL.mkdir(parents=True, exist_ok=True)
    liste = WURZEL / "assets" / "LIZENZ.md"
    zeilen = liste.read_text(encoding="utf-8").rstrip("\n").split("\n")
    for bauen in (laser_stein, laser_holz, drohne, schiffsraum, teil_hoch, teil_ab, begleiter_da, geschafft):
        name, ton = bauen.__name__, bauen()
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-",
                        "-c:a", "libvorbis", "-q:a", "4", str(ZIEL / f"{name}.ogg")],
                       input=np.clip(ton, -0.95, 0.95).astype("f4").tobytes(), check=True)
        pfad = f"audio/effekte/{name}.ogg"
        zeilen = [zeile for zeile in zeilen if f"| {pfad} |" not in zeile]
        zeilen.append(f"| {pfad} | {WERKZEUG} | {TARIF} | {datetime.date.today().isoformat()} | ja |")
        print(f"{name}: {len(ton) / RATE:.1f} s, lauteste Stelle {np.abs(ton).max():.2f}")
    liste.write_text("\n".join(zeilen) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
