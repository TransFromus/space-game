# Leistung

Ziel: 60 Bilder pro Sekunde im Raumschiff auf einer RTX 2060 bei mittlerer Grafik. Für ein Bild bleiben dann 16,7 Millisekunden.

**Auf einer RTX 2060 ist das noch nicht gemessen.** Der Rechner, auf dem das Spiel gebaut wird, hat keine Grafikkarte. Gemessen ist alles, was nicht von der Karte abhängt: wie viel sie zeichnen muss und wie lange der Prozessor braucht. Wer es auf dem eigenen Rechner prüfen will: Einstellungen, „Bildrate anzeigen“. Oben rechts stehen dann die Bilder pro Sekunde und wie lange das langsamste gedauert hat.

## Grafikstufen
Die Stufe wählt man in den Einstellungen. Alle Werte stehen in `spiel/skripte/grafik.gd`.

| | Niedrig | Mittel (Vorgabe) | Hoch |
| --- | --- | --- | --- |
| Kantenglättung | FXAA | MSAA 2-fach | MSAA 4-fach |
| Schatten | 2048, bis 60 m | 4096, bis 110 m | 8192, bis 150 m |
| Dunkle Ecken (SSAO) | aus | halbe Auflösung | volle Auflösung |
| Gras sichtbar bis | 30 m | 55 m | 75 m |
| Pflanzen sichtbar bis | 60 % | 100 % | 130 % |
| Modelle werden in der Ferne einfacher | früh | normal | spät |

## Messwerte bei mittlerer Grafik, 1920 × 1080
| Ort | Zeichenaufrufe | Dreiecke | Dreiecke für Schatten | Prozessor, Zeichnen vorbereiten |
| --- | --- | --- | --- | --- |
| Lobby, Gang | 8 | 411.000 | 99.000 | 0,4 ms |
| Lobby, Brücke | 6 | 404.000 | 99.000 | 0,4 ms |
| Schiff auf dem Planeten, Gang | 194 | 772.000 | 1.398.000 | 1,6 ms |
| Vor dem Schiff | 197 | 813.000 | 1.432.000 | 1,4 ms |
| Blick über die Insel | 162 | 331.000 | 905.000 | 1,2 ms |
| Im Wald | 242 | 885.000 | 1.030.000 | 1,5 ms |
| Vor der ersten Höhle | 174 | 330.000 | 873.000 | 1,9 ms |
| In der ersten Höhle | 198 | 446.000 | 811.000 | 1,2 ms |
| In der großen Höhle, Helmlampen an | 205 | 459.000 | 924.000 | 1,3 ms |
| Vor der Höhle mit See | 194 | 1.137.000 | 912.000 | 1,3 ms |
| In der Höhle mit See, Helmlampen an | 87 | 280.000 | 756.000 | 0,7 ms |
| Im Cockpit, am Boden | 202 | 721.000 | 1.467.000 | 1,8 ms |
| Rundflug, Mitte der Insel | 181 | 715.000 | 1.307.000 | 1,1 ms |
| Rundflug, von der Küste zur Insel | 231 | 1.076.000 | 1.308.000 | 1,3 ms |
| Endsequenz, die ganze Insel im Bild | 194 | 1.079.000 | 1.124.000 | 1,1 ms |

- Die Spiellogik braucht 1,2 ms pro Bild, mit Anzeige und Grafikaufrufen 3 ms. Der Prozessor (Xeon mit 2,1 GHz) ist dabei langsamer als ein üblicher Spielerechner.
- Grafikspeicher: 206 MB bei Mittel, 459 MB bei Hoch, Höhlen eingerechnet. Eine RTX 2060 hat 6 GB.
- Eine Kachel Pflanzen neu anlegen dauert 3 bis 4 ms, höchstens eine pro Bild. Auch beim schnellsten Rundflug ist die nächste leere Kachel immer mehr als 140 m entfernt.
- Wer über die ganze Insel fliegt, hat am Ende etwa 4.400 Dinge mit eigenen Werten für die Grafik, zum Beispiel „Lampe an“ oder „verunreinigt“. Von Godot aus sind 4.096 erlaubt, in den Projekteinstellungen steht die Grenze jetzt auf 16.384 (`rendering/limits/global_shader_variables/buffer_size`, geteilt durch 16).

Für eine Karte dieser Klasse sind das kleine Zahlen. Deshalb ist das Ziel zu erwarten, bewiesen ist es erst auf einem echten Rechner.

## Höhlen und Helmlampen
- In einer Höhle hat die Grafikkarte nicht mehr zu tun als draußen: Für ein Bild braucht der Testrechner in der großen Höhle 440 ms und davor 476 ms, am See 324 und davor 581 ms.
- Das Tageslicht ist in den Fels eingerechnet. In Höhlen gibt es deshalb keine echten Lichter und keine Schatten, die mitlaufen.
- Weiter als etwa 80 m vom Eingang entfernt zeichnet das Spiel nur noch das Felsentor, dahinter eine schwarze Fläche.
- Die Helmlampen sind zwei Lichtkegel ohne Schatten, die 22 m weit reichen. Eingeschaltet dauert ein Bild 1 bis 8 % länger, ausgeschaltet kosten sie nichts. Zeichenaufrufe und Dreiecke bleiben gleich.
- Schatten für die Lampen haben wir ausprobiert und wieder weggelassen: Die Lampen sitzen direkt neben den Augen, man sieht ihre Schatten kaum.

## Was der Profiler gezeigt hat
Gemessen mit dem Grafik-Profiler von Godot (`--gpu-profile`), gerechnet vom Prozessor statt von einer Grafikkarte. Die Zeiten selbst sagen deshalb nichts über einen Spielerechner, die Verhältnisse schon.

| Befund | Ursache | Änderung | Wirkung |
| --- | --- | --- | --- |
| Schatten kosteten in der Lobby mehr als das Bild selbst | Alle Möbel und Wände wurden für jede der vier Schattenstufen noch einmal gezeichnet, obwohl die Außenhaut die Sonne schon abhält | Der Innenraum wirft keine Sonnenschatten mehr, in der Lobby reicht eine Schattenstufe | Lobby: 99.000 statt 1.550.000 Dreiecke für Schatten. Schiff auf dem Planeten: 1.393.000 statt 2.500.000 |
| Das Himmelslicht brauchte in jedem Bild 7 % der Zeit | Wegen der ziehenden Wolken rechnete Godot es ständig in hoher Auflösung neu | kleinere Himmelskarte, denn das Spiel hat keine Spiegelungen | 7,6 statt 53,9 ms |

Zeit für ein ganzes Bild an denselben Stellen, vorher und nachher. Nachher ist die Kantenglättung schon eingeschaltet, vorher gab es sie nicht:

| Ort | Vorher | Nachher | Unterschied |
| --- | --- | --- | --- |
| Lobby, Gang | 519 ms | 272 ms | 48 % weniger |
| Lobby, Brücke | 320 ms | 185 ms | 42 % weniger |
| Schiff auf dem Planeten, Gang | 846 ms | 713 ms | 16 % weniger |
| Vor dem Schiff | 825 ms | 656 ms | 20 % weniger |
| Blick über die Insel | 600 ms | 515 ms | 14 % weniger |
| Im Wald | 737 ms | 629 ms | 15 % weniger |
