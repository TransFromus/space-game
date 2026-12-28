---
name: nachtrag-hoehlen-kohle-helm
description: Status, Entscheidungen und offene Punkte zu Phase K (Höhlen, Kohle, Kohleverdichter, Helm-Taschenlampen)
---

# Bericht: Höhlen, Kohle und Helmlampen

Datum: 28.12.2026
Plan: [[space-game-phase-k|Phase K]]
Vorheriger Bericht: [[grosser-lauf-bericht]]

**Stand:** Phase K steht im Plan, gebaut ist noch nichts. Vorher kommt die Fehlerliste dran. Die Entscheidungen unten sind geplant und lassen sich bis zum Bauen noch ändern.

## 1. Status

| Teilaufgabe | Stand | Commit |
| --- | --- | --- |
| 1. Höhlen und Untergrund | geplant | – |
| 2. Kohle und Generator | geplant | – |
| 3. Kohleverdichter | geplant | – |
| 4. Helm-Taschenlampen | geplant | – |

Gebaut wird in dieser Reihenfolge, nach jeder Teilaufgabe kommen Tests und ein Commit. Am Ende gibt es eine neue Testversion für Windows.

## 2. Entscheidungen und warum

### Höhlen
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Eingang | Ein echtes Loch im Hang mit einem Rahmen aus Fels. Man geht ohne Ladebildschirm hinein | Man sieht von draußen hinein und von drinnen hinaus. Dass ein Loch im Boden geht, ist mit einem kleinen Versuch geprüft |
| Räume | Vier fertige Formen als eigene Szenen: klein, mittel, groß und eine mit See. Fünf Höhlen pro Spiel, eine davon mit See | Einfach zu bauen, und trotzdem sieht nicht jede gleich aus |
| Ort | Vier Höhlen in den Bergen, dazu eine kleine in einem neuen Felshügel etwa 100 m vom Schiff | Die passenden Stellen in den Bergen sind 160 bis 240 m weit weg. Zu Fuß reicht die Luft am Anfang höchstens für den Hinweg. Bei 100 m kommt man hin, hat gut 20 Sekunden Zeit und kommt wieder zurück |
| Luft | In der Höhle wie draußen. Ein Generator am Eingang versorgt auch das erste Stück der Höhle | Am Sauerstoff soll sich nichts ändern |
| Licht | Beim Hineingehen wird es in etwa 2 Sekunden dunkel, auf ungefähr ein Zehntel des Tageslichts. Am Eingang bleibt es hell. Kleine Höhlen haben ein Loch in der Decke, durch das Licht fällt | In die erste Höhle kommt man so auch ohne Helmlampen. In den großen lohnen sie sich |
| Eisen und Kohle | An der Oberfläche etwa 8 Brocken Eisen (heute 70) und 6 Brocken Kohle, in allen Höhlen zusammen je etwa 30. Sie wachsen nach wie bisher | Draußen selten, drinnen die Regel, und keine Höhle ist für immer leer |
| See | Ein kleiner, höchstens hüfttiefer See in einer der Höhlen | Tauchen kann man im Spiel nicht |
| Drohnen und Bauen | Drohnen fliegen nicht in Höhlen, und bauen kann man drinnen nicht | Drohnen fliegen immer über dem Boden und kämen an die Brocken nicht heran. Beides lässt sich später ergänzen |

### So werden die Höhlen verteilt
1. Bei einem neuen Spiel sucht das Spiel alle Hänge, hinter denen der Berg hoch genug für eine Höhle ist.
2. Daraus würfelt es vier Stellen aus. Zwischen zwei Höhlen liegen mindestens 45 m. Die fünfte, kleine Höhle ist immer im neuen Felshügel.
3. Es würfelt aus, welche Form an welcher Stelle steht. Genau eine hat einen See.
4. In jeder Höhle gibt es mehr Plätze für Brocken, als gebraucht werden. Welche davon Eisen oder Kohle bekommen, ist auch Zufall.
5. Das Ergebnis steht im Spielstand. Nach dem Laden ist alles am selben Ort.

Ähnlich machen es die Schiffsteile heute schon. Der Zufall für die Höhlen läuft getrennt von dem für Bäume und Steine.

### Kohle und Generator
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Holz oder Kohle | Der Generator nimmt beides. Die Drohnenstation läuft weiter nur mit Holz | Am Anfang gibt es noch keine Kohle. Ohne Holz im Generator käme man schwer zur ersten Höhle. Die Regel aus Phase I passt also und bleibt |
| Brenndauer | Holz 20 Sekunden wie bisher, Kohle 60, verdichtete Kohle 120 | Verdichtet hält doppelt so lange, wie bestellt. Kohle lohnt den Weg |
| Vorrat im Generator | bis 10 Minuten statt 3 | Sonst passen höchstens zwei Stücke verdichtete Kohle hinein |
| Upgrade „Sparsamer Generator“ | 25 % länger pro Stufe für jeden Brennstoff | Bei Holz ist das genau so viel wie heute (5 Sekunden), und verdichtet bleibt immer das Doppelte |
| Andere Verwendung | Nur im Kohleverdichter. Kein Rezept braucht Kohle | „Fast ausschließlich“ als Brennstoff |

