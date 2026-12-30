---
name: space-game-quellen
description: Alle Quellen und Lizenzen der Modelle, Texturen, Töne und Programme im Weltraumspiel; lesen, bevor etwas Neues dazukommt
aliases: [Lizenzen, Assets, Quellen Weltraumspiel]
---

Im Spiel steckt nur, was man auch in einem verkauften Spiel benutzen darf. CC0 heißt: Der Urheber verzichtet auf alle Rechte. Man darf alles damit machen, auch verkaufen, und muss niemanden nennen.

## 3D-Modelle
Alle von Kenney ([kenney.nl](https://kenney.nl)), Lizenz CC0. Größe und Farben sind angepasst, das macht `werkzeuge/modelle.py`. Heckflosse und Halterungen am Raumschiff, seine Räume mit allen Möbeln (`werkzeuge/innenraum.py`), die Außenhaut, Werkbank und Kleiderschrank, das Fahrzeug mit Kran, Lager, Drohnenstation und die sichtbaren Verbesserungen sind selbst gemacht, ebenso alle Icons (`spiel/icons/`).

| Paket | Benutzt für | Quelle |
| --- | --- | --- |
| Nature Kit 2.1 | Bäume, Baumstümpfe, Steine, Felsen, Büsche, Blumen, Pilze, Schilf | [kenney.nl](https://kenney.nl/assets/nature-kit) |
| Space Kit 2.0 | Drohne, Spielerfigur, Eisenerz, Lasergerät, Generator, Tank, Antenne, Reinigungsmaschine, Kraftfeldgenerator | [kenney.nl](https://kenney.nl/assets/space-kit) |
| Survival Kit 2.0 | Holz-, Stein- und Eisenwerkzeuge | [kenney.nl](https://kenney.nl/assets/survival-kit) |
| Building Kit 1.0 | Boden, Wand, Türrahmen, Dach | [kenney.nl](https://kenney.nl/assets/building-kit) |

## Bodentexturen
Alle von Poly Haven ([Lizenz CC0](https://polyhaven.com/license)). `werkzeuge/bodentextur.py` packt sie in ein Bild.

| Textur | Benutzt für |
| --- | --- |
| [Leafy Grass](https://polyhaven.com/a/leafy_grass) | Wiese |
| [Forrest Ground 01](https://polyhaven.com/a/forrest_ground_01) | Waldboden |
| [Rock Ground](https://polyhaven.com/a/rock_ground) | Fels |
| [Sand 01](https://polyhaven.com/a/sand_01) | Strand |

## Töne und Musik
Alle CC0. `werkzeuge/toene.py` schneidet sie zurecht.

| Aufnahme | Urheber | Benutzt für |
| --- | --- | --- |
| [Daydream](https://opengameart.org/content/daydream) | Adiutorium | Musik |
| [Park ambiences](https://opengameart.org/content/park-ambiences) | Thimras | Wind, Vögel, Fluss, Schritte im Wasser |
| [Fantozzi's Footsteps](https://opengameart.org/content/fantozzis-footsteps-grasssand-stone) | Fantozzi | Schritte auf Gras und Fels |
| [Woodcutting](https://opengameart.org/content/woodcutting) | fvcalderan | Holz hacken, Baum fällt |
| [Mining sample](https://opengameart.org/content/mining-sample) | jordan4ibanez | Stein abbauen |
| [Fast Hammer SFX](https://opengameart.org/content/fast-hammer-sfx) | themightyglider | Bauen |
| [Crash Collision](https://opengameart.org/content/crash-collision) | qubodup | Abreißen, Aufprall |
| [50 RPG sound effects](https://opengameart.org/content/50-rpg-sound-effects) | Kenney | Schritte auf Bauteilen, Holz hacken und nachlegen |
| [Sci-Fi Sounds](https://opengameart.org/content/sci-fi-sounds) | Kenney | Generator, Triebwerk, Metall, Scanner, Explosion |
| [80 CC0 creature SFX](https://opengameart.org/content/80-cc0-creature-sfx) | rubberduck | Husten, Schmerzlaute |
| [Interface Sounds](https://kenney.nl/assets/interface-sounds) | Kenney | Klicks, Kaufen, Warnungen |

## Stimme
Begleiter und Bordcomputer spricht eine künstliche Stimme. `werkzeuge/stimme.py` erzeugt die Aufnahmen, im Spiel liegen nur die fertigen Tondateien.

| Was | Lizenz | Quelle |
| --- | --- | --- |
| Modell „de/thorsten/vits“ von Thorsten Müller | Apache 2.0 | [Hugging Face](https://huggingface.co/Thorsten-Voice/Coqui), [Modellliste von Coqui](https://github.com/coqui-ai/TTS/blob/dev/TTS/.models.json) |
| Aufnahmen, mit denen es trainiert wurde | CC0 | [Thorsten-Voice](https://github.com/thorstenMueller/Thorsten-Voice) |

Nicht benutzt: die deutschen Stimmen von Piper. Sie bauen laut [Modellkarte](https://huggingface.co/rhasspy/piper-voices/blob/main/de/de_DE/thorsten/medium/MODEL_CARD) auf der Stimme „Lessac“ auf, und [deren Lizenz](https://www.cstr.ed.ac.uk/projects/blizzard/2011/lessac_blizzard2011/license.html) verbietet kommerzielle Nutzung.

## Programme und Bibliotheken
| Was | Lizenz | Bedeutung |
| --- | --- | --- |
| [Godot 4.8](https://godotengine.org/license) | MIT | Darf verkauft werden. Der Lizenztext muss beim Spiel dabei sein. |

Mehr Bibliotheken benutzt das Spiel nicht. Godot bringt selbst einige Bausteine mit:

| In Godot enthalten | Lizenz | Benutzt für |
| --- | --- | --- |
| Jolt Physics | MIT | Zusammenstöße, Fahrzeug |
| Open Sans | OFL 1.1 | Schrift im ganzen Spiel. Darf mit dem Spiel verkauft werden, nur nicht einzeln |
| FreeType, HarfBuzz, ICU | FTL, HarfBuzz-Lizenz, Unicode-Lizenz | Text anzeigen |
| Ogg Vorbis | BSD | Töne abspielen |

Die vollständige Liste aller Bausteine mit Lizenztexten liegt jeder Testversion als `LIZENZEN-ANDERER.txt` bei.

Der eigene Programmcode steht unter der GPL 3.

## Werkzeuge
Damit werden die Dateien vorbereitet. Sie sind nicht im Spiel enthalten.

| Werkzeug | Lizenz | Benutzt für |
| --- | --- | --- |
| Python | PSF | Alle Skripte in `werkzeuge/` |
| NumPy | BSD | Modelle, Bodentextur, Töne |
| Pillow | MIT-CMU | Bodentextur, Farben der Modelle |
| FFmpeg | GPL | Töne schneiden und umwandeln |
| coqui-tts | MPL 2.0 | Stimme erzeugen |
| gruut | MIT | Aussprache für die Stimme |
| PyTorch | BSD | Rechnet für coqui-tts |
| sherpa-onnx mit Whisper | Apache 2.0, MIT | Prüft, ob die Aufnahmen verständlich sind |

## Selbst gemacht
Diese Dateien gehören zum Projekt und brauchen keine fremde Lizenz: alle Icons in `spiel/icons/`, das Programmsymbol `spiel/icon.svg`, die Shader in `spiel/shader/` und die oben genannten eigenen Modelle. Seit Nachtrag 9 gehören dazu auch die Töne für Türen (`tuer_auf`, `tuer_zu`), Gurte (`gurt_auf`, `gurt_zu`) und Druckausgleich (`druck_sinkt`, `druck_steigt`), ausgerechnet von `werkzeuge/geraeusche.py`, und das Muster für die Bodenübergänge (`spiel/texturen/uebergang.png`) aus `werkzeuge/uebergangstextur.py`.

## Wie geprüft wurde
- Die Dateien stammen aus einer [Sammlung auf GitHub](https://github.com/zuujis-cc0), die CC0-Material spiegelt.
- Bei allen Kenney-Paketen liegt die Lizenzdatei bei, dort steht CC0. Bei Poly Haven steht es auf der Lizenzseite.
- Bei den Tönen von OpenGameArt wurde die Originalseite nachgelesen. Aufnahmen, bei denen das nicht ging oder die Lizenz unklar war, sind nicht im Spiel.

Verknüpft mit [[space-game]] und [[space-game-plan]].
