---
name: space-game-gesamtauftrag
description: Timons Gesamtauftrag vom 29.12.2026 mit den Nachträgen 2, 2b und 3 bis 8, im Wortlaut
sources: [chat]
aliases: [Gesamtauftrag, Nachträge 2 bis 8]
---

# Gesamtauftrag: Nachträge 2 bis 8

Von Timon am 29.12.2026, der Wortlaut des Auftrags. Was daraus geworden ist, steht im [[gesamtauftrag-nachtraege|Bericht]].

## Arbeitsregeln
- Frage nicht nach. Wenn etwas unklar ist, wähle die sinnvollste Lösung, dokumentiere sie und schreibe den offenen Punkt in den Bericht.
- Nach jedem Nachtrag ein Git-Commit mit Nachtragsname. Vorher prüfen, dass das Projekt ohne Fehler startet.
- Keine kostenpflichtigen Generierungen. Stimmen, Musik, Bilder und 3D-Modelle, die fehlen, kommen als Platzhalter in docs/assets-bedarf.md.
- Steam (Phase F) wird nicht angefasst.
- Wenn der Gesamtauftrag zu groß für einen Lauf ist: Nach jedem Nachtrag den Bericht aktualisieren, damit der nächste Lauf dort weitermachen kann.

Bilder im Projekt: `docs/referenz/stil-referenz.png` ist die Stilvorlage für den Look (Nachtrag 4), `docs/bugs/` enthält Testbilder mit Grafikbugs (Nachtrag 6). Die Bilder sind Vorlagen, keine Spielassets.

## Nachtrag 2: Erze, Horizont, Schrank, Charakter
- Eisen und Kohle sitzen sichtbar im Gestein und in Höhlenwänden. Abbau direkt aus Wand oder Stein, danach bleibt eine Lücke.
- Vom Strand aus ist an mehreren Seiten Land am Horizont sichtbar, nicht überall. Nur Kulisse, keine zusätzliche Spielfläche.
- Schrank im Raumschiff: Material und Textur korrigieren (aktuell schwarz, fehlerhaft). Öffnungsanimation bleibt.
- Beim Öffnen des Schranks erscheint ein UI zur Charakteranpassung: Mann oder Frau, Augenfarbe, Anzugfarben, Hose und Schuhe einzeln färbbar. Drehbar per linker Maustaste, 360 Grad. Keine Kaufoptionen, nur Platzhalter-Datenstruktur für spätere Muster.
- Im selben UI: Geist-Auswahl (männlich oder weiblich). Persönlichkeiten als IDs geist_a und geist_b. Namen stehen nur in einer Konfigurationsdatei, sind Platzhalter.
- Sprachzeilen pro Persönlichkeit getrennt. Fehlt eine Datei, bleibt der Geist still.

## Nachtrag 2b: Höhlen, Kohle, Helm-Licht
- Höhlen im Planeten, begehbar, klein. Eisen und Kohle hauptsächlich dort. Einzelne Höhlen dürfen einen kleinen Unterwassersee haben. Im Inneren weniger Licht.
- Kohle ist Brennstoff für den Generator.
- Kohleverdichter (neues Produktionsgebäude, Bedienung über rechte Maustaste): verdichtete Kohle hält doppelt so lange.
- Helm-Upgrade: zwei Taschenlampen, links und rechts am Helm. Ein- und Ausschalten über eine frei belegbare Taste, Standard L.

## Nachtrag 3: Cockpit-Start und Ende
- Der Spieler sitzt im Pilotensitz, kann sich umsehen (begrenzter Blickwinkel). Bedienpult mit Knöpfen.
- Reihenfolge: "Triebwerke starten" (Ereignis cockpit_start), "Abheben" auf ca. 20 m (cockpit_abheben), optional "Rundflug", dann "In den Orbit" für die Endsequenz.
- Flugzone fest: 50 m über den Inselrand, an jeder Seite. Keine unsichtbare Wand. Die Grenze wird auf einem vorderen Monitor angezeigt, Warnung auf dem Monitor bei Erreichen (cockpit_grenze), sanftes Abbremsen.
- Triebwerksausfall immer, wenn der Spieler die Triebwerke startet. Der Spieler muss aussteigen und an einem Reparaturpunkt ein Teil einbauen. Das Flag ship_repaired steuert nur, was danach passiert: Nach der Reparatur läuft der nächste Start ohne Ausfall durch.
- Endsequenz: Kamera steigt, Schwarzblende, Abspann-Platzhalter.
- Flags ship_repaired und final_repair_done im Speicherstand.

## Nachtrag 4: Stilumstellung
- Ziel: Stilisiertes Low Poly wie in docs/referenz/stil-referenz.png. Weiche Pastelltöne, warmer Sonnenuntergang.
- docs/stil.md erstellen oder ersetzen: Palette höchstens 5 Farben (Himmel Pfirsich bis Rosa, Sonne warmes Orange, Meer blaugrün mit hellen Schaumkanten, Sand warmes Beige, Metall dunkles Grau mit blauem Stich, Astronautenanzug Weiß mit Farbakzenten). Eine tief stehende warme Sonne, weiches Fülllicht, lange weiche Schatten, Dunst am Horizont.
- Eine zentrale WorldEnvironment-Ressource für alle Planeten, pro Planet nur die Farbwerte.
- Gelände, Felsen und Wolken: facettierte Formen, flache Schattierung, keine harten Glanzlichter.
- Meer: einfacher Wellen-Shader, Schaum an der Küste.
- UI: Theme-Ressource für alle Elemente anpassen (Hintergründe gedämpftes Blau-Grau oder Creme, Akzente Orange und Türkis). Lebens- und Sauerstoffleiste in den Farben der Palette.
- Gesamtes UI und alle 3D-Modelle (Gebäude, Schiffsteile, Werkzeuge, Figuren, Begleiter) an den Stil anpassen.
- Vorschaubilder aus Phase J neu rendern.
- Test: Vergleichsscreenshot in docs/referenz/vergleich-ingame.png.
- Performance: 60 fps auf RTX 2060 bei mittleren Einstellungen.

