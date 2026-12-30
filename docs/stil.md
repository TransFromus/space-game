# Stil

So soll das Spiel aussehen: stilisiertes Low Poly in weichen Pastellfarben, bei warmem Sonnenuntergang. Jede neue Fläche, jedes Modell und jedes Bild hält sich an diese Regeln.

Vorlage für den Look ist `docs/referenz/stil-referenz.png`. Das Bild ist nur zum Anschauen da. Es darf weder als Textur noch als Himmel noch sonst irgendwo ins Spiel.

## Die Stilentscheidung
- **Wie aus Papier gefaltet.** Felsen, Wolken, Baumkronen, Boden und Meer bestehen aus ebenen Flächen. Jede Fläche hat genau eine Farbe.
- **Weiche Farben.** Hell und leicht warm, nichts Grelles. Auch Schatten sind farbig (rosa bis lila), nie schwarz.
- **Abendlicht.** Die Sonne steht tief über dem Meer. Schatten sind lang und haben weiche Ränder.
- **Dunst.** Je weiter etwas weg ist, desto mehr nimmt es die Farbe des Horizonts an.
- **Matt.** Keine Glanzlichter, kein Glühen um helle Stellen (Glow), keine Fotos als Textur. Zwei Ausnahmen gibt es seit Nachtrag 11: Der Strahl vom Lasergerät und die Lampen im Cockpit haben einen weichen Schein. Er ist in ihre Shader gemalt und kein Filter über dem ganzen Bild.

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

Die Laser leuchten in denselben Farben, nur so hell wie Licht: der Chronostrahl in Luft `#52E6DA`, der Baumstrahl in Moos `#9BED6C`, das Gerät ohne Laser in Signal `#FF9A55`. Sie stehen in `spiel/skripte/laser.gd`.

## Licht
- Eine warme Sonne, 17 Grad über dem Horizont, hinter dem Heck des Raumschiffs. Nur sie wirft Schatten.
- Ein weiches, leicht lila Fülllicht von der Gegenseite, ohne Schatten.
- Helles Umgebungslicht in Rosa, damit Schatten weich und farbig bleiben.
- An den Geräten ist das Lampenlicht eingerechnet. Im Schiff auch, siehe „Licht im Schiff“.
- Ein Gerät, das aus ist, hat dunkle Lampen und dunkle Bildschirme.
- Im Weltraum sind die dunklen Ecken (SSAO) aus. Im Schiff stehen sie schon im Modell.
- In Höhlen scheinen Sonne und Fülllicht nicht. Das Tageslicht vom Eingang ist in den Fels eingerechnet, echte Lichter sind nur die zwei Helmlampen.

### Licht im Schiff
- **Eine Lampe leuchtet nur, wo man sie sieht.** Licht ohne sichtbare Quelle gibt es nicht.
- Das Licht jeder Lampe ist vorher ausgerechnet, mit verfolgten Lichtstrahlen (`werkzeuge/formen.py`). Es gibt 16 Stromkreise: neun Räume, die Lampe an der Werkbank, vier Leselampen, die Bildschirme und den Himmel, der durch die offene äußere Tür kommt. Der Schalter ändert im Spiel nur eine Zahl. Deshalb kann kein Licht durch eine Wand gehen.
- Jeder Raum hat einen Schalter neben der Tür. Kleine Lampen schaltet man an der Lampe selbst.
- Die Sonne kommt nur durch ein Fenster oder die offene äußere Tür herein, immer aus ihrer festen Richtung.
- In Schleuse und Bad fällt fremdes Licht nur, wenn ihre Tür offen ist.
- Was sich bewegt (Figur, Hände, Türen, Tasten), holt sich sein Licht aus einem vorher gerechneten Gitter (`spiel/skripte/lichtgitter.gd`).
- Wer etwas Neues ins Schiff baut: Eine Lampe bekommt in `werkzeuge/schiff.py` einen Stromkreis. Ein neues Fenster muss auch in `spiel/skripte/raumlicht.gd` unter `FENSTER` und `FENSTERHOEHE` stehen, sonst scheint dort keine Sonne herein.
- Der Kleiderschrank ist innen für offene Türen gerechnet, außen für geschlossene.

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
| Lasergerät (`laserlack`, `laserschale`, `laserlicht`) | die Waffe in der Hand | Lack mit aufgemalten Fugen, Streifen und Kratzern (`werkzeuge/lasertextur.py`). Alles Leuchtende und der Schein daneben haben die Farbe des gewählten Lasers |
| Glas (`glas`) | Fenster, Tanks | leicht getönt, keine Spiegelung |
| Natur (`natur`) | Bäume, Pflanzen, Steine, Erz | wiegt sich im Wind. Erz schimmert etwas, damit man es findet. Verunreinigt gibt es braune Flecken |
| Fern (`fern`) | Wolken und schwebende Felsen | bekommt nur einen Teil des Dunstes |
| Wasser (`wasser`) | Meer, Seen, Flüsse, Titelbild | Dreiecke, die sich ruhig mit den Wellen neigen, Schaum am Ufer. Keine Welle darf kürzer sein als zwei Dreiecke, sonst entstehen Streifen. In der Ferne wird das Wasser glatt |
| Höhle (`hoehle`, `hoehlenwasser`) | Fels und See der Höhlen | eingerechnetes Tageslicht |
| Boden, Gras | der Planet selbst | Wiese und blanker Fels: unregelmäßige Dreiecke, jedes hat eine eigene Farbe, keine Parallelogramme. Übergänge: siehe unten |

