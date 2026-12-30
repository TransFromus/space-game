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


def surren(hoch, staerke):
    """Eine Turbine: ein surrender Ton, der jederzeit so hoch ist, wie hoch (Hertz) es sagt."""
    lauf = 2 * np.pi * np.cumsum(hoch) / RATE
    return staerke * sum(np.sin(k * lauf + k) / k ** 1.4 for k in (1, 2, 3, 4.02, 6.05))


def luftzug(w, staerke, von, bis):
    """Rauschen, das von einer Tonhöhe zur anderen wandert. Beide sind Paare aus unten und oben (Hertz)."""
    laenge = len(staerke) / RATE
    weg = np.linspace(0, 1, len(staerke))
    return staerke * (rauschen(w, laenge, *von) * np.sqrt(1 - weg) + rauschen(w, laenge, *bis) * np.sqrt(weg))


def schlag(t, wann, tief, dauer):
    """Ein dumpfer Schlag zur Zeit wann."""
    nach = np.clip(t - wann, 0, None)
    return (t >= wann) * np.minimum(nach / 0.004, 1) * np.sin(2 * np.pi * (tief * nach - tief * 0.12 * np.exp(-nach / 0.05))) * np.exp(-nach / dauer)


def triebwerk_start():
    """Das Raumschiff fährt hoch: Relais klacken, die Turbine wird schneller, dann zündet das Haupttriebwerk."""
    w = np.random.default_rng(21)
    laenge = 6.2
    t = np.arange(int(laenge * RATE)) / RATE
    weg = np.clip(t / 5.0, 0, 1)
    # Ab Sekunde 5 übernimmt das Dauergeräusch triebwerk.ogg.
    ende = np.clip((laenge - t) / 1.3, 0, 1) ** 2
    turbine = surren(48 * (430 / 48) ** (weg ** 1.25), 0.20 * np.clip(t / 1.2, 0, 1) * (0.35 + 0.65 * weg))
    luft = luftzug(w, 0.5 * weg ** 1.5, (150, 500), (700, 2600))
    zuendung = rauschen(w, laenge, 32, 110) * np.clip((t - 2.7) / 0.5, 0, 1) * 0.9
    klacken = schlag(t, 0.02, 95, 0.05) * 0.6 + schlag(t, 0.32, 120, 0.04) * 0.4 + schlag(t, 2.7, 46, 0.35) * 0.8
    speichern("triebwerk_start", (turbine + luft + zuendung) * ende + klacken, 0.28)


def triebwerk_aus():
    """Die Triebwerke gehen aus: Die Turbine läuft langsam aus, zuletzt klackt ein Ventil."""
    w = np.random.default_rng(22)
    laenge = 3.2
    t = np.arange(int(laenge * RATE)) / RATE
    weg = np.clip(t / 2.8, 0, 1)
    turbine = surren(400 * (42 / 400) ** (weg ** 0.8), 0.24 * (1 - weg) ** 1.3 * np.clip(t / 0.05, 0, 1))
    luft = luftzug(w, 0.45 * (1 - weg) ** 1.8 * np.clip(t / 0.05, 0, 1), (600, 2200), (120, 420))
    speichern("triebwerk_aus", turbine + luft + schlag(t, 2.72, 105, 0.05) * 0.3, 0.24)


