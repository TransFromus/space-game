# Bedarf an Texten, Tönen und Bildern

Was dem Spiel noch fehlt, und wie neue Dateien klingen und aussehen müssen, damit sie zum Rest passen. Fehlt eine Datei, läuft das Spiel trotzdem ohne Fehler weiter: Es bleibt still oder nimmt etwas Ähnliches.

## 1. Fehlt noch

| Name | Zweck | Format | Stilhinweis |
| --- | --- | --- | --- |
| Text und Aufnahme `audio/voice/geist/abheben_4` | Der Begleiter beim Abheben. Ersetzt die Zeile „noch nie geflogen“, im Spiel steht dafür ein Platzhalter, den er nie sagt | MP3 oder OGG, mono, 44,1 kHz, 3 bis 6 Sekunden | frech und herzlich, eigene Stimme wie die anderen Zeilen, darf nicht behaupten, dass das Schiff noch nie geflogen ist |
| Text: Art der Fehlfunktion | Bordcomputer im Vorspann, bei Sekunde 6 | ein kurzer Satz, danach Aufnahme `audio/voice/computer/intro_2` | sachlich, kurze Wörter |
| Text: Vorgeschichte | Bordcomputer im Vorspann, bei Sekunde 10 | ein kurzer Satz, danach Aufnahme `audio/voice/computer/intro_3` | sachlich, macht neugierig |
| Name des Begleiters | Steht vor allem, was er sagt. „Geist“ ist nur ein Platzhalter und heißt in Destiny 2 auch so | ein Wort | kurz, gut auszusprechen |
| Oberfläche des Begleiters | Aussehen der kleinen Figur auf der Hand | eine Farbskizze oder Beschreibung reicht | Luftblau aus der Palette, matt |
| Name des Spiels und Schriftzug | Titelbild, Fenster, Programmsymbol. „Space Game“ ist ein Arbeitstitel | SVG oder PNG, durchsichtig, mindestens 2000 Bildpunkte breit | Papier auf Tinte, keine Verläufe |
| Name, Inhalt und Preis der Erweiterungen | Tafeln der gesperrten Planeten in der Lobby | Text | – |
| Himmel und Licht weiterer Planeten | Je Planet eine Datei wie `planeten/planet_1.tres` | sechs Farben und ein paar Zahlen, siehe docs/stil.md | – |

Die beiden Sätze im Vorspann stehen in `spiel/skripte/sprueche.gd` unter `INTRO`, die Zeile zum Abheben unter `ABHEBEN`.

## 2. Vorhanden, aber vorläufig

| Name | Stand | Was sich ändern kann |
| --- | --- | --- |
| Texte des Bordcomputers (`INTRO` und `COMPUTER` in `sprueche.gd`, 32 Sätze) | Entwurf von Claude, aufgenommen | Ändert sich ein Satz, braucht er eine neue Aufnahme mit demselben Dateinamen |
| Stimme des Begleiters (95 Aufnahmen) | fertig, mit KI erzeugt und danach verfremdet | andere Stimme: alle 95 neu, die Namen stehen in `spiel/assets/audio/voice/geist/` |
| Stimme des Bordcomputers (32 Aufnahmen) | fertig, mit KI erzeugt und danach verfremdet | wie oben, Ordner `computer` |
| Musik (12 Stücke für 7 Zustände) | fertig. 11 davon dürfen nicht als einzelne Datei angeboten werden und fehlen deshalb im öffentlichen Repository | weitere Stücke heißen `ruhe_3`, `bau_3` und so weiter |
| Geräusche mit KI (8) | fertig | – |

## 3. So klingt es schon, damit Neues dazu passt

**Begleiter:** Eleven v4 über Higgsfield, Stimme „Archie“, Deutsch. Regieanweisungen stehen in eckigen Klammern im Text, zum Beispiel `[teasing]` oder `[whispers]`. Danach macht `werkzeuge/stimmen_ki.py` sie etwas heller und legt leise eine gläserne zweite Stimme darüber. Er klingt dadurch nicht nach einem Sprecher im Studio. Keine bekannte Stimme und keine bekannte Figur nachahmen.

**Bordcomputer:** Eleven v4 über Higgsfield, Stimme „Onyx“, ruhig und sachlich. Dasselbe Skript lässt ihn wie aus einem Lautsprecher in der Wand klingen.

**Musik:** Eleven Music v2.5 über Higgsfield. Alle Stücke haben 70 Schläge pro Minute im 4/4-Takt und stehen in g-Moll mit B-Dur-Farben, deshalb passen die Übergänge. Immer gleich laut, kein Anfang, kein Ende, kein Gesang, nahtlos wiederholbar, 1 bis 2 Minuten, OGG in Stereo.

