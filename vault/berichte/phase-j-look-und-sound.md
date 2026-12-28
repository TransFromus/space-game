---
name: phase-j-look-und-sound
description: Bericht zu Phase J (Audio-Busse, zwei Stimmen, Musik, einheitlicher Look, Vorschaubilder, Lizenzliste)
---

# Bericht Phase J: Look und Sound

Datum: 28.12.2026
Plan: [[space-game-phase-j|Phase J]]
Vorheriger Bericht: [[2026-12-28-phase-i]]

**Stand:** Alle acht Punkte sind gebaut. Es fehlen noch Aufnahmen und Musikstücke, dafür ist alles vorbereitet.

## Was gebaut wurde
1. **Audio-Busse** (`default_bus_layout.tres`): Master, Musik, Sprache_Computer, Sprache_Begleiter, Effekte. Jeder hat einen Regler in den Einstellungen. Der alte Regler „Stimme“ wird für beide Stimmen übernommen.
2. **Bordcomputer** (`skripte/bordcomputer.gd`): meldet die sechs Ereignisse über einen eigenen Abspieler. Dieselbe Zeile startet nicht doppelt.
3. **Begleiter:** eigener Bus und eigener Abspieler (`skripte/sprecher.gd`). Alle 95 Zeilen haben einen Dateinamen, die Liste steht in [[space-game-begleiter]].
4. **Musik** (`skripte/musik.gd`, `skripte/musikwahl.gd`): vier Zustände, Schleife, Überblendung in 2 Sekunden. Gefahr geht vor Bau, Bau vor Ruhe, sonst läuft Erkundung.
5. **Look:** Regeln in `docs/stil.md`. Eine Umgebungs-Szene für alle Planeten, die Werte stehen in `planeten/planet_1.tres`. Ein Thema für alle Bedienelemente. Neue Leisten für Leben und Sauerstoff. Wasser und Planeten sind matt.
6. **Vorschaubilder:** 82 Bilder in `assets/ui/vorschau/`, gerendert aus den echten Modellen. Das Werkzeug `szenen/werkzeuge/vorschaubilder.tscn` macht sie neu.
7. **KI-Assets:** Ordner `assets/ai/` und Liste `assets/LIZENZ.md`. Das Spiel nimmt nur Dateien, die dort mit „ja“ stehen. Das gilt auch für Stimmen und Musik.

## Kurztests nach jedem Punkt
| Punkt | Geprüft | Ergebnis |
| --- | --- | --- |
| 1 Busse | Fünf Busse da, jeder Regler wirkt auf seinen Bus, fehlende Datei macht keinen Fehler | in Ordnung |
| 3 Geiststimme | Schlüssel für alle Zeilen, Begleiter spricht, Computer wartet, bis er fertig ist | in Ordnung |
| 2 Cockpit | Leben niedrig meldet einmal und erst nach Erholung wieder, Wegweisung meldet einmal, gleiche Zeile startet nicht neu | in Ordnung. Dabei gefunden und behoben: Direkt am Schiff meldete die Wegweisung doppelt |
| 6 Vorschau | 82 von 82 Bildern gespeichert und im Spiel geladen | in Ordnung. Dabei gefunden und behoben: Manche Bilder waren verrutscht |
| 5 Stil | Bilder von Titel, Lobby, Planet, Wasser und allen Fenstern angeschaut, Nebel kommt aus der Datei des Planeten | in Ordnung |
| 4 Musik | Überblendung nach 1 und 2 Sekunden gemessen, fehlendes Stück bleibt still, alle vier Zustände | in Ordnung. Dabei gefunden und behoben: Ein pausiertes Stück fing von vorn an, statt weiterzulaufen |

Danach liefen alle bisherigen Tests und die drei neuen mit der fertigen Windows-Datei, ohne Fehler: Fahrzeug, Bauen, Inventar, Einstellungen, alte Spielstände, Vorspann, Lobby, Drohnen, Laser und Abflug. Danach änderte sich nur noch die Musik (`musik.gd`), dafür liefen die neuen Tests, Drohnen und Laser noch einmal.

Nicht geprüft: ein echter Windows-Rechner, die Geschwindigkeit dort und wie es klingt. Mit echten neuen Aufnahmen ging es noch nicht zu testen, weil es keine gibt.

