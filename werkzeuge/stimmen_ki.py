"""Macht aus rohen Aufnahmen (WAV) die fertigen Stimmen in spiel/assets/audio/voice/ und trägt sie in LIZENZ.md ein.

Aufruf: python3 stimmen_ki.py ROHORDNER
Im Rohordner liegen geist/<schluessel>.wav und computer/<ereignis>.wav, so wie sie aus dem KI-Werkzeug kommen.
Wie die Aufnahmen entstanden sind, steht in docs/assets-bedarf.md. Braucht ffmpeg.
"""
import datetime
import pathlib
import subprocess
import sys

ASSETS = pathlib.Path(__file__).parent.parent / "spiel" / "assets"
WERKZEUG = "Higgsfield (Eleven v4)"
TARIF = "Starter"

# Der Begleiter soll nicht wie ein Mensch im Studio klingen: etwas heller, darüber leise eine gläserne zweite
# Stimme und ein kurzer Nachhall. Der Bordcomputer klingt wie aus einem Lautsprecher in der Wand.
KLANG = {
    "geist": (
        "[0:a]aresample=44100,asetrate=44100*1.05,aresample=44100,atempo=0.96,highpass=f=130,asplit=3[a][b][c];"
        "[b]asetrate=44100*1.5,aresample=44100,atempo=0.66667,highpass=f=1100,volume=0.10,adelay=16[hoch];"
        "[c]chorus=0.6:0.9:42|57:0.4|0.3:0.25|0.4:2|1.3,volume=0.32[breit];"
        "[a][hoch][breit]amix=inputs=3:normalize=0,aecho=0.9:0.6:31|67:0.12|0.07,"
        "loudnorm=I=-17:TP=-1.5[fertig]"
    ),
    "computer": (
        "[0:a]aresample=44100,highpass=f=240,lowpass=f=6000,aecho=0.85:0.75:9|21:0.22|0.12,"
        "equalizer=f=1800:t=q:w=1:g=4,loudnorm=I=-17:TP=-1.5[fertig]"
    ),
}


def main() -> None:
    roh = pathlib.Path(sys.argv[1])
    liste = ASSETS / "LIZENZ.md"
    zeilen = liste.read_text(encoding="utf-8").rstrip("\n").split("\n")
    heute = datetime.date.today().isoformat()
    for wer, filter_ in KLANG.items():
        ziel = ASSETS / "audio" / "voice" / wer
        for datei in sorted((roh / wer).glob("*.wav")):
            subprocess.run([
                "ffmpeg", "-y", "-loglevel", "error", "-i", str(datei), "-filter_complex", filter_, "-map", "[fertig]",
                "-ac", "1", "-ar", "44100", "-c:a", "libmp3lame", "-b:a", "96k", "-map_metadata", "-1",
                str(ziel / (datei.stem + ".mp3")),
            ], check=True)
            name = f"audio/voice/{wer}/{datei.stem}.mp3"
            zeilen = [zeile for zeile in zeilen if f"| {name} |" not in zeile]
            zeilen.append(f"| {name} | {WERKZEUG} | {TARIF} | {heute} | ja |")
    liste.write_text("\n".join(zeilen) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
