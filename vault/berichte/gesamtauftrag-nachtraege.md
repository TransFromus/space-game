---
name: gesamtauftrag-nachtraege
description: Bericht zum Gesamtauftrag vom 29.12.2026 (Nachträge 2 bis 8) mit Status, Commits, Entscheidungen, Fehlern und offenen Punkten
---

# Bericht: Gesamtauftrag Nachträge 2 bis 8

Auftrag vom 29.12.2026. Vorheriger Bericht: [[kleiderschrank-editor]]

## 1. Status je Nachtrag

| Nachtrag | Stand | Commits |
| --- | --- | --- |
| 2: Erze, Horizont, Schrank, Charakter | fertig | [d54307d](https://github.com/TransFromus/space-game/commit/d54307d) |
| 2b: Höhlen, Kohle, Helm-Licht | fertig, gegen den Auftrag geprüft | [0be911d](https://github.com/TransFromus/space-game/commit/0be911d), [c96557d](https://github.com/TransFromus/space-game/commit/c96557d), [e9284f5](https://github.com/TransFromus/space-game/commit/e9284f5), [012de4f](https://github.com/TransFromus/space-game/commit/012de4f), [37a69f1](https://github.com/TransFromus/space-game/commit/37a69f1) |
| 3: Cockpit-Start und Ende | fertig, gegen den Auftrag geprüft | [bc49f67](https://github.com/TransFromus/space-game/commit/bc49f67), [f16e2f0](https://github.com/TransFromus/space-game/commit/f16e2f0), [4cb8f6e](https://github.com/TransFromus/space-game/commit/4cb8f6e), [1c9a81d](https://github.com/TransFromus/space-game/commit/1c9a81d), [52b098b](https://github.com/TransFromus/space-game/commit/52b098b), [2955c02](https://github.com/TransFromus/space-game/commit/2955c02), [abf2abe](https://github.com/TransFromus/space-game/commit/abf2abe), [3c2b534](https://github.com/TransFromus/space-game/commit/3c2b534), [9931dd2](https://github.com/TransFromus/space-game/commit/9931dd2) |
| 4: Stilumstellung | fertig, nur der Vergleich mit der Stilvorlage fehlt | [cb3f96f](https://github.com/TransFromus/space-game/commit/cb3f96f), [58ecff8](https://github.com/TransFromus/space-game/commit/58ecff8), [6457157](https://github.com/TransFromus/space-game/commit/6457157), [5b79808](https://github.com/TransFromus/space-game/commit/5b79808), [dc3d8ae](https://github.com/TransFromus/space-game/commit/dc3d8ae), [5b538cb](https://github.com/TransFromus/space-game/commit/5b538cb), [a956df0](https://github.com/TransFromus/space-game/commit/a956df0), [a58b8a1](https://github.com/TransFromus/space-game/commit/a58b8a1) |
| 5: Schiff, Strom, Schleuse, Bauen | fertig | [ab54e73](https://github.com/TransFromus/space-game/commit/ab54e73) |
| 6: Grafikbugs und Cockpit-Bedienung | fertig, nur der Vergleich mit den Testbildern fehlt | [3385ae1](https://github.com/TransFromus/space-game/commit/3385ae1) |
| 7: Navigation | fertig | [9e87289](https://github.com/TransFromus/space-game/commit/9e87289) |
| 8: Boden, Fahrzeug, Baum | fertig | [6661b5d](https://github.com/TransFromus/space-game/commit/6661b5d) |

## 2. Was gebaut ist und was ich entschieden habe

### Nachtrag 2: Erze, Horizont, Schrank, Charakter
- **Erz im Fels:** In den Höhlenwänden sind jetzt echte Nischen ausgehauen, das Erz steckt darin. Draußen steckt es in eigenen Felsbrocken. Baut man es ab, bleibt das Loch leer. Nach einer Weile wächst das Erz im Loch nach, wie vorher auch.
- **Land am Horizont:** Sechs ferne Inseln an drei Seiten, etwa 1000 bis 1400 Meter weit weg. Die übrigen Seiten zeigen nur Meer. Man kann nicht hin.
- **Schrank:** Material und Textur waren schon im Kleiderschrank-Umbau repariert ([4de2043](https://github.com/TransFromus/space-game/commit/4de2043)). Ich habe nachgesehen, nichts ist mehr schwarz. Die Türen gehen auf wie vorher.
- **Figur:** Mann oder Frau, sieben Augenfarben, Anzug, Hose, Schuhe, Handschuhe, Streifen und Visier einzeln. Drehen mit gedrückter linker Maustaste. Klickt man eine Augenfarbe an, nimmt die Figur den Helm ab, sonst sähe man die Augen nicht.
- **Begleiter:** Zwei Persönlichkeiten, `geist_a` und `geist_b`. Namen und Geschlecht stehen nur in `spiel/geister.cfg`. Jede hat ihre eigene Datei mit Sätzen und ihren eigenen Ordner für Aufnahmen. Fehlt eine Aufnahme, bleibt der Begleiter still.
- **Muster:** Nur der Platz für spätere Muster ist vorbereitet, im Fenster sieht man davon nichts. Kaufen kann man nichts.

### Nachtrag 2b und 3: Höhlen und Cockpit
- Beides war schon gebaut. Ich habe jeden Punkt mit dem neuen Auftrag verglichen und getestet, es war nichts zu ändern. Einzelheiten: [[nachtrag-hoehlen-kohle-helm]] und [[nachtrag-3-cockpit-ende]].
- Die Helmlampen liegen auf L, das Schiff schwebt auf 20 Metern, die Flugzone reicht 50 Meter über den Inselrand.

### Nachtrag 4: Stilumstellung
- Fertig, Einzelheiten in [[nachtrag-4-stil]]. Das Bild `docs/referenz/stil-referenz.png` fehlt noch. Deshalb ist in `docs/referenz/vergleich-ingame.png` die rechte Hälfte leer.
- 60 Bilder pro Sekunde auf der RTX 2060 kann ich hier nicht messen, hier gibt es keine Grafikkarte. In den Einstellungen gibt es dafür „Bildrate anzeigen“.

### Nachtrag 5: Schiff, Strom, Schleuse, Bauen
- **Startbereich:** Kuppel und Kraftfeld am Schiff sind weg. Vor der Rampe stehen jetzt Leuchten am Weg, ausgeladene Fracht, ein kleines Sonnensegel mit Funkgerät und Trümmer. Die rechte Seite bleibt frei, dort fährt das Fahrzeug vor.
- **Schleuse:** Ein Raum am Heck mit zwei Türen. Es ist immer nur eine offen. Im Schiff und in der Schleuse atmet man, draußen nicht. Nach dem Tod wacht man in der Schleuse auf.
- **Strom:** Generatoren machen nur Strom. Das Stromkabel verbindet zwei Geräte, höchstens 25 Meter, und Strom fließt über Geräte weiter. Das ist die Platzhalter-Fassung: Das Kabel hängt frei, ohne Masten und Steckdosen. Verbraucher sind Drohnenstation, Kohleverdichter, Reinigungsmaschine und Kraftfeldgenerator.
- **Kraftfeldgenerator:** Nur er macht draußen Luft, und er braucht Strom. Weil man ihn jetzt früh braucht, kostet er weniger (60 Holz, 80 Stein statt 180 und 220), und man darf drei bauen.
- **Alte Spielstände:** Dort gab es keine Kabel. Beim Laden hängt sich jedes Gerät von selbst an den nächsten Generator.
- **Mittlere Maustaste:** Mit dem Lasergerät in der Hand öffnet sie wie bisher das Laser-Rad. Sonst nimmt sie das angesehene Gebäude als Vorlage, mit Farbe und Richtung. Gebaut wird erst mit Linksklick.
- **Neue Bauteile:** Wand mit Streben, Brüstung, Durchgang, Tür, Schiebetür, Fensterwand, Panoramafenster, Schrägdach, Glasdach. R dreht das Schrägdach. Das Baumenü hat vier Reiter, damit alles ins Bild passt.
- **Mehrere auf einmal:** Taste halten und ziehen. Böden und Dächer füllen eine Fläche (höchstens 64 Stück), Wände eine Reihe. Was nicht passt oder zu teuer ist, wird rot und ausgelassen.
- **Farbroller:** Zwölf Farben und sechs Muster für alle Wände, Türen und Fensterwände. Streichen kostet nichts.
- **Pflanzen:** Unter allem Gebauten verschwinden Gras und Pflanzen. Reißt man es ab, kommen sie zurück.

### Nachtrag 6: Grafikbugs und Cockpit-Bedienung
- **Ohne Testbilder:** `docs/bugs/` ist nicht angekommen. Ich habe nach den Beschreibungen gearbeitet. Damit nichts übersehen wird, sucht ein neues Werkzeug (`werkzeuge/durchdringung.py`) alle Stellen, an denen Möbel durch Wand, Boden oder Decke gehen. Vorher waren es rund 90, bis zu 39 cm tief. Übrig sind das Generatorrohr, das absichtlich in die Decke führt, und Teile, die bündig in der Decke sitzen (höchstens 2,5 cm).
- **Vordere Monitore:** Zwei stehen aufrecht neben dem Pilotensitz. Links die Karte der Flugzone mit Abstand zur Grenze und Warnung, rechts der Zustand des Schiffs. Was ein Taster tut, steht auf dem mittleren Bildschirm darüber.
- **Taster:** Vier Farben, kein Text darauf.
- **Lichtschalter:** Zwölf Schalter in neun Räumen. Welche Lampen an sind, wird gespeichert. Durch offene Türen fällt Licht in dunkle Räume.
- **Optionale Bedienelemente:** Keins davon ist für den Start nötig, und keins kann ihn aufhalten.
  1. *Kippschalter Kabinenlicht:* Im Dunkeln sieht man beim Rundflug besser hinaus.
  2. *Kippschalter Scheinwerfer:* Das Licht am Bug sieht man von innen und außen, der Schalter hat also eine echte Wirkung.
  3. *Drehregler Bildschirmhelligkeit (drei Stufen):* Passt zum dunklen Cockpit.
  4. *Schubhebel (langsam, normal, schnell):* Zum Anschauen fliegt man langsam, für die Strecke schnell.
  5. *Steuerhorn:* Es bewegt sich mit, wenn man lenkt. So sieht man, dass man selbst fliegt.

### Nachtrag 7: Navigation
- **Wegweisung des Begleiters:** Entfernt, mit den Lichtpunkten, den Sätzen und ihren Aufnahmen. Die Taste E benutzt jetzt immer nur das, was man ansieht.
- **Kompass:** Eine Leiste oben in der Mitte mit den Himmelsrichtungen. Schaut man in Richtung Schiff, steht dort „Absturzstelle“ mit der Entfernung. Sind alle Teile eingebaut, heißt es „Raumschiff“. Schaut man weg, verschwindet der Name.
- **Karte:** Taste M (frei belegbar). Die Insel dreht sich langsam, ein Knopf hält sie an. Ziehen dreht und kippt, das Mausrad zoomt, die mittlere Maustaste verschiebt. Das Spiel steht so lange still. Die Berge sind etwas höher als in echt, sonst sähe man sie kaum.
- **Wegpunkte:** Rechtsklick auf die Karte setzt einen, ein Knopf setzt einen dort, wo man steht. In der Liste kann man sie umbenennen und entfernen. Höchstens zwölf. Der angeklickte steht auf dem Kompass und als Lichtsäule mit Namen in der Welt, immer nur einer zugleich. Noch ein Klick schaltet ihn aus. Alles wird gespeichert.
- **Höhlen** sind auf der Karte nicht eingezeichnet, damit man sie selbst entdeckt.


### Nachtrag 8: Boden, Fahrzeug, Baum
- **Boden:** Statt gleichmäßiger Vierecke besteht das Gelände jetzt aus unregelmäßigen Dreiecken, wie bei den Felsen. Jedes Dreieck hat eine eigene Farbe aus derselben Palette. Der Spieler läuft auf genau den Flächen, die man sieht. Bäume und Steine stehen in alten Spielständen an derselben Stelle wie vorher.
- **Fahrzeug:** Aus dem Kran-Laster ist ein Rover geworden: sechs Räder ohne Luft wie bei einem Mondauto, vorn eine Glaskanzel, in der Mitte ein drehbarer Kranarm mit Magnetgreifer, hinten eine Plattform mit Klammern, am Heck ein Reaktor. Der stärkere Motor zeigt sich als leuchtende Energiezellen statt als Auspuff.
- **Baum:** Mit dem Anreicherungsstrahl erscheint auf dem Stumpf eine Knospe, daraus wird ein Sprössling, dann ein junger Baum, der von unten in Stufen größer wird. Das dauert mit dem Laser 4 Sekunden. Wächst ein Baum von allein nach, sind es 9 Sekunden.
- **Zeitrückkehr:** Die rückwärts laufende Animation gibt es nur noch bei Steinen und Erz. Erz habe ich dazugezählt, weil es Gestein ist.


### Leistung
- Draußen dauert ein Bild auf dem Testrechner ohne Grafikkarte 13 bis 22 % länger als vor dem Auftrag, im Weltraum ungefähr gleich lang. Das meiste davon ist der neue Boden. Er ist deshalb in Stücke geteilt, und nur was im Bild ist, wird gezeichnet. Alle Werte stehen in `docs/leistung.md`.
- **60 Bilder pro Sekunde auf der RTX 2060 sind nicht nachgemessen**, denn hier gibt es keine Grafikkarte. Prüfen kann man es mit Einstellungen, „Bildrate anzeigen“.


### Prüfung
Alle Tests liefen am 30.12.2026 gegen die fertige Windows-Datei, gestartet mit Godot unter Linux. Unter Windows selbst ist sie nicht ausprobiert.

## 3. Bugs mit Ursache und Lösung

| Bug | Ursache | Lösung |
| --- | --- | --- |
| Erz lag als Klumpen auf dem Boden vor der Wand | Die Höhlen hatten nur Stellplätze auf dem Boden | Nischen in der Wand, das Erz füllt sie genau aus |
| Pflanzen wuchsen durch Bodenplatten | Gras und Büsche wussten nichts von Gebäuden | Jedes Bauteil meldet seine Fläche, dort werden die Pflanzen ausgeblendet |
| Vor manchen Erzfelsen konnte man nicht stehen | Das Loch zeigte an steilen Hängen über eine Kante hinaus | Das Loch dreht sich zu einer Seite, vor der man stehen kann |
| Cockpit-Sitz: Gurte neben der Sitzfläche, Textur flackert | Gurte und Polster lagen auf derselben Ebene, und die Gurte waren gerade, das Polster schräg | Gurte folgen beiden Polstern mit Abstand, dazu ein Schloss und eine Kopfstütze mit Haltern |
| Cockpit: Seitenmonitore steckten in der Wand | Das Pult war breiter als der Platz zwischen den Spanten | Pult schmaler, Monitore an Armen vor der Wand. Direkt auf der Wandfläche ging es nicht, dort beginnt das Fenster |
| Lager-Decke: Rohre gingen durch Decke und Stützen | Die Rohre liefen in einem Stück durch alle Räume | Je Raum eigene Rohre mit Flansch an der Wand und Schellen |
| Lager-Decke: dunkle Flecken | Der Schatten der Rohre wurde grob in die Deckenplatten gerechnet | Rohre bekommen ihr Licht getrennt und werfen dort keinen Schatten mehr |
| Lager-Regale: Kisten und Fässer in den Schienen | Die Ladung war stark verdreht und zu breit | Ladung gerade, schmaler und genau auf Bodenhöhe |
| Werkbank: Werkzeuge steckten im Paneel, Schattenflecken | Kein Abstand zum Paneel, Schatten wie an der Decke | Werkzeuge hängen an Haken 1,4 cm davor und werden getrennt beleuchtet |
| Wand-Monitor: Halterung schwebte | Die Halterung war für eine dünnere Wand gebaut | Platte liegt auf dem Paneel, der Arm hält den Monitor |
| Schmaler Wandstreifen: Pflanzen und dunkle Streifen in Boden und Wand | Das Pflanzenregal war breiter als sein Platz, Blätter ragten heraus | Regal schmaler, Blätter bleiben zwischen den Pfosten |
| Küche: Lücken an den Fliesen, Unterschränke im Boden | Die Küche ging über zwei Spanten hinweg und stand zu tief | Küche passt genau zwischen die Spanten, steht auf dem Boden, Fliesen schließen an |
| Toilette: Abstand zu Wand und Boden | Wandpaneele sind 2,5 cm dick, das war nicht eingerechnet | Becken und Spülkasten sitzen an Paneel und Boden |
| Raumübergänge: Deckenbalken gingen durch Trennwände | Ein Balken über die ganze Länge | Ein Balken je Raum |
| Boden: Parallelogramme an Strand und Klippen | Das Gelände war ein gleichmäßiges Raster aus 2-Meter-Feldern, alle in dieselbe Richtung geteilt. Zwei Dreiecke teilten sich eine Farbe und sahen zusammen wie ein Parallelogramm aus | Eckpunkte sind verschoben, die Teilung wechselt, jedes Dreieck hat eigene Farbe und eigenes Licht |
| Nur in der Windows-Version: Schalter, Regler und Schubhebel im Cockpit reagierten nicht | Eine leere Liste als Vorgabe im Skript. Beim Bauen der Windows-Datei gingen dadurch die eingestellten Stufen verloren | Keine leere Vorgabe mehr. Die fertige Datei wird jetzt mit denselben Tests geprüft wie das Projekt |

## 4. Offene Punkte
- Namen der zwei Persönlichkeiten und die Sätze von `geist_b` (Vorschlag von mir)
- Hautfarbe und Haarfarbe sind fest. Soll man sie auch wählen können?
- Die Bilder `docs/referenz/stil-referenz.png` und `docs/bugs/` sowie die Datei `vault/areas/space-game-ideen.md` sind nicht im Projekt angekommen
- Stromkabel: Wie soll die endgültige Fassung aussehen, zum Beispiel mit Masten oder Steckdosen in der Wand?
- Kosten von Kabel, Kraftfeldgenerator und den neuen Bauteilen sind mein Vorschlag
- Sechs Sätze von `geist_a` haben neuen Text, weil der Generator keine Luft mehr macht. Die alten Aufnahmen passten nicht mehr und sind entfernt
- Seitenmonitore im Cockpit sitzen an Armen statt flach auf der Wand, weil dort das Fenster beginnt. Bitte ansehen
- Sollen entdeckte Höhlen und das Fahrzeug auf der Karte erscheinen?
- Bildrate auf der RTX 2060 bei mittlerer Grafik: bitte einmal ansehen (Einstellungen, „Bildrate anzeigen“)

Die Liste der fehlenden Stimmen, Bilder und Texte steht in `docs/assets-bedarf.md`.
