---
name: space-game-nachtrag-4
description: 'Nachtrag 4 zum Weltraumspiel: das ganze Spiel auf den Look der Referenz umstellen'
sources: [chat]
aliases: [Nachtrag 4, Stilumstellung, Referenz-Stil]
---

# Nachtrag 4: Stilumstellung auf die Referenz

Fertig am 29.12.2026, siehe [[nachtrag-4-stil|Bericht]]. Er kam vor den übrigen Nachträgen dran.

Das Bild `docs/referenz/stil-referenz.png` und Nachtrag 2 mit den Farbslots sind noch nicht angekommen, siehe [[space-game-offene-punkte]].

## Arbeitsregeln
- Nicht nachfragen, offene Punkte kommen in den Bericht
- Git-Commit nach jeder Teilaufgabe, mit Phasenname
- Vor dem Start prüfen, dass das Projekt ohne Fehler läuft
- Die Referenz ist nur eine Vorlage für den Look. Sie darf nicht als Textur oder Himmel ins Spiel
- Keine kostenpflichtigen Generierungen

## Ziel
Das gesamte Spiel soll wie die Referenz aussehen: stilisiertes Low Poly mit weichen Pastellfarben und warmem Sonnenuntergang.

## 1. Stilguide `docs/stil.md`
- Himmel Pfirsich bis Rosa, nach oben heller. Sonne warmes Orange, tief am Horizont
- Meer blaugrün bis türkis mit hellen Schaumkanten. Sand warmes Beige bis Hellbraun
- Wrack und Metall dunkles Grau mit leichten Blau-Tönen. Astronautenanzug Weiß mit wenigen Farbakzenten
- Licht: eine tief stehende warme Sonne, weiches Fülllicht, lange weiche Schatten, Dunst am Horizont
- Formen: facettierte Felsen und Wolken, schwebend oder am Boden. Flache Schattierung, keine harten Glanzlichter

## 2. Eine Umgebung für alles
- Eine Umgebungsressource für alle Planeten und Szenen: Himmelsfarbe, Sonnenfarbe, Nebel, Umgebungslicht
- Pro Planet werden nur die Farbwerte geändert, nicht die Szene

## 3. Gelände und Objekte
- Sand und Felsen facettiert, einheitliche Farbe
- Meer mit einfachem Wellen-Shader, Schaum an der Küste
- Wrack und Schiffsteile: dunkles Metall mit matten Flächen
- Astronautenmodelle und Begleiter: weißer Anzug, Farbakzente über die Farbslots aus Nachtrag 2
- Bäume, Steine und Erze: gleiche Formsprache, weiche Farben, Erze leicht hervorgehoben

## 4. Bedienelemente
- Hintergründe in gedämpftem Blau-Grau oder Creme, Akzente in Orange und Türkis
- Lebens- und Sauerstoffleiste in den Farben der Palette, gut lesbar auf hellem Himmel
- Vorschaubilder neu rendern

## 5. Leistung
- 60 Bilder pro Sekunde auf einer RTX 2060 bei mittleren Einstellungen, mit dem Profiler prüfen

## 6. Lizenz
- Die Referenz ist ein KI-Bild. Vor dem Verkauf muss die kommerzielle Nutzbarkeit der generierten Assets geklärt werden, Eintrag in `docs/assets-bedarf.md`

## Tests
- Vergleichsbild: Strandszene im Spiel neben der Referenz, `docs/referenz/vergleich-ingame.png`
- Startbildschirm, Schiffsinnenraum und Planetenoberfläche prüfen

Verknüpft mit [[space-game-plan]] und [[space-game-entscheidungen]].
