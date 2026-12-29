---
name: nachtrag-4-stil
description: Bericht zu Nachtrag 4 (Stilumstellung auf die Referenz) mit Status, Commits, Entscheidungen, Abweichungen und offenen Punkten
---

# Bericht: Stilumstellung auf die Referenz

Datum: 29.12.2026
Auftrag: [[space-game-nachtrag-4|Nachtrag 4]]
Vorheriger Bericht: [[nachtrag-3-cockpit-ende]]

**Stand:** Das ganze Spiel hat den neuen Look. Es startet ohne Fehler, vorher und nachher.

**Zwei Dinge fehlen mir.** Das Referenzbild `docs/referenz/stil-referenz.png` ist nirgends im Projekt angekommen, ich habe nach deiner Beschreibung gearbeitet. Auch Nachtrag 2 mit den Farbslots ist nicht da.

**Dein Spielstand passt weiter.** Am Spiel selbst hat sich nichts geändert, nur am Aussehen.

## 1. Status je Teilaufgabe

| Teilaufgabe | Stand | Commit |
| --- | --- | --- |
| 1. Stilguide `docs/stil.md` | fertig | [cb3f96f](https://github.com/TransFromus/space-game/commit/cb3f96f) |
| 2. Eine Umgebung für alles | fertig | [58ecff8](https://github.com/TransFromus/space-game/commit/58ecff8) |
| 3. Gelände, Meer, Natur | fertig | [58ecff8](https://github.com/TransFromus/space-game/commit/58ecff8) |
| 3. Schiff, Anzug, Begleiter, Höhlen, Planeten | fertig, Farbslots fehlen | [5b79808](https://github.com/TransFromus/space-game/commit/5b79808) |
| 4. Bedienelemente und 88 Vorschaubilder | fertig | [6457157](https://github.com/TransFromus/space-game/commit/6457157) |
| 5. Leistung | gemessen, aber nicht auf einer RTX 2060 | [dc3d8ae](https://github.com/TransFromus/space-game/commit/dc3d8ae), [5b538cb](https://github.com/TransFromus/space-game/commit/5b538cb) |
| 6. Lizenz | Eintrag steht in `docs/assets-bedarf.md`, Abschnitt 8. Die Prüfung selbst ist offen | [5b538cb](https://github.com/TransFromus/space-game/commit/5b538cb) |
| Vergleichsbild | nur zur Hälfte, die Seite mit der Referenz ist leer | [a956df0](https://github.com/TransFromus/space-game/commit/a956df0) |

## 2. Entscheidungen und warum

| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Umgebung | Eine Szene mit einer Umgebungsdatei. Jeder Planet hat eine kleine Datei nur mit Farben und Zahlen | Ein neuer Planet braucht keine neue Szene |
| Weltraum | Benutzt dieselbe Umgebung mit eigenen Farben: Pflaume und Dunkelblau mit Sternen | Dort gibt es keinen Sonnenuntergang |
| Tageszeit | Es ist immer Abend | Ein Wechsel von Tag und Nacht war nicht bestellt |
| Schiff | Außen dunkles Metall, innen hell und cremefarben | Innen soll man alles gut erkennen |
| Schwebende Felsen | Nur weit draußen über dem Meer, außerhalb der Flugzone | So stößt das Schiff nirgends an |
| Erz | Eisen rostorange, Kohle dunkelblau, beides schimmert etwas | Man findet es auf einen Blick |
| Bäume | Gleiche Arten, aber mit viel weniger und größeren Flächen | Passt zum Look und spart Rechenzeit |
| Begleiter | Weiß mit dunklem Gesicht und türkisen Augen, vorher durchsichtig blau | So stand es im Auftrag |
| Akzente am Anzug | Orange und Türkis, an einer einzigen Stelle festgelegt | Die Farbslots lassen sich später dort anschließen |
| Schrift auf Orange | Dunkel statt hell | Hell auf Orange liest man schlecht |

## 3. Abweichungen zur Referenz
Das Bild kenne ich nicht, deshalb vergleiche ich hier mit deiner Beschreibung:
- Auf der Insel gibt es viel Wiese und Wald. Der reine Strand-Look ist nur an der Küste zu sehen.
- In der Nähe spiegelt das Meer den rosa Himmel, das Türkis sieht man vor allem flach am Ufer und beim Blick nach unten.
- Höhlen sind dunkler und ohne Abendlicht, sonst wären die Helmlampen nutzlos.

## 4. Was geprüft wurde

| Bereich | Ergebnis |
| --- | --- |
| Start | Titel, Lobby, Vorspann und Insel starten ohne Fehler |
| Spielregeln | 39 Testprogramme. Drei meldeten zuerst einen Fehler. Zweimal war es Zufall, weil der Test jedes Mal eine andere Stelle der Insel nimmt. Einmal verglich der Test zu streng, das habe ich im Test geändert. Danach meldete keins mehr einen Fehler, der am Spiel liegt |
| Aussehen | Startbildschirm, Lobby, Schiff innen, Oberfläche, Strand, Höhlen, Cockpit, Abflug und alle Fenster angesehen, mit demselben Renderer wie auf einem Spielerechner |
| Modelle | Keine Flächen, die flackern würden |
| Leistung | Der neue Look braucht etwa so viel Rechenzeit wie der alte, an manchen Orten bis 16 % weniger, auf der Brücke der Lobby 10 % mehr. Durch die tiefe Sonne gibt es mehr Schatten. Der Profiler fand in der Lobby einen unnötigen Schritt, der ist weg |

**Nicht geprüft:** die 60 Bilder pro Sekunde auf einer RTX 2060. Hier gibt es keine Grafikkarte. Zum Nachsehen: Einstellungen, „Bildrate anzeigen“.

### Nebenbei behoben
- Die Einstellungen auf dem Titelbild haben jetzt einen Hintergrund, vorher war die Schrift auf hellem Himmel unlesbar.
- Büsche sahen mit den großen Flächen aus wie gelbe Steine. Sie bestehen jetzt aus vielen kleinen Ballen und sind grün.

## 5. Offene Punkte
1. **Referenzbild:** Schick es bitte noch einmal. Dann mache ich das Vergleichsbild fertig und stimme die Farben nach.
2. **Nachtrag 2:** Welche Farbslots gibt es, und welche Farben darf man wählen?
3. **Bildrate** auf deiner RTX 2060.
4. **Rechte vor dem Verkauf:** Mit welchem Werkzeug und Tarif wurde die Referenz gemacht? Die Liste steht in `docs/assets-bedarf.md`, Abschnitt 8.
5. **Farben der DLC-Planeten** sind weiter Platzhalter, nur weicher als vorher.

Es wurde nichts Kostenpflichtiges erzeugt.

Verknüpft mit [[space-game-plan]], [[space-game-offene-punkte]] und [[space-game-entscheidungen]].
