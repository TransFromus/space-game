---
name: space-game-entwickler
description: Entwickler-Cheats für schnelleres Testen im Weltraumspiel, vor dem Release entfernen
sources: [chat]
aliases: [Entwickler-Cheat, Cheats, schnelleres Testen]
---

# Schnelleres Testen

- **F10** gibt von allen Rohstoffen +50, zurzeit Holz, Stein, Eisen, Kohle und verdichtete Kohle (28.12.2026). Die Taste ist ein Vorschlag und noch nicht festgelegt
- Der Cheat gilt nur für die Entwicklerversion und muss vor dem Release raus. Im Spiel wird er nirgends angezeigt

## Vor dem Release entfernen
1. In `spiel/export_presets.cfg` bei `custom_features` das Wort `entwickler` löschen. Danach reagiert das fertige Spiel nicht mehr auf die Taste
2. Die Datei `spiel/skripte/entwickler.gd` und den Knoten `Entwickler` in `spiel/szenen/insel.tscn` löschen

Verknüpft mit [[space-game-plan]] und [[space-game-phase-g]].
