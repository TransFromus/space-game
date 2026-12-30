# Stil

So soll das Spiel aussehen: stilisiertes Low Poly in weichen Pastellfarben, bei warmem Sonnenuntergang. Jede neue Fläche, jedes Modell und jedes Bild hält sich an diese Regeln.

Vorlage für den Look ist `docs/referenz/stil-referenz.png`. Das Bild ist nur zum Anschauen da. Es darf weder als Textur noch als Himmel noch sonst irgendwo ins Spiel.

## Die Stilentscheidung
- **Wie aus Papier gefaltet.** Felsen, Wolken, Baumkronen, Boden und Meer bestehen aus ebenen Flächen. Jede Fläche hat genau eine Farbe.
- **Weiche Farben.** Hell und leicht warm, nichts Grelles. Auch Schatten sind farbig (rosa bis lila), nie schwarz.
- **Abendlicht.** Die Sonne steht tief über dem Meer. Schatten sind lang und haben weiche Ränder.
- **Dunst.** Je weiter etwas weg ist, desto mehr nimmt es die Farbe des Horizonts an.
- **Matt.** Keine Glanzlichter, kein Glühen um helle Stellen (Glow), keine Fotos als Textur.

## Farbpalette der Welt

| Was | Farben | Wo sie stehen |
| --- | --- | --- |
| Himmel am Horizont, darüber, ganz oben | Pfirsich `#F8AD83`, Rosa `#F7BCB0`, helles Creme-Rosa `#FDE4D6` | `spiel/planeten/planet_1.tres` |
| Sonnenlicht und Sonnenscheibe | `#FFCD9F`, `#FF9A52` | `spiel/planeten/planet_1.tres` |
| Dunst | `#F3B596` | `spiel/planeten/planet_1.tres` |
| Meer flach, Meer tief, Schaum | Türkis `#8FD6C7`, Blaugrün `#338F99`, Creme `#FFF7EB` | `spiel/shader/wasser.gdshader` |
| Sand | `#E6C499` | `spiel/shader/boden.gdshaderinc` |
| Wiese, trockene Wiese, Waldboden | `#A8B875`, `#CCBF80`, `#80996B` | `spiel/shader/boden.gdshaderinc` |
| Übergänge: Sandwiese, Moos, Erde, Kies | `#D4C187`, `#999C73`, `#B39F86`, `#B8A799` | `spiel/shader/boden.gdshaderinc` |
| Felsen und Steine | `#B8A8A2`, im Schatten `#93868B`, Kanten `#DCCDC2` | `werkzeuge/natur.py` |
| Wolken | oben `#FFF4E8`, unten `#EFBFB4` | `werkzeuge/natur.py` |
| Wrack, Schiff außen, Schiffsteile | Grau mit etwas Blau `#4B5768`, hell `#5D6A7C`, dunkel `#3A4452` | `werkzeuge/formen.py` |
| Raumanzug und Begleiter | Vorgabe Weiß `#F7F3EC`, Akzente in Orange und Türkis. Der Spieler kann sie am Kleiderschrank ändern | Auswahl in `spiel/skripte/kleidung.gd`, Vorgabe in `werkzeuge/formen.py` |

## Farbpalette für Geräte und Bedienelemente
Es gibt fünf Farben. Erlaubt sind außerdem hellere, dunklere und durchsichtige Stufen davon. Im Programm stehen sie in `spiel/skripte/farben.gd`, für die Modelle in `werkzeuge/formen.py`.

| Name | Farbe | Wofür |
| --- | --- | --- |
| Tinte | gedämpftes Blau-Grau `#3A4A5C` | Fenster, leere Leisten, Umrandung von Schrift |
| Papier | Creme `#FBF1E1` | Schrift, Verkleidung von Geräten und Innenraum |
| Signal | Orange `#EE8B4E` | Leben, Warnungen, alles Gewählte, Griffe und Türrahmen |
| Luft | Türkis `#4DB6AC` | Sauerstoff, Kuppeln, Wegpunkte, Bildschirme |
| Moos | weiches Grün `#8DB580` | Geht, ist frei, ist fertig |

Die Strahlen der Laser behalten ihre eigenen Farben, weil man sie daran erkennt.

