---
name: gesamtauftrag-nachtraege
description: Bericht zum Gesamtauftrag vom 29.12.2026 (Nachträge 2 bis 8) mit Status, Commits, Entscheidungen, Fehlern und offenen Punkten
---

# Bericht: Gesamtauftrag Nachträge 2 bis 8

Auftrag vom 29.12.2026. Vorheriger Bericht: [[kleiderschrank-editor]]

## 1. Status je Nachtrag

| Nachtrag | Stand | Commits |
| --- | --- | --- |
| 2: Erze, Horizont, Schrank, Charakter | fertig | siehe unten |
| 2b: Höhlen, Kohle, Helm-Licht | offen | |
| 3: Cockpit-Start und Ende | offen | |
| 4: Stilumstellung | offen | |
| 5: Schiff, Strom, Schleuse, Bauen | offen | |
| 6: Grafikbugs und Cockpit-Bedienung | offen | |
| 7: Navigation | offen | |
| 8: Boden, Fahrzeug, Baum | offen | |

## 2. Was gebaut ist und was ich entschieden habe

### Nachtrag 2: Erze, Horizont, Schrank, Charakter
- **Erz im Fels:** In den Höhlenwänden sind jetzt echte Nischen ausgehauen, das Erz steckt darin. Draußen steckt es in eigenen Felsbrocken. Baut man es ab, bleibt das Loch leer. Nach einer Weile wächst das Erz im Loch nach, wie vorher auch.
- **Land am Horizont:** Sechs ferne Inseln an drei Seiten, etwa 1000 bis 1400 Meter weit weg. Die übrigen Seiten zeigen nur Meer. Man kann nicht hin.
- **Schrank:** Material und Textur waren schon im Kleiderschrank-Umbau repariert ([4de2043](https://github.com/TransFromus/space-game/commit/4de2043)). Ich habe nachgesehen, nichts ist mehr schwarz. Die Türen gehen auf wie vorher.
- **Figur:** Mann oder Frau, sieben Augenfarben, Anzug, Hose, Schuhe, Handschuhe, Streifen und Visier einzeln. Drehen mit gedrückter linker Maustaste. Klickt man eine Augenfarbe an, nimmt die Figur den Helm ab, sonst sähe man die Augen nicht.
- **Begleiter:** Zwei Persönlichkeiten, `geist_a` und `geist_b`. Namen und Geschlecht stehen nur in `spiel/geister.cfg`. Jede hat ihre eigene Datei mit Sätzen und ihren eigenen Ordner für Aufnahmen. Fehlt eine Aufnahme, bleibt der Begleiter still.
- **Muster:** Nur der Platz für spätere Muster ist vorbereitet, im Fenster sieht man davon nichts. Kaufen kann man nichts.

## 3. Bugs mit Ursache und Lösung

| Bug | Ursache | Lösung |
| --- | --- | --- |
| Erz lag als Klumpen auf dem Boden vor der Wand | Die Höhlen hatten nur Stellplätze auf dem Boden | Nischen in der Wand, das Erz füllt sie genau aus |

## 4. Offene Punkte
- Namen der zwei Persönlichkeiten und die Sätze von `geist_b` (Vorschlag von mir)
- Hautfarbe und Haarfarbe sind fest. Soll man sie auch wählen können?
- Die Bilder `docs/referenz/stil-referenz.png` und `docs/bugs/` sowie die Datei `vault/areas/space-game-ideen.md` sind nicht im Projekt angekommen

Die Liste der fehlenden Stimmen, Bilder und Texte steht in `docs/assets-bedarf.md`.
