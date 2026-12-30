---
name: space-game-plan
description: Entwicklungsplan für das Weltraumspiel in den Phasen A bis K und den Nachträgen bis 11, plus Vorgaben für Claude Code und Berichte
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
- Nachtrag 10 vom 30.12.2026 (Karte, Anzeigen, Insel-Darstellung): fertig, siehe unten und [[nachtrag-10|Bericht]]
- Nachtrag 11 vom 30.12.2026 (Respawn, lebendiges Cockpit, Regale, Laser): fertig, siehe unten und [[nachtrag-11|Bericht]]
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

## Nachtrag 10
Karte, Anzeigen und Insel-Darstellung, Auftrag von Timon vom 30.12.2026, im Wortlaut. Status und Commits stehen im Bericht `vault/berichte/nachtrag-10.md`.

### Arbeitsregeln
- Frage nicht nach. Wenn etwas unklar ist, wähle die sinnvollste Lösung, dokumentiere sie im Bericht und mache weiter.
- Nach jedem Punkt ein Git-Commit mit kurzer Beschreibung. Vorher prüfen, dass das Projekt ohne Fehler startet.
- Keine kostenpflichtigen Generierungen. Fehlende Assets kommen in docs/assets-bedarf.md.
- Steam wird nicht angefasst.
- Windows-Befehle, falls du welche nennst, immer für die CMD (Eingabeaufforderung), nie für PowerShell.
- Nichts außerhalb dieses Nachtrags umbauen.

### 1. FPS-Anzeige und Input-Lag-Anzeige
- Beide Anzeigen sind standardmäßig aus. Sie sind nur über einen Entwicklermodus in den Einstellungen sichtbar (Schalter, Standard aus).
- Der Text im Entwicklermodus ist einheitlich auf Deutsch.
- Im Bericht festhalten, wo der Schalter liegt.

### 2. Abschussstelle auf der Karte
- Die Markierung der Absturzstelle überarbeiten. Aktuell wirkt sie merkwürdig.
- Gleiche Optik wie die anderen Wegpunkte und Symbole der Karte, aber als eigenes Symbol erkennbar.

### 3. Halbkreise unter der Karte
- Ursache finden (vermutlich Reichweiten-Ringe, Dekalkals, Schatten- oder Geometrie-Reste) und entfernen.
- Im Bericht die Ursache nennen.

### 4. Wasser auf der Karte
- Wasserdarstellung auf der Karte so überarbeiten, dass sie ruhig und sauber wirkt, passend zur Palette aus Nachtrag 4.
- Prüfen, ob das Wasser in der Spielwelt dieselben Fehler hat, und gleich mit beheben.

### 5. Großer Berg, Rückseite
- Der Berg sieht von vorn gut aus, von hinten schlecht. Ursache prüfen: fehlende Rückseiten-Flächen, falsche Normalen, Texturen, die nur von einer Seite sichtbar sind, oder Culling-Probleme.
- Die Rückseite so überarbeiten, dass der Berg von allen Seiten passt. Keine offenen Flächen oder Lücken.
- Bei Bedarf eigenes Mesh für die Karte, das ruhiger ist als das Spielmodell.

### 6. Karte: 3D-Modell der Absturzstelle und des Flugzeugs
- Die Karte zeigt nicht alles. Stattdessen ein kleines 3D-Modell der Absturzstelle und des Flugzeugs im aktuellen Zustand.
- Im Modell sichtbar: welche Schiffsteile schon repariert sind und welche noch fehlen. Fehlende Teile dezent, bereits eingebaute deutlich.
- Dieses Modell sitzt auf der Karte der Insel, nicht auf einer eigenen Ebene. Es lässt sich mit der Karte drehen und zoomen.
- Die Minimap bleibt bei der Karte aus Nachtrag 7 (keine Minimap). Das Modell erscheint nur auf der Karte.

### 7. Weiße Würfel auf der Karte entfernen
- Die weißen Würfel auf der Karte sind Debug- oder Platzhalterobjekte und werden entfernt.
- Im Bericht festhalten, woher sie kamen, damit sie nicht wieder auftauchen.

### 8. Höhlen auf der Karte
- Höhlen müssen auf der Karte sichtbar sein. Symbol oder kleine Markierung, die bei Entdeckung erscheint.
- Die Höhlen lassen sich als Wegpunkt setzen, wie andere Punkte aus Nachtrag 7.