## Licht
- Eine warme Sonne, 17 Grad über dem Horizont, hinter dem Heck des Raumschiffs. Nur sie wirft Schatten.
- Ein weiches, leicht lila Fülllicht von der Gegenseite, ohne Schatten.
- Helles Umgebungslicht in Rosa, damit Schatten weich und farbig bleiben.
- Im Schiff und an den Geräten ist das Lampenlicht eingerechnet. Der Kleiderschrank ist innen für offene Türen gerechnet, außen für geschlossene. Echte Lichter gibt es drinnen nur für das, was sich bewegt: Figur, Hände, Türen.
- Ein Gerät, das aus ist, hat dunkle Lampen und dunkle Bildschirme.
- Im Weltraum sind die dunklen Ecken (SSAO) aus. Im Schiff stehen sie schon im Modell.
- In Höhlen scheinen Sonne und Fülllicht nicht. Das Tageslicht vom Eingang ist in den Fels eingerechnet, echte Lichter sind nur die zwei Helmlampen.

## Eine Umgebung für alles
Titelbild, Lobby, Vorspann und alle Planeten benutzen dieselbe Szene `spiel/szenen/umgebung.tscn` mit derselben Umgebung `spiel/szenen/umgebung.tres`. Verschieden sind nur die Werte. Jeder Planet hat dafür eine Datei in `spiel/planeten/`. In Godot kann man sie anklicken und rechts im Inspektor ändern.

| Datei | Himmel | Besonderheit |
| --- | --- | --- |
| `planet_1.tres` | Pfirsich bis Creme-Rosa | gilt für den ersten Planeten und das Titelbild |
| `weltraum.tres` | dunkles Blau mit einem Schimmer Pflaume | Sterne, kein Dunst. Die Planeten sind Kugeln aus ebenen Dreiecken. Gilt für Lobby und Vorspann |

Ein neuer Planet braucht nur eine Kopie von `planet_1.tres` mit anderen Farben und den Pfad dazu bei `stil` in `spiel/skripte/planeten.gd`.

## Materialien

| Material | Für | Besonderheit |
| --- | --- | --- |
| Lack (`lack`) | Schiff, Geräte, Fahrzeug, Drohne, Werkzeuge, Raumanzug, Begleiter | matt, helle Kanten, wenig Abnutzung, eingerechnetes Lampenlicht |
| Glas (`glas`) | Fenster, Tanks | leicht getönt, keine Spiegelung |
| Natur (`natur`) | Bäume, Pflanzen, Steine, Erz | wiegt sich im Wind. Erz schimmert etwas, damit man es findet. Verunreinigt gibt es braune Flecken |
| Fern (`fern`) | Wolken und schwebende Felsen | bekommt nur einen Teil des Dunstes |
| Wasser (`wasser`) | Meer, Seen, Flüsse, Titelbild | Dreiecke, die sich mit den Wellen neigen, Schaum am Ufer |
| Höhle (`hoehle`, `hoehlenwasser`) | Fels und See der Höhlen | eingerechnetes Tageslicht |
| Boden, Gras | der Planet selbst | Wiese und blanker Fels: unregelmäßige Dreiecke, jedes hat eine eigene Farbe, keine Parallelogramme. Übergänge: siehe unten |

## Raumschiff innen
Ein gerader Gang führt von der Luke bis ins Cockpit. Zwei orange Streifen am Boden zeigen ihn, er ist überall mindestens 1,2 m breit und frei. Links und rechts liegen Zonen, jede hat eine Aufgabe und eine eigene Leitfarbe:

| Zone | Leitfarbe | Was man dort tut |
| --- | --- | --- |
| Technik hinten: Generator, Werkbank, Lager, Kleiderschrank | Signal | bauen, Werkzeug und Kleidung wechseln |
| Gemeinschaft: Küche, Tisch, Bank | Moos | essen, zusammensitzen |
| Kabinen: Betten, Bad, Pflanzen | Luft | schlafen, waschen |
| Brücke | dunkles Luftblau, nur Bildschirmlicht | fliegen |

Möbel ohne Aufgabe gibt es nicht. Wer etwas dazustellt, überlegt zuerst, wofür es an Bord da ist.

## Farbslots für Anzug und Begleiter
Sieben Teile haben eine wählbare Farbe: Anzug, Handschuhe und Stiefel, Streifen, Visier, dazu Körper, Ring und Augen des Begleiters. Jedes Teil hat ein eigenes Material in `spiel/szenen/material/` (`anzug.tres`, `streifen.tres` und so weiter). Hände, Figur, Begleiter und der Anzug im Schrank benutzen dieselben Materialien, deshalb ändern sich alle zugleich.

