# Stil

So soll das Spiel aussehen: einheitlich, ruhig und klar. Jede neue Fläche, jedes Modell und jedes Bild hält sich an diese Regeln.

## Die Stilentscheidung
Low-Poly bleibt, aber alles kommt aus einer Hand. Früher stammten die Modelle aus mehreren fertigen Paketen und passten nicht zusammen: verschiedene Farben, verschiedene Feinheit, glatte Flächen neben kantigen. Das wirkte billig. Jetzt entstehen alle Modelle aus eigenen Skripten nach denselben Regeln:

- **Kanten sind gebrochen.** Jede harte Kante hat eine schmale Schräge, die etwas heller ist, als wäre die Farbe dort abgegriffen. Daran erkennt das Auge ein gebautes Ding statt eines Grundkörpers.
- **Licht ist eingerechnet.** In Ecken, unter Möbeln und zwischen Rohren ist es dunkler. Im Schiff ist auch das Licht der Lampen schon in den Modellen enthalten.
- **Materialien sind abgenutzt**, aber matt: Kratzer, Wischspuren und Schmutz in den Ecken statt Glanz.
- **Pflanzen haben echte Blätter.** Keine Kugeln auf Stöcken.

## Farbpalette
Es gibt fünf Farben. Erlaubt sind außerdem hellere, dunklere und durchsichtige Stufen davon. Im Programm stehen sie in `spiel/skripte/farben.gd`.

| Name | Farbe | Wofür |
| --- | --- | --- |
| Tinte | `#1B2430` | Fenster, leere Leisten, Umrandung von Schrift, Fugen und Rahmen an Geräten |
| Papier | `#EFE9DC` | Schrift, helle Flächen, Verkleidung von Schiff und Geräten |
| Signal | `#D9532C` | Raumschiff, Leben, Warnungen, alles Gewählte, Griffe und Türrahmen |
| Luft | `#5BA7C7` | Sauerstoff, Kuppeln, Wegweiser, Begleiter, Bildschirme |
| Moos | `#7A9E4B` | Geht, ist frei, ist fertig, Polster und Küche |

Naturfarben (Gras, Holz, Stein, Sand, Wasser) sind gedeckt und passen dazu. Leuchtende Neonfarben und lila Schimmer gibt es nicht. Die Strahlen der Laser behalten ihre eigenen Farben, weil man sie daran erkennt.

## Licht
- Eine Sonne, leicht warm, mit Schatten.
- Ein kühles Fülllicht von der Gegenseite, viel schwächer und ohne Schatten.
- Kein Leuchten um helle Stellen (Glow).
- Im Schiff und an den Geräten ist das Lampenlicht eingerechnet. Echte Lichter gibt es drinnen nur für das, was sich bewegt: Figur, Hände, Türen.
- Ein Gerät, das aus ist, hat dunkle Lampen und dunkle Bildschirme.
- In Höhlen scheinen Sonne und Fülllicht nicht. Das Tageslicht vom Eingang ist in den Fels eingerechnet, echte Lichter sind nur die zwei Helmlampen.

## Himmel und Nebel pro Planet
Alle Planeten benutzen dieselbe Szene `spiel/szenen/umgebung.tscn`. Die Werte stehen für jeden Planeten in einer eigenen Datei in `spiel/planeten/`. In Godot kann man sie anklicken und rechts im Inspektor ändern.

| Planet | Himmel oben | Horizont | Nebel | Dichte |
| --- | --- | --- | --- | --- |
| Erster Planet (`planet_1.tres`) | `#2F67A0` | `#B4D0DE` | `#A4C0D2` | 0,0014 |
| DLC-Planeten | noch offen | noch offen | noch offen | noch offen |

Ein neuer Planet braucht: eine Kopie von `planet_1.tres` und den Pfad dazu bei `stil` in `spiel/skripte/planeten.gd`.

## Materialien
Es gibt nur fünf Materialien für alle Modelle, in `spiel/szenen/material/` und `spiel/shader/`:

| Material | Für | Besonderheit |
| --- | --- | --- |
| Lack (`lack`) | Schiff, Geräte, Fahrzeug, Drohne, Werkzeuge, Bauteile, Raumanzug | abgegriffene Kanten, Kratzer, Schmutz in den Ecken, eingerechnetes Licht |
| Glas (`glas`) | Fenster, Tanks | leicht getönt, keine Spiegelung |
| Natur (`natur`) | Bäume, Pflanzen, Steine, Erz | Blätter bewegen sich im Wind und lassen Sonne durch, verunreinigt gibt es braune Flecken |
| Höhle (`hoehle`) | Fels der Höhlen, Felsentor am Eingang. Der See darin hat `hoehlenwasser` | große ebene Flächen mit hellen Graten, eingerechnetes Tageslicht |
| Boden, Gras, Wasser | der Planet selbst | eine Farbe pro Untergrund, dazu ein graues Muster für kleine Unebenheiten, keine farbigen Fotos |

- Matt: Rauheit mindestens 0,85, kein Metall, keine Glanzpunkte. Das gilt auch für Wasser.
- Keine Verläufe auf Texturen. Der Himmel ist die einzige Ausnahme.
- Nichts leuchtet von selbst, außer Lampen, Bildschirme, Triebwerke, Feuer, Lichtstrahlen über Schiffsteilen und am Reparaturpunkt und Laser.

