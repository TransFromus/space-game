"""Schneidet die freien Tonaufnahmen für das Spiel zurecht und speichert sie in spiel/klaenge/.

Aufruf: python3 toene.py QUELLORDNER
Im Quellordner liegen die Originale aus vault/areas/space-game-quellen.md. Braucht numpy und ffmpeg.
"""
import pathlib
import subprocess
import sys

import numpy as np

QUELLE = pathlib.Path(sys.argv[1])
ZIEL = pathlib.Path(__file__).parent.parent / "spiel" / "klaenge"
RATE = 44100

# Kurze Töne: Name im Spiel, Originale, Start und Länge in Sekunden, Tonhöhe, Lautstärke.
KURZ = [
    ("schritt_gras_1", ["Fantozzi-SandL1.ogg"], 0, 0.45, 1.0, 0.35),
    ("schritt_gras_2", ["Fantozzi-SandL2.ogg"], 0, 0.45, 1.0, 0.35),
    ("schritt_gras_3", ["Fantozzi-SandR1.ogg"], 0, 0.45, 1.0, 0.35),
    ("schritt_gras_4", ["Fantozzi-SandR2.ogg"], 0, 0.45, 1.0, 0.35),
    ("schritt_fels_1", ["Fantozzi-StoneL1.ogg"], 0, 0.45, 1.0, 0.3),
    ("schritt_fels_2", ["Fantozzi-StoneL2.ogg"], 0, 0.45, 1.0, 0.3),
    ("schritt_fels_3", ["Fantozzi-StoneR1.ogg"], 0, 0.45, 1.0, 0.3),
    ("schritt_fels_4", ["Fantozzi-StoneR2.ogg"], 0, 0.45, 1.0, 0.3),
    ("schritt_bau_1", ["footstep02.ogg"], 0, 0.5, 1.0, 0.35),
    ("schritt_bau_2", ["footstep04.ogg"], 0, 0.5, 1.0, 0.35),
    ("schritt_bau_3", ["footstep06.ogg"], 0, 0.5, 1.0, 0.35),
    ("schritt_wasser_1", ["park_ambience_river.wav"], 20.0, 0.4, 0.8, 0.4),
    ("schritt_wasser_2", ["park_ambience_river.wav"], 41.0, 0.4, 0.9, 0.4),
    ("schritt_wasser_3", ["park_ambience_river.wav"], 73.0, 0.4, 0.7, 0.4),
    ("holz_1", ["chop.ogg"], 0, 0.6, 1.0, 0.7),
    ("holz_2", ["woodcutting_0.ogg"], 0, 0.7, 1.0, 0.7),
    ("holz_3", ["chop.ogg"], 0, 0.6, 0.88, 0.7),
    ("baum_faellt", ["woodcutting_0.ogg", "creak2.ogg", "qubodup-crash.ogg"], 0, 1.4, 0.6, 0.7),
    ("stein_1", ["mining_1.ogg"], 0.09, 0.8, 1.0, 0.6),
    ("stein_2", ["mining_1.ogg"], 2.09, 0.8, 1.0, 0.6),
    ("stein_3", ["mining_1.ogg"], 8.19, 0.8, 1.0, 0.6),
    ("stein_4", ["mining_1.ogg"], 10.19, 0.8, 1.0, 0.6),
    ("stein_bricht", ["mining_1.ogg", "qubodup-crash.ogg"], 6.19, 1.0, 0.75, 0.7),
    ("bauen", ["craft_0.ogg"], 0, 0.8, 1.0, 0.6),
    ("abreissen", ["qubodup-crash.ogg", "chop.ogg"], 0, 0.8, 0.9, 0.5),
    ("kaufen", ["confirmation_002.ogg"], 0, 1.0, 1.0, 0.45),
    ("teil", ["impactMetal_002.ogg"], 0, 1.2, 0.9, 0.55),
    ("knapp", ["error_006.ogg"], 0, 1.0, 1.0, 0.5),
    ("ersticken", ["forceField_002.ogg"], 0, 1.6, 0.6, 0.55),
    ("klick", ["click_001.ogg"], 0, 0.3, 1.0, 0.45),
    ("holz_nachlegen", ["handleSmallLeather2.ogg", "chop.ogg"], 0, 0.6, 0.8, 0.5),
    ("scan", ["computerNoise_001.ogg"], 0, 2.0, 1.0, 0.35),
    ("absturz", ["lowFrequency_explosion_001.ogg", "explosionCrunch_003.ogg", "qubodup-crash.ogg"], 0, 3.5, 0.8, 0.95),
    ("stoerung", ["computerNoise_003.ogg"], 0, 0.7, 0.7, 0.5),
    ("alarm", ["error_004.ogg"], 0, 0.8, 0.8, 0.5),
    ("husten_1", ["cough_01.ogg"], 0, 0.6, 1.0, 0.7),
    ("husten_2", ["cough_02.ogg"], 0, 0.6, 1.0, 0.7),
    ("husten_3", ["cough_03.ogg"], 0, 1.0, 1.0, 0.7),
    ("schmerz_1", ["grunt_01.ogg"], 0, 0.8, 1.0, 0.6),
    ("schmerz_2", ["grunt_02.ogg"], 0, 0.8, 1.0, 0.6),
    ("kran", ["computerNoise_000.ogg", "impactMetal_000.ogg"], 0, 1.0, 0.6, 0.4),
    ("tuer", ["doorOpen_000.ogg"], 0, 1.0, 1.0, 0.35),
    ("kraftfeld", ["forceField_001.ogg"], 0, 1.4, 0.8, 0.5),
]
# Dauertöne: Ende und Anfang werden überblendet, damit man die Nahtstelle nicht hört.
SCHLEIFEN = [
    ("wind", "park_ambience_wind.wav", 40, 50, 4, 0.10),
    ("voegel", "park_ambience_birds.wav", 60, 80, 4, 0.10),
    ("fluss", "park_ambience_river.wav", 120, 30, 3, 0.12),
    ("generator", "spaceEngineSmall_001.ogg", 0.05, None, 0.4, 0.13),
    ("triebwerk", "spaceEngineLow_002.ogg", 0.05, None, 0.6, 0.2),
    ("fahrzeug", "engineCircular_002.ogg", 0.05, None, 0.2, 0.14),
    ("reinigung", "spaceEngineSmall_003.ogg", 0.05, None, 0.4, 0.1),
]