- **Andere Farben zur Auswahl:** in `spiel/skripte/kleidung.gd` die Listen `STOFFFARBEN` oder `GLASFARBEN` ändern. Mehr ist nicht nötig.
- **Neuer Slot:** in `kleidung.gd` unter `SLOTS` eintragen, ein Material anlegen, in `werkzeuge/formen.py` eine `Slotfarbe` dazu und die Modelle neu bauen.

## Natur
- Jede Baumart erkennt man am Umriss: Eiche breit, Birke schmal mit weißem Stamm, Fichte spitz, Kiefer hoch mit flachen Wolken obenauf, Ahorn orange oder rosa.
- Büsche bestehen aus vielen kleinen Ballen und sind immer grün, damit man sie nicht für Steine hält.
- Baumkronen sind kantige Ballen, unten dunkler und oben heller. Einzelne Blätter gibt es nicht.
- Steine sind große ebene Flächen in einer Farbe. Was nach oben zeigt, ist heller.
- **Erz muss man auf einen Blick finden:** Eisen ist leuchtend rostorange, Kohle dunkelblau mit hellen Kanten. Beides schimmert etwas.
- Wolken ziehen langsam. Felsen schweben nur weit draußen über dem Meer, dort kommt das Schiff nicht hin.
- Am Strand liegen kleine helle Steine und Dünengras.
- **Wiese, Sand und Fels stoßen nie hart aneinander.** Zum Sand hin wird die Wiese erst trocken, dann stehen nur noch einzelne Büschel im Sand. Am Fels kommt zuerst Moos, an seinem Fuß und vor den Höhlen liegen Erde und Kiesel aus ebenen Flächen. In den Übergängen und im Sand verschwinden die Kanten der Dreiecke, auf der Wiese und am blanken Fels bleiben sie.
- Sand liegt am Wasser. In einer Mulde weiter weg ist die Wiese nur trocken und sandig.
- Gras wird zum Sand, Kies und Fels hin lichter, kleiner und trockener.
- Kein Baum hat genau dieselbe Farbe wie der nächste. Das macht der Shader aus dem Standort.
- In der Ferne werden Pflanzen und Steine von selbst einfacher.

## Höhlen
- Man erkennt den Eingang von weitem: ein Tor aus großen, hellen Felsen in einem Hang, dahinter ist es dunkel.
- Am Eingang ist es taghell. Je weiter man hineingeht, desto dunkler wird es, bis auf etwa ein Zehntel. Ganz schwarz wird es nie.
- Beim Hineingehen gewöhnen sich die Augen in anderthalb Sekunden an die Dunkelheit. Hände, Werkzeug, Begleiter und Erz werden genauso dunkel wie die Wand daneben.
- Eine Höhle leuchtet nicht von selbst: keine Kristalle, keine Pilze, keine Fackeln.

## Bedienelemente
- Alle Knöpfe, Balken, Fenster und Schriften kommen aus `spiel/oberflaeche.tres`. Einzelne Szenen legen keine eigenen Farben oder Schriftgrößen fest.
- Fenster sind blau-grau, Schrift ist creme. Auf Orange steht dunkle Schrift.
- Flache Flächen, dünner Rand, Ecken mit 6 Bildpunkten Rundung. Keine Schatten, keine Verläufe.
- Der Spielname auf dem Titelbild ist dunkel auf hellem Himmel.
- Schrift ohne Fenster hat einen dunklen Rand, sonst liest man sie auf dem hellen Himmel nicht.
- Schriftgrößen: Großtitel 56, Titel 26, Überschrift 19, Anzeige 18, normal 16, kleine Anzeige 15, klein 13, winzig 11.
- Leben und Sauerstoff: rechteckige Leiste mit dunklem Rand und einem Strich bei jedem Viertel. Leben ist die dickere in Orange, Sauerstoff die dünnere in Türkis.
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
| `python3 uebergangstextur.py` | Flecken, Büschel und Kiesel für die Übergänge am Boden (5 Sekunden) |
| `python3 flaechen_pruefen.py` | sucht Flächen, die genau aufeinander liegen. Die flackern im Spiel. Danach muss überall 0 stehen |

## Nach einer Änderung
1. Farbe geändert: `spiel/szenen/werkzeuge/thema.tscn` in Godot öffnen und F6 drücken. Das baut `oberflaeche.tres` neu.
2. Modell oder Farbe geändert: `spiel/szenen/werkzeuge/vorschaubilder.tscn` öffnen und F6 drücken. Das rendert alle Vorschaubilder neu.