def ausfall():
    """Das Haupttriebwerk fällt aus: ein Knall, zwei Fehlzündungen, klapperndes Blech, dann heult die Turbine herunter."""
    w = np.random.default_rng(23)
    laenge = 3.0
    n = int(laenge * RATE)
    t = np.arange(n) / RATE
    ton = np.zeros(n)
    # Zu denselben Zeiten wird es im Cockpit kurz dunkel (AUSSETZER in cockpit.gd).
    for wann, stark in ((0.0, 1.0), (0.34, 0.45), (0.68, 0.7)):
        nach = np.clip(t - wann, 0, None)
        ton += stark * schlag(t, wann, 52, 0.26)
        ton += stark * 0.8 * rauschen(w, laenge, 90, 900) * (t >= wann) * np.exp(-nach / 0.11)
        for hoch in (311, 523, 787, 1190):
            ton += stark * 0.07 * (t >= wann) * np.sin(2 * np.pi * hoch * w.uniform(0.94, 1.06) * nach) * np.exp(-nach / w.uniform(0.05, 0.16))
    weg = np.clip((t - 0.1) / 2.5, 0, 1)
    ton += surren(380 * (46 / 380) ** weg * (1 + 0.03 * np.sin(2 * np.pi * 9 * t)), 0.22 * (1 - weg) ** 1.2)
    speichern("ausfall", ton * np.clip((laenge - t) / 0.3, 0, 1), 0.6)


def warnton():
    """Warnung im Cockpit: zweimal ein hoher und ein tiefer Ton, weich genug, dass man ihn öfter hören mag."""
    laenge = 1.0
    t = np.arange(int(laenge * RATE)) / RATE
    ton = np.zeros(len(t))
    for wann, hoch in ((0.0, 740), (0.16, 554), (0.42, 740), (0.58, 554)):
        nach = np.clip(t - wann, 0, None)
        huelle = (t >= wann) * np.minimum(nach / 0.006, 1) * np.exp(-nach / 0.075)
        ton += huelle * (np.sin(2 * np.pi * hoch * nach) + 0.28 * np.sin(2 * np.pi * hoch * 2 * nach) + 0.1 * np.sin(2 * np.pi * hoch * 3 * nach))
    speichern("warnton", ton, 0.3)


def glocke(t, von, bis):
    """Steigt weich an und fällt weich ab."""
    return np.sin(np.pi * np.clip((t - von) / (bis - von), 0, 1)) ** 1.5


def tuer_auf():
    """Eine Tür im Schiff geht auf: Die Dichtung löst sich mit einem kurzen Pusten, dann gleitet das Blatt zur Seite und wird dabei höher."""
    w = np.random.default_rng(41)
    laenge = 0.85
    t = np.arange(int(laenge * RATE)) / RATE
    ton = rauschen(w, laenge, 1500, 5200) * np.minimum(t / 0.006, 1) * np.exp(-t / 0.05) * 0.55
    ton += rauschen(w, laenge, 260, 900) * glocke(t, 0.05, 0.62) * 0.4
    ton += surren(150 + 130 * np.clip(t / 0.6, 0, 1), 0.16 * glocke(t, 0.04, 0.62))
    ton += 0.22 * schlag(t, 0.55, 88, 0.05)
    speichern("tuer_auf", ton * np.clip((laenge - t) / 0.1, 0, 1), 0.2)


def tuer_zu():
    """Eine Tür im Schiff geht zu: Das Gleiten wird tiefer, dann rastet sie mit einem dumpfen Klack ein und dichtet leise ab."""
    w = np.random.default_rng(42)
    laenge = 0.95
    t = np.arange(int(laenge * RATE)) / RATE
    ton = rauschen(w, laenge, 200, 700) * glocke(t, 0.0, 0.56) * 0.36
    ton += surren(270 - 140 * np.clip(t / 0.55, 0, 1), 0.15 * glocke(t, 0.0, 0.56))
    ton += 0.75 * schlag(t, 0.5, 64, 0.07) + 0.3 * schlag(t, 0.535, 150, 0.02)
    ton += rauschen(w, laenge, 1100, 3200) * (t > 0.56) * np.exp(-np.clip(t - 0.56, 0, None) / 0.07) * 0.2
    speichern("tuer_zu", ton * np.clip((laenge - t) / 0.12, 0, 1), 0.2)


