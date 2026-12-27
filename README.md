# Space Game

Ein kleines 3D-Survival-Spiel in Ego-Sicht und Low-Poly-Stil. Du bist mit einem kaputten Raumschiff auf einem kleinen Planeten gestrandet, sammelst Rohstoffe und achtest auf deinen Sauerstoff.

![Das Raumschiff auf der Insel](steam/screenshots/screenshot-3.png)

Auf kleinen Inseln im All sammelst du Holz und Steine, baust Werkzeuge, Generatoren und eine Basis. Drohnen nehmen dir nach und nach Arbeit ab, und ein vorlauter Begleiter kommentiert alles. Wenn du alle sechs Schiffsteile gefunden und eingebaut hast, fliegst du nach Hause.

Das Spiel ist in Arbeit, lässt sich aber schon ganz durchspielen.

## Spielen
1. [Godot 4.8](https://godotengine.org/download) installieren.
2. Dieses Repository herunterladen.
3. In Godot „Importieren“ wählen, `spiel/project.godot` öffnen und F5 drücken.

| Taste | Wirkung |
| --- | --- |
| WASD oder Pfeiltasten | Laufen |
| Maus | Umsehen |
| Leertaste | Springen |
| E | Baum oder Stein abbauen (gedrückt halten), Holz nachlegen, Schiffsteile aufheben und einbauen |
| 1 bis 7 | Etwas aus der Bauliste wählen |
| Linksklick | Bauen |
| Rechtsklick | Bauen abbrechen |
| X | Angesehenes Bauteil abreißen |
| Tab oder Esc | Menü: Verbesserungen kaufen, Einstellungen, zum Titelbild |

Das Spiel speichert von selbst, alle 20 Sekunden und beim Beenden.

## Aufbau
- `spiel/`: das Godot-Projekt, geschrieben in GDScript
- `werkzeuge/toene.py`: berechnet alle Töne und die Musik
- `steam/`: Bilder für die Steam-Seite
- `vault/`: Konzept, Plan und Berichte als Obsidian-Vault. Der [Entwicklungsplan](vault/areas/space-game-plan.md) zeigt, was als Nächstes kommt.

## Lizenz
[GNU GPL Version 3](LICENSE)