### Bericht
`vault/berichte/nachtrag-10.md` mit Status je Punkt (1 bis 8) und Commit-Hash, Ursache der Halbkreise, des Rückseitenfehlers und der weißen Würfel, offenen Punkten und Vorschlägen. Eintrag in docs/assets-bedarf.md, falls Symbole oder Modelle fehlen.

## Nachtrag 11
Respawn, lebendiges Cockpit, Regale, Laser, Auftrag von Timon vom 30.12.2026, im Wortlaut, direkt nach Nachtrag 10. Status und Commits stehen im Bericht `vault/berichte/nachtrag-11.md`.

### Arbeitsregeln
Dieselben wie bei Nachtrag 10.

### 1. Respawn-Cutscene
- Nach dem Tod läuft eine kurze Cutscene: Der Spieler liegt im Bett, steht auf.
- Danach geht die Steuerung nahtlos weiter, ohne Ladebildschirm oder Sprung.
- Bett im Schiff als Respawn-Punkt. Inventarverlust wie in Nachtrag 4 beibehalten.

### 2. Cockpit erwacht beim Start
- Beim Drücken des Startknopfs am Pilotensitz startet eine Aufwach-Sequenz: Bildschirme gehen an, Leuchten blinken, Anzeigen laufen hoch.
- Auch Elemente ohne echte Funktion bekommen eine sichtbare Animation oder Lichtreaktion.
- Die Sequenz läuft einmal pro Start, nicht im Endlos-Loop.

### 3. Lichter an allen Bedienelementen
- Alle Knöpfe, Schalter, Hebel und Regler im Cockpit bekommen Leuchten, die auf Zustand und Funktion reagieren.
- Aktuell leuchten nur die Bildschirme. Das wird auf die Bedienelemente erweitert.
- Die Leuchten sind an Funktionen gebunden: aus vor dem Start, an bei aktivem Zustand.

### 4. Pilotensitz verschiebbar
- Der Pilotensitz sitzt auf einer Schiene und lässt sich vor und zurück schieben.
- Die Position wird gespeichert, sodass sie beim nächsten Besuch gleich bleibt.
- Der Sitz bewegt sich nur innerhalb der Schiene und stößt nicht an Wand oder Pult.

### 5. Overhead-Panel erreichbar
- Beim maximalen Hochschauen sieht man nur die erste Reihe des Overhead-Panels.
- Wenn der Spieler weiter nach oben schaut, rutscht der Pilotensitz ein Stück nach hinten.
- Die Kamera bleibt frei beweglich, und die Knöpfe des Overhead-Panels bleiben drückbar, auch in den oberen Reihen.
- Die Rückwärtsbewegung ist weich, kein harter Sprung.

### 6. Regale über dem Bett
- Die kleinen Regale oben links und rechts am Bett mit den Büchern schweben in der Luft.
- Befestigen: Halterung an die Wand setzen, Bücher auf die Regalfläche setzen.
- Keine Durchdringung, keine Schwebe.

### 7. Laser: Textur und Verzögerung
- Der Laserstrahl hinkt der Hand beim schnellen Drehen hinterher. Ursache finden (vermutlich Interpolation, Smoothing oder ein Node, der nicht an die Hand gekoppelt ist).
- Der Strahl muss direkt aus der Waffenmündung kommen, ohne Nachziehen.
- Neue Textur für den Strahl: leuchtend, weicher Kern, Glow passend zur Palette aus Nachtrag 4.
- Die Waffe selbst bekommt ebenfalls eine bessere Textur.

### 8. Laserauswahl-Menü
- Die Wörter im Menü werden durch klare Icons ersetzt, die zeigen, was der Strahl macht: Chronostrahl (Stein zurückdrehen) und Baumstrahl (Baum regenerieren).
- Icons verständlich ohne Beschriftung. Falls Text nötig bleibt, nur als kleine Ergänzung.
- Der Menühintergrund und die Strahl-Symbole werden schöner texturiert, im Stil aus Nachtrag 4.
- Im Bericht festhalten: Annahme, dass mit "Kronenstrahl" der Chronostrahl gemeint ist.

### Bericht
`vault/berichte/nachtrag-11.md` mit Status je Punkt (1 bis 8) und Commit-Hash, Ursache der Laser-Verzögerung und der schwebenden Regale, Annahmen (z. B. Chronostrahl statt Kronenstrahl), offenen Punkten und Vorschlägen. Eintrag in docs/assets-bedarf.md, falls Icons oder Texturen fehlen.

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
