---
name: space-game-nachtrag-3
description: 'Nachtrag 3 zum Weltraumspiel: Cockpit-Sitz, Startsequenz, Flugzone, Triebwerksausfall und Endsequenz'
sources: [chat]
aliases: [Nachtrag 3, Cockpit-Start, Startsequenz, Endsequenz]
---

# Nachtrag 3: Cockpit-Start und Ende

Fertig am 28.12.2026, siehe [[nachtrag-3-cockpit-ende|Bericht]].

Dieser Nachtrag kommt nach Nachtrag 2. Der ist noch nicht angekommen, siehe [[space-game-offene-punkte]].

## Arbeitsregeln
- Nicht nachfragen, offene Punkte kommen mit der gewählten Lösung in den Bericht
- Git-Commit nach jeder Teilaufgabe, mit Phasenname
- Vor dem Start prüfen, dass das Projekt ohne Fehler läuft
- Keine kostenpflichtigen Generierungen. Platzhalter und Bedarf stehen in `docs/assets-bedarf.md`

## 1. Cockpit-Sitz
- Der Spieler setzt sich in den Pilotensitz. Danach ist die Kamera an den Sitz gebunden
- Mit der Maus sieht er sich im Sitz um, mit begrenztem Blickwinkel, damit er nicht durch die Wand schaut
- Ein Bedienpult mit Knöpfen, Bedienung per Mausklick oder Taste E

## 2. Knöpfe in der Reihenfolge
1. „Triebwerke starten“: Anzeige hochfahren, Geräusch-Platzhalter, Ereignis `cockpit_start`
2. „Abheben“: Das Schiff steigt auf etwa 20 m über dem Boden und schwebt, Ereignis `cockpit_abheben`
3. „Rundflug“ (freiwillig): im Schwebemodus über die Insel, Steuerung mit WASD und Maus
4. „In den Orbit“: startet die Endsequenz

Jeder Knopf wird erst frei, wenn der vorherige Schritt erledigt ist.

## 3. Flugzone
- Fest, nicht einstellbar: Das Schiff fliegt höchstens 50 m über den Inselrand hinaus, an jeder Seite
- Am Rand kommt eine Warnung im Display (Ereignis `cockpit_grenze`), und das Schiff bremst sanft ab. Kein hartes Stoppen

## 4. Triebwerksausfall
- Immer: Jedes Mal, wenn der Spieler „Triebwerke starten“ drückt, fällt ein Triebwerk aus (Ereignis `cockpit_ausfall`)
- Das Schiff setzt ab. Der Spieler steigt aus und baut an einem Reparaturpunkt das fehlende Teil ein (Platzhalter für den Reparaturpunkt)
- `ship_repaired` steuert nur, was danach passiert: Nach der Reparatur läuft der nächste Start ohne Ausfall durch
- Danach ins Cockpit: Startsequenz, dann Endsequenz
- `ship_repaired` und `final_repair_done` stehen im Spielstand

## 5. Endsequenz
- Die Kamera steigt, Schwarzblende, Abspann als Platzhalter
- Danach Spielende oder Rückkehr ins Hauptmenü. Die Entscheidung steht im Bericht

## 6. Sprache und Geräusche
- Ereignisse: `cockpit_start`, `cockpit_abheben`, `cockpit_grenze`, `cockpit_ausfall`, `cockpit_orbit`
- Sprache läuft über den Bus Sprache_Computer aus [[space-game-phase-j|Phase J]]. Fehlt eine Datei, bleibt es still

## Tests
- Vollständige Startsequenz ohne Fehler
- Flugzone an allen Seiten, Warnung und Abbremsen
- Ausfall, Reparatur, Neustart ohne Ausfall, Endsequenz
- Spielstand mit beiden Flags laden

Zurück zum Plan: [[space-game-plan]]
