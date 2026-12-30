---
name: space-game-plan
description: Entwicklungsplan für das Weltraumspiel in den Phasen A bis K und den Nachträgen bis 9, plus Vorgaben für Claude Code und Berichte
sources: [chat]
aliases: [Entwicklungsplan Weltraumspiel, Space Game Plan]
---

- Der Plan liegt im Vault, Claude Code liest ihn und arbeitet ihn Phase für Phase in dieser Reihenfolge ab
- Nach jeder Phase schreibt Claude Code einen Bericht in den Ordner `vault/berichte/`, mit Datum und Links zu den betroffenen Notizen
- Die fünf Etappen von vorher sind fertig, siehe [[2026-12-27-etappe-5]]

## Wichtige Notizen
- [[space-game-entscheidungen|Entscheidungen und Arbeitsweise]]
- [[space-game-offene-punkte|Alle offenen Punkte]]
- [[space-game|Konzept]], [[space-game-begleiter|Begleiter]] und [[space-game-spieler|Spieler]]
- [[space-game-quellen|Quellen und Lizenzen]]
- [[space-game-entwickler|Schnelleres Testen]] (unendlich Material und F10), vor dem Release entfernen
- [[space-game-steam|Entwurf für Steam]], ruht

## Phasen
- [[space-game-phase-a|Phase A: Grafik und Sound]]: fertig, [[2026-12-27-phase-a|Bericht]]
- [[space-game-phase-b|Phase B: Erster Planet]]: fertig, [[2026-12-28-phase-b|Bericht]]
- [[space-game-phase-c|Phase C: Intro]]: fertig, [[2026-12-28-phase-c|Bericht]]
- [[space-game-phase-d|Phase D: Steuerung und Begleiter]]: fertig, [[2026-12-28-phase-d|Bericht]] und [[2026-12-28-phase-d-nachtrag|Bericht zum Nachtrag]] und [[2026-12-28-begleiter-und-spielstand|Bericht zu Begleiter und Spielstand]]
- [[space-game-phase-e|Phase E: Rohstoffe]]: fertig, [[2026-12-28-phase-e|Bericht]]
- [[space-game-phase-f|Phase F: Steam]]: ruht bis auf Weiteres
- [[space-game-phase-g|Phase G: Kernmechaniken]]: fertig, [[2026-12-28-phase-g|Bericht]] und [[2026-12-28-nachtrag-d-g|Bericht zum Nachtrag D und G]]
- [[space-game-phase-h|Phase H: 3D-Lobby]]: fertig, [[2026-12-28-phase-h|Bericht]]
- [[space-game-phase-i|Phase I: Drohnenstationen, Laser, Werkzeuge und Raumschiff]]: fertig, [[2026-12-28-phase-i|Bericht]]
- [[space-game-phase-j|Phase J: Look und Sound]]: fertig, [[phase-j-look-und-sound|Bericht]]
- Großer Lauf (Nachtrag zu D, dann G, H, I und J noch einmal gründlich): fertig, [[grosser-lauf-bericht|Bericht]]
- [[space-game-phase-k|Phase K: Höhlen, Kohle und Helmlampen]]: fertig, [[nachtrag-hoehlen-kohle-helm|Bericht]]
- [[space-game-nachtrag-3|Nachtrag 3: Cockpit-Start und Ende]]: fertig, [[nachtrag-3-cockpit-ende|Bericht]]
- [[space-game-nachtrag-4|Nachtrag 4: Stilumstellung auf die Referenz]]: fertig, [[nachtrag-4-stil|Bericht]]
- Charakter-Editor im Kleiderschrank: fertig, [[kleiderschrank-editor|Bericht]]
- [[space-game-gesamtauftrag|Gesamtauftrag vom 29.12.2026]] (Nachträge 2 bis 8): fertig, [[gesamtauftrag-nachtraege|Bericht]]
- Nachtrag 9 vom 30.12.2026 (Cockpit, Licht, Ton, Schleuse, Einrichtung, Rover, Ablegezone, Boden): fertig, siehe unten und [[nachtrag-9|Bericht]]
- Nachtrag 10: angekündigt am 30.12.2026, der Text fehlt noch
- Abgleich aller Punkte mit dem Spiel vom 30.12.2026: [[abgleich-plan]]