def gurt_zu():
    """Einen Gurt anlegen: Das Band läuft mit leisem Rattern heraus, dann rastet die Zunge im Schloss ein."""
    w = np.random.default_rng(45)
    laenge = 0.62
    t = np.arange(int(laenge * RATE)) / RATE
    rattern = 0.55 + 0.45 * np.sign(np.sin(2 * np.pi * (34 * t + 14 * t * t)))
    ton = rauschen(w, laenge, 900, 3800) * glocke(t, 0.0, 0.36) * rattern * 0.4
    ton += rauschen(w, laenge, 2600, 7000) * np.exp(-np.abs(t - 0.4) / 0.004) * 0.9
    ton += 0.5 * schlag(t, 0.402, 420, 0.014) + 0.32 * schlag(t, 0.425, 240, 0.02)
    speichern("gurt_zu", ton * np.clip((laenge - t) / 0.08, 0, 1), 0.2)


def gurt_auf():
    """Einen Gurt lösen: Der Knopf klackt, und das Band zieht sich zurück."""
    w = np.random.default_rng(46)
    laenge = 0.6
    t = np.arange(int(laenge * RATE)) / RATE
    ton = rauschen(w, laenge, 2200, 6000) * np.exp(-np.abs(t - 0.03) / 0.005) * 0.8 + 0.45 * schlag(t, 0.032, 330, 0.016)
    ton += rauschen(w, laenge, 700, 3000) * glocke(t, 0.08, 0.5) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * (52 * t - 26 * t * t)))) * 0.34
    speichern("gurt_auf", ton * np.clip((laenge - t) / 0.08, 0, 1), 0.2)


def druck(name, startzahl, von, bis):
    """Der Druckausgleich in der Schleuse, vier Sekunden Zischen. Fällt der Druck, wird es tiefer und leiser, steigt er, umgekehrt."""
    w = np.random.default_rng(startzahl)
    laenge = 4.0
    n = int(laenge * RATE)
    t = np.arange(n) / RATE
    weg = t / laenge
    ton = np.zeros(n)
    # Sechs Streifen Rauschen nebeneinander. Der lauteste wandert von einer Tonhöhe zur anderen.
    for k in range(6):
        hoch = 350 * 2 ** (k * 0.8)
        jetzt = von + (bis - von) * weg
        ton += rauschen(w, laenge, hoch * 0.7, hoch * 1.4) * np.exp(-0.5 * ((k - jetzt) / 0.9) ** 2)
    laut = (0.35 + 0.65 * (weg if bis > von else 1 - weg)) * np.minimum(t / 0.15, 1) * np.clip((laenge - t) / 0.25, 0, 1)
    speichern(name, ton * laut * (1 + 0.08 * np.sin(2 * np.pi * 7 * t)), 0.3)


def piep(t, wann, hoch, dauer, laut):
    """Ein kurzer, weicher Ton wie von einem Gerät, das sich meldet."""
    nach = np.clip(t - wann, 0, None)
    huelle = (t >= wann) * np.minimum(nach / 0.005, 1) * np.exp(-nach / dauer)
    return laut * huelle * (np.sin(2 * np.pi * hoch * nach) + 0.22 * np.sin(2 * np.pi * 2 * hoch * nach) + 0.06 * np.sin(2 * np.pi * 3 * hoch * nach))


