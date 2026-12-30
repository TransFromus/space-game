---
name: nachtrag-10
description: Bericht zu Nachtrag 10 vom 30.12.2026 (Karte, Anzeigen, Insel-Darstellung) mit Status, Commits, Ursachen der Fehler, Entscheidungen und offenen Punkten
---

# Bericht: Nachtrag 10

Auftrag vom 30.12.2026. Die acht Punkte stehen im [[space-game-plan]] unter „Nachtrag 10“. Vorheriger Bericht: [[nachtrag-9]]

Alle acht Punkte sind gebaut. Es wurde nichts Kostenpflichtiges erzeugt und Steam nicht angefasst.

## 1. Status je Punkt

| Nr. | Punkt | Stand | Commit |
| --- | --- | --- | --- |
| 1 | Bildrate und Eingabeverzögerung nur im Entwicklermodus | fertig | [47dd1b9](https://github.com/TransFromus/space-game/commit/47dd1b9) |
| 2 | Eigenes Symbol für die Absturzstelle | fertig | [6710ec3](https://github.com/TransFromus/space-game/commit/6710ec3) |
| 3 | Halbkreise unter der Karte weg | fertig | [8ed49c6](https://github.com/TransFromus/space-game/commit/8ed49c6) |
| 4 | Ruhiges, sauberes Wasser auf der Karte und in der Welt | fertig | [8b3c1b8](https://github.com/TransFromus/space-game/commit/8b3c1b8) |
| 5 | Rückseite des großen Bergs | fertig | [3d1b479](https://github.com/TransFromus/space-game/commit/3d1b479) |
| 6 | Modell der Absturzstelle und des Flugzeugs auf der Karte | fertig | [a40cfb7](https://github.com/TransFromus/space-game/commit/a40cfb7) |
| 7 | Weiße Würfel auf der Karte weg | fertig | [924a96d](https://github.com/TransFromus/space-game/commit/924a96d) |
| 8 | Entdeckte Höhlen auf der Karte, als Wegpunkt setzbar | fertig | [8ad2912](https://github.com/TransFromus/space-game/commit/8ad2912) |

## 2. Ursachen der Fehler

### Halbkreise unter der Karte
Der Boden der Insel ist in Wirklichkeit ein Viereck von 600 mal 600 Metern, das bis zum Meeresgrund in 8 Metern Tiefe reicht. Der Sockel der Karte ist dagegen rund und wird nach unten schmaler. Deshalb schaute der Meeresgrund an den Seiten unten aus dem Sockel heraus, das waren die hellen Halbkreise. Durch das halb durchsichtige Wasser sah man außerdem die geraden Kanten des Vierecks als dunklere Kreisstücke.

Jetzt endet der Boden auf der Karte an der Wasserlinie, das Wasser ist undurchsichtig, und der Sockel ist rundum und unten geschlossen.

### Weiße Würfel
Sie kamen aus Nachtrag 7. Damals bekam alles, was der Spieler baut (Böden, Wände, Generator, Lager und so weiter), auf der Karte einen einfachen weißen Kasten als Platzhalter. Die graue Kapsel war der Platzhalter für das Raumschiff.

Beide Platzhalter sind gelöscht. Damit sie nicht wieder auftauchen, steht die Regel oben in `spiel/skripte/kartenmodell.gd`: Auf der Karte steht nur, was ein eigenes Modell hat. Der Test `n7` prüft die Karte mit.

### Rückseite des großen Bergs
Es fehlten keine Flächen, und keine Fläche war falsch herum. Der Fehler lag in der Rechnung für die Küste: Sie schnitt den Berg mitten durch. Dahinter fiel er auf etwa 20 Metern von ganz oben bis ins Meer. Die Dreiecke waren dort so in die Länge gezogen, dass es wie ein Vorhang aussah.

Der Berg hat jetzt eine richtige Rückseite, die sanft bis zu einem Strand ausläuft. Den kleinen Hügel im Südwesten hatte derselbe Fehler getroffen, er ist mit repariert. Die Vorderseite ist gleich geblieben, nur ein zweiter Gipfel schaut dahinter hervor.

### Wasser
- **Auf der Karte** war das Wasser halb durchsichtig und hatte dieselben Wellen wie in der Welt. Aus der Höhe flimmerte das.
- **In der Welt** war eine der Wellen kürzer als die Dreiecke des Wassers. Dadurch liefen gleichmäßige Streifen über das ganze Meer. Diese Welle ist weg, die übrigen sind ruhiger, und weit draußen wird das Wasser glatt.
- Die Seen in den Höhlen hatten diesen Fehler nicht.

### Blaue Türen an den Bergen
Das kam beim Nachsehen dazu: An den Eingängen der Höhlen hat der Boden Löcher. Auf der Karte sah man dort das Wasser darunter, es sah aus wie kleine blaue Türen. Unentdeckte Höhlen sind jetzt mit Fels geschlossen, entdeckte haben ihr Tor.

## 3. Was gebaut ist und was ich entschieden habe

### Entwicklermodus (Punkt 1)
- **Der Schalter:** Einstellungen, unter „Grafik“ die Zeile „Entwicklermodus“. Die Einstellungen öffnest du im Titelbild oder im Spiel mit Esc. Er ist am Anfang aus.
- **Was er zeigt:** rechts oben drei Zeilen auf Deutsch, die Bildrate und die Eingabeverzögerung.
- F10 und das unendliche Material in der Entwicklerversion sind unverändert.

### Symbole (Punkt 2)
- Alle Zeichen auf der Karte sind Rauten mit demselben dunklen Rand. Wegpunkte sind klein und leer. Was zur Insel gehört, ist größer, trägt ein Bild und steht auf einem Stiel, damit man das Modell darunter sieht.
- Die Absturzstelle zeigt ein abgestürztes Schiff. Sind alle Teile eingebaut, heißt sie „Raumschiff“ und zeigt ein stehendes Schiff.
- Zwei Namen stehen nicht mehr übereinander. Der wichtigere bleibt, der andere kommt wieder, sobald Platz ist.

### Modell der Absturzstelle (Punkt 6)
- Auf der Karte steht das echte Raumschiff mit dem Lager und den Trümmern daneben. Eingebaute Teile sehen aus wie in der Welt, fehlende sind blass und durchsichtig. Teile, die du schon zum Schiff gebracht hast, liegen daneben.
- Unten links steht es noch einmal in Worten, zum Beispiel „3 von 6 Teilen eingebaut“ und was noch fehlt.
- Von Weitem ist das Schiff größer als in Wirklichkeit, sonst wäre es nur ein Punkt. Je näher man herangeht, desto kleiner wird es, bis die Größe stimmt.
- Fliegt das Schiff, ist es auch auf der Karte in der Luft.

### Höhlen (Punkt 8)
- **Entdeckt** ist eine Höhle, wenn man aus weniger als 40 Metern von vorn auf ihren Eingang schaut und nichts dazwischen steht, oder wenn man darin ist. Dann kommt eine kurze Meldung.
- Auf der Karte steht danach ihr Felsentor und darüber das Zeichen mit ihrem Namen: Höhle 1, Höhle 2 und so weiter, in der Reihenfolge, in der du sie findest.
- **Als Wegpunkt:** Ein Klick auf das Zeichen setzt dort einen Wegpunkt mit diesem Namen, links oder rechts ist egal. Er steht wie die anderen in der Liste und auf dem Kompass, und man kann ihn umbenennen.
- Alte Spielstände gehen weiter. Dort gelten die Höhlen als entdeckt, in denen gerade Erz abgebaut ist. Die anderen erscheinen, sobald man wieder daran vorbeikommt.

### Alte Spielstände und der Berg (Punkt 5)
Alle 1975 Bäume und Steine stehen noch genau am selben Platz, das habe ich verglichen. Was in einem alten Spielstand hinter dem Berg gebaut ist, wird beim Laden auf den neuen Boden gehoben.

## 4. Geprüft
- **Alle 57 Tests des Spiels laufen durch**, zusammen über 1600 einzelne Prüfungen. Zwei Tests sind neu: `hen` für die Höhlen auf der Karte (entdecken, anklicken, umbenennen, speichern, alter Spielstand) und `hb` für den großen Berg.
- 15 Rundgänge zu Fuß durch alle Höhlen und vier Läufe mit ihren Regeln, alle gut.
- Fünf Prüfungen schlugen zuerst fehl. Jedes Mal lag es am Test und nicht am Spiel. Zwei Beispiele: Eine Höhle lag außerhalb des Kartenausschnitts, den der Test eingestellt hatte. Und der Test für schnelles Steigen flog über den Berg, der dort jetzt flacher ist.
- Vor jedem Commit habe ich geprüft, dass Titelbild, Lobby, Vorspann und Insel ohne Fehler starten.
- Nicht prüfen konnte ich die Bildrate auf deiner Grafikkarte. Dafür ist jetzt der Entwicklermodus da.

## 5. Offene Punkte und Vorschläge
- **Eigene Gebäude auf der Karte:** Seit die Würfel weg sind, zeigt die Karte nichts Gebautes. Ich könnte kleine echte Modelle hinstellen, so wie beim Schiff.
- **Der Rover auf der Karte:** Er hat noch kein Zeichen. Das wäre mit den neuen Symbolen schnell gemacht.
- **Bäume auf der neuen Rückseite des Bergs:** Dort wachsen zurzeit nur Gras, Büsche und kleine Steine, damit alte Spielstände passen.
- **F10 und unendliches Material** könnten später auch am neuen Schalter „Entwicklermodus“ hängen, dann gäbe es nur noch eine Stelle für alles, was vor dem Verkauf weg muss.

## 6. Assets
Es fehlt nichts. Die drei Symbole `karte_absturz`, `karte_raumschiff` und `karte_hoehle` in `spiel/icons/` sind selbst gezeichnet, die Modelle auf der Karte sind die aus dem Spiel.

Verknüpft mit [[space-game-plan]], [[space-game-entscheidungen]] und [[space-game-offene-punkte]].