## Nachtrag 9
Rückmeldung von Timon nach der Umsetzung von Nachtrag 2 bis 8, Stand 30.12.2026, im Wortlaut. Alle Punkte sind fertig, Status und Commits stehen im [[nachtrag-9|Bericht]].

### Arbeitsregeln
- Frage nicht nach. Wenn etwas unklar ist, wähle die sinnvollste Lösung, dokumentiere sie im Bericht und mache weiter.
- Nach jedem Unterpunkt ein Git-Commit mit kurzer Beschreibung. Vorher prüfen, dass das Projekt ohne Fehler startet.
- Keine kostenpflichtigen Generierungen. Fehlende Assets kommen in docs/assets-bedarf.md.
- Steam wird nicht angefasst.
- Windows-Befehle, falls du welche nennst, immer für die CMD (Eingabeaufforderung), nie für PowerShell.
- Nichts im Spiel umbenennen oder verschieben, was nicht in diesem Nachtrag steht.

### A) Cockpit
1. Den zusätzlichen Monitor und die zusätzliche Schaltfläche vorne im Cockpit entfernen. Keine Monitore auf Monitoren stapeln.
2. Stattdessen die vorhandenen Knöpfe nutzen, die flach auf dem Pult liegen. Sie werden zu den Bedienelementen für Triebwerke, Abheben, Grenze und Orbit.
3. Knöpfe am Overhead-Panel oben und an den Seitenmonitoren links und rechts drückbar machen. Sie haben eine Funktion oder eine sichtbare Rückmeldung.
4. Die seitlichen Sitze im Cockpit bekommen eine kleinere Kollisionsform. Der Spieler kann bis vor zum Pilotensitz laufen und sich nicht nur per E hinsetzen. E bleibt zum Hinsetzen am Pilotensitz.

### B) Licht
5. Recherche vor der Umsetzung: Lies die offizielle Godot-4.8-Dokumentation zu Beleuchtung (DirectionalLight3D, OmniLight3D, SpotLight3D, Schatten, Lightmaps, SDFGI, VoxelGI, Reflection Probes, Light Bleeding und Light Leaks). Prüfe, ob Raytracing in Godot 4.8 für dieses Spiel sinnvoll und auf einer RTX 2060 tragbar ist. Schreibe die Entscheidung mit Begründung in den Bericht.
6. Ziel: Keine Lichtfehler mehr, weder bei ausgeschaltetem noch bei eingeschaltetem Licht. Es darf kein Licht durch Wände, Decken oder Böden schillern. Es darf kein Licht an Stellen geben, an denen keine Lichtquelle ist.
7. Sonnenlicht von außen: Die Sonne hat eine feste Richtung. Licht kommt nur durch die Fenster herein und folgt dieser Richtung. Es scheint nicht durch Wände.
8. Innenbeleuchtung: Lampen nur dort, wo eine Lichtquelle sichtbar ist. Lichtschalter pro Abteil, also einer für das gesamte Lager mit Werkbank.
9. Die Werkbank bekommt ein kleines eigenes Licht oben. Es lässt sich separat an- und ausschalten.
10. In den Schlafzimmern gibt es über jedem Kopfkissen eine kleine Lampe, einzeln an- und ausschaltbar.
11. Beim Öffnen der Schleuse fällt temporär Außenlicht ins Schiff. Beim Schließen verschwindet es wieder.
12. Gesamte Lichtberechnung auf Lightmap oder einem anderen sauberen Verfahren prüfen, damit das Ergebnis stabil ist. Ergebnis mit Screenshots aus Tag und Nacht in docs/referenz/licht-test.png dokumentieren.