| Zustand | Stimmung |
| --- | --- |
| Erkundung | Marimba, gezupfte Gitarre, weite Flächen: neugierig, hell, ein bisschen einsam |
| Bau | leises E-Piano, Holz-Schlagwerk, Kalimba: Hände beschäftigt, zuversichtlich |
| Gefahr | tiefer Puls, kalte gläserne Töne: unruhig, aber kein Grusel |
| Ruhe | Filzklavier, Streicher wie vom Tonband: sicher, müde, zu Hause weit weg von zu Hause |
| Titel, Lobby, Abflug | Klavier und weite Flächen: Sternenlicht, Vorfreude, Erleichterung |

**Geräusche:** Mirelo SFX 2.0 über Higgsfield, dazu rechnet `werkzeuge/effekte_ki.py` passende Töne in g-Moll. Warm und trocken, keine schrillen Höhen. Dauertöne müssen nahtlos in sich übergehen.

**Vorschaubilder** für Bauen und Verbessern macht das Spiel selbst aus den echten Modellen. Hier niemals KI-Bilder verwenden.

## 4. Eine neue Datei einbauen
1. Datei unter `spiel/assets/` ablegen, mit genau dem Namen aus der Liste oben.
2. In `spiel/assets/LIZENZ.md` eine Zeile dazu schreiben: Werkzeug, Tarif, Datum und ob die Datei verkauft werden darf. Ohne **ja** bindet das Spiel sie nicht ein.
3. Fertig. Am Programm muss man nichts ändern.

## 5. Kosten
Für Stimmen, Musik und Geräusche wurden 269 von 270 vorhandenen Higgsfield-Credits verbraucht. Es wurde nichts gekauft, und das automatische Aufladen ist aus. Neue Aufnahmen brauchen also neues Guthaben oder ein anderes Werkzeug.

## 6. Fehlt seit Phase K (Höhlen, Kohle, Helmlampen)
Die Höhlen, der Kohleverdichter und die Helmlampen sind gebaut. Für Stimme und Musik gibt es noch keine Aufnahmen, denn es sollte nichts Kostenpflichtiges erzeugt werden. Das Spiel läuft ohne sie, der Platzhalter steht in der letzten Spalte.

| Name | Zweck | Format | Stilhinweis | Bis dahin |
| --- | --- | --- | --- | --- |
| `audio/voice/geist/erste_hoehle_1` und `_2` | Der Begleiter, wenn man zum ersten Mal in eine Höhle geht | MP3 oder OGG, mono, 44,1 kHz, 3 bis 6 Sekunden | neckend, etwas leiser als sonst | nur der Text |
| `audio/voice/geist/erste_kohle_1` und `_2` | Der Begleiter beim ersten Fund von Kohle | wie oben | trocken, vorlaut | nur der Text |
| `audio/voice/geist/kohleverdichter_1` und `_2` | Der Begleiter, wenn der Kohleverdichter gebaut ist | wie oben | wie bei den anderen Geräten | nur der Text |
| `audio/music/hoehle` | Musik in der Höhle | OGG in Stereo, 1 bis 2 Minuten, nahtlos, 70 Schläge pro Minute, g-Moll | dunkel und weit, ruhig, kein Grusel | Die Musik für „Ruhe“ läuft |
| `audio/effekte/hoehle` | Dauerton in der Höhle | OGG, mono, nahtlos | leises Grollen, einzelne Tropfen, viel Hall | `klaenge/hoehle.ogg`, selbst berechnet, darf bleiben |
| `klaenge/presse.ogg` | Der Kohleverdichter bei der Arbeit | OGG, mono, nahtlos, genau 2 Sekunden, der Schlag kommt nach 1 Sekunde (der Stempel im Spiel bewegt sich im selben Takt) | schweres, langsames Pressen, warm | selbst berechnet, darf bleiben |

- Was der Begleiter in den sechs Zeilen sagt, steht in `spiel/skripte/sprueche.gd` unter `erste_hoehle`, `erste_kohle` und `Kohleverdichter`.
- Die zwei Geräusche rechnet `werkzeuge/geraeusche.py` aus Sinuswellen und Rauschen aus. Darin steckt keine fremde Aufnahme, sie gehören zum Projekt.
- Die Helmlampen benutzen das Klicken der Knöpfe.
- Alle Modelle und Vorschaubilder sind fertig und selbst gemacht.