def cockpit_an():
    """Das Cockpit wacht auf. Die Zeiten passen zu cockpitstrom.gd.

    Ein Relais klackt, der Strom summt hoch, jeder Bildschirm meldet sich mit einem Ton, und am Ende klingt ein leiser Dreiklang."""
    w = np.random.default_rng(61)
    laenge = 4.4
    t = np.arange(int(laenge * RATE)) / RATE
    weg = np.clip(t / 2.6, 0, 1)
    # Das Summen steigt schnell und wird dann wieder leise.
    summen = surren(46 * (230 / 46) ** (weg ** 0.6), 0.16 * np.minimum(t / 0.25, 1) * np.exp(-np.clip(t - 0.9, 0, None) / 1.1))
    ton = summen + schlag(t, 0.0, 120, 0.05) * 0.7 + schlag(t, 0.07, 210, 0.025) * 0.35
    ton += rauschen(w, laenge, 2500, 8000) * np.exp(-np.abs(t - 0.004) / 0.006) * 0.5
    # Die Welle aus Licht: ein feines Glitzern, das höher wird
    for i in range(18):
        ton += piep(t, 0.14 + i * 0.056, 1150 * 2 ** (i / 13) * w.uniform(0.99, 1.01), 0.035, 0.05)
    # Elf Bildschirme, einer nach dem anderen, in einer Tonleiter ohne schiefe Töne
    leiter = [392, 440, 523, 587, 659, 784, 880, 1047, 1175, 1319, 1568]
    for i, hoch in enumerate(leiter):
        ton += piep(t, 0.45 + i * 0.125, hoch, 0.07, 0.13)
    # Beim Lampentest tickt es im Takt des Blinkens.
    for i in range(5):
        ton += rauschen(w, laenge, 1800, 5200) * np.exp(-np.abs(t - (0.8 + i / 2.2)) / 0.004) * 0.16
    for wann, hoch, laut in ((3.25, 523, 0.2), (3.37, 659, 0.2), (3.49, 1047, 0.24)):
        ton += piep(t, wann, hoch, 0.22, laut)
    speichern("cockpit_an", ton * np.clip((laenge - t) / 0.4, 0, 1), 0.3)


def cockpit_aus():
    """Das Cockpit geht aus: Das Summen fällt herunter, dann klackt das Relais."""
    laenge = 0.9
    t = np.arange(int(laenge * RATE)) / RATE
    weg = np.clip(t / 0.7, 0, 1)
    ton = surren(260 * (40 / 260) ** (weg ** 0.8), 0.22 * (1 - weg) ** 1.2 * np.minimum(t / 0.02, 1)) + piep(t, 0.0, 440, 0.08, 0.12) + piep(t, 0.12, 294, 0.1, 0.12)
    speichern("cockpit_aus", ton + schlag(t, 0.66, 130, 0.04) * 0.4, 0.2)


def sitz_rollt():
    """Der Pilotensitz rollt auf seiner Schiene. Eine Schleife, das Spiel macht sie je nach Tempo lauter und leiser."""
    w = np.random.default_rng(71)
    laenge = 1.5
    t = np.arange(int(laenge * RATE)) / RATE
    ton = rauschen(w, laenge, 90, 260) * 0.8 + rauschen(w, laenge, 500, 1500) * (0.24 + 0.08 * np.sin(2 * np.pi * 4 / laenge * t))
    # Die Zähne der Leiste zwischen den Schienen: zwölf in der Sekunde, jeder ein bisschen anders laut
    for i in range(18):
        weg = (t - i / 12 + laenge / 2) % laenge - laenge / 2
        ton += w.uniform(0.25, 0.45) * np.exp(-np.abs(weg) / 0.004) * np.sin(2 * np.pi * 640 * weg)
    speichern("sitz_rollt", ton, 0.3)


def sitz_rastet():
    """Er rastet ein: ein kurzer Klack mit einem dumpfen Nachschlag."""
    w = np.random.default_rng(72)
    laenge = 0.32
    t = np.arange(int(laenge * RATE)) / RATE
    ton = rauschen(w, laenge, 1500, 4500) * np.exp(-np.abs(t - 0.02) / 0.004) * 0.6
    ton += 0.6 * schlag(t, 0.02, 310, 0.018) + 0.5 * schlag(t, 0.045, 105, 0.035)
    speichern("sitz_rastet", ton * np.clip((laenge - t) / 0.08, 0, 1), 0.2)


if __name__ == "__main__":
    hoehle()
    presse()
    triebwerk_start()
    triebwerk_aus()
    ausfall()
    warnton()
    tuer_auf()
    tuer_zu()
    gurt_zu()
    gurt_auf()
    druck("druck_sinkt", 43, 4.4, 1.2)
    druck("druck_steigt", 44, 1.2, 4.4)
    cockpit_an()
    cockpit_aus()
    sitz_rollt()
    sitz_rastet()