### C) Sound
13. Im Raumschiff sind Außengeräusche entweder komplett aus oder sehr stark gedämpft. Eine Lösung über Audio-Bus mit Tiefpass ist bevorzugt.
14. Türen öffnen nicht automatisch beim Vorbeilaufen. Man öffnet und schließt jede Tür per E.
15. Jede Tür bekommt zwei unterschiedliche, leise Sounds: einen für Öffnen und einen für Schließen.
16. Die Toilettentür geht ständig auf und zu. Ursache finden und beheben, das ist ein Fehler.

### D) Schrank und Schleuse
17. Der Kleiderschrank pausiert das Spiel. Das darf nicht passieren. Die Pause-Logik entfernen, das Spiel läuft weiter, während der Schrank offen ist.
18. Grafikfehler um den Kleiderschrank beheben.
19. Kleiderschrank und das Objekt rechts in der Schleuse aus der Schleuse entfernen und an einen passenden Platz im Schiff setzen.
20. Schiff verlängern, damit die Schleuse ein eigener Bereich ist.
21. Druckausgleich in der Schleuse simulieren: Beim Betreten der Schleuse fällt der Druck, der Sauerstoff wird im Verlauf angepasst. Beim Verlassen steigt der Druck wieder. Dauer und Anzeige (Monitor oder Text) festlegen und im Bericht dokumentieren.

### E) Sitze, Betten, Einrichtung
22. Alle Sitze und Betten im Schiff bekommen Anschnallgurte, wie die Gurte am Cockpitsitz. Anschnallen mit E, Lösen mit E.
23. Keine Pflanzen im Raumschiff. Alle Pflanzen aus den Innenräumen entfernen.
24. Das Kissen auf der Sitzbank liegt richtig auf der Sitzfläche, es steht nicht.
25. Die Trennwand zwischen Lagerraum mit Werkbank und Wohnraum entfällt. Es ist ein offener Bereich.
26. Grafikfehler in den Schlafzimmern und der Toilette überarbeiten: Durchdringungen, falsche Texturen, Flackern.

### F) Fahrzeug (Rover)
27. Die Räder schlagen beim Lenken sichtbar ein.

### G) Ablegezone um das Raumschiff
28. Die Zone, in der fehlende Schiffsteile abgelegt werden können, wird größer und natürlicher. Der Spieler muss nicht gegen das Raumschiff fahren, um es zu erreichen.

### H) Bodenübergänge
29. Übergänge zwischen Wiese, Steinklippe und Sand überarbeiten. Das ist an vielen Stellen schlecht. Bitte sehr sorgfältig und detailliert arbeiten: weiche Übergänge, passende Materialien, keine harten Kanten, keine Parallelogramm-Flächen.
30. Die Wiese bleibt überall sonst unverändert. Nur die Übergangsbereiche werden überarbeitet.

### Bericht
`vault/berichte/nachtrag-9.md` mit Status je Punkt (1 bis 30) und Commit-Hash, Entscheidung zu Raytracing mit Begründung, Bugs mit Ursache und Lösung, offenen Punkten und Vorschlägen. Eintrag in docs/assets-bedarf.md, falls Sounds oder Modelle fehlen.

## Offen, nicht bauen
- Belohnungen (Münzen bei Meilensteinen)
- Shop
- Schwerkraft pro Planet
- Name des Zeit-Werkzeugs (Chronostrahl gesetzt, aber nicht bestätigt)
- Spielstände nach Änderungen (Versionsnummer oder Neustart), bis dahin Versionsnummer mit Hinweis
- Planetenluft und Regen (Werte sind in der Planetenauswahl sichtbar)
- Texturen des Begleiters
- Zweiter Planet
- Multiplayer

## Offene Punkte
Dazu trifft Claude Code keine Entscheidung, sondern markiert sie im Bericht:
- Anzahl der Planeten am Anfang (1 bis 3)
- Ob andere Planeten am Himmel zu sehen sind
- Art der Fehlfunktion und Backstory der Cutscene

Verknüpft mit [[space-game]], [[space-game-begleiter]] und [[space-game-spieler]].
