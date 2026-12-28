---
name: space-game-phase-k
description: 'Phase K im Entwicklungsplan des Weltraumspiels: Höhlen, Kohle, Kohleverdichter und Helm-Taschenlampen'
sources: [chat]
aliases: [Phase K, Höhlen, Kohleverdichter, Helm-Taschenlampen]
---

# Phase K: Höhlen, Kohle und Helmlampen

Fertig am 28.12.2026, siehe [[nachtrag-hoehlen-kohle-helm|Bericht]].

Zuerst war sie für die Zeit nach dem großen Lauf und der Fehlerliste geplant. Dann hat Timon entschieden: Sie kommt als Nachtrag zuerst, vor allen übrigen Phasen (28.12.2026).

## Arbeitsregeln
- Nicht nachfragen, offene Punkte kommen in den Bericht
- Git-Commit nach jeder Teilaufgabe, mit Phasenname
- Keine kostenpflichtigen Generierungen. Platzhalter und Bedarf stehen in `docs/assets-bedarf.md`
- Vor dem Start prüfen, dass das Projekt ohne Fehler läuft

## 1. Höhlen und Untergrund
- Höhlen im Planeten, nicht nur an der Oberfläche. Eingänge sind sichtbar, Innenräume begehbar
- Eisen und Kohle kommen hauptsächlich in Höhlen vor, an der Oberfläche nur selten
- Einzelne Höhlen dürfen einen kleinen Unterwassersee haben. Höhlen dürfen klein sein
- Im Höhleninneren ist es dunkler, die Beleuchtung ändert sich entsprechend
- Platzierung zunächst einfach halten: Höhlen als eigene Räume, die im Planeten platziert werden. Die Zufallsregel steht im Bericht

## 2. Kohle und Generator
- Kohle wird fast ausschließlich als Brennstoff für den Generator genutzt
- Liegt Kohle im Generator, läuft er
- Wie das zur Holz-Regel der Station aus [[space-game-phase-i|Phase I]] passt, steht im Bericht

## 3. Kohleverdichter (neues Produktionsgebäude)
- Nimmt Kohle entgegen und verdichtet sie
- Verdichtete Kohle hält im Generator doppelt so lange wie normale Kohle
- Bedienung über die rechte Maustaste, wie bei den anderen Gebäuden
- Upgrades erst nach dem Bau, wie bei den anderen Gebäuden

## 4. Helm-Taschenlampen (neues Helm-Upgrade)
- Zwei Leuchten am Helm: eine links, eine rechts
- Ein- und Ausschalten über eine frei belegbare Taste, Standard ist L
- Die Taste erscheint in den Einstellungen unter den anderen Tasten, mit Neubelegung
- Das Upgrade ist nur verfügbar, wenn es gebaut oder hergestellt wurde
- Lichtquellen sparsam einsetzen, damit die Performance nicht leidet
- Ob beide Leuchten gemeinsam oder einzeln schalten, steht im Bericht

## 5. Bericht
- [[nachtrag-hoehlen-kohle-helm]] mit Status je Teilaufgabe, Commit-Hash, offenen Punkten und Entscheidungen

Zurück zum Plan: [[space-game-plan]]
