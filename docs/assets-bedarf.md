# Bedarf an Texten, Tönen und Bildern

Was dem Spiel noch fehlt, und wie neue Dateien klingen und aussehen müssen, damit sie zum Rest passen. Fehlt eine Datei, läuft das Spiel trotzdem ohne Fehler weiter: Es bleibt still oder nimmt etwas Ähnliches.

## 1. Fehlt noch

| Name | Zweck | Format | Stilhinweis |
| --- | --- | --- | --- |
| Text und Aufnahme `audio/voice/geist_a/abheben_4` | Der Begleiter beim Abheben. Ersetzt die Zeile „noch nie geflogen“, im Spiel steht dafür ein Platzhalter, den er nie sagt | MP3 oder OGG, mono, 44,1 kHz, 3 bis 6 Sekunden | frech und herzlich, eigene Stimme wie die anderen Zeilen, darf nicht behaupten, dass das Schiff noch nie geflogen ist |
| Text: Art der Fehlfunktion | Bordcomputer im Vorspann, bei Sekunde 6 | ein kurzer Satz, danach Aufnahme `audio/voice/computer/intro_2` | sachlich, kurze Wörter |
| Text: Vorgeschichte | Bordcomputer im Vorspann, bei Sekunde 10 | ein kurzer Satz, danach Aufnahme `audio/voice/computer/intro_3` | sachlich, macht neugierig |
| Zwei Namen für den Begleiter | Stehen vor allem, was er sagt. „Geist A“ und „Geist B“ sind Platzhalter in `spiel/geister.cfg` | je ein Wort | kurz, gut auszusprechen |
| Name des Spiels und Schriftzug | Titelbild, Fenster, Programmsymbol. „Space Game“ ist ein Arbeitstitel | SVG oder PNG, durchsichtig, mindestens 2000 Bildpunkte breit | Papier auf Tinte, keine Verläufe |
| Name, Inhalt und Preis der Erweiterungen | Tafeln der gesperrten Planeten in der Lobby | Text | – |
| Himmel und Licht weiterer Planeten | Je Planet eine Datei wie `planeten/planet_1.tres` | sechs Farben und ein paar Zahlen, siehe docs/stil.md | – |

Die beiden Sätze im Vorspann stehen in `spiel/skripte/sprueche.gd` unter `INTRO`, die Zeile zum Abheben in `spiel/skripte/geist_a.gd` unter `ABHEBEN`.

## 2. Vorhanden, aber vorläufig

| Name | Stand | Was sich ändern kann |
| --- | --- | --- |
| Texte des Bordcomputers (`INTRO` und `COMPUTER` in `sprueche.gd`, 36 Sätze) | Entwurf von Claude, 32 aufgenommen, 4 fehlen (Abschnitt 7) | Ändert sich ein Satz, braucht er eine neue Aufnahme mit demselben Dateinamen |
| Stimme des Begleiters `geist_a` (89 Aufnahmen) | fertig, mit KI erzeugt und danach verfremdet | andere Stimme: alle 89 neu, die Namen stehen in `spiel/assets/audio/voice/geist_a/` |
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
| `audio/voice/geist_a/erste_hoehle_1` und `_2` | Der Begleiter, wenn man zum ersten Mal in eine Höhle geht | MP3 oder OGG, mono, 44,1 kHz, 3 bis 6 Sekunden | neckend, etwas leiser als sonst | nur der Text |
| `audio/voice/geist_a/erste_kohle_1` und `_2` | Der Begleiter beim ersten Fund von Kohle | wie oben | trocken, vorlaut | nur der Text |
| `audio/voice/geist_a/kohleverdichter_1` und `_2` | Der Begleiter, wenn der Kohleverdichter gebaut ist | wie oben | wie bei den anderen Geräten | nur der Text |
| `audio/music/hoehle` | Musik in der Höhle | OGG in Stereo, 1 bis 2 Minuten, nahtlos, 70 Schläge pro Minute, g-Moll | dunkel und weit, ruhig, kein Grusel | Die Musik für „Ruhe“ läuft |
| `audio/effekte/hoehle` | Dauerton in der Höhle | OGG, mono, nahtlos | leises Grollen, einzelne Tropfen, viel Hall | `klaenge/hoehle.ogg`, selbst berechnet, darf bleiben |
| `klaenge/presse.ogg` | Der Kohleverdichter bei der Arbeit | OGG, mono, nahtlos, genau 2 Sekunden, der Schlag kommt nach 1 Sekunde (der Stempel im Spiel bewegt sich im selben Takt) | schweres, langsames Pressen, warm | selbst berechnet, darf bleiben |

