---
name: nachtrag-hoehlen-kohle-helm
description: Bericht zu Phase K (Höhlen, Kohle, Kohleverdichter, Helm-Taschenlampen) mit Status, Commits, Zufallsregel, Entscheidungen und offenen Punkten
---

# Bericht: Höhlen, Kohle und Helmlampen

Datum: 28.12.2026
Plan: [[space-game-phase-k|Phase K]]
Vorheriger Bericht: [[grosser-lauf-bericht]]

**Stand:** Alle vier Teilaufgaben sind gebaut, getestet und hochgeladen. Vor dem Start lief das Projekt ohne Fehler, danach auch.

**Alte Spielstände passen nicht mehr.** Die Höhlen werden mit gespeichert, deshalb ist es jetzt Version 8. Das Spiel sagt Bescheid, legt den alten Stand zur Seite und beginnt neu. Gelöscht wird nichts.

**Die übrigen Phasen aus dem Plan:** Alle sind schon fertig, nur Phase F (Steam) fehlt, und die ruht auf deinen Wunsch. Es gibt also gerade keine weitere Phase zu bauen.

## 1. Status je Teilaufgabe

| Teilaufgabe | Stand | Commit |
| --- | --- | --- |
| 1. Höhlen und Untergrund | fertig | [0be911d](https://github.com/tfrommichen-source/space-game/commit/0be911d) |
| 2. Kohle und Generator | fertig | [c96557d](https://github.com/tfrommichen-source/space-game/commit/c96557d) |
| 3. Kohleverdichter | fertig, Modell danach noch einmal verbessert | [e9284f5](https://github.com/tfrommichen-source/space-game/commit/e9284f5) |
| 4. Helm-Taschenlampen | fertig | [012de4f](https://github.com/tfrommichen-source/space-game/commit/012de4f) |

Die Verbesserung am Kohleverdichter, die Anleitungen und dieser Bericht kamen danach mit [37a69f1](https://github.com/tfrommichen-source/space-game/commit/37a69f1) dazu.

## 2. So probierst du es aus
1. **Erste Höhle:** Geh aus der Luke geradeaus. Nach etwa 80 m kommt ein felsiger Hügel, der Eingang zeigt zum Schiff. Drinnen liegen sieben Brocken Eisen und Kohle. Hin und zurück kostet etwa die Hälfte deiner Luft. Länger bleibst du mit einem Generator vor dem Eingang.
2. **Kohle verbrennen:** Generator ansehen, rechte Maustaste, Kohle hineinlegen. Er läuft sofort.
3. **Kohleverdichter:** Q drücken und für 60 Stein und 20 Eisen bauen, in die blaue Kuppel eines laufenden Generators. Rechte Maustaste öffnet ihn.
4. **Helmlampen:** I drücken und für 20 Stein und 8 Eisen herstellen. Danach schaltet L beide Lampen ein und aus.
5. Zum schnellen Testen gibt F10 jetzt auch 50 Kohle und 50 verdichtete Kohle. Bauen und kaufen kannst du in der Testversion auch ohne Material, siehe Abschnitt 9.

## 3. Höhlen
Es gibt vier fertige Formen als eigene Räume. Pro Spiel liegen fünf Höhlen im Planeten.

| Form | Platz zum Gehen | Tiefe | Plätze für Erz | Besonderheit |
| --- | --- | --- | --- | --- |
| klein | 45 m² | 15 m | 7 | eine Kammer |
| mittel | 75 m² | 22 m | 15 | zwei Kammern, ein Spalt in der Decke lässt Licht herein |
| mit See | 116 m² | 22 m | 13 | ein See, 10 mal 9 m groß und etwa hüfttief, dazu ein Lichtspalt |
| groß | 137 m² | 31 m | 21 | drei Kammern, zwei Säulen, ein Lichtspalt |

### Die Zufallsregel
Sie läuft einmal bei jedem neuen Spiel. Das Ergebnis steht im Spielstand, nach dem Laden ist alles am selben Ort. Der Code steht in `spiel/skripte/hoehlen.gd`, Funktion `auslosen`.

1. Das Spiel sucht alle Stellen, an denen ein Eingang möglich ist. Der Hang muss steil genug sein, der Berg dahinter hoch genug, und man muss zu Fuß hinkommen. Mindestens 60 m vom Schiff, 10 m vom Fluss und 18 m von einem Schiffsteil entfernt.
2. Diese Liste wird gemischt.
3. Die erste Höhle ist immer klein und liegt im felsigen Hügel vor dem Raumschiff. Ihr Eingang zeigt zum Schiff.
4. Danach kommen eine Höhle mit See, eine große und eine mittlere. Bei der fünften bestimmt der Zufall auch die Form: klein, mittel oder groß.
5. Jede nimmt den ersten Platz aus der gemischten Liste, an den sie passt. Zwischen zwei Höhlen liegen mindestens 45 m. Passt eine Form nirgends hin, wird es eine kleinere.
6. An jedem Platz für Erz wächst Eisen oder Kohle, von beidem gleich viel. Welcher Platz was bekommt, ist Zufall.

In 40 Probeläufen kamen immer fünf Höhlen heraus, an 100 verschiedenen Orten.

### Eisen und Kohle
| | In Höhlen | An der Oberfläche |
| --- | --- | --- |
| Eisen | 34 bis 41 Brocken | 8 (vorher 70) |
| Kohle | 29 bis 36 Brocken | 6 |

Beides wächst nach wie bisher.

## 4. Kohle und die Holz-Regel aus Phase I
**Es beißt sich nicht.** Die Drohnenstation braucht weiter ihr eigenes Holz und dazu Strom. Der Strom kommt von einem laufenden Generator, und ob der mit Holz oder Kohle läuft, ist egal. Kohle kann man in die Station nicht einfüllen.

Der Generator nimmt beides, denn am Anfang gibt es noch keine Kohle. Ein Stück brennt so lange:

| Brennstoff | Ein Stück | Voll beladen (10 Stück) |
| --- | --- | --- |
| Holz | 20 Sekunden, wie bisher | 3 Minuten 20 |
| Kohle | 60 Sekunden | 10 Minuten |
| Verdichtete Kohle | 120 Sekunden | 20 Minuten |

Jede Sorte hat ihr eigenes Fach. Zuerst verbrennt Holz, dann Kohle, zuletzt verdichtete Kohle.

## 5. Entscheidungen und warum

### Höhlen
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Eingang | Ein echtes Loch im Hang mit einem Felsentor. Kein Ladebildschirm | Man sieht von draußen hinein und von drinnen hinaus |
| Licht | Am Eingang ist es taghell, hinten bleibt etwa ein Zehntel. Das Bild passt sich in anderthalb Sekunden an, wie Augen | In die erste Höhle kommt man auch ohne Lampen, in den großen lohnen sie sich |
| Lichtspalt | Mittlere, große und See-Höhle haben einen. Man sieht ihn nur von innen, oben auf dem Berg ist kein Loch | Ein Loch in der Wiese wäre eine Falle |
| Luft | Der Sauerstoff sinkt drinnen genauso wie draußen | Am Sauerstoff soll sich nichts ändern |
| Bauen | In Höhlen und direkt davor nicht möglich | Sonst baut man sich den Eingang zu |
| Drohnen | Sie fliegen nicht in Höhlen | Sie fliegen immer hoch über dem Boden und kämen nicht an die Brocken |
| Fahrzeug | Es bleibt vor dem Eingang stehen | Es passt nicht hinein |
| Schiffsteile | Ein getragenes Teil lässt sich drinnen nicht ablegen | Teile liegen im Spiel immer auf der Wiese. Drinnen läge es plötzlich oben auf dem Berg |
| Wegweiser (E) | Er führt erst aus der Höhle hinaus und dann zum Schiff | Sonst ginge er mitten durch den Fels |
| Boden darüber | Der Hang über einer Höhle wird bis zu 1,5 m höher | Sonst schaut an manchen Stellen die Decke heraus |
| Richtung | Eingänge zeigen in eine von vier Richtungen | Einfach gehalten, wie im Auftrag |
| Ton | Tropfen, leises Grollen und Hall. Die Vögel werden leise | Man hört sofort, dass man drinnen ist |

### Kohle und Kohleverdichter
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Vorrat im Generator | Zehn Stück je Sorte. Im Plan standen „10 Minuten“ | In Stück versteht man es schneller, und verdichtete Kohle lohnt sich mehr |
| Verunreinigt | In Generator und Verdichter kommt nur saubere Kohle | Wie beim Holz. Die Reinigungsmaschine macht sie sauber |
| Sparsamer Generator | Verlängert jeden Brennstoff um 25 % je Stufe | So bleibt verdichtete Kohle immer doppelt so gut wie normale |
| Andere Verwendung | Nur der Kohleverdichter braucht Kohle, kein anderes Rezept | „Fast ausschließlich als Brennstoff“ |
| Verhältnis | Aus einem Stück Kohle wird ein Stück verdichtete, in 8 Sekunden | Bei zwei zu eins hätte man nichts gewonnen |
| Strom | Er arbeitet nur in der Kuppel eines laufenden Generators, wie die Drohnenstation | Sonst verdoppelt er den Brennstoff ganz umsonst |
| Größe | Je 50 Stück Kohle und fertige Blöcke, ein Gerät pro Spiel | Eines reicht, wie bei Lager und Reinigungsmaschine |
| Upgrade | „Stärkere Presse“, vier Stufen, je 50 % schneller. Erst nach dem Bau, jede Stufe sieht man am Gerät | Wie bei den anderen Gebäuden |

### Helm-Taschenlampen
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| **Gemeinsam oder einzeln** | **Beide Leuchten schalten gemeinsam** | Beide leuchten nach vorn. Einzeln schalten bringt nichts und braucht eine zweite Taste |
| Taste | L, änderbar in den Einstellungen unter „Tasten ändern“ | So steht es im Auftrag. Zuerst hatte ich F geplant |
| Herstellen | Im Inventar bei den Upgrades für dich selbst. Vorher zeigt L nur einen kurzen Hinweis | Dort liegen alle Upgrades für den Spieler |
| Verbrauch | keiner | War nicht bestellt |
| Schatten | keine, bei keiner Grafikstufe | Ausprobiert: Die Lampen sitzen neben den Augen, man sieht ihre Schatten kaum. Sie kosten aber viel Leistung |
| Im Fahrzeug | aus | Man sitzt hinter der Scheibe |
| Nach dem Laden | Man hat sie noch, sie sind aber aus | Einfach gehalten |
| Aussehen | Zwei Lampen am Helm. Die kleine Zierlampe, die dort vorher war, ist weg | Sonst wären es drei |

## 6. Was geprüft wurde
Zuerst im Projekt, danach noch einmal mit der fertigen Windows-Datei: 25 Testprogramme und ein Rundgang durch alle Höhlen, alles ohne Fehler.

| Bereich | Geprüft |
| --- | --- |
| Höhlen | Eine Figur lief in vier verschiedenen Spielen durch alle fünf Höhlen, baute jedes Erz ab und ging wieder hinaus. Danach rannte und sprang sie wild herum. Sie blieb nirgends hängen und fiel nirgends durch |
| Höhlen, Regeln | See, Licht, Ton, Bauverbot, Drohnen, Fahrzeug, Wegweiser, Nachwachsen, Speichern und Laden |
| Kohle | Ein Stück genügt, damit der Generator läuft. Reihenfolge, Drohnenstation, Upgrade, Speichern, Abreißen |
| Kohleverdichter | Zeit pro Block auf die Sekunde, mit und ohne Strom, volle Rutsche, Upgrade, doppelte Brenndauer, Speichern, Abreißen |
| Helmlampen | Herstellen, Schalten, neue Taste, vergebene Taste, Fahrzeug, Tod, Speichern |
| Alles andere | 23 ältere Testprogramme laufen noch ohne Fehler. Dazu habe ich Bilder aus allen Höhlen angeschaut, gerechnet mit demselben Renderer wie auf einem Spielerechner |
| Modelle | Das Prüfskript findet an Schiff und Geräten keine Flächen, die flackern könnten. Beim Kohleverdichter gab es zuerst welche, das ist behoben |
| Leistung | In einer Höhle braucht ein Bild nicht länger als draußen. Die Lampen kosten 1 bis 8 % Zeit pro Bild. Alle Werte stehen in `docs/leistung.md` |

**Nicht geprüft:** ein echter Windows-Rechner und die Bildrate auf einer RTX 2060. Wie sich Kosten und Zeiten beim Spielen anfühlen, kannst nur du sagen.

### Nebenbei behoben
- In den Einstellungen war die Liste der Tasten am rechten Rand abgeschnitten.
- Mit dem neuen Gebäude passte das Baumenü nicht mehr ins Bild. Die Karten sind jetzt etwas schmaler, neun stehen nebeneinander.

## 7. Offene Punkte
1. **„Unterwassersee“** habe ich als kleinen See in der Höhle verstanden, in dem man stehen kann. Tauchen gibt es nicht, das wäre eine neue Mechanik.
2. **Strom für den Kohleverdichter** stand nicht im Auftrag. Soll er auch ohne laufen? Das ist eine kleine Änderung.
3. **Mengen und Kosten** sind mein Vorschlag: Eisen und Kohle, Brenndauer, 60 Stein und 20 Eisen für den Verdichter, 20 Stein und 8 Eisen für die Lampen.
4. **Stimme und Musik:** Zu den sechs neuen Zeilen des Begleiters gibt es nur Text, in der Höhle läuft die ruhige Musik vom Schiff. Das Guthaben ist aufgebraucht, und es sollte nichts Kostenpflichtiges erzeugt werden.
5. **Deine Fehlerliste** ist noch nicht angekommen.
6. **Bildrate** auf deinem Rechner: Einstellungen, „Bildrate anzeigen“, dann in eine große Höhle gehen und L drücken.

## 8. Bedarf an Assets
Die Liste steht in `docs/assets-bedarf.md`, Abschnitt 6. Es fehlen sechs Sprachaufnahmen und ein Musikstück. Zwei Geräusche (Höhle und Presse) rechnet ein eigenes Skript aus, `werkzeuge/geraeusche.py`. Modelle und Vorschaubilder sind selbst gemacht.

## 9. Danach dazugekommen: unendlich Material zum Testen
Auftrag vom 28.12.2026, 18:15 Uhr: In der Entwicklerversion ist die Anzeige der Rohstoffe unendlich, und Kaufen geht immer. Abbauen füllt den Rucksack trotzdem normal. Das kommt später wieder raus, die Schritte dafür stehen in [[space-game-entwickler]].

| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Wofür es gilt | Bauen, Werkzeuge, Upgrades, Laser, Helmlampen, Schiffsteile einbauen und alles, was man in Generator, Kohleverdichter und Drohnenstation füllt | „Upgrades oder so“ habe ich als alles verstanden, was sonst Material kostet |
| Rucksack | Beim Kaufen wird nichts abgezogen | Es ist ja unendlich. Voll werden kann er weiterhin, dann im Inventar einen Stapel anklicken und neben das Fenster klicken |
| Verunreinigtes | Zeigt die echte Zahl | Damit die Reinigungsmaschine etwas zu tun hat |
| Reihenfolge | Was ein Gebäude oder Gerät braucht, bleibt so. Den Sparsamen Generator gibt es erst nach dem Generator | Es ging nur ums Material |
| Preise | Stehen weiter auf den Karten | So siehst du, was es später kostet |

Geprüft mit einem eigenen Testprogramm, 32 Prüfungen, alle ohne Fehler.

Verknüpft mit [[space-game-plan]], [[space-game-offene-punkte]] und [[space-game-entscheidungen]].
