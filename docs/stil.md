# Stil

So soll das Spiel aussehen: einheitlich, ruhig und klar. Jede neue Fläche, jedes Modell und jedes Bild hält sich an diese Regeln.

## Farbpalette
Es gibt fünf Farben. Erlaubt sind außerdem hellere, dunklere und durchsichtige Stufen davon. Im Programm stehen sie in `spiel/skripte/farben.gd`.

| Name | Farbe | Wofür |
| --- | --- | --- |
| Tinte | `#1B2430` | Fenster, leere Leisten, Umrandung von Schrift |
| Papier | `#EFE9DC` | Schrift, helle Flächen |
| Signal | `#D9532C` | Raumschiff, Leben, Warnungen, alles Gewählte |
| Luft | `#5BA7C7` | Sauerstoff, Kuppeln, Wegweiser, Begleiter |
| Moos | `#7A9E4B` | Geht, ist frei, ist fertig |

Naturfarben (Gras, Holz, Stein, Sand, Wasser) sind gedeckt und passen dazu. Leuchtende Neonfarben und lila Schimmer gibt es nicht. Die Strahlen der Laser behalten ihre eigenen Farben, weil man sie daran erkennt.

## Licht
- Eine Sonne, leicht warm, mit Schatten.
- Ein kühles Fülllicht von der Gegenseite, viel schwächer und ohne Schatten.
- Kein Leuchten um helle Stellen (Glow).

## Himmel und Nebel pro Planet
Alle Planeten benutzen dieselbe Szene `spiel/szenen/umgebung.tscn`. Die Werte stehen für jeden Planeten in einer eigenen Datei in `spiel/planeten/`. In Godot kann man sie anklicken und rechts im Inspektor ändern.

| Planet | Himmel oben | Horizont | Nebel | Dichte |
| --- | --- | --- | --- | --- |
| Erster Planet (`planet_1.tres`) | `#3F6F9C` | `#B4CCD4` | `#A9C0C9` | 0,0022 |
| DLC-Planeten | noch offen | noch offen | noch offen | noch offen |

Ein neuer Planet braucht: eine Kopie von `planet_1.tres` und den Pfad dazu bei `stil` in `spiel/skripte/planeten.gd`.

## Materialien
- Matt: Rauheit mindestens 0,85, kein Metall, keine Glanzpunkte. Das gilt auch für Wasser.
- Keine Verläufe auf Texturen. Der Himmel ist die einzige Ausnahme.
- Eine Farbe pro Fläche, kantige Formen.
- Nichts leuchtet von selbst, außer Lampen, Bildschirme, Triebwerke, Lichtstrahlen über Schiffsteilen und Laser.

## Bedienelemente
- Alle Knöpfe, Balken, Fenster und Schriften kommen aus `spiel/oberflaeche.tres`. Einzelne Szenen legen keine eigenen Farben oder Schriftgrößen fest.
- Flache Flächen, dünner Rand, Ecken mit 3 Bildpunkten Rundung. Keine Schatten, keine Verläufe.
- Schriftgrößen: Großtitel 56, Titel 26, Überschrift 19, Anzeige 18, normal 16, kleine Anzeige 15, klein 13, winzig 11.
- Leben und Sauerstoff: rechteckige Leiste mit dunklem Rand und einem Strich bei jedem Viertel. Leben ist die dickere in Signal, Sauerstoff die dünnere in Luft.
- Verletzt: ein einfarbiger Rahmen um das Bild, der mit jeder Wunde deutlicher wird.

## Nach einer Änderung
1. Farbe geändert: `spiel/szenen/werkzeuge/thema.tscn` in Godot öffnen und F6 drücken. Das baut `oberflaeche.tres` neu.
2. Modell oder Farbe geändert: `spiel/szenen/werkzeuge/vorschaubilder.tscn` öffnen und F6 drücken. Das rendert alle Vorschaubilder neu.