- Was der Begleiter in den sechs Zeilen sagt, steht in `spiel/skripte/geist_a.gd` unter `erste_hoehle`, `erste_kohle` und `Kohleverdichter`.
- Beide Geräusche rechnet `werkzeuge/geraeusche.py` aus Sinuswellen und Rauschen aus. Darin steckt keine fremde Aufnahme, sie gehören zum Projekt.
- Die Helmlampen benutzen das Klicken der Knöpfe.
- Alle Modelle und Vorschaubilder sind fertig und selbst gemacht.

## 7. Fehlt seit Nachtrag 3 (Cockpit und Ende)
Cockpit, Flugzone, Triebwerksausfall und Endsequenz sind gebaut. Alles hier ist ein Platzhalter oder fehlt noch, denn es sollte nichts Kostenpflichtiges erzeugt werden.

**Sprache**

| Name | Zweck | Format | Stilhinweis | Bis dahin |
| --- | --- | --- | --- | --- |
| `audio/voice/computer/cockpit_start` | „Triebwerke starten. Systeme werden geprüft.“ | MP3 oder OGG, mono, 44,1 kHz, höchstens 5 Sekunden (so lange laufen die Triebwerke hoch) | sachlich und ruhig, Stimme wie bei den anderen Zeilen | nur der Text |
| `audio/voice/computer/cockpit_grenze` | „Warnung. Grenze der Flugzone. Bitte umkehren.“ | wie oben, 3 bis 4 Sekunden | ernst, nicht laut | der Text und ein Warnton |
| `audio/voice/computer/cockpit_ausfall` | „Warnung. Triebwerk ausgefallen. Notlandung.“ | wie oben, höchstens 3 Sekunden (das Schiff setzt nach etwa 2 Sekunden auf) | schneller als sonst, aber keine Panik | der Text und ein Warnton |
| `audio/voice/computer/cockpit_orbit` | „Kurs auf den Orbit gesetzt. Bitte festhalten.“ | wie oben, höchstens 4 Sekunden | feierlich, ein bisschen wärmer | nur der Text |
| `audio/voice/geist_a/rat_ausfall_1` | Der Begleiter nach dem Ausfall: „Das Triebwerk ist hin. Geh raus und sieh hinten rechts am Schiff nach, da fehlt ein Teil.“ | MP3 oder OGG, mono, 44,1 kHz, 4 bis 6 Sekunden | hilfsbereit, leicht genervt | nur der Text |

`audio/voice/computer/cockpit_abheben` gibt es schon. Das ist die Aufnahme, die vorher `abflug` hieß („Triebwerke bereit. Start in drei, zwei, eins.“). Das Schiff wartet mit dem Abheben, bis sie zu Ende ist.

**Geräusche**

Die Platzhalter rechnet `werkzeuge/geraeusche.py` aus. Legt man eine bessere Aufnahme unter dem Namen aus der ersten Spalte ab, spielt das Spiel diese.

