---
name: nachtrag-11
description: Bericht zu Nachtrag 11 vom 30.12.2026 (Aufwachen im Bett, Cockpit, Pilotensitz, Regale, Laser) mit Status, Commits, Ursachen, Annahmen und offenen Punkten
---

# Bericht: Nachtrag 11

Auftrag vom 30.12.2026. Die acht Punkte stehen im [[space-game-plan]] unter „Nachtrag 11“. Vorheriger Bericht: [[nachtrag-10]]

Alle acht Punkte sind gebaut. Es wurde nichts Kostenpflichtiges erzeugt und Steam nicht angefasst.

## 1. Status je Punkt

| Nr. | Punkt | Stand | Commit |
| --- | --- | --- | --- |
| 1 | Nach dem Tod im Bett aufwachen | fertig | [f6c5790](https://github.com/TransFromus/space-game/commit/f6c5790) |
| 2 | Cockpit erwacht beim Start | fertig | [b58d933](https://github.com/TransFromus/space-game/commit/b58d933) |
| 3 | Lichter an allen Bedienelementen | fertig | [cb82a27](https://github.com/TransFromus/space-game/commit/cb82a27) |
| 4 | Pilotensitz auf einer Schiene | fertig | [545cf85](https://github.com/TransFromus/space-game/commit/545cf85) |
| 5 | Tafel an der Decke erreichbar | fertig | [63f71c4](https://github.com/TransFromus/space-game/commit/63f71c4) |
| 6 | Regale über den Betten | fertig | [1a8d24a](https://github.com/TransFromus/space-game/commit/1a8d24a) |
| 7 | Laser: Strahl ohne Nachziehen, neue Texturen | fertig | [64e2c45](https://github.com/TransFromus/space-game/commit/64e2c45) |
| 8 | Laserauswahl mit Bildern | fertig | [5d431be](https://github.com/TransFromus/space-game/commit/5d431be) |

## 2. Ursachen

### Warum der Laser hinterherhinkte
Deine Vermutung war richtig: Der Strahl war nicht an die Hand gekoppelt. Er wurde nur im Takt der Physik neu gezeichnet, also 60-mal in der Sekunde. Hand und Kamera drehen sich dagegen in jedem einzelnen Bild. Beim schnellen Drehen begann der Strahl deshalb bis zu 57 Zentimeter neben der Mündung, das habe ich nachgemessen.

Jetzt ist der Strahl ein Teil der Waffe und beginnt an ihrer Linse. In derselben Messung ist der Abstand null.

### Warum die Regale schwebten
Die Bretter waren einfache Kästen ohne jede Halterung. Dazu saßen sie falsch: Das untere reichte bis vor das Fenster, dort war gar keine Wand dahinter. Das obere hing genau da, wo die Wand schräg wird, und steckte zwei Zentimeter darin.

### Warum man nur die erste Reihe der Tafel sah
Den Kopf konnte man früher nur um 35 Grad heben. Die erste Reihe der Tafel lag damit am oberen Bildrand, die anderen beiden darüber. Seit Nachtrag 9 geht es höher, aber um eine Taste in der obersten Reihe zu treffen, musste man fast senkrecht nach oben schauen. Erst mit dem Sitz, der zurückrutscht, liegt die ganze Tafel bequem im Blick.

## 3. Was gebaut ist und was ich entschieden habe

### Aufwachen im Bett (Punkt 1)
- Man liegt im unteren Bett der linken Kabine, macht die Augen auf, schaut aus dem Fenster, setzt sich auf die Bettkante und steht auf. Das dauert knapp fünf Sekunden. Mit der Leertaste geht es schneller.
- Die Kamera kommt genau dort an, wo sie auch beim Laufen ist. Deshalb geht es ohne Sprung und ohne Ladebildschirm weiter.
- Der Rucksack ist leer wie bisher. Werkzeuge, Verbesserungen und das Lager bleiben.

### Cockpit erwacht (Punkt 2)
- **Der Startknopf** ist die große orange Taste „Triebwerke“. Vorher ist das Cockpit dunkel, nur sie blinkt.
- Nach dem Druck läuft eine Welle aus Licht über alle Tasten, die Lampen blinken zum Test, und die elf Bildschirme gehen nacheinander an, prüfen sich und lassen ihre Anzeigen hochlaufen. Nach knapp vier Sekunden ist Ruhe.
- Auch die zehn Kontrolllampen ohne Aufgabe machen mit.
- Fehlen noch Schiffsteile, wacht nur die Elektronik auf. Sind alle da, starten mit demselben Druck die Triebwerke.
- Das Cockpit bleibt an, wenn man aufsteht. Es geht aus, wenn man das Schiff verlässt oder einen Spielstand lädt.
- In der Lobby wacht es auf, sobald man sich hinsetzt. Dort lenkt die Maus, deshalb gibt es keinen Startknopf zum Drücken.

### Lampen (Punkt 3)
- Alle 82 Tasten haben eine Lampe mit weichem Schein. Dazu kommen eine an jedem Kippschalter, drei am Drehregler, sechs am Schubhebel und drei auf dem Steuerhorn.
- Jede hängt an ihrer Aufgabe: aus vor dem Start, an, solange das an ist, was sie schaltet. Regler und Hebel zeigen ihre Stufe.
- Das Steuerhorn leuchtet orange, wenn du lenkst, und türkis, wenn der Autopilot lenkt.
- Ohne Strom sind die Tasten gesperrt und sagen das auch. Kippschalter und Hebel lassen sich trotzdem bewegen, weil sie mechanisch sind.

### Pilotensitz (Punkte 4 und 5)
- **Schieben:** im Sitz mit W und S oder mit dem Mausrad, 20 Zentimeter nach vorn und 45 nach hinten. In der Lobby geht nur das Mausrad, weil W und S dort fliegen. Beim Rundflug ist es genauso.
- **Der Platz** wird sofort gespeichert. Er gilt überall: in der Lobby, auf dem Planeten und auch in einem neuen Spiel.
- Er fährt weich an, bremst weich ab, rollt hörbar und rastet am Ende ein. An beiden Enden sitzt ein oranger Anschlag.
- **Hochschauen:** Ab 46 Grad rutscht der Sitz bis zu 30 Zentimeter zurück, wenn er nicht schon so weit hinten steht. Dann sieht man alle drei Reihen der Tafel. Er bleibt dort, bis man wieder nach vorn schaut (unter 32 Grad), und fährt dann an seinen Platz. So bewegt sich nichts, während man oben Tasten drückt.
- Der höchste Blick endet jetzt bei 66 statt 76 Grad. Vom neuen Platz aus liegt die Tafel dort mitten im Bild, weiter oben ist nur die leere Decke.

### Regale (Punkt 6)
- Jedes der vier Bretter hängt an zwei Winkeln mit Schrauben. Die Bücher stehen auf dem Brett, eine dünne Reling und eine Stütze halten sie beim Start fest.
- Das untere Brett endet jetzt neben dem Fenster, das obere hängt 17 Zentimeter tiefer an der geraden Wand.

### Laser (Punkte 7 und 8)
- Der Strahl hat einen hellen weichen Kern und einen Schein in seiner Farbe: Türkis für den Chronostrahl, Grün für den Baumstrahl. Das Muster zeigt, was er tut: Beim Chronostrahl laufen Ringe zurück zur Waffe, beim Baumstrahl winden sich Ranken und Blätter nach vorn.
- Die Waffe ist neu gebaut, mit Fugen, Warnstreifen, Kratzern und leuchtenden Röhren in der Farbe des gewählten Lasers. Auf einem kleinen Bildschirm steht sein Zeichen.
- Im Auswahlmenü zeigt ein Bild einen Stein mit rückwärts laufendem Pfeil, das andere einen Baum, der aus einem Stumpf wächst. Der Name steht nur klein darunter. Die Felder haben ein Zifferblatt oder Jahresringe als Muster.

## 4. Annahmen
- Mit „Kronenstrahl“ ist der **Chronostrahl** gemeint.
- Der weiche Schein an Laser und Cockpitlampen ist eine Ausnahme von der Regel „kein Glühen“ aus Nachtrag 4, weil du ihn hier ausdrücklich wolltest. Er ist nur an diesen Stellen aufgemalt, der Rest des Spiels bleibt matt. So steht es jetzt auch in `docs/stil.md`.
- Man wacht immer im selben Bett auf, auch wenn man sich vorher in ein anderes gelegt hat.

## 5. Geprüft
- **Alle 61 Tests des Spiels laufen mit der fertigen Windows-Datei durch**, zusammen 1783 einzelne Prüfungen. Dazu kommen 15 Rundgänge zu Fuß durch alle Höhlen und vier Läufe mit ihren Regeln, alle gut. So ist der ganze Inhalt der Datei geprüft, allerdings unter Linux und nicht auf einem echten Windows.
- Vier Tests sind neu: `wach` (Aufwachen im Bett), `cst` (Cockpit und Lampen), `psz` (Pilotensitz) und `las` (Strahl an der Mündung).
- Vom vordersten, vom normalen und vom hintersten Sitzplatz aus lassen sich alle 50 Bedienteile im Cockpit treffen. An keiner dieser Stellen berührt der Sitz etwas.
- Die Winkel der Regale liegen ohne Spalt an der Wand, und kein Brett und kein Buch steckt mehr darin.
- Das Aufwachen des Cockpits und der fahrende Sitz kosten den Prozessor nichts, was man messen kann: rund 3 Millisekunden pro Bild, genauso viel wie im ruhigen Cockpit. Für 60 Bilder pro Sekunde darf ein Bild 16 dauern.
- Einige ältere Tests habe ich angepasst, weil sich das Spiel dort absichtlich geändert hat. Zum Beispiel wacht man jetzt im Bett auf und nicht mehr in der Schleuse.
- Vor jedem Commit habe ich geprüft, dass Titelbild, Lobby, Vorspann und Insel ohne Fehler starten.

## 6. Offene Punkte und Vorschläge
- **Bildrate und Töne:** Hier gibt es keine Grafikkarte und keine Lautsprecher. Schau bitte einmal im Cockpit auf die Bildrate (Einstellungen, „Entwicklermodus“) und hör dir die vier neuen Töne an: Cockpit an und aus, Sitz rollt und rastet ein.
- **Eigenes Bett:** Man könnte dort aufwachen, wo man zuletzt gelegen hat.
- **Die Sitze an den Seiten der Brücke** stehen noch fest. Sie könnten dieselbe Schiene bekommen.
- **Laser-Rad:** Kommen später weitere Laser dazu, braucht jeder nur ein neues Bild und ein Muster, das Rad teilt sich von selbst auf.

## 7. Assets
Es fehlt nichts. Icons, Texturen, Modelle und Töne sind mit eigenen Skripten gemacht. Die Liste steht in `docs/assets-bedarf.md`, Abschnitt 12.

Verknüpft mit [[space-game-plan]], [[space-game-entscheidungen]] und [[space-game-offene-punkte]].