## Raumschiff innen
Ein gerader Gang führt von der Luke bis ins Cockpit. Zwei orange Streifen am Boden zeigen ihn, er ist überall mindestens 1,2 m breit und frei. Links und rechts liegen Zonen, jede hat eine Aufgabe und eine eigene Leitfarbe:

| Zone | Leitfarbe | Was man dort tut |
| --- | --- | --- |
| Technik hinten: Generator, Werkbank, Lager, Kleiderschrank | Signal | bauen, Werkzeug und Kleidung wechseln |
| Gemeinschaft: Küche, Tisch, Bank | Moos | essen, zusammensitzen |
| Kabinen: Betten, Bad, Pflanzen | Luft | schlafen, waschen |
| Brücke | dunkles Luftblau, nur Bildschirmlicht | fliegen |

Möbel ohne Aufgabe gibt es nicht. Wer etwas dazustellt, überlegt zuerst, wofür es an Bord da ist.

## Natur
- Jede Baumart erkennt man am Umriss: Eiche breit, Birke schmal mit weißem Stamm, Fichte spitz mit hängenden Zweigen, Kiefer hoch mit Wolken obenauf, Ahorn mit Zacken (einer davon orange).
- Steine sehen aus wie gehauen: große ebene Flächen, helle Kanten, Moos nur auf dem, was nach oben zeigt.
- Kein Baum hat genau dieselbe Farbe wie der nächste. Das macht der Shader aus dem Standort.
- Baumstümpfe gehören zu gefällten Bäumen. Als Dekoration liegt deshalb ein bemooster Stamm im Wald, kein Stumpf.
- In der Ferne werden Pflanzen und Steine von selbst einfacher.

## Höhlen
- Man erkennt den Eingang von weitem: ein Tor aus großen, hellen Felsen in einem Hang, dahinter ist es schwarz.
- Der Fels sieht aus wie bei den Steinen draußen: große ebene Flächen, helle Kanten. Moos gibt es drinnen nicht.
- Am Eingang ist es taghell. Je weiter man hineingeht und je mehr Ecken dazwischen liegen, desto dunkler wird es, bis auf etwa ein Zehntel. Ganz schwarz wird es nie, man sieht immer noch die Wände.
- Beim Hineingehen gewöhnen sich die Augen in anderthalb Sekunden an die Dunkelheit. Hände, Werkzeug, Begleiter und Erz werden genauso dunkel wie die Wand daneben.
- Eine Höhle leuchtet nicht von selbst: keine Kristalle, keine Pilze, keine Fackeln.
- Eisen ist rostrot, Kohle schwarz mit hellen Kanten. Beides muss man auch im Dunkeln unterscheiden können.

## Bedienelemente
- Alle Knöpfe, Balken, Fenster und Schriften kommen aus `spiel/oberflaeche.tres`. Einzelne Szenen legen keine eigenen Farben oder Schriftgrößen fest.
- Flache Flächen, dünner Rand, Ecken mit 3 Bildpunkten Rundung. Keine Schatten, keine Verläufe.
- Schriftgrößen: Großtitel 56, Titel 26, Überschrift 19, Anzeige 18, normal 16, kleine Anzeige 15, klein 13, winzig 11.
- Leben und Sauerstoff: rechteckige Leiste mit dunklem Rand und einem Strich bei jedem Viertel. Leben ist die dickere in Signal, Sauerstoff die dünnere in Luft.
- Verletzt: ein einfarbiger Rahmen um das Bild, der mit jeder Wunde deutlicher wird.

## Modelle ändern
Die Modelle entstehen aus Python-Skripten in `werkzeuge/`. Sie brauchen Python 3 mit `numpy`, `scipy`, `embreex` und `Pillow`.

| Aufruf | Baut |
| --- | --- |
| `python3 schiff.py` | Raumschiff innen und außen mit Licht (dauert einige Minuten, `schiff.py grob` geht schnell für einen Entwurf) |
| `python3 cockpit.py` | Bedienpult mit Knöpfen im Cockpit und den Reparaturpunkt am Triebwerk (etwa 30 Sekunden) |
| `python3 geraete.py [name …]` | Geräte, Fahrzeug, Drohne, Werkzeuge, Bauteile, Raumanzug |
| `python3 natur.py [name …]` | Bäume, Steine, Pflanzen |
| `python3 hoehlen.py [name …]` | Höhlen mit Licht und `spiel/skripte/hoehlenplan.gd` (vier Formen, etwa 30 Sekunden) |
| `python3 geraeusche.py` | sechs berechnete Geräusche: Höhle, Kohleverdichter, Triebwerke starten und auslaufen, Triebwerksausfall und Warnton |
| `python3 lacktextur.py` | die Kratzer und Wischspuren |
| `python3 flaechen_pruefen.py` | sucht Flächen, die genau aufeinander liegen. Die flackern im Spiel. Danach muss überall 0 stehen |

## Nach einer Änderung
1. Farbe geändert: `spiel/szenen/werkzeuge/thema.tscn` in Godot öffnen und F6 drücken. Das baut `oberflaeche.tres` neu.
2. Modell oder Farbe geändert: `spiel/szenen/werkzeuge/vorschaubilder.tscn` öffnen und F6 drücken. Das rendert alle Vorschaubilder neu.
