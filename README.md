# Space Game

Ein kleines 3D-Survival-Spiel in Ego-Sicht und Low-Poly-Stil. Du bist mit einem kaputten Raumschiff auf einem kleinen Planeten gestrandet, sammelst Rohstoffe und achtest auf deinen Sauerstoff.

![Ein Fluss auf dem ersten Planeten](bilder/planet.jpg)

Auf einem erdähnlichen Planeten mit Wäldern, Flüssen und Bergen sammelst du Holz und Steine, baust Werkzeuge, Generatoren und eine Basis. Drohnen nehmen dir nach und nach Arbeit ab, und ein vorlauter Begleiter kommentiert alles. Wenn du alle sechs Schiffsteile gefunden und eingebaut hast, fliegst du nach Hause.

Das Spiel ist in Arbeit, lässt sich aber schon ganz durchspielen.

## Spielen
1. [Godot 4.8](https://godotengine.org/download) installieren.
2. Dieses Repository herunterladen.
3. In Godot „Importieren“ wählen, `spiel/project.godot` öffnen und F5 drücken.

| Taste | Wirkung |
| --- | --- |
| WASD oder Pfeiltasten | Laufen |
| Maus | Umsehen |
| Umschalttaste | Rennen |
| Leertaste | Springen |
| E | Baum oder Stein abbauen (gedrückt halten), Holz nachlegen, Schiffsteile aufheben und einbauen |
| Q | Menü zum Bauen und Verbessern |
| 1 bis 7 | Bauteil direkt wählen, ohne Menü |
| Linksklick | Bauen |
| Rechtsklick | Bauen abbrechen |
| X | Angesehenes Bauteil abreißen |
| Tab | Begleiter rufen oder wegschicken |
| Esc | Pause: Einstellungen, zum Titelbild |

Das Spiel speichert von selbst, alle 20 Sekunden und beim Beenden.

## Aufbau
- `spiel/`: das Godot-Projekt, geschrieben in GDScript
- `werkzeuge/`: Skripte, die freie Modelle, Texturen, Töne und die Stimme fürs Spiel vorbereiten
- `steam/`: Bilder für die Steam-Seite
- `vault/`: Konzept, Plan und Berichte als Obsidian-Vault. Der [Entwicklungsplan](vault/areas/space-game-plan.md) zeigt, was als Nächstes kommt.

## Lizenz
Der Programmcode steht unter der [GNU GPL Version 3](LICENSE). Modelle, Texturen, Töne und Musik sind CC0, die Stimme stammt aus einem Modell unter Apache 2.0, die Urheber stehen in der [Quellenliste](vault/areas/space-game-quellen.md).