## Nachtrag 5: Schiff, Strom, Schleuse, Bauen
- Startkuppel und Startkraftfeld am Schiff entfernen. Startbereich neu gestalten.
- Generatoren liefern nur Strom. Verbraucher (Produktionsstätten, Drohnenstation usw.) werden per Kabel verbunden (Kabelsystem als eigener Teilschritt, Platzhalter-Version zuerst).
- Nur der Kraftfeldgenerator erzeugt eine atembare Zone. Außen gibt es kein Kraftfeld.
- Schleuse im Schiff: Dort kann man atmen. Beim Verlassen nimmt der Sauerstoff ab.
- Mittlere Maustaste ohne Laser in der Hand: keine Aktion, kein Laserwechsel.
- Mittlere Maustaste auf einem Gebäude: öffnet den Baumodus für dieses Gebäude und kopiert es in die Hand. Linksklick platziert es. Nicht automatisch.
- Bauteil-Varianten: verschiedene Wände, Durchgänge, Türen, Fensterwände, Dächer.
- Mehrfach-Platzierung: Eine Funktion, mit der man mehrere Bodenplatten, Wände, Türrahmen und Dächer in einem Zug setzt, zum Beispiel per Ziehen über eine Reihe oder ein Raster.
- Bemal-Werkzeug: Wände, Türrahmen und Fensterwände streichen (verschiedene Farben) oder ein anderes Muster wählen.
- Gras und Pflanzen dürfen unter gesetzten Bodenplatten nicht durchscheinen. Vegetation unter gebauten Flächen entfernen oder ausblenden.

## Nachtrag 6: Grafikbugs und Cockpit-Bedienung
Bugs aus docs/bugs/, jeweils Ursache und Lösung dokumentieren:
- Cockpit-Sitz: Gurte liegen nicht auf der Sitzfläche, Textur dahinter flackert. Anpassen.
- Cockpit: Seitenmonitore stecken in der Wand. Auf die Wandfläche setzen.
- Lager-Decke: Rohre durchdringen Decke und Stützen. Dunkle Flecken auf der Deckentextur entfernen.
- Lager-Regale: Kisten und Fässer durchdringen die Schienen. Auf Regalhöhe setzen.
- Werkbank: Werkzeuge stecken im Paneel, Schatten-Flecken auf der Paneelfläche beheben.
- Wand-Monitor: Halterung schwebt. Am Paneel befestigen.
- Schmaler Wandstreifen: Pflanzengeometrie und dunkle Streifen durchdringen Boden und Wand.
- Küche: Bodenfliesen bündig zur Wand, Lücken am Übergang schließen. Unterschränke stehen auf dem Boden, nicht im Boden.
- Toilette: Becken und Spülkasten bündig zur Wand und zum Boden.
- Alle Raumübergänge im Schiff auf Durchdringungen prüfen.

Cockpit-Bedienung:
- Texte und Status auf den vorderen Monitoren. Die Grenze der Flugzone wird dort angezeigt (siehe Nachtrag 3).
- Knöpfe als farbige Taster am Pult ohne Text darauf.
- Dynamische Bedienelemente: Schalter, Hebel, Regler, die sich sichtbar verändern.
- Lichtschalter in allen Kabinen.
- Optionale Bedienelemente: drei bis fünf Ideen vorschlagen und im Bericht begründen. Sie dürfen den Ablauf nicht blockieren.

## Nachtrag 7: Navigation
- Die Richtungsanzeige über den Geist entfällt.
- Kompass oben am Bildschirmrand als Leiste. Schiff bzw. Absturzstelle wird markiert, sobald der Spieler in diese Richtung schaut, mit Namen.
- Keine Minimap. Taste M öffnet eine 3D-Karte der Insel, drehbar, stoppbar, zoombar.
- Wegpunkte setzen, umbenennen, entfernen. Ein angeklickter Wegpunkt erscheint auf dem Kompass und direkt in der Welt.

## Nachtrag 8: Boden, Fahrzeug, Baum
- Bodenoberfläche: Parallelogramm-Flächen entfernen, besonders an Stränden und Klippen. Neue Bodenlösung mit gleicher Palette wie Nachtrag 4.
- Schiffsteil-Transporter (Kran-Fahrzeug): weltraummäßiger gestalten, weniger LKW-artig.
- Baum-Regeneration über den Anreicherungsstrahl: Wächst von unten. Zuerst eine kleine Knospe, dann in mehreren Stufen größer.
- Die umgekehrte Animation (Zeitrückkehr) bleibt nur für Steine. Beim Baum entfernen.

Verknüpft mit [[space-game-plan]] und [[space-game-entscheidungen]].