### Kohleverdichter
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Verhältnis | Aus einem Stück Kohle wird ein Stück verdichtete Kohle, das dauert etwa 8 Sekunden | Müsste man zwei Stücke hineingeben, hätte man nichts gewonnen |
| Strom | Er arbeitet nur in der Kuppel eines laufenden Generators, wie die Drohnenstation | Sonst verdoppelt er den Brennstoff ganz umsonst |
| Bedienung | Rechtsklick öffnet sein Fenster: Kohle hinein, verdichtete Kohle heraus | wie Generator und Lager |
| Upgrade | „Stärkere Presse“, 50 % schneller pro Stufe. Erst nach dem Bau zu haben, jede Stufe sieht man am Gerät | wie bei den anderen Gebäuden |
| Kosten und Anzahl | 60 Stein und 20 Eisen, ein Stück pro Spiel | Eisen hat man, sobald man in einer Höhle war. Eines reicht, wie bei Reinigungsmaschine und Lager |

### Helm-Taschenlampen
| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Taste | **F**, in den Einstellungen änderbar | Sie ist frei, liegt direkt neben den Lauftasten, und in vielen Spielen ist F die Taschenlampe |
| Schalten | Beide Leuchten zusammen | Beide leuchten nach vorn. Einzeln schalten bringt nichts und kostet eine zweite Taste |
| Herstellen | Im Inventar bei den Spieler-Upgrades, für 20 Stein und 8 Eisen. Vorher tut die Taste nichts, es kommt nur ein kurzer Hinweis | Upgrades für den Spieler liegen dort, jeder kauft für sich. 8 Eisen bekommt man mit einer Spitzhacke aus einem einzigen sauberen Brocken, den findet man auch draußen |
| Verbrauch | keiner | War nicht bestellt |
| Leistung | Zwei Lichtkegel ohne Schatten. Nur bei Grafikstufe Hoch wirft einer Schatten. Ausgeschaltet kosten sie nichts | Schatten sind das Teure an einem Licht |
| Aussehen | Zwei kleine Lampen links und rechts am Helm des Raumanzugs | Man sieht sie am Anzug im Kleiderschrank und später bei Mitspielern |

## 3. Schon geprüft
- **Loch im Boden:** In einem Versuch mit der Physik des Spiels ist der Boden auf 5 m Breite wirklich offen und daneben fest.
- **Platz:** Auf dem Planeten, wie er jetzt ist, gibt es 10 passende Stellen für mittlere Höhlen (22 × 16 m) und 7 für große (30 × 22 m). Alle liegen in den vier Bergen.
- **Luft:** Mit dem Verbrauch im Spiel nachgerechnet. 100 m hin und zurück kosten 61 von 100, 160 m kosten schon für den Hinweg 60.

## 4. Offene Punkte
1. **Die Fehlerliste** ist noch nicht da. Gemeint sind vermutlich deine Rückmeldungen aus dem Test der neuen Version. Phase K beginnt danach.
2. **„Unterwassersee“** habe ich als kleinen See in der Höhle verstanden. Falls man darin tauchen soll, ist das eine neue Mechanik.
3. **Holz im Generator:** Soll es später ganz wegfallen, sobald man Kohle hat? Geplant ist: nein.
4. **Strom für den Verdichter** stand nicht im Auftrag. Ohne diese Regel wäre er einfacher, aber auch sehr stark.
5. **Alte Spielstände** passen nach Phase K wieder nicht, weil die Höhlen mit gespeichert werden. Das Spiel legt sie wie bisher zur Seite.
6. **Der neue Felshügel** ändert die Landschaft ein wenig, einige Bäume und Steine stehen danach woanders.
7. **Stimmen, Musik und Geräusche** für die Höhlen fehlen. Das Guthaben ist aufgebraucht, deshalb kommen Platzhalter hinein.

## 5. Bedarf an Assets
Die Liste steht in `docs/assets-bedarf.md`, Abschnitt 6. Alle 3D-Modelle und Vorschaubilder mache ich (Claude) wieder selbst.

## 6. Für die Umsetzung gemerkt
- Der Boden ist ein Höhenraster mit 2 m Abstand (`gelaende.gd`). Für den Eingang die Dreiecke im Netz weglassen und in der Kollision `NAN` eintragen. Die Höhen selbst nicht ändern, Bäume, Gras und Wegweiser brauchen sie.
- Alles unter Höhe 0 ist für das Spiel Meer (`im_wasser()` in `spieler.gd`). Höhlen müssen darüber liegen, der See braucht eine eigene Wasserzone.
- Eingänge vor den Bäumen festlegen und mit `_freihalten` in `insel.gd` frei halten.
- Der Wegweiser läuft auf der Höhe des Bodens. Aus einer Höhle muss er zuerst zum Ausgang führen.
- `_ziel_suchen()` in `drohne.gd` nimmt alle Rohstoffe. Die in Höhlen müssen ausgenommen werden.
- Das Licht regelt `umgebung.gd` mit den Werten des Planeten. Für Höhlen dorthin überblenden, keine zweite Umgebung anlegen.
- Höhlen nur zeichnen, wenn man in der Nähe ist. Licht vom Eingang wie beim Schiff in die Modelle einrechnen.
- Spielstand auf Version 8 setzen.
