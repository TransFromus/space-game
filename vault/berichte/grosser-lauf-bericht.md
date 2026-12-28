---
name: grosser-lauf-bericht
description: Bericht zum großen Lauf (D-Nachtrag, G, H, I, J) mit Commits, Tests, offenen Punkten, Entscheidungen, Fehlern und Asset-Bedarf
---

# Bericht: großer Lauf

Datum: 28.12.2026
Plan: [[space-game-plan]]
Vorheriger Bericht: [[phase-j-look-und-sound]]

**Stand:** Alle Phasen aus dem Auftrag sind gebaut, getestet und hochgeladen. Das Projekt startet ohne Fehler im Log. Eine Sache ließ sich hier nicht messen: die 60 Bilder pro Sekunde auf einer RTX 2060. Dafür gibt es jetzt eine Anzeige in den Einstellungen.

**Alte Spielstände passen nicht mehr.** Das Spiel sagt Bescheid, legt sie zur Seite und beginnt neu. Gelöscht wird nichts.

**Drei Namen und Texte sind Platzhalter:** Der Name Chronostrahl ist ein Arbeitstitel. Statt der Zeile „noch nie geflogen“ steht ein Platzhalter, den der Begleiter nie sagt. Die Texte des Bordcomputers sind Entwürfe von mir (Claude).

## 1. Status je Phase

