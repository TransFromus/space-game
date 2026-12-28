"""Spricht alle Sätze aus sprueche.gd und speichert sie in spiel/stimme/.

Aufruf: python3 stimme.py MODELLORDNER
Im Modellordner liegen model_file.pth und config.json der Stimme "tts_models/de/thorsten/vits"
(Quelle und Lizenz: vault/areas/space-game-quellen.md). Braucht coqui-tts, gruut[de], torch und ffmpeg.

Der Dateiname ist eine Prüfsumme des Satzes. Ändert man einen Satz, entsteht beim nächsten Lauf nur
diese Aufnahme neu, und Aufnahmen ohne passenden Satz werden gelöscht. Text in [eckigen Klammern] ist
ein Platzhalter und wird nicht gesprochen.
"""
import hashlib
import pathlib
import re
import subprocess
import sys
import tempfile

SPIEL = pathlib.Path(__file__).parent.parent / "spiel"
ZIEL = SPIEL / "stimme"

# Der Begleiter klingt etwas heller, der Bordcomputer wie aus einem kleinen Lautsprecher.
FILTER = {
    "begleiter": "asetrate=22050*1.1,aresample=44100,atempo=0.93,highpass=f=110,"
                 "aecho=0.9:0.5:22|37:0.16|0.1",
    "bordcomputer": "aresample=44100,highpass=f=420,lowpass=f=3200,acrusher=bits=9:mix=0.25,volume=1.3",
}

# Manche Wörter liest das Modell falsch vor und braucht sie so geschrieben, wie sie klingen.
LAUTSCHRIFT = {"orangen": "oranschen"}

# Jeder Anlauf klingt etwas anders. Hier steht, welcher bei einem Satz am deutlichsten war (sonst der erste).
ANLAUF = {
    "Oh, du lebst! Gut. Allein mit dem Wrack wäre es langweilig geworden.": 4,
    "Hübscher Kasten. Mit Holz drin wäre er sogar nützlich.": 2,
    "Ein Dach über dem Kopf. Jetzt fehlt nur noch schlechtes Wetter.": 2,
    "Du wirst ja richtig brauchbar.": 2,
    "Da liegt es gut. Einbauen musst du es aber noch.": 2,
    "Warnung! [Platzhalter: Art der Fehlfunktion]": 2,
    "Aufgewacht? Schön. Das Schiff ist hin, aber deine Frisur hat es überstanden.": 2,
    "Der Generator hat Hunger. Er mag Holz.": 3,
    "Das gehört zum Schiff! Und jetzt schön langsam, nicht fallen lassen.": 2,
    "Schöne Aussicht. Grün, mit viel Grün.": 3,
    "Du trägst da etwas Wichtiges. Bring es zurück zum Schiff.": 2,
    "Er läuft! Tief durchatmen. Du, meine ich. Ich brauche das nicht.": 6,
    "Kleiner Hinweis: Die blaue Kuppel ist die mit der Luft.": 4,
    "Noch ein Teil! Das Schiff hat sich wirklich Mühe gegeben beim Kaputtgehen.": 2,
    "Das Teil liegt schon am Schiff. Sammle genug Holz und Stein, dann bau es ein.": 6,
    "Warm, hell, Luft. Fast wie ein Zuhause.": 2,
    "Fliegen ist mein Ding. Bleib du beim Laufen.": 2,
    "Schwer? Ich würde ja helfen, aber ich habe keine Arme.": 3,
    "Du hast gerufen? Eine Spitzhacke wäre jetzt gut. Mit den Händen dauern Steine ewig.": 2,
    "Kauf dir eine Sammeldrohne. Dann arbeitet endlich jemand hier.": 2,
    "Kurs stabil. Alle Systeme normal.": 4,
    "Es war hier sehr lange still, bevor du kamst. ... Egal. Da drüben steht ein Baum.": 2,
    "Schon wieder verlaufen? Na gut. Immer den Punkten nach.": 2,
    "Luft! Du brauchst sofort Luft!": 2,
    "Lauf zur blauen Kuppel. Jetzt!": 2,
    "Autsch. Fliegen ist mein Ding, nicht deins.": 6,
    "Voll. Bring etwas ins Lager, dann geht es weiter.": 5,
    "Folge den Lichtern. Sie bringen dich zum Schiff.": 3,
    "Hängt. Fahr vorsichtig, das war teuer.": 3,
    "Der Boden kam ganz schön schnell auf uns zu letztes Mal. Vielleicht gucken wir diesmal vorher aufs Display.": 2,
    "Ich hab die Absturzstelle übrigens markiert. Nicht als Erinnerung, sondern als Warnung an dich.": 7,
    "Schön, dass wir wieder zusammen fliegen. Bitte, nur ein bisschen weniger Bodenkontakt als beim letzten Mal.": 2,
}


def saetze() -> dict[str, str]:
    """Jeder gesprochene Satz und wer ihn sagt."""
    ergebnis = {}
    for zeile in (SPIEL / "skripte" / "sprueche.gd").read_text(encoding="utf-8").splitlines():
        treffer = re.fullmatch(r'\t+"([^"]+)",', zeile) or re.search(r'"(?:rat|text)": "([^"]+)"', zeile)
        if treffer:
            ergebnis[treffer[1]] = "bordcomputer" if '"sekunde"' in zeile else "begleiter"
    return ergebnis


def aussprache(satz: str) -> str:
    satz = re.sub(r"\[[^\]]*\]", "", satz)
    for wort, klang in LAUTSCHRIFT.items():
        satz = satz.replace(wort, klang)
    return re.sub(r"\s*\.\.\.\s*", ", ", satz).strip(" ,")


def sprechen(stimme, satz: str, sprecher: str, datei: pathlib.Path, anlauf: int) -> None:
    import torch
    torch.manual_seed(anlauf)
    with tempfile.TemporaryDirectory() as ordner:
        roh = pathlib.Path(ordner) / "roh.wav"
        stimme.tts_to_file(aussprache(satz), file_path=str(roh))
        subprocess.run([
            "ffmpeg", "-y", "-loglevel", "error", "-i", str(roh),
            "-af", FILTER[sprecher] + ",loudnorm=I=-17:TP=-1.5", "-ac", "1", "-ar", "44100",
            "-c:a", "libvorbis", "-q:a", "3", str(datei),
        ], check=True)


def main() -> None:
    modell = pathlib.Path(sys.argv[1])
    ZIEL.mkdir(exist_ok=True)
    offen = {}
    gueltig = set()
    for satz, sprecher in saetze().items():
        datei = ZIEL / (hashlib.md5(satz.encode()).hexdigest()[:12] + ".ogg")
        if not aussprache(satz):
            continue
        gueltig.add(datei.stem)
        if not datei.exists():
            offen[satz] = (sprecher, datei)
    for alt in ZIEL.glob("*.ogg*"):
        if alt.name.split(".")[0] not in gueltig:
            alt.unlink()
    print(f"{len(gueltig)} Sätze, {len(offen)} davon neu")
    if not offen:
        return

    from TTS.api import TTS
    stimme = TTS(model_path=str(modell / "model_file.pth"), config_path=str(modell / "config.json"))
    for satz, (sprecher, datei) in offen.items():
        sprechen(stimme, satz, sprecher, datei, ANLAUF.get(satz, 1))


if __name__ == "__main__":
    main()
