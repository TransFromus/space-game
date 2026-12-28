"""Rechnet Geräusche aus, für die es keine freie Aufnahme gibt, und speichert sie in spiel/klaenge/.

Alles entsteht hier aus Sinuswellen und Rauschen, es steckt keine fremde Aufnahme darin.
Aufruf: python3 geraeusche.py      Braucht numpy und ffmpeg.
"""
import pathlib
import subprocess

import numpy as np

ZIEL = pathlib.Path(__file__).parent.parent / "spiel" / "klaenge"
RATE = 44100


def speichern(name, ton, laut):
    ton = ton / np.abs(ton).max() * laut
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "4",
                    "-map_metadata", "-1", str(ZIEL / f"{name}.ogg")], input=ton.astype("f4").tobytes(), check=True)
    print(name, f"{len(ton) / RATE:.1f} s")


def rauschen(w, laenge, unten, oben):
    """Rauschen zwischen zwei Tonhöhen (Hertz). Es passt am Ende nahtlos wieder an den Anfang."""
    n = int(laenge * RATE)
    f = np.fft.rfftfreq(n, 1 / RATE)
    stark = np.exp(-0.5 * (np.log(np.maximum(f, 1) / np.sqrt(unten * oben)) / np.log(np.sqrt(oben / unten))) ** 2)
    ton = np.fft.irfft(stark * np.exp(2j * np.pi * w.random(len(f))), n)
    return ton / np.abs(ton).max()


def hall(ton, w, dauer, dumpf):
    """Ein großer Raum. Was am Ende nachklingt, läuft vorne weiter, deshalb hört man die Schleife nicht."""
    n = len(ton)
    t = np.arange(n) / RATE
    echo = w.normal(0, 1, n) * np.exp(-6.9 * t / dauer) * (1 - np.exp(-t / 0.012))
    f = np.fft.rfftfreq(n, 1 / RATE)
    return np.fft.irfft(np.fft.rfft(ton) * np.fft.rfft(echo) / (1 + (f / dumpf) ** 2), n)


def hoehle():
    """Wassertropfen in einem großen, stillen Raum, darunter ein leises, tiefes Grollen."""
    w = np.random.default_rng(5)
    laenge = 26.0
    ton = np.zeros(int(laenge * RATE))
    ort = 0.4
    while ort < laenge - 0.5:
        for nach in [0.0] + ([w.uniform(0.09, 0.2)] if w.random() < 0.35 else []):
            t = np.arange(int(0.16 * RATE)) / RATE
            hoch = w.uniform(700, 1700)
            # Ein Tropfen klingt wie ein kurzer Ton, der schnell höher wird.
            welle = np.sin(2 * np.pi * (hoch * t + hoch * 1.6 * t ** 2)) * np.exp(-t / w.uniform(0.016, 0.035)) * np.minimum(t / 0.002, 1)
            i = int((ort + nach) * RATE)
            ton[i:i + len(t)] += welle[:len(ton) - i] * w.uniform(0.15, 1.0)
        ort += w.uniform(0.5, 3.4)
    nass = hall(ton, w, 2.4, 3500)
    t = np.arange(len(ton)) / laenge / RATE * 2 * np.pi
    grollen = rauschen(w, laenge, 35, 90) * (0.7 + 0.3 * np.sin(t * 2 + 1)) + 0.3 * rauschen(w, laenge, 180, 420) * (0.5 + 0.5 * np.sin(t * 3))
    speichern("hoehle", ton * 0.35 + nass / np.abs(nass).max() * 0.55 + grollen * 0.22, 0.32)


def presse():
    """Der Kohleverdichter: Der Stempel fährt herunter, schlägt auf und zieht sich zischend zurück."""
    w = np.random.default_rng(8)
    laenge = 2.0
    n = int(laenge * RATE)
    t = np.arange(n) / RATE
    # Der Motor läuft durch und strengt sich vor dem Schlag an.
    last = 0.5 + 0.5 * np.clip((t - 0.1) / 0.9, 0, 1) * (t < 1.0)
    motor = sum(np.sin(2 * np.pi * 48 * k * t + k) / k for k in (1, 2, 3, 5)) * 0.10 * last
    nach = np.clip(t - 1.0, 0, None)
    da = t >= 1.0
    schlag = da * (np.sin(2 * np.pi * (62 * nach + 9 * np.exp(-nach / 0.03))) * np.exp(-nach / 0.09) + 0.35 * w.normal(0, 1, n) * np.exp(-nach / 0.012))
    knirschen = rauschen(w, laenge, 700, 2600) * np.exp(-((t - 1.02) / 0.07) ** 2) * 0.5
    zischen = rauschen(w, laenge, 3000, 9000) * np.where(t > 1.35, np.exp(-(t - 1.35) / 0.16), 0) * np.clip((t - 1.35) / 0.02, 0, 1) * 0.22
    speichern("presse", motor + schlag * 0.8 + knirschen + zischen, 0.3)


if __name__ == "__main__":
    hoehle()
    presse()