| Name | Zweck | Format | Stilhinweis | Bis dahin |
| --- | --- | --- | --- | --- |
| `audio/effekte/triebwerk_start` | „Triebwerke starten“: Relais klacken, die Turbine wird schneller, nach 2,7 Sekunden zündet das Haupttriebwerk | OGG, mono, 6 Sekunden, ab Sekunde 5 leiser, dann übernimmt der Dauerton `klaenge/triebwerk.ogg` | kraftvoll und tief, nicht schrill | `klaenge/triebwerk_start.ogg` |
| `audio/effekte/triebwerk_aus` | Die Triebwerke laufen aus, nach dem Aufstehen und nach der Notlandung | OGG, mono, 3 Sekunden | Ton fällt ab, zuletzt ein leises Klacken | `klaenge/triebwerk_aus.ogg` |
| `audio/effekte/ausfall` | Das Haupttriebwerk fällt aus | OGG, mono, 3 Sekunden, Knall sofort, Fehlzündungen nach 0,34 und 0,68 Sekunden (dann wird es im Cockpit kurz dunkel) | dumpf, Blech klappert | `klaenge/ausfall.ogg` |
| `audio/effekte/warnton` | An der Grenze der Flugzone und während der Notlandung | OGG, mono, höchstens 1 Sekunde | zwei Töne, deutlich, aber weich | `klaenge/warnton.ogg` |

**Bilder und Texte**

| Name | Zweck | Format | Stilhinweis | Bis dahin |
| --- | --- | --- | --- | --- |
| Reparaturpunkt am Haupttriebwerk | Offene Klappe, in der nach dem Ausfall ein Teil fehlt | eine Skizze oder Beschreibung reicht, das Modell baut `werkzeuge/cockpit.py` | Farben und Regeln aus `docs/stil.md` | `modelle/reparaturpunkt.glb`, selbst gebaut |
| Namen im Abspann | Idee, Spiel, Modelle, Geräusche, Musik, Stimmen, Dank | Text, je eine Zeile | – | „[Platzhalter: Name]“ |
| Letzter Satz im Abspann | Steht ganz am Ende, bevor es ins Hauptmenü geht | ein kurzer Satz | – | „[Platzhalter: letzter Satz]“ |

- Die Texte des Bordcomputers stehen in `spiel/skripte/sprueche.gd` unter `COMPUTER`, der Abspann in `spiel/skripte/abspann.gd` unter `ZEILEN`.
- Im Abspann läuft die Musik vom Abflug weiter. Ein eigenes Stück ist nicht nötig.

## 8. Vor dem Verkauf klären: Rechte an KI-Dateien
**Stand: offen.** Diese Prüfung muss fertig sein, bevor das Spiel verkauft wird. Sie ersetzt keine Rechtsberatung.

| Was | Woher | Was zu klären ist | Stand |
| --- | --- | --- | --- |
| Stilvorlage `docs/referenz/stil-referenz.png` | mit KI erzeugtes Bild | Mit welchem Werkzeug und Tarif wurde es gemacht, und darf man es geschäftlich nutzen? Ähnelt es einem bekannten Spiel oder Kunstwerk zu sehr? | offen. Das Bild selbst liegt noch nicht im Projekt. Es ist nur Vorlage und steckt nirgends im Spiel |
| Bild für die Werbung | – | Die Vorlage nicht für Shopseite, Trailer oder Titelbild benutzen. Dafür Bilder aus dem Spiel nehmen | als Regel festgelegt |
| Stimmen, Musik und Geräusche mit KI | Higgsfield, siehe `spiel/assets/LIZENZ.md` | Vor dem Verkauf die Nutzungsbedingungen noch einmal lesen, sie können sich ändern. Musik darf nicht einzeln zum Herunterladen angeboten werden | am 28.12.2026 geprüft, vor dem Verkauf wiederholen |
| Kennzeichnung im Shop | – | Shops wie Steam fragen, ob ein Spiel KI-Inhalte enthält. Stimmen, Musik und einige Geräusche müssen dort angegeben werden | offen |
| Modelle, Farben, Himmel, Wolken, Meer, Vorschaubilder | eigene Skripte in `werkzeuge/` und eigene Shader | nichts, hier steckt kein KI-Bild und keine fremde Datei drin | erledigt |

