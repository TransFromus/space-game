# Space Game

Ein kleines 3D-Survival-Spiel in Ego-Sicht und Low-Poly-Stil. Du bist mit einem kaputten Raumschiff auf einem kleinen Planeten gestrandet, sammelst Rohstoffe und achtest auf deinen Sauerstoff.

![Das Raumschiff auf dem ersten Planeten](bilder/planet.jpg)

Das Spiel beginnt in deinem Raumschiff im Weltraum. Vom Cockpit aus fliegst du zu einem Planeten und wählst ihn aus. Auf dem ersten, einem erdähnlichen Planeten mit Wäldern, Flüssen und Bergen, sammelst du Holz und Steine, baust Werkzeuge, Generatoren und eine Basis. Schwere Schiffsteile holst du mit einem Fahrzeug mit Kran. Mit Eisen aus den Bergen baust du bessere Werkzeuge und Laser, die Bäume und Steine zurückholen. Drohnen aus eigenen Stationen nehmen dir nach und nach Arbeit ab, und ein vorlauter Begleiter kommentiert alles. Wenn du alle sechs Schiffsteile gefunden und eingebaut hast, fliegst du nach Hause.

Das Spiel ist in Arbeit, lässt sich aber schon ganz durchspielen.

## Spielen
1. [Godot 4.8](https://godotengine.org/download) installieren.
2. Dieses Repository herunterladen.
3. In Godot „Importieren“ wählen, `spiel/project.godot` öffnen und F5 drücken.

| Taste | Wirkung |
| --- | --- |
| WASD oder Pfeiltasten | Laufen |
| Maus | Umsehen |
| Umschalttaste | Rennen. Ohne sie gehst du langsamer und verbrauchst weniger Sauerstoff |
| Leertaste | Springen |
| Linke Maustaste | Baum, Stein oder Erz abbauen (gedrückt halten), Bauteil setzen, im Fahrzeug: Kran |
| Rechte Maustaste | Generator, Lager, Werkbank oder Drohnenstation öffnen. Mit dem Lasergerät in der Hand: Laser. Beim Bauen: abbrechen |
| E | Benutzen: hinsetzen im Cockpit, Schiffsteile einbauen, ein- und aussteigen, am Ende vom Pilotensitz aus starten |
| E gedrückt halten | Schiffsteil aufheben (2 Sekunden, noch einmal E legt es ab), im Cockpit: auf dem Planeten landen |
| I | Inventar: Rucksack, Hotbar und Verbesserungen für dich selbst |
| Q | Menü zum Bauen und Verbessern |
| Mausrad oder 1 bis 9 | Werkzeug in der Hotbar wählen |
| Mausrad gedrückt halten | Laser wählen |
| X | Angesehenes Bauteil abreißen |
| Tab | Begleiter auf die linke Hand rufen oder wegschicken. Ist er da und hast du kein Bauteil in der Hand, zeigt E den Weg zum Raumschiff. Rennen beendet beides |
| Esc | Pause: Einstellungen, zum Titelbild |

Alle Tasten lassen sich in den Einstellungen ändern. Das Spiel speichert von selbst, alle 20 Sekunden und beim Beenden. Jeder Spielstand trägt eine Versionsnummer. Stände aus einer anderen Version legt das Spiel als „nicht kompatibel“ zur Seite, es löscht sie nicht.

## Aufbau
- `spiel/`: das Godot-Projekt, geschrieben in GDScript
- `docs/stil.md`: Farben, Licht und Regeln für das Aussehen
- `werkzeuge/`: Skripte, die freie Modelle, Texturen, Töne und die Stimme fürs Spiel vorbereiten
- `steam/`: Screenshots aus einer früheren Phase
- `vault/`: Konzept, Plan und Berichte als Obsidian-Vault. Der [Entwicklungsplan](vault/areas/space-game-plan.md) zeigt, was als Nächstes kommt.

## Lizenz
Der Programmcode steht unter der [GNU GPL Version 3](LICENSE). Modelle, Texturen und die meisten Töne sind CC0, die Urheber stehen in der [Quellenliste](vault/areas/space-game-quellen.md). Dateien aus KI-Werkzeugen, zum Beispiel die Stimmen, stehen in [LIZENZ.md](spiel/assets/LIZENZ.md).