## Raumschiff innen
Ein gerader Gang führt vom Heck bis ins Cockpit. Zwei orange Streifen am Boden zeigen ihn, er ist überall mindestens 1,2 m breit und frei. Jede Zone hat eine Aufgabe und eine eigene Leitfarbe:

| Zone | Leitfarbe | Was man dort tut |
| --- | --- | --- |
| Schleuse, ein eigener schmaler Raum am Heck | Signal | hinein- und hinausgehen, Druck ausgleichen |
| Lager mit Werkbank und Generator | Signal, dunkel | bauen, Werkzeug wechseln |
| Gemeinschaft: Küche, Tisch, Bank. Zum Lager hin offen | Moos | essen, zusammensitzen |
| Kabinen: Betten, Bad, Umkleide mit Kleiderschrank | Luft | schlafen, waschen, umziehen |
| Brücke | dunkles Luftblau | fliegen |

- Möbel ohne Aufgabe gibt es nicht. Wer etwas dazustellt, überlegt zuerst, wofür es an Bord da ist.
- Pflanzen gibt es im Schiff nicht.
- Jeder Sitz und jedes Bett hat Gurte, sie sehen überall gleich aus.
- Türen öffnen nie von selbst. Jede geht mit E auf und zu.
- Nichts geht durch eine Wand, und nichts schwebt. `werkzeuge/durchdringung.py` sucht Stellen, an denen Möbel in Wand, Boden oder Decke stecken.
- Ein Brett an der Wand hängt an zwei Winkeln mit Schrauben (`bord` in `werkzeuge/schiff.py`). Was darauf steht, steht auf dem Brett, und eine dünne Reling hält es beim Start fest.

### Pilotensitz
- Er fährt auf zwei Schienen, 20 cm vor und 45 cm zurück (`spiel/skripte/pilotensitz.gd`). An beiden Enden sitzen orange Anschläge, der orange Griff unter dem Sitz löst ihn. Er fährt immer weich an und bremst weich ab.
- Schaut man zur Tafel an der Decke, rutscht er von selbst ein Stück zurück (`spiel/skripte/cockpit.gd`). So sieht man alle drei Reihen und kann sie drücken. Schaut man wieder nach vorn, fährt er an seinen Platz.
- Wohin man ihn geschoben hat, steht in den Einstellungen. Der Platz gilt für alle Spielstände, in der Lobby und auf jedem Planeten.
- Sein Licht ist für den normalen Platz ausgerechnet. Der weiche Schatten am Boden ist ein eigenes Modell und fährt mit.
- Wer am Pult oder am Sitz etwas ändert, prüft danach mit `werkzeuge/durchdringung.py`: Der Sitz darf vorn, in der Mitte und hinten nichts berühren.

### Tasten und Bildschirme auf der Brücke
- Tasten liegen flach in einer Platte: im Pult, in der Tafel an der Decke und an den zwei Arbeitsplätzen an den Seiten. Bildschirme stehen nie auf Bildschirmen.
- Auf den Tasten steht kein Text. Wie die vier großen heißen (Triebwerke, Abheben, Grenze, Orbit), steht auf dem Bildschirm daneben.
- Eine Taste zeigt mit ihrem Licht, was sie tut: Dunkel heißt gesperrt oder aus, langsames Blinken heißt „drück mich als Nächstes“, ruhiges Leuchten heißt „ist an“.
- Jede Taste bewegt sich beim Drücken, klickt und leuchtet kurz auf, auch wenn sie sonst nichts tut.
- Unter jeder Kappe sitzt eine Lampe: Die Mitte ist am hellsten, und auf der Platte ringsum liegt ein weicher Schein in ihrer Farbe (`taste.gdshader`, `tastenschein.gdshader`).
- Was keine Taste ist, hat kleine runde Lampen (`spiel/skripte/lampenfeld.gd`): Kippschalter eine, Regler und Hebel eine für jede Stufe. Auf dem Steuerhorn leuchten sie orange, wenn man selbst lenkt, und türkis, wenn der Autopilot lenkt.
- **Vor dem Start ist das Cockpit dunkel** (`spiel/skripte/cockpitstrom.gd`). Nur der Startknopf blinkt. Jeder Start lässt es einmal aufwachen: Eine Welle aus Licht läuft vom Startknopf über alle Bedienelemente, die Lampen blinken zum Test, die Bildschirme gehen nacheinander an, und ihre Anzeigen laufen hoch. Nach knapp vier Sekunden ist Ruhe.
- Etwas Neues im Cockpit, das man bedienen oder ablesen kann, bekommt auch eine Lampe und hängt am selben Strom.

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