## 9. Fehlt seit dem Gesamtauftrag (Nachträge 2 bis 8)
Fehlt eine Aufnahme, bleibt der Begleiter still, und nur sein Text steht da. Er leiht sich nie die Stimme der anderen Persönlichkeit.

| Name | Zweck | Format | Stilhinweis | Bis dahin |
| --- | --- | --- | --- | --- |
| Alle Aufnahmen für `audio/voice/geist_b/` | Die zweite, weibliche Persönlichkeit. Die Zeilen stehen in `spiel/skripte/geist_b.gd`, die Dateinamen erklärt `geist_b/LIESMICH.md` | MP3 oder OGG, mono, 44,1 kHz, 3 bis 6 Sekunden | ruhig, warm und aufmerksam, eigene Stimme, klar anders als `geist_a` und als der Bordcomputer | nur der Text |
| `audio/voice/geist_a/generator_an_1` | „Er läuft! Jetzt noch ein Kabel, dann hat auch jemand etwas davon.“ (neuer Text, weil der Generator keine Luft mehr macht) | MP3 oder OGG, mono, 44,1 kHz | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/generator_an_2` | „Warm, hell, laut. Fast wie ein Zuhause.“ (neuer Text, weil der Generator keine Luft mehr macht) | MP3 oder OGG, mono, 44,1 kHz | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/husten_3` | „Ins Schiff oder in ein Kraftfeld. Jetzt!“ (neuer Text, weil der Generator keine Luft mehr macht) | MP3 oder OGG, mono, 44,1 kHz | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/weit_draussen_1` | „Je weiter weg vom Schiff, desto weiter der Weg zurück. Ein Kraftfeld hier draußen wäre schlau.“ (neuer Text, weil der Generator keine Luft mehr macht) | MP3 oder OGG, mono, 44,1 kHz | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/rat_generator_1` | „Bau einen Generator. Er macht Strom, und ohne Strom läuft hier gar nichts.“ (neuer Text, weil der Generator keine Luft mehr macht) | MP3 oder OGG, mono, 44,1 kHz | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/rat_brennholz_1` | „Dein Generator ist aus. Leg Holz hinein, dann hast du wieder Strom.“ (neuer Text, weil der Generator keine Luft mehr macht) | MP3 oder OGG, mono, 44,1 kHz | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/kabel_1` | „Stecker drin. Sogar auf beiden Seiten. Ich bin beeindruckt.“ | wie oben | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/kein_strom_1` | „Ohne Strom ist das nur ein teurer Briefbeschwerer. Sieh nach dem Kabel.“ | wie oben | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/rat_kraftfeld_1` | „Bau einen Kraftfeldgenerator. Dann kannst du draußen atmen, ohne umzufallen.“ | wie oben | wie die anderen Zeilen | nur der Text |
| `audio/voice/geist_a/rat_kabel_1` | „Verbinde das Kraftfeld mit dem Generator. Das Kabel findest du im Baumenü.“ | wie oben | wie die anderen Zeilen | nur der Text |
| Geräusch `klaenge/farbroller.ogg` | Streichen mit dem Farbroller, etwa 0,4 Sekunden | OGG, mono | weiches Rollen | ein Schritt im Gras, höher abgespielt |
| Geräusch `klaenge/kabel.ogg` | Stecker rastet ein | OGG, mono | kurzes Klicken | das Geräusch vom Schiffsteil, höher abgespielt |
| Texte für `geist_b` | Alle Zeilen sind ein Vorschlag von Claude | Text | – | der Vorschlag |
| Muster für Anzug und Hose | Spätere Auswahl am Kleiderschrank. Der Platz dafür ist in `spiel/skripte/kleidung.gd` unter `MUSTER` vorbereitet | PNG, 512 × 512, kachelbar, eine Farbe auf durchsichtig | flächig, keine Verläufe | nur „einfarbig“, im Fenster nicht zu sehen |

