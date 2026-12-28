---
name: space-game-phase-k
description: 'Phase K im Entwicklungsplan des Weltraumspiels: Höhlen, Kohle, Kohleverdichter und Helm-Taschenlampen'
sources: [chat]
aliases: [Phase K, Höhlen, Kohleverdichter, Helm-Taschenlampen]
---

# Phase K: Höhlen, Kohle und Helmlampen

Geplant am 28.12.2026. Gebaut wird erst, wenn der große Lauf und die Fehlerliste abgearbeitet sind. Der große Lauf ist fertig, siehe [[grosser-lauf-bericht]].

## Arbeitsregeln
- Nicht nachfragen, offene Punkte kommen in den Bericht
- Git-Commit nach jeder Teilaufgabe
- Keine kostenpflichtigen Generierungen. Platzhalter einbauen und den Bedarf in `docs/assets-bedarf.md` festhalten

## 1. Höhlen und Untergrund
- Höhlen im Planeten, nicht nur an der Oberfläche. Eingänge sichtbar, Innenräume begehbar
- Eisen und Kohle kommen hauptsächlich in Höhlen vor, an der Oberfläche nur selten
- Einzelne Höhlen dürfen einen kleinen Unterwassersee haben. Die Höhlen dürfen klein sein
- Beim Eintritt in eine Höhle ändert sich die Beleuchtung, es gibt weniger Tageslicht
- Generierung vorerst einfach halten: Höhlen als eigene Szenen oder Räume, die im Planeten platziert werden. Wie die Platzierung zufällig gesteuert wird, steht im Bericht

## 2. Kohle und Generator
- Kohle wird fast ausschließlich als Brennstoff für den Generator genutzt
- Wenn Kohle im Generator liegt, läuft er
- Die Holz-Regel bleibt für die Station mit Holz bestehen, wie in [[space-game-phase-i|Phase I]] festgelegt, es sei denn, das passt nicht zusammen. Die Entscheidung steht im Bericht

## 3. Kohleverdichter (neues Produktionsgebäude)
- Das Gebäude nimmt Kohle entgegen und verdichtet sie
- Verdichtete Kohle hält im Generator doppelt so lange wie normale Kohle
- Bedienung über die rechte Maustaste, wie bei den anderen Gebäuden
- Eigenes Upgrade-Verhalten nach dem Bau, wie bei den anderen Gebäuden

## 4. Helm-Taschenlampen (neues Helm-Upgrade)
- Zwei Leuchten am Helm: eine links, eine rechts
- Ein- und Ausschalten über eine Taste, die der Spieler frei belegen kann. Der Standard steht mit Begründung im Bericht
- Beide Leuchten gemeinsam oder einzeln schaltbar, die Entscheidung steht im Bericht
- Das Helm-Upgrade ist nur verfügbar, wenn das Upgrade gebaut oder hergestellt wurde
- Lichtquellen sparsam einsetzen, damit die Performance nicht leidet

## 5. Bericht
- `vault/berichte/nachtrag-hoehlen-kohle-helm.md` mit Status, offenen Punkten und Entscheidungen. Er ist schon angelegt: [[nachtrag-hoehlen-kohle-helm]]

Zurück zum Plan: [[space-game-plan]]
