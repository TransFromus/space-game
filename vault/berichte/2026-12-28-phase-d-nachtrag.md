---
name: 2026-12-28-phase-d-nachtrag
description: Bericht zum Nachtrag von Phase D (Begleiter auf der Hand, Wegweisung, Abbauen mit der Maus, Tasten umbelegen)
---

# Bericht Phase D: Nachtrag

Datum: 28.12.2026
Plan: [[space-game-phase-d|Phase D: Steuerung und Begleiter]]
Vorheriger Bericht: [[2026-12-28-phase-e]]

**Stand:** Der Begleiter ist nur noch zu sehen, wenn man ihn ruft. Alle Tasten lassen sich ändern.

## Was gebaut wurde
1. **Begleiter ausgeblendet:** Normalerweise hört man ihn nur ab und zu.
2. **Tab hebt die linke Hand** (`skripte/linke_hand.gd`), und der Begleiter erscheint darüber. Er sagt, was als Nächstes hilft. Noch einmal Tab schickt ihn weg.
3. **E zeigt den Weg zum Raumschiff**, aber nur, solange der Begleiter da ist (`skripte/wegweiser.gd`). Eine Spur aus leuchtenden Punkten führt 25 Sekunden lang zum Schiff.
4. **Abbauen mit der linken Maustaste.** E ist nur noch zum Benutzen da, zum Beispiel für den Generator und das Schiff.
5. **Tasten umbelegen:** In den Einstellungen gibt es „Tasten ändern“. Ist eine Taste schon vergeben, tauschen die beiden. Alle Texte im Spiel zeigen immer die aktuelle Taste.

## Was geprüft wurde
- Die automatischen Tests sind durchgelaufen, auch für das Umbelegen und Speichern der Tasten.

## Offene Punkte (nicht entschieden)
- Der Begleiter ist ein echter Teil der Welt und könnte später auch für andere sichtbar sein. Multiplayer selbst ist nicht gebaut.
- Texturen des Begleiters sind laut Plan offen und bleiben unverändert.

Verknüpft mit [[space-game-begleiter]] und [[space-game-plan]].