## 10. Seit Nachtrag 9 (Schiff innen, Rover, Boden)
Für Nachtrag 9 fehlt nichts: Alle Modelle, Farben und Geräusche sind mit eigenen Skripten gemacht, ohne kostenpflichtige Werkzeuge. Die neuen Geräusche rechnet `werkzeuge/geraeusche.py` aus. Wer sie später gegen Aufnahmen tauschen will, legt die neue Datei unter demselben Namen nach `spiel/klaenge/`.

| Name | Zweck | Format | Stilhinweis | Bis dahin |
| --- | --- | --- | --- | --- |
| Geräusch `klaenge/tuer_auf.ogg` | Eine Tür im Schiff geht auf | OGG, mono, etwa 0,9 Sekunden | leises Pusten, dann ein Gleiten, das höher wird | selbst ausgerechnet, kann so bleiben |
| Geräusch `klaenge/tuer_zu.ogg` | Eine Tür im Schiff geht zu | OGG, mono, etwa 1 Sekunde | Gleiten, das tiefer wird, am Ende ein dumpfer Klack | selbst ausgerechnet, kann so bleiben |
| Geräusch `klaenge/gurt_zu.ogg` | Anschnallen | OGG, mono, etwa 0,6 Sekunden | Band läuft aus, Schloss rastet ein | selbst ausgerechnet, kann so bleiben |
| Geräusch `klaenge/gurt_auf.ogg` | Abschnallen | OGG, mono, etwa 0,6 Sekunden | Knopf klackt, Band läuft zurück | selbst ausgerechnet, kann so bleiben |
| Geräusch `klaenge/druck_sinkt.ogg` | Die Schleuse lässt Luft ab | OGG, mono, 4 Sekunden | Zischen, das tiefer und leiser wird | selbst ausgerechnet, kann so bleiben |
| Geräusch `klaenge/druck_steigt.ogg` | Die Schleuse füllt sich mit Luft | OGG, mono, 4 Sekunden | Zischen, das höher wird und ausklingt | selbst ausgerechnet, kann so bleiben |

## 11. Seit Nachtrag 10 (Karte, Insel)
Für Nachtrag 10 fehlt nichts: Die drei Symbole der Karte (`karte_absturz`, `karte_raumschiff`, `karte_hoehle` in `spiel/icons/`) sind selbst gezeichnet, und die Modelle auf der Karte sind dieselben wie im Spiel.

## 12. Seit Nachtrag 11 (Cockpit, Pilotensitz, Laser)
Für Nachtrag 11 fehlt nichts. Die zwei Bilder im Laser-Rad (`laser_chrono`, `laser_baum` in `spiel/icons/`) sind selbst gezeichnet. Die Textur der Waffe rechnet `werkzeuge/lasertextur.py` aus, die Töne rechnet `werkzeuge/geraeusche.py` aus. Strahl, Schein und Muster entstehen in den Shadern.

| Name | Zweck | Format | Stilhinweis | Bis dahin |
| --- | --- | --- | --- | --- |
| Geräusch `klaenge/cockpit_an.ogg` | Das Cockpit wacht auf | OGG, mono, 4,4 Sekunden, die Pieptöne passen zu den Bildschirmen | tiefes Summen, das ansteigt, dazu kurze Pieptöne | selbst ausgerechnet, kann so bleiben |
| Geräusch `klaenge/cockpit_aus.ogg` | Das Cockpit geht aus | OGG, mono, etwa 1 Sekunde | Summen, das tiefer wird und ausklingt | selbst ausgerechnet, kann so bleiben |
| Geräusch `klaenge/sitz_rollt.ogg` | Der Pilotensitz fährt auf der Schiene | OGG, mono, Schleife, etwa 1,5 Sekunden | leises Rollen auf Metall | selbst ausgerechnet, kann so bleiben |
| Geräusch `klaenge/sitz_rastet.ogg` | Der Sitz rastet ein | OGG, mono, etwa 0,3 Sekunden | kurzer, dumpfer Klack | selbst ausgerechnet, kann so bleiben |
