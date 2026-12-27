---
name: space-game-steam
description: Vorbereitung für Steam mit Seitentext, Preis, Trailerplan und Schritten bis zur Veröffentlichung
sources: [chat]
aliases: [Steam, Steam-Seite, Veröffentlichung]
---

Entwurf von Claude, noch nicht von Timon bestätigt. Gehört zu [[space-game]] und [[space-game-plan]].

## Was nur Timon machen kann
1. Bei [Steam Direct](https://partner.steamgames.com/steamdirect) anmelden. Steam will dafür Ausweis-, Bank- und Steuerangaben.
2. Die Gebühr von 100 US-Dollar pro Spiel bezahlen. Man bekommt sie nur angerechnet, wenn das Spiel mindestens 1.000 US-Dollar bereinigten Umsatz macht ([Quelle](https://partner.steamgames.com/doc/gettingstarted/appfee)).
3. Vorher klären, was beim Verkaufen in Deutschland nötig ist, zum Beispiel Gewerbe und Steuern.

## Zeitplan
- Nach dem Bezahlen dauert es mindestens 30 Tage, bis das erste Spiel erscheinen darf.
- Die Seite muss vorher mindestens zwei Wochen als „Demnächst“ sichtbar sein.
- Die Prüfung der Seite dauert meist 3 bis 5 Werktage, das Spiel selbst wird danach auch geprüft ([Quelle](https://partner.steamgames.com/doc/store/releasing)).

## Vor der Veröffentlichung zu entscheiden
- [ ] Endgültiger Name des Spiels. „Space Game“ ist sehr allgemein und auf Steam kaum zu finden.
- [ ] Eigener Name für den Begleiter ([[space-game-begleiter]])
- [ ] Preis

## Preisvorschlag
4,99 Euro. Das passt zu „eher unter 10 Euro“ und zur jetzigen Spielzeit. Sie ist bisher deutlich kürzer als die geplanten 3 bis 4 Stunden (geschätzt, nicht gemessen).

## Kurzbeschreibung (Entwurf)
> Gestrandet auf winzigen Inseln im All, das Schiff in Einzelteilen und nur ein vorlauter kleiner Begleiter zum Reden. Sammle Rohstoffe, baue Generatoren und Drohnen, achte auf deinen Sauerstoff und mach dein Raumschiff wieder flott.

## Lange Beschreibung (Entwurf)
> Dein Schiff ist abgestürzt. Sechs Teile fehlen, die Luft ist knapp, und dein Begleiter findet das alles ziemlich unterhaltsam.
>
> - **Sammeln und bauen:** Aus Holz und Stein werden Werkzeuge, Generatoren und eine Basis.
> - **Luft holen:** Je weiter du dich vom Schiff entfernst, desto schneller geht dir der Sauerstoff aus.
> - **Arbeiten lassen:** Drohnen sammeln für dich, während du die nächsten Verbesserungen planst.
> - **Erkunden:** Orange Lichtstrahlen zeigen dir, wo die verlorenen Schiffsteile liegen.
> - **Nicht allein:** Dein Begleiter kommentiert alles. Fast alles davon meint er nicht so.

## Schlagwörter
Survival, Basenbau, Ego-Perspektive, Low Poly, Weltraum, Erkundung, Crafting, Einzelspieler, Lustig, Indie

## Bilder
- Fünf Bilder aus dem Spiel in 1920 x 1080 liegen im Repository unter `steam/screenshots/`. Steam verlangt mindestens fünf.
- Es fehlen noch die Titelgrafiken. Sie brauchen den endgültigen Namen: 920 x 430, 462 x 174, 1232 x 706 und 748 x 896 Pixel ([Quelle](https://partner.steamgames.com/doc/store/assets/standard)).

## Trailerplan (etwa 45 Sekunden)
1. 0 bis 5 s: Blick auf das Wrack und den Planeten, der Begleiter sagt: „Oh, du lebst!“
2. 5 bis 15 s: Holz und Steine sammeln, Axt bauen
3. 15 bis 25 s: Generator geht an, die blaue Kuppel erscheint, eine Basis entsteht
4. 25 bis 32 s: Drohnen fliegen, die Zahlen steigen
5. 32 bis 40 s: Orange Lichtstrahlen, ein Schiffsteil wird zurückgetragen, der Sauerstoff wird rot
6. 40 bis 45 s: Das Schiff hebt ab, Schnitt auf den Spielnamen

Das Ende nur kurz andeuten. Aufnehmen kann man den Trailer am PC mit OBS Studio.

## Angabe zu KI
Steam fragt danach, ob Inhalte, die Spieler sehen oder hören, mit KI entstanden sind. Dazu zählen Bilder, Ton, Texte und Übersetzungen ([Bericht](https://www.gamingonlinux.com/2026/01/valve-tweak-steam-ai-disclosure-form-for-developers-to-clarify-its-for-content-consumed-by-players)). Bei diesem Spiel trifft das zu. Entwurf für die Angabe:

> Der Code, die Texte des Begleiters, die einfachen 3D-Modelle sowie die Töne und die Musik wurden mit Hilfe des KI-Assistenten Claude erstellt. Während des Spielens wird nichts durch KI erzeugt.

## Multiplayer später
Das Spiel steht unter GPL 3, Steams eigene Programmbibliothek ist aber nicht frei. Vor dem Einbau von GodotSteam muss man klären, ob die Lizenz eine Ausnahme dafür braucht.
