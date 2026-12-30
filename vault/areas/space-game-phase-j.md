---
name: space-game-phase-j
description: 'Phase J im Entwicklungsplan des Weltraumspiels: Look und Sound'
sources: [chat]
aliases: [Phase J, Look und Sound]
---

# Phase J: Look und Sound

Ziel: Das Spiel soll nicht nach generiertem Billig-Look aussehen. Alles wird einheitlich, mit klarer Farbpalette, ruhiger Beleuchtung und sauberen UI-Elementen. Keine Effekte, die nach Standard-KI-Bildern aussehen.

[[space-game-phase-i|Phase I]] (Drohnen, Laser, Zeit-Werkzeug) bleibt getrennt und wird nicht angefasst.

## 1. Audio-Busse einrichten
- Busse: Master, Musik, Sprache_Computer, Sprache_Begleiter, Effekte
- Lautstärke-Regler im Einstellungsmenü für jeden Bus (Musik, Sprache, Effekte)
- Fehlt eine Audiodatei, läuft das Spiel normal weiter, ohne Absturz und ohne Warnung im Spiel

## 2. Cockpit-Computerstimme
- Ereignisse: Schiff-Status, Sauerstoff niedrig, Lebensenergie niedrig, Teil gefunden, Teil eingebaut, Wegweisung aktiv
- Dateien liegen unter `res://assets/audio/voice/computer/<ereignis>.mp3`
- Abspielen über einen eigenen AudioStreamPlayer auf dem Bus Sprache_Computer. Gleiche Zeile nicht doppelt starten, wenn sie schon läuft

## 3. Geiststimme (Begleiter)
- Eigener Bus Sprache_Begleiter, getrennt von der Computerstimme
- Dateien unter `res://assets/audio/voice/geist_a/<schluessel>.mp3`
- Die Zeilen stehen in [[space-game-begleiter]]. Die Zeile „noch nie geflogen“ wird nicht mehr verwendet, bis ein Ersatz da ist
- Die Stimme ist eine eigene Stimme. Sie soll nicht wie ein echter Sprecher klingen. Kein Versuch, eine bestehende Figurenstimme nachzuahmen

## 4. Musik
- Tracks unter `res://assets/audio/music/`. Ein Track pro Zustand: Erkundung, Bau, Gefahr (niedriger Sauerstoff), Ruhe am Schiff
- Schleife, Überblendung zwischen Zuständen in etwa 2 Sekunden
- Fehlt ein Track, bleibt die Stille

## 5. Einheitlicher Look
- Datei `docs/stil.md` mit: Farbpalette mit höchstens 5 Farben, Licht (eine Sonne, ein kühles Fülllicht), Nebel und Himmelsfarbe pro Planet, Regeln für Materialien (matt, keine Glanzeffekte, keine Verläufe auf Texturen)
- Eine WorldEnvironment-Szene, die alle Planeten verwendet. Nebel und Farben kommen aus einer Ressource, nicht aus Einzelszenen
- Ein Theme-Resource für alle UI-Elemente (Schaltflächen, Balken, Panels, Schriftgrößen). Standard-Grau ersetzen
- Die Lebens- und Sauerstoffleiste bekommt eine klare Form und die gleiche Palette wie der Rest

## 6. Vorschau-Bilder für Bau und Upgrades
- Keine KI-Bilder dafür. Die Vorschau wird im Spiel gerendert: ein SubViewport mit dem echten 3D-Modell, feste Kamera, feste Beleuchtung, als Bild gespeichert unter `res://assets/ui/vorschau/<bauteil>.png`
- Ein Skript oder Werkzeug, das diese Bilder neu erzeugt, damit sie nach Stiländerungen aktualisiert werden können

## 7. Platz für KI-Assets
- Ordner `res://assets/ai/`. Für jede Datei dort eine Zeile in `res://assets/LIZENZ.md`: Dateiname, Werkzeug (ElevenLabs oder Higgsfield), Tarif, Datum, kommerzielle Nutzung erlaubt ja oder nein
- Eine Datei ohne Eintrag wird nicht eingebunden

## 8. Bericht
- Bericht in `vault/berichte/phase-j-look-und-sound.md` mit: geänderten Dateien, offenen Stellen, welche Assets fehlen, wie man es testet
- Keine Eigenbau-Stimmen oder Musik ohne Lizenzprüfung

Reihenfolge: 1 Busse, 3 Geiststimme-Anbindung, 2 Cockpit-Anbindung, 6 Vorschau-Renderer, 5 Stil und Theme, 4 Musik. Nach jedem Punkt kurz testen und im Bericht festhalten.

Zurück zum Plan: [[space-game-plan]]
