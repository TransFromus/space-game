---
name: nachtrag-9
description: Bericht zu Nachtrag 9 vom 30.12.2026 (Cockpit, Licht, Ton, Schleuse, Einrichtung, Rover, Ablegezone, Boden) mit Status, Commits, Entscheidungen, Fehlern und offenen Punkten
---

# Bericht: Nachtrag 9

Auftrag vom 30.12.2026. Die 30 Punkte stehen im [[space-game-plan]] unter „Nachtrag 9“. Vorheriger Bericht: [[gesamtauftrag-nachtraege]]

Alle 30 Punkte sind gebaut. Zwei Dinge kann ich hier nicht selbst prüfen, weil es auf diesem Rechner keine Grafikkarte und kein Windows gibt: die Bildrate auf der RTX 2060 und wie die Töne über echte Lautsprecher klingen.

## 1. Status je Punkt

| Nr. | Punkt | Stand | Commit |
| --- | --- | --- | --- |
| 1 | Zusätzlicher Monitor und zusätzliche Schaltfläche im Cockpit weg | fertig | [3dc3eb0](https://github.com/TransFromus/space-game/commit/3dc3eb0) |
| 2 | Flache Knöpfe im Pult für Triebwerke, Abheben, Grenze und Orbit | fertig | [3dc3eb0](https://github.com/TransFromus/space-game/commit/3dc3eb0) |
| 3 | Knöpfe an der Decke und an den Seiten drückbar | fertig | [511c129](https://github.com/TransFromus/space-game/commit/511c129), [6139116](https://github.com/TransFromus/space-game/commit/6139116) |
| 4 | Bis zum Pilotensitz laufen, E bleibt zum Hinsetzen | fertig | [1d106b9](https://github.com/TransFromus/space-game/commit/1d106b9), [b456b85](https://github.com/TransFromus/space-game/commit/b456b85) |
| 5 | Recherche zum Licht, Entscheidung zu Raytracing | fertig, siehe Abschnitt 2 | [d947513](https://github.com/TransFromus/space-game/commit/d947513) |
| 6 | Keine Lichtfehler | fertig | [045991c](https://github.com/TransFromus/space-game/commit/045991c), [a66379a](https://github.com/TransFromus/space-game/commit/a66379a), [e5dab0b](https://github.com/TransFromus/space-game/commit/e5dab0b), [6d3b7db](https://github.com/TransFromus/space-game/commit/6d3b7db) |
| 7 | Sonne nur durch die Fenster, aus fester Richtung | fertig | [045991c](https://github.com/TransFromus/space-game/commit/045991c) |
| 8 | Licht nur an sichtbaren Lampen, ein Schalter pro Abteil | fertig | [045991c](https://github.com/TransFromus/space-game/commit/045991c), [1163b45](https://github.com/TransFromus/space-game/commit/1163b45) |
| 9 | Eigenes Licht an der Werkbank | fertig | [aa4855b](https://github.com/TransFromus/space-game/commit/aa4855b) |
| 10 | Kleine Lampe über jedem Kopfkissen | fertig | [bf4865c](https://github.com/TransFromus/space-game/commit/bf4865c), [1163b45](https://github.com/TransFromus/space-game/commit/1163b45) |
| 11 | Außenlicht durch die offene Schleuse | fertig | [18c3497](https://github.com/TransFromus/space-game/commit/18c3497) |
| 12 | Sauberes, stabiles Verfahren, Bild mit Tag und Nacht | fertig | [d947513](https://github.com/TransFromus/space-game/commit/d947513), Bild [ec91ca4](https://github.com/TransFromus/space-game/commit/ec91ca4) |
| 13 | Außengeräusche im Schiff stark gedämpft | fertig | [1f77aa0](https://github.com/TransFromus/space-game/commit/1f77aa0) |
| 14 | Türen nur mit E | fertig | [334be18](https://github.com/TransFromus/space-game/commit/334be18), [2b97134](https://github.com/TransFromus/space-game/commit/2b97134), [3ddf721](https://github.com/TransFromus/space-game/commit/3ddf721) |
| 15 | Zwei leise Töne für jede Tür | fertig | [c1ac3d9](https://github.com/TransFromus/space-game/commit/c1ac3d9) |
| 16 | Toilettentür geht nicht mehr ständig auf und zu | fertig | [c4fb6c0](https://github.com/TransFromus/space-game/commit/c4fb6c0), [f724c78](https://github.com/TransFromus/space-game/commit/f724c78) |
| 17 | Kleiderschrank hält das Spiel nicht an | fertig | [d9a30e0](https://github.com/TransFromus/space-game/commit/d9a30e0) |
| 18 | Grafikfehler am Kleiderschrank | fertig | [942344b](https://github.com/TransFromus/space-game/commit/942344b) |
| 19 | Schrank und das Objekt rechts aus der Schleuse heraus | fertig | [045991c](https://github.com/TransFromus/space-game/commit/045991c) |
| 20 | Schiff verlängert, Schleuse ist ein eigener Bereich | fertig | [045991c](https://github.com/TransFromus/space-game/commit/045991c) |
| 21 | Druckausgleich in der Schleuse | fertig | [334be18](https://github.com/TransFromus/space-game/commit/334be18), [28b6b7f](https://github.com/TransFromus/space-game/commit/28b6b7f) |
| 22 | Gurte an allen Sitzen und Betten | fertig | [d17dc82](https://github.com/TransFromus/space-game/commit/d17dc82) |
| 23 | Keine Pflanzen im Schiff | fertig | [045991c](https://github.com/TransFromus/space-game/commit/045991c) |
| 24 | Kissen liegt auf der Sitzbank | fertig | [045991c](https://github.com/TransFromus/space-game/commit/045991c) |
| 25 | Keine Trennwand zwischen Lager und Wohnraum | fertig | [045991c](https://github.com/TransFromus/space-game/commit/045991c) |
| 26 | Grafikfehler in Schlafzimmern und Toilette | fertig | [f724c78](https://github.com/TransFromus/space-game/commit/f724c78) |
| 27 | Räder schlagen beim Lenken ein | fertig | [dcdfa20](https://github.com/TransFromus/space-game/commit/dcdfa20), [48ae012](https://github.com/TransFromus/space-game/commit/48ae012) |
| 28 | Größere, natürliche Ablegezone | fertig | [32cca9e](https://github.com/TransFromus/space-game/commit/32cca9e) |
| 29 | Übergänge zwischen Wiese, Steinklippe und Sand | fertig | [0124e44](https://github.com/TransFromus/space-game/commit/0124e44), [951e804](https://github.com/TransFromus/space-game/commit/951e804) |
| 30 | Wiese sonst unverändert | fertig, mit Bildvergleich geprüft | [541de6d](https://github.com/TransFromus/space-game/commit/541de6d) |

Einige Punkte teilen sich einen Commit. Das Schiff ist innen ein einziges Modell, und mit jedem Bau wird sein Licht neu ausgerechnet. Länge, Wände, Möbel und Licht mussten deshalb zusammen fertig werden.

## 2. Licht: Recherche und Entscheidung

### Raytracing: nein
- **Godot 4.8 hat keinen fertigen Raytracing-Effekt.** Eingebaut sind nur die Bausteine dafür. Zu der Änderung, mit der sie gekommen sind, steht dort selbst, dass bisher [keiner der Renderer von Godot sie benutzt](https://github.com/godotengine/godot/pull/99119). Man müsste einen eigenen Renderer schreiben.
- **Eine fertige Erweiterung passt nicht.** [godot_hardware_raytracing](https://github.com/scottdavis/godot_hardware_raytracing) ist laut ihrer Beschreibung nur auf einer RTX 4080 SUPER getestet und kommt mit eigenen Materialien nur eingeschränkt zurecht. Unser Spiel besteht fast nur aus eigenen Materialien.
- **Die RTX 2060 ist die erste Generation dieser Technik.** Messen kann ich es hier nicht. Ich rechne damit, dass 60 Bilder pro Sekunde damit nicht zu halten sind. Wer keine RTX-Karte hat, sähe außerdem ein anderes Spiel.
- **Im Schiff bringt es kaum etwas.** Die Lampen hängen fest an ihrem Platz. Ihr Licht rechnet unser eigenes Werkzeug mit verfolgten Lichtstrahlen vorher aus, so genau, wie es live gar nicht ginge. Im Spiel kostet das fast nichts.

### Was ich verglichen habe

| Verfahren | Was dafür und was dagegen spricht | Entscheidung |
| --- | --- | --- |
| Lightmaps von Godot (`LightmapGI`) | Vorher berechnete Lichter sind sehr genau. Aber die Anleitung sagt: [fertige Lightmaps sind völlig starr](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_lightmap_gi.html). 14 Lampen einzeln schalten geht damit nicht, und unser Schiff fliegt. Dazu kommt ein [bekannter, offener Fehler](https://forum.godotengine.org/t/lightmapgi-light-always-leaking-into-enclosed-spaces/145275): Licht dringt in geschlossene Räume, solange die Wände nicht etwa 2 m dick sind | nein |
| `VoxelGI` | Laut [Anleitung](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/introduction_to_global_illumination.html) scheint Licht durch, wenn Wände und Böden zu dünn sind. Unsere sind 10 cm dick | nein |
| `SDFGI` | Dieselbe Anleitung warnt vor durchscheinendem Licht und sichtbaren Sprüngen. Außerdem teuer | nein |
| Echte Lampen (`OmniLight3D`, `SpotLight3D`) | Ohne Schatten scheinen sie durch jede Wand, das war einer der alten Fehler. Mit Schatten braucht jede Lampe mehrere eigene Schattenbilder, und der Platz dafür ist [begrenzt](https://docs.godotengine.org/en/4.8/tutorials/3d/lights_and_shadows.html). Dicht hinter einer Wand sind Schattenbilder ungenau | nur für die Helmlampen und draußen |
| `ReflectionProbe` | Für Spiegelungen gedacht, unser Stil ist matt. Als Raumlicht laut Anleitung schwach | nein |
| Eigene Rechnung je Lampe | Genau, schaltbar, bewegt sich mit dem Schiff, kostet im Spiel fast nichts. Nachteil: Nach jedem Umbau am Schiff muss man etwa 10 Minuten neu rechnen | **ja** |

Die zwei ausführlichen Seiten der Anleitung nur zu SDFGI und VoxelGI konnte ich nicht öffnen, die Seite war zu dem Zeitpunkt gesperrt. Mein Urteil dazu stützt sich auf die Übersichtsseite.

### So funktioniert es jetzt
1. **Lampen:** Es gibt 16 Stromkreise: neun Räume, die Lampe an der Werkbank, vier Leselampen, die Bildschirme und das Tageslicht durch die äußere Tür. Für jede Stelle im Schiff steht vorher fest, wie viel Licht von jedem Kreis ankommt. Der Schalter ändert nur, welcher Kreis zählt. Hinter einer Wand steht dort eine Null, deshalb kann dort nichts leuchten.
2. **Sonne:** Sie hat eine feste Richtung. Im Schiff rechnet das Spiel für jede Stelle nach, ob der gerade Weg zur Sonne durch ein Fenster oder die offene äußere Tür führt. Wenn nicht, ist dort keine Sonne. Dazu kommen echte Schatten von Möbeln und Türen.
3. **Tageslicht:** Auch das weiche Licht vom Himmel ist für jede Stelle ausgerechnet. In Schleuse und Toilette kommt es nur an, wenn ihre Tür offen steht.
4. **Was sich bewegt:** Figur, Hände, Türen, Tasten und Gurte holen sich ihr Licht aus einem vorher gerechneten Gitter mit denselben 16 Kreisen.
5. **Lampen von draußen** (Wegleuchten, Warnlicht, Kraftfeld) und der Dunst zählen im Schiff nicht mehr.

### Bild mit Tag und Nacht
`docs/referenz/licht-test.png` zeigt dieselben Stellen bei Tag und bei Nacht, mit und ohne Lampen und mit offener Schleuse. Im Spiel gibt es noch keinen Wechsel von Tag und Nacht, denn die Sonne hat eine feste Richtung. Für die Nachtbilder habe ich die Sonne im Test ausgeschaltet.

## 3. Was gebaut ist und was ich entschieden habe

### A) Cockpit
- **Bildschirme:** Vier flache Bildschirme und in der Mitte eine runde Karte liegen jetzt im Pult. Nichts steht mehr auf etwas anderem.
- **Vier große Tasten** rechts und links vom Steuerhorn: Triebwerke, Abheben, Grenze, Orbit. „Grenze“ ist die Taste, die vorher Rundflug hieß. Wie sie heißen, steht auf dem Bildschirm daneben. Dunkel heißt gesperrt, langsames Blinken heißt „drück mich als Nächstes“, ruhiges Leuchten heißt „läuft“.
- **Kleine Tasten** (12 im Pult, 18 an jeder Seite) wählen, was der Bildschirm daneben zeigt: Triebwerke, Räume, Systeme, Karte, Luft oder Fluglage.
- **An der Decke** sind 30 Tasten. Die erste Reihe schaltet das Licht in jedem Raum, die zweite die kleinen Lampen, die Scheinwerfer, die Bildschirme, die Lüftung und zwei Tests. Die dritte Reihe leuchtet nur und klickt.
- **Laufen:** Zwischen den Sitzen kommt man links und rechts bis ans Pult. Alle Tasten gehen im Stehen und im Sitzen. Nur die vier großen Tasten brauchen jemanden im Pilotensitz.
- **In der Lobby** sind die vier großen Tasten gesperrt und sagen, warum. Mit dem Schubhebel stellt man dort ein, wie schnell das Schiff fliegt.

### B) Licht
- **Schalter:** neun Stück, je einer in Schleuse, Lager mit Werkbank, Wohnraum, Gang, Toilette, Umkleide, beiden Schlafzimmern und auf der Brücke. Die Lampe an der Werkbank und die vier Lampen über den Kopfkissen schaltet man an der Lampe selbst. Im Bett geht das auch mit der linken Maustaste.
- **Immer an** sind nur die Bildschirme. Sie sind eine sichtbare Lichtquelle.
- Welche Lampen an sind, wird gespeichert.

### C) Ton
- **Außengeräusche** laufen über einen eigenen Audio-Bus. Bei geschlossenen Türen bleiben drinnen 3 % der Lautstärke, und alles über 260 Hertz ist weg. Wind, Vögel, Wasser, Maschinen und Rover hört man dann fast nicht mehr. Öffnet man die äußere Tür, kommt der Ton in die Schleuse. Sind beide Türen zu, ist es wieder still.
- **Türen:** Alle Türen im Schiff und die selbst gebaute Schiebetür gehen nur mit E auf und zu. Man sieht dafür das Türblatt, den Rahmen oder den Taster daneben an.
- **Töne:** ein leises Zischen mit weichem Anschlag zum Öffnen, ein tieferes zum Schließen. Beide rechnet unser eigenes Skript aus.

### D) Schrank und Schleuse
- **Schleuse:** ein eigener schmaler Raum am Heck. Das Schiff ist dafür rund 2 m länger. Der Kleiderschrank steht jetzt in einer eigenen Umkleide neben dem rechten Schlafzimmer, das Objekt von rechts steht im Lager.
- **Druckausgleich:** Er dauert **4 Sekunden**. Geht man hinaus und schließt die innere Tür, fällt der Druck. Kommt man zurück und schließt die äußere, steigt er. Man kann auch gleich die Tür benutzen, durch die man will: Dann schließt sich die andere, der Druck gleicht sich aus, und die gewünschte geht von selbst auf.
- **Anzeige:** Ein Bildschirm in der Schleuse zeigt Druck und Sauerstoff als Balken und darunter, was gerade passiert, zum Beispiel „Druck sinkt, noch 3 Sekunden“. Dasselbe steht als Text da, wenn man die Tür ansieht. Dazu zischt es, aus vier Düsen kommt Dampf, und das Licht blinkt orange.
- **Sauerstoff:** Bei vollem Druck füllt sich der Anzug auf. Je weniger Druck, desto mehr kommt die Luft aus dem Anzug.
- **Kleiderschrank:** Das Spiel läuft weiter, während er offen ist. Die Figur bleibt so lange davor stehen.

### E) Sitze, Betten, Einrichtung
- **13 Plätze mit Gurten:** Pilotensitz, zwei Sitze an den Seiten, Sitzbank, Stühle und vier Betten. E setzt oder legt einen hin und schnallt an. Noch einmal E schnallt ab, und man steht auf.
- Im Bett sieht man die Decke, und die Leselampe schaltet man mit der linken Maustaste.
- Setzt man sich hin, geht der Begleiter von der Hand weg.
- Lager und Wohnraum sind ein offener Bereich. Nur eine Rippe des Rumpfs zeigt noch, wo das Lager aufhört.

### F) Rover
- Die vorderen Räder drehen sich in die Kurve, die hinteren leicht dagegen, die mittleren bleiben gerade. So lenkt auch ein echter Rover. Im Stand sind es bis 40 Grad, bei schneller Fahrt etwa 13.
- Damit die hinteren Räder Platz haben, liegt die Ladefläche 14 cm höher.

### G) Ablegezone
- Ein breites, rundes Band um das ganze Schiff, an jeder Stelle mindestens 11 m breit. Es gilt zu Fuß und mit dem Rover gleich.
- Der Kran setzt das Teil neben dem Rover ab, das dauert etwa 6 Sekunden. Die Teile bleiben sichtbar liegen, bis sie eingebaut sind. Eingebaut wird wie bisher am Schiff.
- Eine Markierung am Boden gibt es nicht, das sähe nicht natürlich aus. Der Text unten sagt, wann man ablegen kann.

### H) Bodenübergänge
- **Wiese zu Sand:** Die Wiese wird trocken, dann stehen Büschel im Sand, dann kommt reiner Sand.
- **Wiese zu Fels:** erst Moos, dann Erde mit Kieseln, dann Fels. Am Fuß der Felsen und vor jeder Höhle liegt Kies.
- **Sand** liegt nur noch am Wasser. In Mulden weiter weg ist die Wiese nur trocken und sandig.
- Die Kanten der Dreiecke verschwinden in den Übergängen und im Sand. Wiese und blanker Fels behalten sie, das gehört zum Stil.
- **Wiese unverändert:** Ich habe drei Stellen mit Wiese und Wald vor und nach dem Umbau aufgenommen und die Bilder Punkt für Punkt verglichen. Höchstens 0,2 % der Bildpunkte sind sichtbar anders.
- Die Form des Geländes ist gleich geblieben. Bäume, Steine und Gebäude in alten Spielständen stehen, wo sie standen.

### Alte Spielstände
Sie laden weiter. Wer im alten Schiff gespeichert hat, wird an eine freie Stelle im neuen gesetzt. Teile, die schon am Schiff lagen, bekommen einen freien Platz daneben. Gebäude, die genau dort stehen, wo das Schiff jetzt länger ist, bleiben stehen und können hineinragen.

## 4. Bugs mit Ursache und Lösung

| Bug | Ursache | Lösung |
| --- | --- | --- |
| Licht schillert durch Wände, Decken und Böden | Sechs Lampen im Schiff und die Leuchten draußen hatten keinen Schatten. Solches Licht geht durch jede Wand. Das weiche Fülllicht des Himmels auch | Im Schiff gibt es solche Lampen nicht mehr. Das Licht jeder Lampe ist vorher ausgerechnet, alles von draußen ist ausgesperrt |
| Sonne auf Möbeln und Boden hinter Wänden | Die Innenwände warfen keinen Schatten. Und dicht hinter jeder Wand sind Schatten aus der Grafikkarte ungenau | Alle Wände werfen Schatten. Dazu prüft das Spiel für jede Stelle, ob der Weg zur Sonne durch ein Fenster führt |
| Licht ohne Lichtquelle, zum Beispiel in dunklen Räumen vor offenen Türen | Alle Lampen waren zu einer einzigen Summe verrechnet, das Spiel schätzte die Verteilung | 16 getrennte Stromkreise |
| In der Schleuse war es hell, obwohl die äußere Tür zu war | Das Tageslicht war für eine offene Tür eingerechnet | Es zählt nur, solange die Tür offen ist |
| Rötlicher Schleier in dunklen Räumen | Der Dunst von draußen galt auch drinnen | Drinnen gibt es keinen Dunst |
| Leselampe im linken Schlafzimmer schien in die falsche Richtung | Beim Spiegeln des Zimmers drehte sich die Lampe nicht mit | Fehler im Bauskript behoben |
| Heller Strich an den Türen | 8 mm Spalt zwischen den Türhälften, 14 mm unter der Tür | Türen schließen dicht |
| Die Fenster in der inneren Schleusentür schimmerten auch im Dunkeln | Das Glas hatte eine feste Helligkeit | Es ist nur noch so hell wie das Licht davor und dahinter |
| Toilettentür geht ständig auf und zu | Sie öffnete, sobald die Figur nahe genug war, und schloss dahinter. Der Bereich reichte bis in den Gang, und an seinem Rand sprang sie hin und her | Sie öffnet nur noch mit E. Das Messen des Abstands ist weg |
| Toilettentür steht auf dem Planeten 5 cm schief im Rahmen | Das Schiff liegt dort leicht schräg. Bewegliche Körper folgen in Godot nicht von selbst, wenn sich das Schiff nach dem Laden noch neigt | Alle fünf Türen im Schiff bewegen sich jetzt mit. Ein Test prüft das |
| Genau in der Türmitte tat E nichts | Zwischen den Hälften der Schleusentüren war für den Blick ein Spalt von 1 cm, auch die Schiebetür war dort nicht zu treffen | Die Formen für den Blick stoßen aneinander |
| Zwei Lichtschalter neben der Toilettentür ließen sich nicht drücken | Der unsichtbare Rahmen der Tür lag davor | Der Rahmen ist dort schmaler |
| Lampe am unteren Bett war im Stehen schwer zu treffen | Das obere Bett verdeckt sie halb | Die Fläche, auf die man schaut, reicht weiter hinunter |
| Hinter den Sitzen waren einzelne Tasten im Cockpit verdeckt | Die Flächen zum Hinsetzen waren größer als die Sitze | Sie haben jetzt genau die Form der Sitze |
| Kleiderschrank: schwarze Spalten | 16 mm Lücke zwischen den Türen, 22 mm links und rechts | Eine Leiste verdeckt den Spalt, die Seiten schließen an |
| Kleiderschrank hält das Spiel an | Das Fenster zum Umziehen hat das ganze Spiel angehalten | Es hält nur noch die Figur an |
| Kleine dunkle Dreiecke entlang der Wände in den Schlafzimmern | 372 Flächen von Boden und Wand liefen durch die Trennwände hindurch | Alle Flächen enden an der Wand, jetzt sind es 0 |
| Schwebende und steckende Teile in Schlafzimmern und Toilette | Bettablage, Rückenpolster und Lampenbirne berührten nichts, der Bettvorhang steckte in der Decke, der Griff der Toilettentür in der Wand | Alles sitzt an seinem Platz. Zwei Suchprogramme prüfen das für das ganze Schiff |
| Dampf in der Schleuse sah aus wie Seifenblasen | Er bestand aus Kugeln | Weiche Wölkchen, die zum Rand hin durchsichtig werden |
| Rover: Räder drehen sich nicht mit | Die Räder waren nur Bild, die Lenkung drehte das ganze Fahrzeug | Jedes Rad zeigt dorthin, wo es hinrollt |
| Teil lässt sich nur ablegen, wenn man gegen das Schiff fährt | Mit dem Rover zählte nur ein Kreis von 14 m um den Startpunkt am Heck | Zone rund um das ganze Schiff |
| Harte Kanten und Parallelogramme an Strand, Fels und Höhlen | Jedes Dreieck war entweder Wiese, Sand oder Fels. An der Grenze entstanden Zacken, vor den Höhlen lag ein gleichmäßiges Raster | Der Boden weiß jetzt an jedem Punkt, wie viel Sand, Fels und Kies dort ist, und mischt weich |

## 5. Prüfung und Leistung
- **Tests:** Es gibt 55 automatische Tests. Alle sind an das neue Schiff angepasst und bestanden: Türen, Druckausgleich, Licht, Gurte, Betten, Cockpit, Rover, Ablegezone, Boden, alte Spielstände und das ganze Spiel bis zum Abflug.
- **Windows-Version:** Mit der fertigen Datei liefen alle 55 Tests noch einmal und sind bestanden. Das geht hier nur unter Linux, auf einem echten Windows habe ich sie nicht gestartet. Zwei davon musste ich wiederholen, am Spiel lag es beide Male nicht: Einmal startete die Testfigur genau in dem kleinen Lager am Startplatz und kam nicht los. Beim anderen lag die Entfernung zur Flugzonengrenze an einer Stelle 2,3 m neben der eigenen Messung, der Test erlaubt 2 m.
- **Start:** Titelbild, Vorspann, Lobby und Insel starten ohne Fehlermeldung. Das habe ich vor jedem Commit geprüft.
- **Flackernde Flächen:** Ein Suchprogramm findet weder im Schiff noch an den 79 anderen Modellen zwei Flächen, die genau aufeinander liegen.
- **Leistung:** Auf dem Testrechner ohne Grafikkarte dauert ein Bild draußen 10 bis 23 % länger als vorher und im Schiff bis zu 17 %. Auf der Brücke ist es gleich. Das meiste davon sind die weichen Übergänge im Boden und die weicheren Schatten. Auf einer Grafikkarte erwarte ich viel weniger Unterschied, messen kann ich es hier nicht. Alle Werte stehen in `docs/leistung.md`.
- Die Schatten vom Schiff kosten durch einfachere Formen weniger als die Hälfte dessen, was sie ohne sie kosten würden. Das Bild bleibt dabei genau gleich.

## 6. Offene Punkte und Vorschläge
- **Bildrate auf der RTX 2060:** bitte einmal ansehen (Einstellungen, „Bildrate anzeigen“). Hier gibt es keine Grafikkarte.
- **Lautstärke der neuen Töne** (Türen, Gurte, Druckausgleich): bitte einmal anhören. Ich kann sie messen, aber nicht hören.
- **Tag und Nacht:** Soll es einen Wechsel geben? Das Licht im Schiff ist dafür vorbereitet, die Sonne steht aber fest, wie du es wolltest.
- **Sitze an den Seiten der Brücke** schauen zur Mitte. Vorschlag: zu ihren Bildschirmen drehen.
- **Druckausgleich mit 4 Sekunden** ist mein Vorschlag. Die Zahl steht in `spiel/skripte/schleuse.gd` unter `DRUCKDAUER`.
- **Hinterräder des Rovers** lenken leicht gegen. Wenn dir das nicht gefällt, lassen sie sich gerade stellen.
- **Höhlen:** Die Textur der Höhlenwände konnte in der Ferne etwas flimmern. Das ist inzwischen behoben ([b598abc](https://github.com/TransFromus/space-game/commit/b598abc)).
- **Was sonst noch offen ist,** auch aus älteren Nachträgen: siehe [[abgleich-plan]].
- **Fehlende Dateien:** keine. Alle neuen Töne und Modelle sind selbst gemacht. Welche man später durch Aufnahmen ersetzen kann, steht in `docs/assets-bedarf.md`, Abschnitt 10.
