---
name: kleiderschrank-editor
description: Bericht zum Charakter-Editor im Kleiderschrank, zum neuen Raumanzug und zu den Flecken an Möbeln und Wänden
---

# Bericht: Charakter-Editor im Kleiderschrank

Datum: 29.12.2026
Auftrag: Timons Nachricht vom 29.12.2026, siehe [[space-game-phase-i]]
Vorheriger Bericht: [[nachtrag-4-stil]]

**Stand:** Macht man den Kleiderschrank mit E auf, öffnet sich ein Bildschirm, in dem man Raumanzug, Helm und Begleiter gestaltet. Das geht in der Lobby und im Schiff auf dem Planeten.

**Dein Spielstand passt weiter.** Das Aussehen liegt in einer eigenen Datei und gilt für alle Spielstände.

## 1. Was neu ist

| Thema | Vorher | Jetzt |
| --- | --- | --- |
| Kleiderschrank | ging nur auf und zu | öffnet den Charakter-Editor |
| Anzug im Schrank | lose Klötze | derselbe Raumanzug, den die Figur trägt, auf einem Bügel und in den gewählten Farben |
| Schranktüren innen | dunkle Flecken | gleichmäßig hell |
| Wände, Kisten, Küche, Cockpit, Geräte | leichte Flecken und Zacken | glatt |
| Rohre an der Wand | liefen sichtbar durch den Schrank | enden an seiner Seite |

## 2. Was man einstellen kann
- **Helm:** Kugel, Panorama oder Kamm
- **Raumanzug:** Anzug, Handschuhe und Stiefel, Streifen (je 12 Farben), Visier (8 Farben)
- **Begleiter:** Körper, Ring und Augen (je 12 Farben)
- **Fertig zusammengestellt:** Standard, Rettung, Nachtflug, Wald, Bonbon oder zufällig

Die Figur links dreht man mit der Maus. Die Farben sieht man danach überall: an den eigenen Händen, am Begleiter, im Inventar und am Anzug im Schrank.

## 3. Woher die Flecken kamen
Das Licht im Schiff ist in die Modelle eingerechnet. Für die Schranktüren war es bei geschlossenem Schrank gerechnet, innen also fast im Dunkeln. Jetzt gilt für innen der offene Schrank und für außen der geschlossene.

Die leichteren Flecken an anderen Möbeln und Wänden hatten eine zweite Ursache: Jeder Punkt bekam ein zufällig etwas anderes Licht. Das ist behoben, und das ganze Schiff und alle Geräte sind neu gerechnet. Das Muster aus Kratzern und Wischspuren ist jetzt fast unsichtbar.

## 4. Entscheidungen, die du ändern kannst
Eine Beschreibung des Editors gab es nicht, Nachtrag 2 fehlt weiter. Deshalb sind das Vorschläge:

| Entscheidung | Warum |
| --- | --- |
| Sieben Teile, 12 und 8 Farben | Passen zu den Pastellfarben des Spiels. Neue Farben sind eine Zeile in `spiel/skripte/kleidung.gd` |
| Drei Helme | Damit sich mehr ändert als nur Farben |
| Alles ist kostenlos und von Anfang an da | Skins für Echtgeld sind erst für später vorgesehen und nicht gebaut |
| Das Aussehen gilt für alle Spielstände | In der Lobby ist noch kein Spielstand geladen |
| Bilder der Verbesserungen zeigen immer den weißen Anzug | Es sind fertige Bilder |

## 5. Was geprüft wurde
| Bereich | Ergebnis |
| --- | --- |
| Editor | Mit echten Maus- und Tasteneingaben in der Lobby und auf dem Planeten bedient: öffnen, Farbe und Helm wählen, drehen, mit Esc und E schließen, speichern und wieder laden |
| Esc | Schließt nur das Fenster. Das Pausenmenü geht dabei nicht mit auf |
| Spielregeln | 40 Testprogramme mit der fertigen Windows-Datei. 38 liefen sofort ohne Fehler. Eines meldete einen bekannten Zufallsfehler, eines wartete zu kurz auf einen Spruch des Begleiters. Diese Wartezeit im Test ist verlängert, danach liefen beide ohne Fehler |
| Aussehen | Schrank, Lager, Gang, Küche und Cockpit mit demselben Renderer angesehen wie auf einem Spielerechner |
| Modelle | Keine Flächen, die flackern würden |

**Nicht geprüft:** die Bildrate auf deiner RTX 2060.

## 6. Offene Punkte
1. **Nachtrag 2:** Welche Teile und Farben soll es geben? Dann passe ich die Auswahl an.
2. **Mehr als Kleidung?** Zum Beispiel Körperform, Gesicht oder Name. Zurzeit trägt die Figur immer einen Helm.
3. **Namen** der drei Helme und der fertigen Zusammenstellungen.

Es wurde nichts Kostenpflichtiges erzeugt.

Verknüpft mit [[space-game-plan]], [[space-game-offene-punkte]] und [[space-game-phase-i]].
