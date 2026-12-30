# Leistung

Ziel: 60 Bilder pro Sekunde im Raumschiff auf einer RTX 2060 bei mittlerer Grafik. Für ein Bild bleiben dann 16,7 Millisekunden.

**Auf einer RTX 2060 ist das noch nicht gemessen.** Der Rechner, auf dem das Spiel gebaut wird, hat keine Grafikkarte. Gemessen ist alles, was nicht von der Karte abhängt: wie viel sie zeichnen muss und wie lange der Prozessor braucht. Wer es auf dem eigenen Rechner prüfen will: Einstellungen, „Entwicklermodus“. Oben rechts stehen dann die Bilder pro Sekunde, wie lange das langsamste gedauert hat und die Eingabeverzögerung.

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
Stand nach Nachtrag 9, 30.12.2026. Die fünf Zeilen zu den Höhlen sind noch vom 29.12.2026, dort zählt der alte Boden mit.

| Ort | Zeichenaufrufe | Aufrufe für Schatten | Dreiecke | Dreiecke für Schatten | Prozessor, Zeichnen vorbereiten |
| --- | --- | --- | --- | --- | --- |
| Lobby, Gang | 53 | 22 | 445.000 | 69.000 | 0,5 ms |
| Lobby, Brücke | 33 | 22 | 425.000 | 69.000 | 0,4 ms |
| Schiff auf dem Planeten, Gang | 283 | 1.418 | 669.000 | 1.016.000 | 2,4 ms |
| Schiff auf dem Planeten, Blick zur Schleuse | 305 | 702 | 712.000 | 463.000 | 1,7 ms |
| Vor dem Schiff | 317 | 1.437 | 723.000 | 1.012.000 | 2,4 ms |
| Blick über die Insel | 250 | 622 | 207.000 | 308.000 | 1,6 ms |
| Im Wald | 381 | 891 | 783.000 | 519.000 | 2,1 ms |
| Vor der ersten Höhle | 211 | 601 | 333.000 | 870.000 | 2,0 ms |
| In der ersten Höhle | 259 | 365 | 386.000 | 804.000 | 1,3 ms |
| In der großen Höhle, Helmlampen an | 246 | 714 | 402.000 | 953.000 | 1,8 ms |
| Vor der Höhle mit See | 261 | 673 | 979.000 | 909.000 | 1,9 ms |
| In der Höhle mit See, Helmlampen an | 116 | 147 | 297.000 | 757.000 | 1,2 ms |
| Im Cockpit, am Boden | 235 | 1.475 | 629.000 | 975.000 | 2,4 ms |
| Rundflug, Mitte der Insel | 257 | 1.206 | 639.000 | 833.000 | 2,4 ms |
| Rundflug, von der Küste zur Insel | 300 | 642 | 914.000 | 498.000 | 2,0 ms |
| Endsequenz, die ganze Insel im Bild | 294 | 320 | 904.000 | 350.000 | 1,7 ms |

### Vor und nach Nachtrag 9
Beide Fassungen am selben Tag auf demselben Rechner gemessen, ohne Grafikkarte, jede Stelle zweimal. Nur das Verhältnis zählt, und auch das schwankt um etwa 5 %.

| Ort | Ein Bild, vorher | Ein Bild, nachher | Unterschied |
| --- | --- | --- | --- |
| Lobby, Gang | 229 ms | 257 ms | 12 % mehr |
| Lobby, Brücke | 187 ms | 180 ms | gleich |
| Schiff auf dem Planeten, Gang | 601 ms | 705 ms | 17 % mehr |
| Schiff auf dem Planeten, Blick zur Schleuse | 479 ms | 525 ms | 10 % mehr |
| Vor dem Schiff | 570 ms | 627 ms | 10 % mehr |
| Blick über die Insel | 385 ms | 472 ms | 23 % mehr |
| Im Wald | 517 ms | 576 ms | 11 % mehr |

- Es werden etwa gleich viele Dreiecke gezeichnet wie vorher. Länger dauern die weichen Übergänge im Boden und die weicheren Ränder der Schatten. Beides rechnet eine Grafikkarte nebenbei, der Prozessor des Testrechners nicht. Auf einer echten Karte erwarte ich deshalb einen viel kleineren Unterschied, gemessen ist das nicht.
- Wände und Möbel im Schiff werfen jetzt Schatten, solange man näher als 35 m ist (`SCHATTENNAEHE` in `spiel/skripte/innenraum.gd`). Nur so scheint die Sonne allein durch die Fenster.
- Für diese Schatten gibt es eigene, einfache Formen (`schatten_innen` und `schatten_rumpf`). Die sichtbaren Modelle haben für das eingerechnete Licht acht- bis neunmal so viele Dreiecke. Mit ihnen wären es am Schiff 2,4 statt 1,0 Millionen Dreiecke für Schatten und rund 15 % mehr Zeit für ein Bild. Die Bilder sind Punkt für Punkt gleich.
- Auf der reinen Wiese und tief im Meer mischt der Boden nichts, dort kostet er so viel wie vorher.
- Die Insel braucht beim Laden 2,1 statt 1,9 Sekunden. Eine Kachel Pflanzen neu anlegen dauert weiter rund 3 ms, höchstens eine pro Bild.

### Vor und nach dem Gesamtauftrag
Beide Fassungen am selben Tag auf demselben Rechner gemessen, ohne Grafikkarte. Nur das Verhältnis zählt.