| Phase | Commit | Ergebnis |
| --- | --- | --- |
| D-Nachtrag: Begleiter | [df0f880](https://github.com/tfrommichen-source/space-game/commit/df0f880) | fertig |
| G: Kernmechaniken | [1f33bba](https://github.com/tfrommichen-source/space-game/commit/1f33bba) | fertig |
| H: Lobby-Prüfung | [976e5cc](https://github.com/tfrommichen-source/space-game/commit/976e5cc) | drei Fehler gefunden und behoben |
| I: Drohnen | [f01b675](https://github.com/tfrommichen-source/space-game/commit/f01b675) | fertig |
| I: Laser und Chronostrahl | [7f1e754](https://github.com/tfrommichen-source/space-game/commit/7f1e754) | fertig |
| J: Musik, Stimmen und Geräusche | [b597089](https://github.com/tfrommichen-source/space-game/commit/b597089) | fertig |
| J: Raumschiff neu gebaut, Boden-Flackern behoben | [0ad00e9](https://github.com/tfrommichen-source/space-game/commit/0ad00e9) | fertig |
| J: Geräte, Fahrzeug und Werkzeuge im neuen Stil | [4a59cf0](https://github.com/tfrommichen-source/space-game/commit/4a59cf0) | fertig |
| J: Bäume, Steine und Pflanzen im neuen Stil | [33c8269](https://github.com/tfrommichen-source/space-game/commit/33c8269) | fertig |
| J: Grafik-Einstellung, Leistung und Stilregeln | [c33d37a](https://github.com/tfrommichen-source/space-game/commit/c33d37a) | fertig, RTX 2060 nicht gemessen |
| Schlussprüfung | [c910f68](https://github.com/tfrommichen-source/space-game/commit/c910f68), [631c638](https://github.com/tfrommichen-source/space-game/commit/631c638) | vier Kleinigkeiten gefunden und behoben |

Phase F (Steam) wurde nicht angefasst.

## 2. Was geprüft wurde
Am Ende liefen 22 Testprogramme mit der fertigen Windows-Datei, alle ohne Fehler. Danach änderte sich nur noch das Beenden, dafür liefen die betroffenen Tests noch einmal. Zum Schluss startete das Projekt ganz normal: Titelbild, Lobby, Vorspann und Planet, kein Fehler im Log, auch nicht beim Schließen. Dazu habe ich Bilder aus dem ganzen Spiel angeschaut, vom Vorspann bis zum Abflug, gerechnet mit demselben Renderer wie auf einem Spielerechner.

| Phase | Geprüft |
| --- | --- |
| D-Nachtrag | Begleiter ist am Anfang unsichtbar, Tab und linke Hand zeigen ihn. E zeigt den Weg nur, wenn er da ist und kein Bauteil in der Hand liegt. Beim Gehen bleibt der Weg, beim Rennen verschwinden Weg, Hand und Anzeige. Der Platzhalter wird nie gesagt |
| G, Steuerung | Rechtsklick öffnet Generator, Lager, Werkbank und Drohnenstation. Ohne Gerät im Blick schaltet er den Laser. Das Laser-Rad ist ohne Laser leer und mit zweien halb und halb. Alle Tasten lassen sich ändern |
| G, Werkzeuge | Hand 5 Schläge, Stein 3, Eisen 2 oder 1. Die Steinaxt landet genau auf dem Platz der Holzaxt. Mit einem Schiffsteil in den Händen geht kein Abbauen, kein Wechsel und kein Laser-Rad |
| G, Schiffsteile | Aufheben braucht zwei Sekunden, loslassen beginnt von vorn. Abgelegte Teile liegen nach dem Laden noch dort. Vier Szenarien, Fahrzeug und Kran bringen alle schweren Teile heim |
| G, Verbesserungen | Ohne Generator ist sein Upgrade gesperrt, eine Vorschau beim Bauen zählt nicht, nach dem Abreißen ist es wieder gesperrt |
| G, Spielstände | Version 7. Ein alter Stand wird erkannt, gemeldet und zur Seite gelegt |
| H | Eine Figur läuft an drei Orten durch das Schiff: in der Innenraum-Szene allein, in der Lobby und im gelandeten Schiff. Sie kommt überall hin, auch in jede Kabine |
| I, Drohnen | Eine Drohne je Station, höchstens fünf. Ohne Strom oder Holz arbeitet sie nicht. Sie wählt selbst, wartet bei vollem Speicher, und jede Station wird für sich ausgebaut |
| I, Laser | Das Lasergerät allein tut nichts. Der Chronostrahl wirkt nur auf Steine, der Baumstrahl nur auf Bäume |
| J, Ton | Fünf Busse mit Reglern, alle Ereignisse des Bordcomputers, fehlende Dateien, sieben Musikzustände, Überblendung nach 1 und nach 2 Sekunden gemessen |
| J, Look | Alle 82 Vorschaubilder neu gerendert. Himmel und Nebel kommen aus der Datei des Planeten. Kein einziges Modell stammt noch aus einem fertigen Paket |
| J, Boden-Flackern | Gemessen vorher und nachher, siehe Abschnitt 5 |
| J, Leistung | Gemessen mit dem Grafik-Profiler, siehe unten |

**Nicht geprüft:** ein echter Windows-Rechner, die Bildrate dort, und wie sich Stimmen und Musik beim Spielen anhören.

### Leistung
Der Rechner, auf dem gebaut wird, hat keine Grafikkarte. Deshalb ist nur gemessen, was nicht von ihr abhängt. Im Schiff braucht ein Bild 8 Zeichenaufrufe in der Lobby und 194 auf dem Planeten, dazu höchstens 2,2 Millionen Dreiecke mit allen Schatten. Der Prozessor braucht für ein Bild unter 5 ms von 16,7 ms. Für eine RTX 2060 ist das wenig, das Ziel ist also zu erwarten. Bewiesen ist es erst auf einem echten Rechner.

So prüfst du es selbst: Einstellungen, „Bildrate anzeigen“, dann im Schiff umsehen. Ist es zu langsam, hilft die Grafikstufe Niedrig. Voreingestellt ist Mittel. Alle Messwerte stehen in `docs/leistung.md`.

## 3. Offene Punkte
**Das brauche ich von dir:**
1. Art der Fehlfunktion und Vorgeschichte. Beide stehen im Vorspann noch in eckigen Klammern.
2. Eine neue Zeile für den Abflug statt „noch nie geflogen“.
3. Gefallen dir die Texte des Bordcomputers? Es sind 32 kurze Sätze in `spiel/skripte/sprueche.gd` unter `INTRO` und `COMPUTER`.
4. Der endgültige Name für den Chronostrahl. Auch „Baumstrahl“ ist nur vorläufig. Beide ändert man an einer Stelle, `titel` in `spiel/skripte/laser.gd`.
5. Name des Spiels, Name des Begleiters und die Texte der Erweiterungen.
6. Ein Blick auf die Bildrate auf deinem Rechner.

**Das fiel auf, gehörte aber nicht zum Auftrag:**
- Eine Ideen-Notiz mit der genauen Sprint-Regel gibt es im Vault nicht. Umgesetzt ist, was in [[space-game-phase-g]] unter Bewegung steht.
- In [[space-game-quellen]] stehen noch die alten Modelle von Kenney. Ich durfte im Vault nur in diesem Ordner schreiben. Der neue Text steht fertig in Abschnitt 7.
- Der Kleiderschrank geht auf und zu, kann aber noch nichts. Das war so geplant.
- Die Taste F10 (50 Stück von jedem Material) muss vor dem Verkauf raus, siehe [[space-game-entwickler]].
- Einen Mehrspielermodus gibt es noch nicht. Begleiter und linke Hand liegen schon auf einer eigenen Bildebene, die Mitspieler später nicht sehen.

## 4. Entscheidungen und warum

| Thema | Entscheidung | Warum |
| --- | --- | --- |
| Regel zu Credits | Im Auftrag stand „keine Generierungen“. Danach hast du geschrieben, dass ich das vorhandene Guthaben nutzen soll, ohne neue Kosten. Verbraucht sind 269 von 270 Higgsfield-Credits, gekauft wurde nichts | Die spätere Nachricht gilt |
| Wofür die Credits | Stimmen, Musik und Geräusche. Keine Bilder, keine 3D-Modelle | Ton lässt sich nicht selbst rechnen, Modelle schon. Und die sollen aus einer Hand kommen |
| Wegweisung beenden | „Laufen oder Sprinten“ heißt hier: Rennen beendet sie, Gehen nicht | Die langsame Bewegung heißt im Auftrag „Gehen“. Sonst wäre die Spur auch beim ersten Schritt weg, und man könnte ihr nicht folgen |
| „Leere Hand“ | Kein Schiffsteil und kein Bauteil. Ein Werkzeug stört nicht | Der Begleiter steht über der linken Hand, das Werkzeug liegt in der rechten |
| Sprint | Gehen 4,2 m pro Sekunde, Rennen 7,4. Rennen kostet das 1,8-Fache an Sauerstoff, Tragen das 1,7-Fache. Mit einem Teil kann man nicht rennen | So steht es sinngemäß in Phase G. Am Sauerstoff selbst hat sich nichts geändert |
| Tod | Verloren ist der Inhalt des Rucksacks. Werkzeuge, Verbesserungen und Lager bleiben | Sonst müsste man nach jedem Tod ganz von vorn anfangen |
| Eisenwerkzeug | Ersetzt das Steinwerkzeug genauso wie Stein das Holz. 2 Schläge, mit „Gehärtetes Eisen“ 1 | Gleiche Regel für alle Stufen |
| Rechte Maustaste | Sieht man ein Gerät an, öffnet es sich. Sonst schaltet sie den Laser | So stören sich beide nicht |
| Reinigungsmaschine | Bleibt bei E | Sie hat kein Fenster, das man öffnen könnte |
| Teil ablegen | Geht fast überall, nicht im tiefen Wasser. Stirbt man beim Tragen, liegt es wieder dort, wo man es aufgehoben hat | Sonst wäre ein Teil unerreichbar oder verloren |
| Nachwachsen | Von selbst nach 5 Minuten, mit dem Laser in 2,5 Sekunden | Der Laser soll sich lohnen |
| Drohne wählt selbst | Sie nimmt, was nah liegt und wovon wenig da ist. Eine feste Vorgabe geht weiter | Der Auftrag wollte es so, die alte Auswahl schadet nicht |
| Stil | Low-Poly bleibt, aber alles kommt aus eigenen Skripten: gebrochene helle Kanten, eingerechnetes Licht, matte abgenutzte Farbe, fünf Farben | Billig wirkte vor allem die Mischung aus mehreren Paketen. Eigene Modelle passen zusammen, kosten nichts und haben klare Rechte |
| Innenraum | Ein gerader Gang mit vier Zonen, jede mit eigener Farbe: Technik (Generator, Werkbank, Lager), Gemeinschaft, Kabinen, Brücke | Man sieht sofort, wo man ist und wo es langgeht |
| Licht im Schiff | In die Modelle eingerechnet, echte Lampen nur für Figur, Hände und Türen | Sieht besser aus und kostet fast keine Leistung |
| Musik | Elf Stücke liegen nicht im öffentlichen Repository, nur in der Windows-Version | Sie dürfen in ein Spiel, aber nicht als einzelne Datei angeboten werden |
| Musik beim Sprechen | Wird leiser, nach gut drei Minuten kommt das nächste Stück | Man versteht die Stimmen besser |
| Grafikstufe | Voreingestellt ist Mittel | Daran ist das Ziel gemessen |

## 5. Fehler und ihre Ursache

### Boden-Flackern im Schiff
**Ursache:** Z-Fighting. Der Fußboden des Innenraums und die Oberseite der Rumpfwanne lagen beide genau auf Höhe 0, auf 65 Quadratmetern, mit 0,0 mm Abstand. Die Grafikkarte entscheidet dann in jedem Bild neu, welche Fläche vorn liegt. Bei der Decke war es genauso, auf 68 Quadratmetern. Dazu kamen rund 500 kleinere Stellen an Wänden, Fenstern und Möbeln. Licht, Shader, Kamera und Kollision waren nicht schuld.

**Behoben:** Der Innenraum ist neu gebaut, jede Fläche gibt es nur noch einmal. Das neue Skript `werkzeuge/flaechen_pruefen.py` sucht solche Stellen.

| | Vorher | Nachher |
| --- | --- | --- |
| Stellen mit doppelten Flächen | 547 | 0 |
| Flackernde Bildpunkte beim Laufen, im Heck | 7,07 % | höchstens 0,01 % |
| Möbel, die im Boden stecken | nicht gemessen | 0 |
| Löcher in 4 Millionen Blicken durch das Schiff | nicht gemessen | 1 |

### Fehlerliste Lobby (Phase H)
| Fehler | Ursache | Behoben |
| --- | --- | --- |
| Der Innenraum war keine eigene Szene | Er war beim Umbau zweimal kopiert worden, in die Lobby und ins gelandete Schiff | `szenen/innenraum.tscn`, beide benutzen sie, sie startet auch allein |
| Werkbank und Kleiderschrank waren in der Lobby nur Kulisse | Sie gehörten zur Wand und hatten keinen eigenen Körper | Eigene Körper mit Hinweis, der Schrank geht auf |
| Man blieb zwischen Sitz und Werkbank hängen | Nur 70 cm Platz, genau so breit ist die Figur | Sitze stehen weiter vorn |

### Weitere Fehler
| Fehler | Ursache | Behoben |
| --- | --- | --- |
| Generator-Upgrade ohne Generator verfügbar (Testfehler) | Frühere Versionen prüften nur das Material, nicht das Gerät | Die Sperre gab es schon seit Phase G, jetzt ist sie mit einem Test abgesichert |
| Schwarzer Fleck am Türrahmen im Bad | Beim Einrechnen des Lichts war die Tür zu | Türen werden getrennt berechnet |
| Lampenschirm innen offen, Erde im Blumentopf falsch herum, 2 cm Spalt am Boden | Einzelne Flächen fehlten oder zeigten in die falsche Richtung | berichtigt |
| Schatten kosteten in der Lobby mehr als das Bild | Alle Möbel wurden für jede Schattenstufe noch einmal gezeichnet | Der Innenraum wirft keine Sonnenschatten mehr |
| Himmelslicht wurde in jedem Bild in hoher Auflösung neu gerechnet | Wegen der ziehenden Wolken | Kleinere Himmelskarte. Beides zusammen halbiert die Zeit pro Bild in der Lobby |
| Begleiter war bei der Begrüßung kaum zu sehen | Er kreiste um das Schiff, und das ist jetzt länger | Er schwebt neben der Kamera und fliegt nur beim Scan am Schiff entlang |
| Baumkronen von unten schwarz | Das eingerechnete Himmelslicht ging mitten in der Krone auf 0 | Ein Rest bleibt immer |
| Beim Beenden standen zwei Fehlerzeilen im Log | Die Musik lief noch, während Godot schon aufräumte | Das Spiel wird erst still und schließt sich dann |
| Hinweis im Fahrzeug steckte im Text des Begleiters | Beide hatten einen festen Platz | Der Hinweis rückt nach oben |

**Ein Absturz, der nur im Testlauf vorkommt:** Bei drei Läufen im Zeitraffer stürzte der Tonteil von Godot ab. Godot löscht dort alte Lautstärken nach zwei Bildern, im Zeitraffer sind das weniger als eine tausendstel Sekunde. Im echten Spiel sind es 33. Der Fehler steckt in der Engine, nicht im Spiel. Die Musik stellt die Lautstärke jetzt trotzdem nur noch, wenn sie sich ändert.

## 6. Bedarfsliste der Assets
Die ganze Liste mit Hinweisen zum Klang steht in `docs/assets-bedarf.md`.

### Fehlt noch
| Name | Zweck | Format | Stilhinweis |
| --- | --- | --- | --- |
| Text und Aufnahme `audio/voice/geist/abheben_4` | Begleiter beim Abheben, ersetzt „noch nie geflogen“ | MP3 oder OGG, mono, 3 bis 6 Sekunden | frech und herzlich, eigene Stimme |
| Text: Art der Fehlfunktion | Bordcomputer im Vorspann, danach Aufnahme `audio/voice/computer/intro_2` | ein kurzer Satz | sachlich |
| Text: Vorgeschichte | Bordcomputer im Vorspann, danach Aufnahme `audio/voice/computer/intro_3` | ein kurzer Satz | sachlich, macht neugierig |
| Name des Begleiters | Steht vor allem, was er sagt | ein Wort | kurz, „Geist“ heißt in Destiny 2 auch so |
| Oberfläche des Begleiters | Aussehen der Figur auf der Hand | Farbskizze oder Beschreibung | Luftblau, matt |
| Name des Spiels und Schriftzug | Titelbild, Fenster, Symbol | SVG oder PNG, durchsichtig | Papier auf Tinte, keine Verläufe |
| Name, Inhalt und Preis der Erweiterungen | Tafeln der gesperrten Planeten | Text | |
| Himmel und Licht weiterer Planeten | Je Planet eine Datei wie `planeten/planet_1.tres` | sechs Farben und ein paar Zahlen | siehe `docs/stil.md` |

### Vorhanden
| Name | Stand |
| --- | --- |
| Stimme des Begleiters | 95 Aufnahmen, mit KI erzeugt und verfremdet |
| Stimme des Bordcomputers | 32 Aufnahmen, Texte sind Entwürfe |
| Musik | 12 Stücke für 7 Zustände |
| Geräusche | 8 mit KI, alle anderen CC0 |
| 3D-Modelle und Vorschaubilder | alle selbst gemacht, ohne KI-Generator |

Für weitere Aufnahmen fehlt jetzt Guthaben. Bis dahin läuft das Spiel auch ohne sie.

## 7. Text für die Quellenliste
Dieser Text ersetzt in [[space-game-quellen]] die Abschnitte „3D-Modelle“ und „Stimme“ und ergänzt „Töne und Musik“. Sag einfach Bescheid, dann trage ich ihn ein.

> **3D-Modelle:** Alle selbst gemacht, mit `werkzeuge/schiff.py`, `geraete.py` und `natur.py`. Sie stehen wie der Programmcode unter der GPL 3. Aus den Paketen von Kenney ist kein Modell mehr im Spiel.
>
> **Stimmen:** Begleiter und Bordcomputer mit Eleven v4 über Higgsfield, bezahlter Tarif Starter. Die [Nutzungsbedingungen](https://higgsfield.ai/terms-of-use-agreement) (Abschnitt 4.4) erlauben den Verkauf. Danach bearbeitet mit `werkzeuge/stimmen_ki.py`. Die Stimme von Thorsten Müller springt nur ein, wenn eine Aufnahme fehlt.
>
> **Musik:** Elf Stücke mit Eleven Music v2.5 über Higgsfield. Sie dürfen in ein Indie-Spiel, aber nicht als einzelne Datei angeboten werden ([Bedingungen](https://elevenlabs.io/eleven-music-model-specific-terms)). „Daydream“ von Adiutorium ist CC0.
>
> **Geräusche:** Acht mit Mirelo SFX 2.0 über Higgsfield ([Bedingungen](https://mirelo.ai/terms)), Verkauf erlaubt. Die unsichtbare Kennzeichnung in den Dateien bleibt drin. Alle anderen sind CC0 wie bisher.
>
> Jede KI-Datei steht einzeln in `spiel/assets/LIZENZ.md`.
