---
name: nachtrag-3-cockpit-ende
description: Bericht zu Nachtrag 3 (Cockpit, Startsequenz, Flugzone, Triebwerksausfall, Endsequenz) mit Status, Commits, Entscheidungen und offenen Punkten
---

# Bericht: Cockpit-Start und Ende

Datum: 28.12.2026
Auftrag: [[space-game-nachtrag-3|Nachtrag 3]]
Vorheriger Bericht: [[nachtrag-hoehlen-kohle-helm]]

**Stand:** Alle sechs Teilaufgaben sind gebaut, getestet und hochgeladen. Vor dem Start lief das Projekt ohne Fehler, danach auch.

**Nachtrag 2 fehlt.** Er ist weder hier noch im Projekt-Chat angekommen. Fertig war davor nur der Nachtrag mit den Höhlen. Steht in Nachtrag 2 etwas zum Reparaturpunkt oder zu den beiden Flags, schick ihn bitte noch einmal, dann passe ich das Cockpit daran an.

**Dein Spielstand aus der letzten Testversion passt weiter.** Es bleibt bei Version 8.

## 1. Status je Teilaufgabe

| Teilaufgabe | Stand | Commit |
| --- | --- | --- |
| 1. Cockpit-Sitz und Bedienpult | fertig | [bc49f67](https://github.com/tfrommichen-source/space-game/commit/bc49f67) |
| 2. Knöpfe in der Reihenfolge, Abheben, Rundflug | fertig | [f16e2f0](https://github.com/tfrommichen-source/space-game/commit/f16e2f0) |
| 3. Flugzone | fertig | [4cb8f6e](https://github.com/tfrommichen-source/space-game/commit/4cb8f6e) |
| 4. Triebwerksausfall, Reparaturpunkt, Flags | fertig, Reparaturpunkt ist ein Platzhalter | [1c9a81d](https://github.com/tfrommichen-source/space-game/commit/1c9a81d) |
| 5. Endsequenz | fertig, Namen im Abspann sind Platzhalter | [52b098b](https://github.com/tfrommichen-source/space-game/commit/52b098b) |
| 6. Sprache und Geräusche | fertig, vier Aufnahmen fehlen und bleiben still | [2955c02](https://github.com/tfrommichen-source/space-game/commit/2955c02) |

Danach kamen noch drei kleine Änderungen: ein Fehler im Log, wenn man über die ganze Insel fliegt ([abf2abe](https://github.com/tfrommichen-source/space-game/commit/abf2abe)), F10 im Pilotensitz zum Testen ([3c2b534](https://github.com/tfrommichen-source/space-game/commit/3c2b534)) und eine klarere Tastenliste im Sitz ([9931dd2](https://github.com/tfrommichen-source/space-game/commit/9931dd2)).

## 2. So probierst du es aus
1. Geh im Raumschiff auf dem Planeten nach vorn ins Cockpit und setz dich mit E.
2. **Fehlen noch Schiffsteile, drück im Sitz F10.** Dann sind alle eingebaut. Das geht nur in der Testversion.
3. Schau auf „Triebwerke starten“ und drück die linke Maustaste oder E. Nach etwa sieben Sekunden fällt das Haupttriebwerk aus, und das Schiff setzt wieder auf.
4. Schau vom Pult weg und drück E, dann stehst du auf. Geh hinaus und hinten rechts um das Schiff. Dort leuchtet der Reparaturpunkt, E baut das Teil ein.
5. Setz dich wieder hin und starte noch einmal. Jetzt bleibt alles heil. Danach „Abheben“, „Rundflug“ und „In den Orbit“.
6. Beim Rundflug fliegst du mit WASD, die Maus dreht das Schiff, die Umschalttaste macht es schneller, E beendet ihn.
7. Leertaste oder Esc überspringt am Ende den Flug und den Abspann.

## 3. So läuft es ab

| Schritt | Was passiert | Dauer |
| --- | --- | --- |
| Triebwerke starten | Der Bildschirm prüft vier Dinge der Reihe nach, das Geräusch wird höher, alles vibriert | 5 Sekunden |
| Ausfall | Das Schiff hebt einen Meter ab, stottert, es knallt, im Cockpit wird es dreimal kurz dunkel, dann setzt es auf | 4 bis 5 Sekunden |
| Abheben | Der Bordcomputer zählt, dann steigt das Schiff auf 20 m über dem Boden und schwebt | 13 Sekunden |
| Rundflug | 14 Meter pro Sekunde, mit Umschalttaste 20. Vor Bergen steigt es von selbst | so lange du willst |
| Grenze | Warnung 25 m vor der Grenze, dann bremst das Schiff von selbst und bleibt davor stehen | |
| In den Orbit | Das Schiff dreht sich über die Insel, dann siehst du es von außen, und die Kamera steigt mit | 15 Sekunden, dann ist es schwarz |
| Abspann | Text rollt durch, danach das Hauptmenü | 20 Sekunden |

## 4. Entscheidungen und warum

### Cockpit
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Hinsetzen | Geht immer, auch wenn noch Schiffsteile fehlen. Dann sagt das Pult, was fehlt | So sieht man das Ziel schon früh |
| Blickwinkel | 100 Grad zur Seite, 35 nach oben, 50 nach unten | Weiter sähe man nur Lehne und Wand |
| Aufstehen | E, wenn man keinen Knopf ansieht. Das schaltet die Triebwerke aus. In der Luft geht es nicht | Eine Taste reicht |
| Wo es das Pult gibt | Nur im Raumschiff auf dem Planeten. In der Lobby steht es als Dekoration | Dort fliegt man schon mit Maus und WASD |
| Gesperrte Knöpfe | Sind dunkel. Schaut man sie an, steht da, was noch fehlt | Man rät nicht herum |

### Flug
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| „In den Orbit“ | Ist frei, sobald das Schiff schwebt | Der Rundflug ist freiwillig |
| Landen | **Von mir ergänzt:** Solange das Schiff schwebt, heißt der zweite Knopf „Landen“. Es fliegt von selbst zurück | Sonst käme man ohne Ende nicht mehr hinaus |
| Steuerung | A und D fliegen zur Seite, die Maus dreht | Wie beim Laufen |
| 50 Meter | Gemessen von der Küstenlinie bis zur Mitte des Schiffs | Einfache, klare Regel für jede Seite |
| Meer | Ist jetzt viel größer | Von oben sah man vorher die Kante der Welt |

### Ausfall
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Welches Triebwerk | Immer das Haupttriebwerk. Mit den kleinen Steuerdüsen landet das Schiff noch | Erklärt, warum es nicht abstürzt |
| `ship_repaired` | Wird wahr, wenn das Teil am Reparaturpunkt eingebaut ist | So steht es im Auftrag |
| `final_repair_done` | Wird wahr, wenn der Start danach durchgelaufen ist. **Ab dann fällt nie wieder etwas aus** | Im Auftrag steht nicht, was es bedeutet. Mit „Landen“ kann man mehrmals starten, und jedes Mal reparieren wäre lästig |
| Ersatzteil | Kostet nichts und liegt bereit | Es ist ein Platzhalter |
| Gespeichert wird | Nach dem Ausfall, nach der Reparatur, nach dem gelungenen Start und beim Ende | Nichts geht verloren |
| Alte Spielstände | Fehlen die Flags, gelten sie als „nein“ | So passen alle Stände der Version 8 |

### Ende
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| **Spielende oder Hauptmenü** | **Zurück ins Hauptmenü** | Dort kann man gleich weiterspielen oder neu anfangen |
| Danach | „Auf dem Planeten weiterspielen“ gibt es auch nach dem Ende. Man steht dann im geparkten Schiff | Niemand verliert seine Basis |
| Altes Ende | Die Tafel mit „Zurück in den Weltraum“ ist weg | Der Abspann ersetzt sie |
| Abspann | Spielzeit, Drohnen und Bauteile aus dem Spiel, dazu Platzhalter für Namen und den letzten Satz | Namen trage ich nicht selbst ein |

### Sprache und Geräusche
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| `cockpit_abheben` | Benutzt die Aufnahme, die vorher `abflug` hieß | „Triebwerke bereit. Start in drei, zwei, eins.“ passt genau |
| Die anderen vier | Bleiben still, der Text steht oben im Bild | So steht es im Auftrag |
| Geräusche | Start, Auslaufen, Ausfall und Warnton sind mit einem eigenen Skript berechnet | Kostet nichts und gehört dem Projekt |

## 5. Was geprüft wurde
Zuerst im Projekt, danach noch einmal mit der fertigen Windows-Datei: 14 neue Testprogramme für das Cockpit und 26 ältere für den Rest, alles ohne Fehler.

| Bereich | Geprüft |
| --- | --- |
| Der ganze Weg | An einem Stück, bedient mit Tasten und Mausklicks: hinsetzen, starten, Ausfall, zu Fuß zum Reparaturpunkt, Teil einbauen, zurück, Neustart ohne Ausfall, Abheben, Rundflug, Orbit, Schwarzblende, Abspann, Hauptmenü, Spielstand laden |
| Startsequenz | Jeder Knopf bleibt gesperrt, bis der Schritt davor fertig ist. Landen und neu starten geht auch |
| Flugzone | In 72 Richtungen über die Küste geflogen, langsam und schnell, dazu einmal ganz an der Grenze entlang. Das Schiff kam nirgends weiter als 50 m (Messfehler höchstens 30 cm). Die Warnung kam auf allen vier Seiten 25 m vorher, und es bremste überall ohne Ruck |
| Ausfall | Ohne Reparatur fällt jeder Start aus, nach der Reparatur keiner mehr |
| Spielstand | Sieben Arten geladen, darunter beide Flags, nur eins davon, keins und ein alter Stand ohne die Flags |
| Endsequenz | Von sieben Orten aus, auch von der Küste und neben dem höchsten Berg. Schiff und Kamera blieben immer über dem Boden. Überspringen geht mit Leertaste und Esc |
| Sprache und Geräusche | Alle fünf Ereignisse kommen einmal und zur richtigen Zeit. Fehlt eine Aufnahme, bleibt es still, ohne Fehler im Log |
| Alles andere | Die 26 älteren Programme prüfen den Rest des Spiels. Vier davon musste ich anpassen, drei an das neue Ende und eins an die Kohle aus dem letzten Nachtrag |
| Aussehen | Bilder von Cockpit, Rundflug, Ausfall, Reparaturpunkt, Flug in den Orbit und Abspann angeschaut, gerechnet mit demselben Renderer wie auf einem Spielerechner |
| Leistung | Beim Rundflug muss die Grafikkarte etwa so viel zeichnen wie am Boden. Die Werte stehen in `docs/leistung.md` |

**Nicht geprüft:** ein echter Windows-Rechner und die Bildrate auf einer RTX 2060. Ob Tempo, Geräusche und Blick aus dem Fenster gefallen, kannst nur du sagen.

### Nebenbei behoben
- Nach einem Flug über die ganze Insel standen Fehler im Log, und neue Dinge konnten falsch beleuchtet sein. Der Grund: Es gab mehr Dinge mit eigenem Licht, als die Grafik erlaubte. Die Grenze ist jetzt viermal so hoch.
- Stieg oder flog das Schiff schnell, traf der Blick die Knöpfe nicht. Jetzt geht es bei jedem Tempo.

## 6. Offene Punkte
1. **Nachtrag 2** ist nicht angekommen, siehe oben.
2. **Hält das Triebwerk nach der Reparatur für immer?** Zurzeit ja. Man kann den Auftrag auch so lesen, dass nur der nächste Start gelingt.
3. **Ersatzteil:** Soll es etwas kosten, oder soll man es suchen? Zurzeit ist es umsonst.
4. **Reparaturpunkt:** Eine offene Klappe mit Lichtstrahl, als Platzhalter. Wie soll er am Ende aussehen?
5. **Abspann:** Welche Namen sollen darin stehen, und wie lautet der letzte Satz?
6. **Aufnahmen:** Es fehlen vier Zeilen des Bordcomputers und eine des Begleiters. Dafür gibt es kein Guthaben mehr.
7. **Rückflug in die Lobby:** Früher flog man nach dem Ende im Weltraum weiter. Der Code dafür ist noch da, wird aber nicht mehr benutzt.
8. **Deine Fehlerliste** ist noch nicht angekommen.

## 7. Bedarf an Assets
Die Liste steht in `docs/assets-bedarf.md`, Abschnitt 7: fünf Sprachaufnahmen, vier Geräusche (dafür gibt es berechnete Platzhalter), das Aussehen des Reparaturpunkts und die Texte im Abspann. Es wurde nichts Kostenpflichtiges erzeugt.

Verknüpft mit [[space-game-plan]], [[space-game-offene-punkte]] und [[space-game-entscheidungen]].