| Ort | Ein Bild, vorher | Ein Bild, nachher |
| --- | --- | --- |
| Lobby, Gang | 247 ms | 249 ms |
| Lobby, Brücke | 182 ms | 195 ms |
| Schiff auf dem Planeten, Gang | 589 ms | 664 ms |
| Vor dem Schiff | 548 ms | 667 ms |
| Blick über die Insel | 365 ms | 414 ms |
| Im Wald | 496 ms | 564 ms |

- Draußen dauert ein Bild auf dem Testrechner 13 bis 22 % länger. Der größte Teil kommt vom neuen Boden: Jedes Dreieck hat drei eigene Ecken, damit es eine eigene Farbe haben kann. Der Prozessor rechnet diese Ecken einzeln aus. Einer Grafikkarte macht das voraussichtlich viel weniger aus, gemessen ist das nicht.
- Damit es nicht mehr wird, ist der Boden in 36 Stücke geteilt. Was nicht im Bild ist, wird nicht gezeichnet. Dadurch sind es draußen bis zu 37 % weniger Dreiecke im Bild und bis zu zwei Drittel weniger für die Schatten als mit dem Boden in einem Stück.
- Der Kompass zeichnet sich nur neu, wenn sich an ihm etwas ändert.
- Die Spiellogik braucht 3 bis 7 ms pro Bild.

### Alter und neuer Look im Vergleich
Beide Fassungen am selben Tag auf demselben Rechner gemessen, ohne Grafikkarte. Nur das Verhältnis zählt.

| Ort | Ein Bild, alter Look | Ein Bild, neuer Look |
| --- | --- | --- |
| Lobby, Gang | 306 ms | 307 ms |
| Lobby, Brücke | 209 ms | 229 ms |
| Schiff auf dem Planeten, Gang | 783 ms | 788 ms |
| Vor dem Schiff | 747 ms | 743 ms |
| Blick über die Insel | 541 ms | 456 ms |
| Im Wald | 714 ms | 681 ms |

- Die Bäume sind einfacher geworden, das spart Dreiecke. Die tief stehende Sonne wirft dafür längere Schatten: Es gibt bis zu 2,7-mal so viele Aufrufe für Schatten, das kostet den Prozessor höchstens 1,5 ms mehr.
- Der Profiler zeigte in der Lobby 70 ms für dunkle Ecken (SSAO), die dort schon im Modell stehen. Sie sind im Weltraum jetzt aus, das spart 15 bis 27 % der Zeit.

- Die Spiellogik braucht mit Anzeige und Grafikaufrufen knapp 4 ms pro Bild, genauso viel wie vor Nachtrag 4. Der Prozessor (Xeon mit 2,1 GHz) ist dabei langsamer als ein üblicher Spielerechner.
- Grafikspeicher: 242 MB bei Mittel, 501 MB bei Hoch, Höhlen eingerechnet. Eine RTX 2060 hat 6 GB.
- Eine Kachel Pflanzen neu anlegen dauert 3 bis 4 ms, höchstens eine pro Bild. Auch beim schnellsten Rundflug ist die nächste leere Kachel immer mehr als 140 m entfernt.
- Wer über die ganze Insel fliegt, hat am Ende etwa 4.400 Dinge mit eigenen Werten für die Grafik, zum Beispiel „Lampe an“ oder „verunreinigt“. Von Godot aus sind 4.096 erlaubt, in den Projekteinstellungen steht die Grenze jetzt auf 16.384 (`rendering/limits/global_shader_variables/buffer_size`, geteilt durch 16).

Für eine Karte dieser Klasse sind das kleine Zahlen. Deshalb ist das Ziel zu erwarten, bewiesen ist es erst auf einem echten Rechner.

## Höhlen und Helmlampen
Die Zeiten in diesem Abschnitt und im nächsten stammen aus der Zeit vor Nachtrag 4.

- In einer Höhle hat die Grafikkarte nicht mehr zu tun als draußen: Für ein Bild braucht der Testrechner in der großen Höhle 440 ms und davor 476 ms, am See 324 und davor 581 ms.
- Das Tageslicht ist in den Fels eingerechnet. In Höhlen gibt es deshalb keine echten Lichter und keine Schatten, die mitlaufen.
- Weiter als etwa 80 m vom Eingang entfernt zeichnet das Spiel nur noch das Felsentor, dahinter eine schwarze Fläche.
- Die Helmlampen sind zwei Lichtkegel ohne Schatten, die 22 m weit reichen. Eingeschaltet dauert ein Bild 1 bis 8 % länger, ausgeschaltet kosten sie nichts. Zeichenaufrufe und Dreiecke bleiben gleich.
- Schatten für die Lampen haben wir ausprobiert und wieder weggelassen: Die Lampen sitzen direkt neben den Augen, man sieht ihre Schatten kaum.

## Was der Profiler gezeigt hat
Gemessen mit dem Grafik-Profiler von Godot (`--gpu-profile`), gerechnet vom Prozessor statt von einer Grafikkarte. Die Zeiten selbst sagen deshalb nichts über einen Spielerechner, die Verhältnisse schon.

| Befund | Ursache | Änderung | Wirkung |
| --- | --- | --- | --- |
| Schatten kosteten in der Lobby mehr als das Bild selbst | Alle Möbel und Wände wurden für jede der vier Schattenstufen noch einmal gezeichnet, obwohl die Außenhaut die Sonne schon abhält | Der Innenraum warf danach keine Sonnenschatten mehr (seit Nachtrag 9 wieder, mit einfachen Formen), in der Lobby reicht eine Schattenstufe | Lobby: 99.000 statt 1.550.000 Dreiecke für Schatten. Schiff auf dem Planeten: 1.393.000 statt 2.500.000 |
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
