---
name: space-game-entwickler
description: Entwickler-Cheats für schnelleres Testen im Weltraumspiel, vor dem Release entfernen
sources: [chat]
aliases: [Entwickler-Cheat, Cheats, schnelleres Testen]
---

# Schnelleres Testen

- **Unendlich Material** (28.12.2026): In der Anzeige, wie viele Rohstoffe man hat, steht ∞. Abbauen geht trotzdem und füllt den Rucksack ganz normal. Wer Upgrades oder Ähnliches kauft, kann das immer, egal wie viel er dabei hat. Das kommt später wieder raus
- **F10** gibt von allen Rohstoffen +50, zurzeit Holz, Stein, Eisen, Kohle und verdichtete Kohle (28.12.2026). Die Taste ist ein Vorschlag und noch nicht festgelegt
- **F10 im Pilotensitz** baut alle fehlenden Schiffsteile ein (28.12.2026). Das hat Claude ergänzt, damit sich der Start aus [[space-game-nachtrag-3|Nachtrag 3]] sofort testen lässt
- Alles gilt nur für die Entwicklerversion und muss vor dem Release raus. Die Taste F10 wird im Spiel nirgends angezeigt

## Vor dem Release entfernen
1. In `spiel/export_presets.cfg` bei `custom_features` das Wort `entwickler` löschen. Danach kostet im fertigen Spiel wieder alles Material, und F10 macht nichts mehr
2. Die Datei `spiel/skripte/entwickler.gd` und den Knoten `Entwickler` in `spiel/szenen/insel.tscn` löschen
3. In `spiel/skripte/inventar.gd` alles zu `unendlich` löschen: die Variable, `GENUG`, `ist_unendlich`, `mengentext` und die beiden Abfragen in `verfuegbar` und `bezahlen`. In `anzeige.gd` und `fenster.gd` kommen die Zeilen mit `unendlich` weg, und statt `mengentext` steht dort wieder die Zahl

Verknüpft mit [[space-game-plan]] und [[space-game-phase-g]].