def laden(name, start=0.0, laenge=None):
    datei = next(QUELLE.rglob(name))
    befehl = ["ffmpeg", "-v", "error", "-ss", str(start)]
    if laenge:
        befehl += ["-t", str(laenge)]
    befehl += ["-i", str(datei), "-ac", "1", "-ar", str(RATE), "-f", "f32le", "-"]
    return np.frombuffer(subprocess.run(befehl, capture_output=True, check=True).stdout, "f4").copy()


def speichern(name, ton):
    befehl = ["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-",
              "-map_metadata", "-1", "-c:a", "libvorbis", "-q:a", "4", str(ZIEL / f"{name}.ogg")]
    subprocess.run(befehl, input=ton.astype("f4").tobytes(), check=True)
    print(f"{name}: {len(ton) / RATE:.2f} s")


for name, dateien, start, laenge, hoehe, laut in KURZ:
    spuren = []
    for i, datei in enumerate(dateien):
        ton = laden(datei, start if i == 0 else 0, laenge * hoehe)
        spuren.append(np.interp(np.arange(0, len(ton) - 1, hoehe), np.arange(len(ton)), ton) / np.abs(ton).max())
    summe = np.zeros(max(map(len, spuren)))
    for i, spur in enumerate(spuren):
        summe[:len(spur)] += spur * 0.75 ** i
    rand = min(len(summe) // 4, int(0.08 * RATE))
    summe[-rand:] *= np.linspace(1, 0, rand)
    if name.startswith("schritt_wasser"):
        summe *= np.sin(np.linspace(0, np.pi, len(summe))) ** 2
    speichern(name, summe / np.abs(summe).max() * laut)

for name, datei, start, laenge, blende, laut in SCHLEIFEN:
    ton = laden(datei, start, laenge)
    n = int(blende * RATE)
    hoch = np.sqrt(np.linspace(0, 1, n))
    schleife = ton[:-n].copy()
    schleife[:n] = schleife[:n] * hoch + ton[-n:] * hoch[::-1]
    schleife *= laut / np.sqrt((schleife ** 2).mean())
    speichern(name, np.clip(schleife, -0.95, 0.95))

musik = next(QUELLE.rglob("daydream.mp3"))
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(musik), "-map", "0:a", "-map_metadata", "-1",
                "-c:a", "libvorbis", "-q:a", "3", str(ZIEL.parent / "assets/audio/music/erkundung.ogg")], check=True)
