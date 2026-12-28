---
name: 2026-12-28-begleiter-und-spielstand
description: Bericht zum zweiten Nachtrag von Phase D (Begleiter), zum Hinweis bei alten Spielständen und zur Lizenzliste
---

# Bericht: Begleiter, Spielstände und Lizenzliste

Datum: 28.12.2026
Plan: [[space-game-phase-d|Phase D: Steuerung und Begleiter]]
Vorheriger Bericht: [[2026-12-28-phase-h]]

**Stand:** Alle drei Punkte sind gebaut. An Abbau, Werkzeugen und Sauerstoff wurde nichts geändert.

## Was gebaut wurde
1. **Begleiter:** Er ist ausgeblendet, bis man Tab drückt, und erscheint dann links vom Körper über der linken Hand. Die Hand sitzt etwas weiter links als vorher, damit er den Hinweistext nicht verdeckt.
2. **Wegweisung:** E zeigt den Weg nur, wenn der Begleiter da ist und man kein Bauteil in der Hand hat. Als Bauteil zählen getragene Schiffsteile und Bauteile, die man gerade setzen will.
3. **Sprinten:** Sprintet man los, verschwindet die Spur, und die Hand geht von selbst herunter.
4. **Neue Sätze:** Die Voiceline mit „noch nie geflogen“ ist weg. Beim Abflug kommt dafür zufällig einer der drei neuen Sätze, alle mit Stimme.
5. **Alte Spielstände:** Jeder Spielstand trägt eine Versionsnummer, zurzeit 5. Lädt man einen älteren, erscheint ein Fenster. Vorher wird eine Kopie des alten Stands angelegt, dann passt das Spiel ihn an und lädt ihn.
6. **Nicht ladbare Spielstände:** Beschädigte Stände und solche aus einer neueren Version werden nicht geladen. Ein Fenster sagt das und nennt den Ort der Datei. Sie wird zur Seite gelegt und nicht gelöscht.
7. **Lizenzliste:** [[space-game-quellen]] gab es schon. Ergänzt sind Bibliotheken und Schrift, die Godot mitbringt, die Werkzeuge zum Vorbereiten der Dateien und eine Liste der selbst gemachten Dateien.

## Was ich selbst festgelegt habe
- Alte Spielstände werden angepasst und weitergespielt, statt sie abzulehnen.
- Die Hand geht beim Lossprinten auch dann herunter, wenn gerade keine Spur zu sehen ist. Tab während des Sprintens ruft den Begleiter trotzdem.
- Im Intro nach dem Absturz und beim Abflug ist der Begleiter wie bisher ohne Tab zu sehen, weil das Filmszenen sind.
- Der zweite Satz beim Abflug wartet, bis der neue erste zu Ende gesprochen ist.

## Was geprüft wurde
- Automatische Tests für jeden Punkt, dazu alle bisherigen Tests, im Projekt und mit den Spieldaten der Windows-Version.
- Spielstände der Versionen 1, 3 und 4, dazu sieben Arten kaputter oder zu neuer Dateien.
- Eine Spracherkennung hat die drei neuen Aufnahmen fast wörtlich verstanden.

**Nicht geprüft:** ein echter Windows-Rechner, und wie sich die Sätze anhören. Einen Mehrspielermodus gibt es noch nicht, deshalb ließ sich „für Mitspieler unsichtbar“ nicht ausprobieren.

## Offene Punkte (nicht entschieden)
- Ob der Begleiter in den beiden Filmszenen ohne Tab zu sehen sein soll

Verknüpft mit [[space-game-plan]], [[space-game-begleiter]] und [[space-game-quellen]].
