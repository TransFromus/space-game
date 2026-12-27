---
name: space-game-plan
description: Entwicklungsplan für das Weltraumspiel in den Phasen A bis F, plus Vorgaben für Claude Code und Berichte
sources: [chat]
aliases: [Entwicklungsplan Weltraumspiel, Space Game Plan]
---

- Der Plan liegt im Vault, Claude Code liest ihn und arbeitet ihn Phase für Phase in dieser Reihenfolge ab
- Nach jeder Phase schreibt Claude Code einen Bericht in den Ordner `vault/berichte/`, mit Datum und Links zu den betroffenen Notizen
- Die fünf Etappen von vorher sind fertig, siehe [[2026-12-27-etappe-5]]

## Phase A: Grafik und Sound
- Die groben Blöcke durch gutes Low Poly ersetzen
- Die Erde braucht Gras, Bodentextur, Wälder und Flüsse
- Die Sounds ersetzen
- Nur lizenzfreie Assets und Libraries, weil das Spiel verkauft werden soll
- Liste aller Quellen und Lizenzen: [[space-game-quellen]]

## Phase B: Erster Planet
- Erdähnlich, mit echtem Gelände statt der Blockscheibe mit Inseln
- Die Bewegung muss flüssig sein, man darf nicht bei jedem Schritt springen müssen
- Stufen und Hänge sollen automatisch funktionieren

## Phase C: Intro
- Kurze Cutscene im Weltraum: Fehlfunktion, Absturz auf dem Planeten
- Fehlfunktion und Backstory sind noch offen, dafür stehen Platzhalter
- Beim Absturz scannt der Begleiter das Schiff und zeigt eine Liste der Teile, die man finden muss

## Phase D: Steuerung und Begleiter
- Das Bau- und Upgrade-Menü liegt auf Q
- Mit Tab ruft man den Begleiter, er kommt ins Bild und spricht mit dem Spieler
- Im normalen Spiel schwebt er weiter weg, nicht im Gesicht
- Zufällige Kommentare kommen deutlich seltener, und der seltsame Sound fällt weg
- Sprachausgabe: eine lizenzfreie Text-to-Speech-Option prüfen, die unter Windows läuft und offline funktioniert. Die Auswahl steht im Bericht

## Phase E: Rohstoffe
- Am Anfang gibt es nur Holz und Stein
- Später hat jeder Planet andere Rohstoffe
- Eine Minimap gibt es nicht

## Phase F: Steam
Für Steam wird nichts vorbereitet, bevor Phase A bis E fertig und getestet sind. Das ist ausdrücklich so gewollt.

## Offene Punkte
Dazu trifft Claude Code keine Entscheidung, sondern markiert sie im Bericht:
- Anzahl der Planeten am Anfang (1 bis 3)
- Ob andere Planeten am Himmel zu sehen sind
- Art der Fehlfunktion und Backstory der Cutscene

Verknüpft mit [[space-game]], [[space-game-begleiter]] und [[space-game-spieler]].
