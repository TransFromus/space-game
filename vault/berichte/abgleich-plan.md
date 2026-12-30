---
name: abgleich-plan
description: Abgleich vom 30.12.2026, jeder Punkt aus Plan, Phasen und Nachträgen mit seinem Stand im Spiel, und was noch von Timon fehlt
---

# Abgleich: Plan, Phasen und Nachträge

Stand 30.12.2026, nach Nachtrag 11. Auftrag von Timon: alle offenen Aufträge, Szenarien, Phasen und Nachträge abarbeiten.

Ich habe jeden Punkt aus dem [[space-game-plan]], den Phasen A bis K und den Nachträgen 2 bis 11 mit dem Spiel verglichen. **Alles, was ohne dich geht, ist gebaut.** Was noch offen ist, sind Entscheidungen, Texte und Bilder von dir. Sie stehen in Abschnitt 1, das Wichtigste zuerst.

## 1. Das brauche ich von dir

| Was | Wo es fehlt | Was ich dann mache |
| --- | --- | --- |
| Was am Schiff kaputtgeht und was vorher war, je ein Satz | Im Vorspann steht an zwei Stellen „Platzhalter“ auf dem Bildschirm | eintragen |
| Namen und letzter Satz für den Abspann | Dort steht noch viermal „Platzhalter: Name“ und einmal „Platzhalter: letzter Satz“ | eintragen |
| Ein Satz des Begleiters beim Abflug | Ersatz für „noch nie geflogen“. Zurzeit wechseln sich drei andere Sätze ab, es fehlt also nichts Sichtbares | eintragen |
| Name des Spiels, Namen der zwei Begleiter, Namen für Chronostrahl und Baumstrahl | Überall stehen vorläufige Namen | an je einer Stelle ändern |
| Name, Inhalt und Preis der zwei Erweiterungen | Im Werbebanner steht „Platzhalter“ | eintragen |
| Das Bild `docs/referenz/stil-referenz.png` | Es ist nie angekommen. Der Look folgt bisher deiner Beschreibung | vergleichen und Farben nachstimmen |
| Die Bilder aus `docs/bugs/` | Auch sie sind nie angekommen | mit den Reparaturen vergleichen |
| Ein Blick auf die Bildrate (Einstellungen, „Entwicklermodus“) und ein Ohr für die neuen Töne | Hier gibt es keine Grafikkarte und keine Lautsprecher | nachbessern, falls nötig |
| Die Pull Requests 1 bis 4 übernehmen, in dieser Reihenfolge | Auf `main` liegt noch der Stand von vor Nachtrag 4 | nichts, dann ist alles im Hauptstand |

Kleinere Fragen ohne Eile stehen in [[space-game-offene-punkte]].

## 2. Phasen

| Phase | Punkte | Stand |
| --- | --- | --- |
| A: Grafik und Sound | Low Poly statt Blöcke, Gras, Wälder, Flüsse, neue Töne, nur freie Quellen | gebaut |
| B: Erster Planet | echtes Gelände, Laufen ohne Springen, Hänge und Stufen gehen von selbst | gebaut |
| C: Vorspann | Flug, Fehlfunktion, Absturz, der Begleiter scannt das Schiff und zeigt die Liste der Teile | gebaut, zwei Sätze fehlen von dir |
| D: Steuerung und Begleiter | Baumenü auf Q, Begleiter mit Tab an der linken Hand, seltene Kommentare, drei neue Sätze, Abbauen mit linker Maustaste, alle Tasten änderbar | gebaut. Den Weg zeigt er nicht mehr, dafür gibt es Kompass und Karte (Nachtrag 7) |
| E: Rohstoffe | Holz und Stein am Anfang, keine Minimap | gebaut. Eisen und Kohle kamen mit Phase K dazu |
| F: Steam | | ruht, so entschieden |
| G: Kernmechaniken | Werkzeuge, unreine Rohstoffe, Sprint, Leben und Sauerstoff, Husten, Fallschaden, Tod mit leerem Rucksack, Lager, Stapel bis 100, Upgrades erst nach dem Bau, Fahrzeug mit Kran, Versionsnummer im Spielstand | gebaut |
| G: Szenarien für die Schiffsteile | vier Verteilungen, in jeder liegen manche Teile nah und manche weit weg, dazu drei Stufen Schaden, ausgelost bei jedem neuen Spiel | gebaut |
| H: 3D-Lobby | Schiff im Weltraum, Planet vom Cockpit aus wählen, Vorteile und Nachteile, Werbebanner, vier Betten, Küche, Toilette | gebaut, Texte der Erweiterungen fehlen von dir |
| I: Drohnen, Laser, Werkzeuge | fünf Stationen mit je einer Drohne, Chronostrahl, Baumstrahl, Laser-Rad, Stümpfe, Nachwachsen, Schläge je Werkzeug, Hotbar, Vorschaubilder, begehbares Schiff | gebaut |
| J: Look und Sound | Audio-Busse mit Reglern, Stimme des Bordcomputers und des Begleiters, Musik je Zustand, ein Stil für alles, Lizenzliste | gebaut. 18 Sätze des Begleiters `geist_a`, alle von `geist_b` und vier vom Bordcomputer haben noch keine Aufnahme, weil Aufnahmen Geld kosten |
| K: Höhlen, Kohle, Helmlampen | begehbare Höhlen, eine mit See, Eisen und Kohle dort, Kohle im Generator, Kohleverdichter, zwei Helmlampen mit Taste L | gebaut |