## Welche Assets fehlen
- **Bordcomputer:** `schiff_status`, `sauerstoff_niedrig`, `leben_niedrig`, `teil_gefunden`, `teil_eingebaut`, `weg_aktiv` (je `.mp3`). Bis dahin schweigt er bei diesen Ereignissen. Auch die Texte dafür fehlen noch.
- **Vorspann:** `intro_1` bis `intro_4` für den Bordcomputer. Bis dahin spricht die bisherige Stimme.
- **Begleiter:** alle 95 Aufnahmen. Bis dahin spricht die bisherige Stimme.
- **Musik:** `bau`, `gefahr`, `ruhe`. Bis dahin ist es in diesen Zuständen still. Für Erkundung läuft weiter „Daydream“ (CC0).

Es wurde nichts mit ElevenLabs oder Higgsfield erzeugt.

## Offene Stellen
- Der Auftrag sagt, die Zeilen des Begleiters stehen in [[space-game-begleiter]]. Dort standen keine. Eingetragen sind jetzt die Zeilen, die schon im Spiel waren. Hat Timon eine eigene Liste, ersetzt sie diese.
- Die Zeile „noch nie geflogen“ gab es im Spiel nicht. Es war nichts zu entfernen.
- Die bisherige Stimme „Thorsten“ wurde mit Aufnahmen eines echten Sprechers trainiert, der sie dafür frei gegeben hat. Sie ist also noch nicht die eigene Stimme, die sich Timon wünscht.
- Himmel und Nebel der DLC-Planeten sind offen.
- Phase I war schon gebaut, als dieser Auftrag kam. An ihrer Funktion hat sich nichts geändert. Drohne, Station und Fenster haben nur die neuen Farben.

## Was ich selbst festgelegt habe
Das stand nicht im Auftrag und lässt sich leicht ändern:
- Die fünf Farben und ihre Namen.
- Der Begleiter ist blaugrau statt lila und leuchtet nicht mehr.
- Schiff-Status kommt beim Betreten des Raumschiffs, höchstens alle zwei Minuten. „Leben niedrig“ kommt unter 30 Prozent.
- Bordcomputer und Begleiter fallen sich nicht ins Wort, der zweite wartet.
- Ruhe-Musik beginnt 14 Meter vor dem Schiff, Bau-Musik klingt 8 Sekunden nach.
- Die Bilder im Baumenü zeigen das Gerät ohne Verbesserungen. Was eine Verbesserung ändert, zeigt ihre eigene Karte.

## Wie man es testet
1. Einstellungen öffnen und jeden Regler bewegen.
2. Auf dem Planeten vom Schiff weggehen: Nach etwa 20 Metern blendet die Musik ein. Zurück am Schiff wird sie still.
3. Etwas zum Bauen auswählen: Die Musik blendet aus.
4. Q, I und die Werkbank öffnen und die Bilder ansehen.
5. Sich fallen lassen: Der Rahmen um das Bild und die Lebensleiste zeigen den Schaden.
6. Eine eigene Aufnahme ausprobieren: Datei nach `assets/audio/voice/geist/start_1.mp3` legen, in `assets/LIZENZ.md` eintragen, Spiel in Godot starten. Ohne den Eintrag bleibt es bei der alten Stimme.

## Geänderte Dateien
- **Neu:** `docs/stil.md`, in `spiel/`: `default_bus_layout.tres`, `oberflaeche.tres`, `assets/`, `planeten/planet_1.tres`, `szenen/umgebung.tscn`, `szenen/werkzeuge/`, `icons/regler.svg`, `icons/schalter_an.svg`, `icons/schalter_aus.svg`
- **Neue Skripte:** `assets`, `sprecher`, `bordcomputer`, `musik`, `musikwahl`, `farben`, `leiste`, `planetenstil`, `umgebung`, `vorschaubilder`, `vorschaubilder_erzeugen`, `thema_erzeugen`
- **Ton geändert:** `klang`, `einstellungen`, `einstellungsfeld`, `sprueche`, `begleiter`, `intro`, `wegweiser`
- **Aussehen geändert:** `fenster`, `karte`, `fach`, `hotbarleiste`, `baumenue`, `inventarfenster`, `stationsfenster`, `werkbankfenster`, `anzeige`, `lobbyanzeige`, `tastenfeld`, `laserrad`, `anbauten`, `aussehen`, `vorschau`, `ankunft`, `baumeister`, `drohnenstation`, `linke_hand`, `planeten`
- **Szenen:** fast alle, meist nur Schriftgrößen und Farben. Dazu die Shader für Boden, Wasser, Planet und Sterne
- **Verschoben:** `klaenge/musik.ogg` nach `assets/audio/music/erkundung.ogg`
