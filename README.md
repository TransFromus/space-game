# Space Game

Ein kleines 3D-Survival-Spiel in Ego-Sicht und Low-Poly-Stil. Du bist mit einem kaputten Raumschiff auf einem kleinen Planeten gestrandet, sammelst Rohstoffe und achtest auf deinen Sauerstoff.

![Das Raumschiff auf dem ersten Planeten](bilder/planet.jpg)

| | |
| --- | --- |
| ![Der Gang im Raumschiff](bilder/innenraum.jpg) | ![Die Brücke im Weltraum](bilder/bruecke.jpg) |
| ![Eine Basis mit Fahrzeug, Generator und Drohnenstation](bilder/basis.jpg) | ![Eine Höhle mit See, beleuchtet von den Helmlampen](bilder/hoehle.jpg) |
| ![Rundflug über die Insel, gesehen aus dem Pilotensitz](bilder/cockpit.jpg) | ![Das reparierte Raumschiff fliegt über die Insel davon](bilder/abflug.jpg) |

Das Spiel beginnt in deinem Raumschiff im Weltraum. Vom Cockpit aus fliegst du zu einem Planeten und wählst ihn aus. Auf dem ersten, einem erdähnlichen Planeten mit Wäldern, Flüssen und Bergen, sammelst du Holz und Steine, baust Werkzeuge, Generatoren und eine Basis. Schwere Schiffsteile holst du mit einem Fahrzeug mit Kran. In dunklen Höhlen findest du Eisen und Kohle. Aus Eisen werden bessere Werkzeuge, Helmlampen und Laser, die Bäume und Steine zurückholen, und Kohle hält deine Generatoren viel länger am Laufen als Holz. Drohnen aus eigenen Stationen nehmen dir nach und nach Arbeit ab, und ein vorlauter Begleiter kommentiert alles. Wenn du alle sechs Schiffsteile gefunden und eingebaut hast, setzt du dich ins Cockpit, startest die Triebwerke, drehst eine Runde über der Insel und fliegst nach Hause. Falls dabei nichts kaputtgeht.

Das Spiel ist in Arbeit, lässt sich aber schon ganz durchspielen.

## Spielen
1. [Godot 4.8](https://godotengine.org/download) installieren.
2. Dieses Repository herunterladen.
3. In Godot „Importieren“ wählen, `spiel/project.godot` öffnen und F5 drücken.

| Taste | Wirkung |
| --- | --- |
| WASD oder Pfeiltasten | Laufen, beim Rundflug mit dem Raumschiff: fliegen |
| Maus | Umsehen, beim Rundflug: das Schiff drehen |
| Umschalttaste | Rennen. Ohne sie gehst du langsamer und verbrauchst weniger Sauerstoff. Beim Rundflug: schneller |
| Leertaste | Springen |
| Linke Maustaste | Baum, Stein oder Erz abbauen (gedrückt halten), Bauteil setzen, im Fahrzeug: Kran, im Cockpit: Knopf drücken |
| Rechte Maustaste | Generator, Lager, Werkbank, Drohnenstation oder Kohleverdichter öffnen. Mit dem Lasergerät in der Hand: Laser. Beim Bauen: abbrechen |
| E | Benutzen: im Cockpit hinsetzen, Knöpfe drücken und aufstehen, Schiffsteile einbauen, ein- und aussteigen, Rundflug beenden |
| E gedrückt halten | Schiffsteil aufheben (2 Sekunden, noch einmal E legt es ab), im Weltraum: auf dem Planeten landen |
| I | Inventar: Rucksack, Hotbar und Verbesserungen für dich selbst |
| Q | Menü zum Bauen und Verbessern |
| Mausrad oder 1 bis 9 | Werkzeug in der Hotbar wählen |
| Mausrad drücken | Angesehenes Gebäude kopieren. Mit dem Lasergerät in der Hand: gedrückt halten und Laser wählen |
| X | Angesehenes Bauteil abreißen |
| L | Helmlampen an und aus, sobald du sie im Inventar hergestellt hast |
| Tab | Begleiter auf die linke Hand rufen oder wegschicken |
| M | 3D-Karte der Insel mit eigenen Wegpunkten |
| R | Bauteil drehen |
| Esc | Pause: Einstellungen, zum Titelbild |

Alle Tasten lassen sich in den Einstellungen ändern. Das Spiel speichert von selbst, alle 20 Sekunden und beim Beenden. Jeder Spielstand trägt eine Versionsnummer. Stände aus einer anderen Version legt das Spiel als „nicht kompatibel“ zur Seite, es löscht sie nicht.

## Aufbau
- `spiel/`: das Godot-Projekt, geschrieben in GDScript
- `docs/`: [Regeln für das Aussehen](docs/stil.md), [Leistung und Grafikstufen](docs/leistung.md) und [was noch fehlt](docs/assets-bedarf.md)
- `werkzeuge/`: Python-Skripte, die alle 3D-Modelle, Höhlen und Texturen erzeugen und Töne und Stimmen fürs Spiel vorbereiten
- `steam/`: Screenshots aus einer früheren Phase
- `vault/`: Konzept, Plan und Berichte als Obsidian-Vault. Der [Entwicklungsplan](vault/areas/space-game-plan.md) zeigt, was als Nächstes kommt.

## Lizenz
Der Programmcode steht unter der [GNU GPL Version 3](LICENSE). Das gilt auch für die 3D-Modelle, denn sie entstehen aus den Skripten in `werkzeuge/`. Die Bodentexturen von Poly Haven und die meisten Töne sind CC0, die Urheber stehen in der [Quellenliste](vault/areas/space-game-quellen.md). Sechs Geräusche, zum Beispiel die Höhle, den Kohleverdichter und den Start der Triebwerke, rechnet `werkzeuge/geraeusche.py` selbst aus.

Die Stimmen, ein Teil der Geräusche und der größte Teil der Musik sind mit KI-Werkzeugen erzeugt. Jede dieser Dateien steht mit Werkzeug und Tarif in [LIZENZ.md](spiel/assets/LIZENZ.md). Elf Musikstücke dürfen nicht als einzelne Datei angeboten werden und liegen deshalb nicht in diesem Repository. Ohne sie läuft das Spiel mit dem einen freien Stück, sie sind nur in der fertigen Windows-Version enthalten.
