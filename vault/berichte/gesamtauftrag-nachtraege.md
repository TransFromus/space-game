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
| 5: Schiff, Strom, Schleuse, Bauen | fertig | Commit „Nachtrag 5“ |
| 6: Grafikbugs und Cockpit-Bedienung | offen | |
| 7: Navigation | offen | |
| 8: Boden, Fahrzeug, Baum | offen | |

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

## 3. Bugs mit Ursache und Lösung

| Bug | Ursache | Lösung |
| --- | --- | --- |
| Erz lag als Klumpen auf dem Boden vor der Wand | Die Höhlen hatten nur Stellplätze auf dem Boden | Nischen in der Wand, das Erz füllt sie genau aus |
| Pflanzen wuchsen durch Bodenplatten | Gras und Büsche wussten nichts von Gebäuden | Jedes Bauteil meldet seine Fläche, dort werden die Pflanzen ausgeblendet |
| Vor manchen Erzfelsen konnte man nicht stehen | Das Loch zeigte an steilen Hängen über eine Kante hinaus | Das Loch dreht sich zu einer Seite, vor der man stehen kann |

## 4. Offene Punkte
- Namen der zwei Persönlichkeiten und die Sätze von `geist_b` (Vorschlag von mir)
- Hautfarbe und Haarfarbe sind fest. Soll man sie auch wählen können?
- Die Bilder `docs/referenz/stil-referenz.png` und `docs/bugs/` sowie die Datei `vault/areas/space-game-ideen.md` sind nicht im Projekt angekommen
- Stromkabel: Wie soll die endgültige Fassung aussehen, zum Beispiel mit Masten oder Steckdosen in der Wand?
- Kosten von Kabel, Kraftfeldgenerator und den neuen Bauteilen sind mein Vorschlag
- Sechs Sätze von `geist_a` haben neuen Text, weil der Generator keine Luft mehr macht. Die alten Aufnahmen passten nicht mehr und sind entfernt

Die Liste der fehlenden Stimmen, Bilder und Texte steht in `docs/assets-bedarf.md`.