## Karte der Insel
- Die Karte ist ein Modell der Insel auf einem runden Sockel (`spiel/skripte/kartenmodell.gd`). Darauf steht nur, was ein eigenes Modell hat. **Platzhalter wie Würfel oder Kapseln kommen nie auf die Karte.**
- Ihr Wasser ist ruhig: undurchsichtig, ohne Wellen, am Ufer hell und nach draußen dunkler, mit einer schmalen hellen Uferlinie (`kartenwasser.gdshader`).
- Alle Zeichen sind Rauten mit dunklem Rand. Ein Wegpunkt ist klein und leer. Was zur Insel gehört (Absturzstelle, Höhlen), ist groß, trägt ein dunkles Bild und steht auf einem Stiel über seinem Modell. Der ausgewählte Wegpunkt ist türkis.
- Zwei Namen stehen nie übereinander, der wichtigere bleibt.
- Eingebaute Schiffsteile sehen aus wie in der Welt, fehlende sind blass und durchsichtig (`kartengeist.gdshader`).

## Lasergerät und Laser-Rad
- Der Strahl beginnt an der Linse der Waffe und ist ein Kind des Lasergeräts (`spiel/skripte/lasergeraet.gd`). Was an der Hand hängen soll, wird nie im Takt der Physik gezeichnet, sonst hinkt es beim schnellen Drehen hinterher.
- In der Mitte hat er einen weichen hellen Kern, darum den Schein in seiner Farbe. Das Muster zeigt, was er macht: Beim Chronostrahl laufen Stöße und offene Ringe zurück zur Waffe, beim Baumstrahl winden sich Ranken und Blätter nach vorn.
- Jeder Laser hat ein Bild, das ohne Worte sagt, was er tut (`spiel/icons/laser_chrono.svg`, `laser_baum.svg`). Es steht im Laser-Rad und auf dem kleinen Bildschirm der Waffe. Der Name steht im Rad nur klein darunter.
- Die Felder im Rad sind aus Dreiecken gefaltet und haben ein passendes Muster: Zifferblatt oder Jahresringe.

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
| `python3 schiff.py` | Raumschiff innen und außen mit Licht, auch Pult, Schalter und Türen (etwa 10 Minuten). `schiff.py grob` macht in 2 Minuten einen Entwurf, `schiff.py gurte` baut nur die Gurte, `schiff.py schatten` nur die einfachen Formen, mit denen das Schiff Schatten wirft. Wer Wände, Möbel oder den Rumpf ändert, muss auch diese neu bauen (der ganze Lauf macht es von selbst) |
| `python3 cockpit.py` | die Form der Tasten und kleinen Lampen und den Reparaturpunkt am Triebwerk (wenige Sekunden) |
| `python3 geraete.py [name …]` | Geräte, Fahrzeug, Drohne, Werkzeuge, Bauteile, Raumanzug |
| `python3 natur.py [name …]` | Bäume, Steine, Pflanzen |
| `python3 hoehlen.py [name …]` | Höhlen mit Licht und `spiel/skripte/hoehlenplan.gd` (vier Formen, etwa 30 Sekunden) |
| `python3 geraeusche.py` | sechzehn berechnete Geräusche: Höhle, Kohleverdichter, Triebwerke starten und auslaufen, Triebwerksausfall, Warnton, Tür auf und zu, Gurt auf und zu, Druck steigt und sinkt, Cockpit an und aus, Pilotensitz rollt und rastet ein |
| `python3 lacktextur.py` | die Kratzer und Wischspuren |
| `python3 lasertextur.py` | Fugen, Streifen, Schrauben und Kratzer auf dem Lasergerät (30 Sekunden) |
| `python3 uebergangstextur.py` | Flecken, Büschel und Kiesel für die Übergänge am Boden (5 Sekunden) |
| `python3 flaechen_pruefen.py` | sucht Flächen, die genau aufeinander liegen. Die flackern im Spiel. Danach muss überall 0 stehen |
| `python3 durchdringung.py` | sucht Möbel im Schiff, die durch Wand, Boden oder Decke gehen, und prüft, ob der Pilotensitz auf seiner Schiene irgendwo anstößt |

## Nach einer Änderung
1. Farbe geändert: `spiel/szenen/werkzeuge/thema.tscn` in Godot öffnen und F6 drücken. Das baut `oberflaeche.tres` neu.
2. Modell oder Farbe geändert: `spiel/szenen/werkzeuge/vorschaubilder.tscn` öffnen und F6 drücken. Das rendert alle Vorschaubilder neu.