## 3. Nachträge

| Nachtrag | Punkte | Stand |
| --- | --- | --- |
| 2: Erze, Horizont, Schrank, Charakter | Erz im Fels mit Lücke danach, Land am Horizont, Schrank ohne Fehler, Figur und Begleiter wählen, Farben einzeln, getrennte Sätze je Persönlichkeit | gebaut |
| 2b: Höhlen, Kohle, Helm-Licht | siehe Phase K | gebaut |
| 3: Cockpit-Start und Ende | Pilotensitz, vier Tasten nacheinander, Flugzone mit 50 m, Triebwerksausfall, Reparaturpunkt, Endsequenz mit Abspann, beide Werte im Spielstand | gebaut, Text im Abspann fehlt von dir |
| 4: Stil | Pastell, Sonnenuntergang, eine Umgebung für alle Planeten, kantige Formen, Meer mit Schaum, neue Oberfläche | gebaut, das Vergleichsbild ist ohne die Referenz nur halb |
| 5: Schiff, Strom, Schleuse, Bauen | keine Startkuppel, Generator macht nur Strom, Stromkabel, Luft nur im Kraftfeld, mittlere Maustaste kopiert Gebäude, neue Bauteile, mehrere in einem Zug, Farbroller, kein Gras unter Platten | gebaut |
| 6: Grafikfehler und Cockpit | alle genannten Stellen im Schiff, Anzeigen auf den Bildschirmen, farbige Taster, Hebel und Regler, Lichtschalter überall | gebaut, das Cockpit hat Nachtrag 9 noch einmal verändert |
| 7: Navigation | Kompass, 3D-Karte mit M, Wegpunkte setzen, umbenennen und entfernen | gebaut |
| 8: Boden, Fahrzeug, Baum | Boden ohne Parallelogramme, Rover, Bäume wachsen aus einer Knospe, Zeitrückkehr nur für Steine | gebaut |
| 9: Cockpit, Licht, Schleuse, Gurte, Rover, Boden | 30 Punkte | gebaut, siehe [[nachtrag-9]] |
| 10: Karte, Anzeigen, Insel | 8 Punkte | gebaut, siehe [[nachtrag-10]] |
| 11: Aufwachen im Bett, Cockpit, Pilotensitz, Regale, Laser | 8 Punkte | gebaut, siehe [[nachtrag-11]] |

Fast jeder Punkt wird von einem der 61 automatischen Tests geprüft, das Aussehen von Bildern aus dem Spiel. Vorspann, Ankunft und Abflug habe ich mit dem längeren Schiff noch einmal angesehen.

## 4. Was beim Abgleich aufgefallen ist
Vier kleine Reste aus früheren Nachträgen, alle behoben:

| Was | Commit |
| --- | --- |
| Der Begleiter sprach von „der blauen Kuppel“, auch wenn gar keine stand. Seit Nachtrag 5 gibt es am Schiff keine mehr | [101146d](https://github.com/TransFromus/space-game/commit/101146d) |
| Im Baumenü stand bei der Schiebetür noch, dass sie von selbst aufgeht | [3ddf721](https://github.com/TransFromus/space-game/commit/3ddf721) |
| In der Planetenauswahl stand noch, dass der Generator draußen Luft macht | [0df8a90](https://github.com/TransFromus/space-game/commit/0df8a90) |
| Höhlenwände konnten in der Ferne leicht flimmern | [b598abc](https://github.com/TransFromus/space-game/commit/b598abc) |

Außerdem stimmt die Liste der Sätze in [[space-game-begleiter]] wieder mit dem Spiel überein, elf davon waren veraltet.

## 5. Bewusst nicht gebaut
So steht es im Plan unter „Offen, nicht bauen“: Belohnungen, Shop, Schwerkraft pro Planet, Planetenluft und Regen, Texturen des Begleiters, zweiter Planet, Multiplayer. Dazu ruht Steam. Sag Bescheid, wenn eines davon drankommen soll.

Verknüpft mit [[space-game-plan]], [[space-game-offene-punkte]], [[nachtrag-9]], [[nachtrag-10]] und [[nachtrag-11]].
