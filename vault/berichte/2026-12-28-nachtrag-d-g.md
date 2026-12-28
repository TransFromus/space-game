---
name: 2026-12-28-nachtrag-d-g
description: Bericht zum Nachtrag für Phase D und G (Hand beim Sprinten, Lagergerät, alte Spielstände, Entwickler-Taste)
---

# Bericht Nachtrag Phase D und G: Testfeedback

Datum: 28.12.2026
Plan: [[space-game-phase-d|Phase D]] und [[space-game-phase-g|Phase G]]
Vorheriger Bericht: [[2026-12-28-begleiter-und-spielstand]]

**Stand:** Der Nachtrag ist gebaut und wartet auf Timons Test.

## Was gebaut wurde
1. **Hand beim Sprinten:** Zeigt der Begleiter den Weg zum Schiff und man sprintet los, geht die Hand herunter und der Weg verschwindet. Das war schon im letzten Nachtrag gebaut und wurde noch einmal geprüft.
2. **Lagergerät** (`skripte/lager.gd`): Das Lager ist jetzt ein eigenes Gerät und steht im Baumenü. Rechtsklick öffnet es, E nicht mehr. Im Fenster schiebt man das Material mit der Maus hinein.
3. **Alte Spielstände:** Der Spielstand hat jetzt die Versionsnummer 6. Bei älteren Ständen kommt ein Hinweis, vorher legt das Spiel eine Kopie an.
4. **Entwickler-Taste:** F10 gibt von allen Rohstoffen 50, also Holz, Stein und Eisen. Im Spiel steht davon nichts, nur in [[space-game-entwickler]].

## Was ich selbst festgelegt habe
- Das Lager kostet 30 Holz und 20 Stein, und es gibt nur eines.
- In der Nähe des Lagers zählt sein Inhalt beim Bauen mit.
- Ein Lager mit Inhalt lässt sich nicht abreißen.
- In alten Ständen steht das Lagergerät neben dem Raumschiff. Darin liegt auch das Material, das die alten Drohnen gekostet haben, und das von Bauteilen, die jetzt im größeren Schiff stecken würden.

## Was geprüft wurde
- Ein Testprogramm hat das Lager gebaut, mit Rechtsklick geöffnet, gefüllt, gespeichert und wieder geladen.
- Spielstände der Versionen 1, 3 und 4 wurden geladen, dazu mehrere absichtlich kaputte.

Nicht geprüft: ein echter Windows-PC.

## Offene Punkte (nicht entschieden)
- Die Taste für den Entwickler-Cheat, F10 ist nur der Vorschlag
- Ob es bei einem Lager bleibt
- Spielstände nach Änderungen: Bis dahin gilt die Versionsnummer mit Hinweis

Verknüpft mit [[space-game-plan]] und [[space-game-phase-i]].
