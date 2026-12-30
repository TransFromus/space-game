---
name: space-game-entscheidungen
description: Alles, was Timon für das Weltraumspiel fest entschieden hat, und wie Claude daran arbeiten soll
sources: [chat]
aliases: [Entscheidungen, Arbeitsweise]
---

# Entscheidungen

Was im Spiel vorkommt, steht in den Phasen im [[space-game-plan]]. Hier stehen die Festlegungen, die für das ganze Projekt gelten. Was noch nicht entschieden ist, steht in [[space-game-offene-punkte]].

## Projekt
- Engine: Godot 4.8 mit GDScript
- Das Spiel ist Open Source und liegt in einem öffentlichen Repository: [github.com/TransFromus/space-game](https://github.com/TransFromus/space-game)
- Lizenz des Repositorys: GPL 3 (27.12.2026)
- Das Spiel soll verkauft werden. Deshalb nur lizenzfreie Assets und Libraries, jede Quelle steht in [[space-game-quellen]]
- Phase F (Steam) ruht bis auf Weiteres, für Steam wird nichts vorbereitet (28.12.2026). Der Entwurf von vorher liegt in [[space-game-steam]]
- Multiplayer kommt später. Es gibt keine eigenen Server, sie laufen auf den Geräten der Spieler. Der erste Plan sah dafür GodotSteam vor

## Arbeitsweise
- Claude arbeitet den Plan Phase für Phase ab und schreibt nach jeder Phase einen Bericht nach `vault/berichte/`, mit Datum und Links zu den betroffenen Notizen
- Offene Punkte markiert Claude im Bericht, statt sie selbst festzulegen
- Zu jeder Phase gehört eine eigene Datei, der Plan verlinkt auf jede
- Die Entwicklungssprünge sollen groß sein (27.12.2026). Aus sieben Etappen wurden dafür fünf, danach kamen die Phasen
- Claude legt alles Übliche selbstständig auf GitHub ab, ohne dass Timon es jedes Mal sagen muss
- Claude fragt nur nach, wenn etwas wirklich unklar ist
- Jeder Schritt wird kurz erklärt, weil Timon keine Programmiererfahrung hat
- Nach jedem großen Schritt gibt es eine Testversion für Windows, die Timon selbst ausprobiert
- Alle Informationen zum Projekt werden außerdem im Obsidian-Vault gespeichert (28.12.2026)

## Stimme des Begleiters
- Vorgabe von Timon: lizenzfrei, läuft unter Windows und offline. Die Auswahl steht im Bericht, siehe [[space-game-phase-d]]
- Eingebaut hat Claude die Stimme „Thorsten“ von Coqui, der Vergleich steht in [[2026-12-28-phase-d]]. Timon hat sie noch nicht bestätigt

## Look und Sound
Aus [[space-game-phase-j|Phase J]], 28.12.2026:
- Einheitlicher Look mit höchstens fünf Farben, matten Materialien und ruhigem Licht. Die Regeln stehen in `docs/stil.md`
- Bilder für Bau und Upgrades sind nie KI-Bilder, sie werden aus den echten Modellen gerendert
- Der Begleiter und der Bordcomputer haben getrennte Stimmen
- Die Stimme des Begleiters ist eine eigene. Sie klingt nicht wie ein echter Sprecher und ahmt keine bekannte Figur nach
- Dateien aus KI-Werkzeugen kommen nur mit Eintrag in `assets/LIZENZ.md` ins Spiel. Keine Stimmen oder Musik ohne Lizenzprüfung

## Cockpit und Ende
Aus [[space-game-nachtrag-3|Nachtrag 3]], 28.12.2026:
- Das Ende beginnt im Pilotensitz mit vier Knöpfen: Triebwerke starten, Abheben, Rundflug (freiwillig), In den Orbit
- Die Flugzone ist fest: höchstens 50 m über den Inselrand, mit Warnung und sanftem Abbremsen
- Beim Starten der Triebwerke fällt immer eines aus. Erst nach der Reparatur läuft der nächste Start durch
- `ship_repaired` und `final_repair_done` stehen im Spielstand

## Stil
Aus [[space-game-nachtrag-4|Nachtrag 4]], 29.12.2026. Ersetzt die Farben aus Phase J:
- Das ganze Spiel ist stilisiertes Low Poly in weichen Pastellfarben bei warmem Sonnenuntergang. Die Regeln stehen in `docs/stil.md`
- Es gibt eine Umgebung für alle Planeten und Szenen. Ein Planet ändert nur Farbwerte
- Wrack und Schiff sind außen aus dunklem Metall, Raumanzug und Begleiter sind weiß mit wenigen Akzenten
- Das Referenzbild ist nur Vorlage und kommt nie ins Spiel
- Vor dem Verkauf werden die Rechte an allen KI-Dateien geklärt, Liste in `docs/assets-bedarf.md`

## Schiff, Strom und Luft
Aus dem [[space-game-gesamtauftrag|Gesamtauftrag]], 29.12.2026:
- Atmen kann man im Schiff, in der Schleuse und in der Kuppel eines Kraftfeldgenerators, sonst nirgends
- Generatoren liefern nur Strom. Wer Strom braucht, wird mit einem Kabel verbunden
- Die mittlere Maustaste wechselt nur mit dem Lasergerät in der Hand den Laser. Sonst kopiert sie das angesehene Gebäude, gesetzt wird mit Linksklick
- Unter gebauten Flächen wachsen keine Pflanzen

## Orientierung
Aus dem [[space-game-gesamtauftrag|Gesamtauftrag]], 29.12.2026:
- Der Begleiter zeigt keinen Weg mehr. Dafür gibt es den Kompass oben, die 3D-Karte mit Taste M und eigene Wegpunkte
- Eine Minimap gibt es nicht

## Boden, Fahrzeug, Baum
Aus dem [[space-game-gesamtauftrag|Gesamtauftrag]], 29.12.2026:
- Der Boden besteht aus unregelmäßigen Flächen, keine Parallelogramme
- Das Kran-Fahrzeug ist ein Rover und kein Lastwagen
- Bäume wachsen von unten aus einer Knospe nach. Die Zeitrückkehr gibt es nur für Steine

## Figur und Begleiter
Aus dem [[space-game-gesamtauftrag|Gesamtauftrag]], 29.12.2026:
- Am Kleiderschrank wählt man Mann oder Frau, Augenfarbe und die Farben von Anzug, Hose und Schuhen. Keine Kaufoptionen
- Der Begleiter hat zwei Persönlichkeiten, `geist_a` und `geist_b`. Ihre Namen stehen nur in einer Konfigurationsdatei. Fehlt eine Aufnahme, bleibt er still

## Raumschiff innen: Licht, Ton, Türen, Einrichtung
Aus Nachtrag 9 ([[space-game-plan]]), 30.12.2026:
- Licht gibt es nur dort, wo man eine Lichtquelle sieht. Es geht nie durch Wände, Decken oder Böden
- Die Sonne hat eine feste Richtung und scheint nur durch die Fenster herein, dazu durch die offene Schleuse
- Jedes Abteil hat einen Lichtschalter. Die Werkbank und jedes Kopfkissen haben eine eigene kleine Lampe
- Kein Raytracing in Echtzeit (Entscheidung von Claude, die Begründung steht in [[nachtrag-9]])
- Türen öffnen nie von selbst, immer mit E. Jede hat einen Ton für Öffnen und einen für Schließen
- Im Schiff hört man fast nichts von draußen
- Die Schleuse ist ein eigener Bereich mit Druckausgleich. Der Kleiderschrank steht nicht darin
- Der Kleiderschrank hält das Spiel nicht an
- Alle Sitze und Betten haben Gurte, anschnallen und lösen mit E
- Keine Pflanzen im Raumschiff. Lager und Wohnraum sind ein offener Bereich
- Im Cockpit stehen keine Monitore auf Monitoren. Bedient wird mit flachen Tasten auf dem Pult, an der Decke und an den Seiten

Aus Nachtrag 11 ([[space-game-plan]]), 30.12.2026:
- Nach dem Tod wacht man im Bett im Schiff auf und steht auf, ohne Ladebildschirm. Was im Rucksack war, ist weiterhin verloren
- Vor dem Start ist das Cockpit dunkel. Der Startknopf weckt es einmal pro Start auf, auch alles ohne echte Aufgabe reagiert mit Licht
- Alle Tasten, Schalter, Hebel und Regler im Cockpit haben Lampen, die an ihrer Funktion hängen
- Der Pilotensitz fährt auf einer Schiene, sein Platz wird gespeichert. Beim Hochschauen rutscht er zurück, damit man die Tafel an der Decke erreicht

## Draußen
Aus Nachtrag 9 ([[space-game-plan]]), 30.12.2026:
- Die Räder des Rovers schlagen beim Lenken ein
- Fehlende Schiffsteile kann man in einer breiten Zone rund um das ganze Schiff ablegen
- Übergänge zwischen Wiese, Fels und Sand sind weich, ohne harte Kanten und ohne Parallelogramme. Die Wiese selbst bleibt, wie sie ist

## Karte und Anzeigen
Aus Nachtrag 10 ([[space-game-plan]]), 30.12.2026:
- Bildrate und Eingabeverzögerung sieht man nur im Entwicklermodus. Der Schalter steht in den Einstellungen und ist am Anfang aus
- Auf der Karte steht ein kleines Modell der Absturzstelle und des Raumschiffs im aktuellen Zustand. Eine Minimap gibt es nicht
- Höhlen erscheinen auf der Karte, sobald man sie entdeckt hat, und lassen sich als Wegpunkt setzen
- Auf der Karte stehen keine Platzhalter

## Laser
Aus Nachtrag 11 ([[space-game-plan]]), 30.12.2026:
- Der Strahl kommt immer genau aus der Mündung, ohne Nachziehen
- In der Laserauswahl stehen Bilder statt Wörter. Der Name ist höchstens eine kleine Ergänzung
- Strahl und Cockpitlampen dürfen weich leuchten, das ist die Ausnahme von der Regel „matt“ aus [[space-game-nachtrag-4]]

## Wo die Wünsche aus den Nachträgen stehen
| Wunsch | Notiz |
| --- | --- |
| Begleiter mit Tab an der linken Hand, Wegweisung mit E, die drei neuen Sätze, linke Maustaste, Tasten umbelegbar | [[space-game-phase-d]] |
| Lagergerät mit Rechtsklick, Versionsnummer für Spielstände | [[space-game-phase-g]] |
| Cheats für schnelleres Testen: F10 und unendlich Material | [[space-game-entwickler]] |
| Drohnenstationen, Laser, Bäume und Steine, Werkzeuge, begehbares Raumschiff, Vorschaugalerie | [[space-game-phase-i]] |
| Höhlen, Kohle als Brennstoff, Kohleverdichter, Helm-Taschenlampen mit Taste L | [[space-game-phase-k]] |
| Cockpit mit Bedienpult, Rundflug, Flugzone, Triebwerksausfall, Endsequenz mit Abspann | [[space-game-nachtrag-3]] |
| Bildschirm zum Bearbeiten des Charakters am Kleiderschrank | [[space-game-phase-i]] |
| Look wie die Referenz: Low Poly, Pastell, Sonnenuntergang | [[space-game-nachtrag-4]] |
| Erz im Fels, Figur am Schrank, Schleuse, Stromkabel, neue Bauteile, Farbroller, Grafikbugs, Kompass und Karte, Rover, Baumwachstum | [[space-game-gesamtauftrag]] |
| Cockpit mit flachen Tasten, Licht im Schiff, Töne, Druckausgleich, Gurte, lenkende Räder, Ablegezone, Bodenübergänge | [[space-game-plan]], Abschnitt Nachtrag 9 |
| Entwicklermodus, Symbole, Schiffsmodell und Höhlen auf der Karte, ruhiges Wasser, Rückseite des großen Bergs | [[space-game-plan]], Abschnitt Nachtrag 10 |
| Aufwachen im Bett, Cockpit erwacht, Lampen, Pilotensitz auf Schiene, Regale, Laserstrahl und Laserauswahl | [[space-game-plan]], Abschnitt Nachtrag 11 |

## Nicht mehr gültig
- Aufwachen nach dem Tod in der Schleuse, seit dem 30.12.2026 im Bett (Nachtrag 11)
- Namen im Auswahlrad vom Lasergerät (so gebaut in [[2026-12-28-phase-i|Phase I]]), seit dem 30.12.2026 mit Bildern
- Schiebetüren, die von selbst aufgehen (so gebaut im [[gesamtauftrag-nachtraege|Gesamtauftrag]]), seit dem 30.12.2026 gehen alle Türen nur mit E
- Zwei zusätzliche Monitore und die Taster darauf (so gebaut im [[gesamtauftrag-nachtraege|Gesamtauftrag]]), seit dem 30.12.2026 durch flache Tasten im Pult ersetzt
- Pflanzen in den Kabinen des Raumschiffs, seit dem 30.12.2026 gibt es dort keine mehr
- Wegweisung des Begleiters mit E ([[space-game-phase-d|Phase D]]), seit dem 29.12.2026 durch Kompass und Karte ersetzt
- Atemluft rund um den Generator und Startkraftfeld am Schiff, seit dem 29.12.2026 macht nur der Kraftfeldgenerator Luft
- „Drohnen haben nur Strom innerhalb der Generator-Kuppel“ ([[space-game-phase-i|Phase I]]), ersetzt durch Stromkabel
- „Ändere keine Abbau-, Werkzeug- oder Sauerstoff-Logik, bis ich den Test von G abgeschlossen habe“ (28.12.2026). Danach hat Timon mit [[space-game-phase-i|Phase I]] neue Regeln für Abbau und Werkzeuge bestellt. Zum Sauerstoff kam nichts Neues, dort bleibt alles, wie es ist
- Der erste Plan mit sieben Etappen, ersetzt durch die Phasen A bis K
- „Phase K erst nach dem großen Lauf und der Fehlerliste“ (28.12.2026). Am selben Tag hat Timon sie vorgezogen

Verknüpft mit [[space-game]] und [[space-game-plan]].
