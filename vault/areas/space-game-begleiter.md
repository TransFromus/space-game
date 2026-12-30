---
name: space-game-begleiter
description: 'Begleiter-Figur (vom Spieler "Geist" genannt) im Weltraumspiel: Persönlichkeit, Bindung, Lore-Ideen, noch offen'
sources: [chat]
aliases: [Geist, Begleiter, Companion]
---

- Begleiter folgt dem Spieler die ganze Zeit wie ein Geist, redet mit dem Spieler, ohne dass man mit ihm reden kann
- Soll eine Bindung zum Spieler aufbauen
- Persönlichkeit: eher neckend und vorlaut, mit wenigen Momenten, in denen er plötzlich ernst wird
- Inspiration aus dem Gefühl von Destiny 2 (Cayde), aber eigener Charakter, eigener Name und eigenes Design
- Soll eine eigene Geschichte haben, die man Stück für Stück erfährt
- Lore des Spiels wird später festgelegt, Zusammenhang mit dem Begleiter noch offen

## Die Zeilen und ihre Dateinamen

Der Begleiter hat seit Nachtrag 2 zwei Persönlichkeiten, `geist_a` (männlich) und `geist_b` (weiblich). Man wählt sie am Kleiderschrank. Die Namen stehen nur in `spiel/geister.cfg`.

Die Zeilen unten gehören zu `geist_a`. Sie stehen in `spiel/skripte/geist_a.gd`, die von `geist_b` in `geist_b.gd`. Sie sind hier nur abgeschrieben. Eine Aufnahme kommt nach `spiel/assets/audio/voice/geist_a/` und braucht einen Eintrag in `spiel/assets/LIZENZ.md` (siehe [[space-game-phase-j|Phase J]]). Fehlt eine Aufnahme, bleibt er still, und nur der Text steht da. Das gilt zurzeit für 18 Zeilen: sechs zu Kohle, Höhle und Kohleverdichter aus [[space-game-phase-k|Phase K]], den Rat nach dem Triebwerksausfall aus [[space-game-nachtrag-3|Nachtrag 3]], zehn zu Strom und Kraftfeld aus dem [[space-game-gesamtauftrag|Gesamtauftrag]] und den Platzhalter `abheben_4`. Welche es sind, steht in `docs/assets-bedarf.md`.

Die Zeile „noch nie geflogen“ wird nicht verwendet, bis ein Ersatz da ist. Der Bordcomputer hat eine eigene Stimme und steht nicht in dieser Liste.

| Datei | Zeile |
| --- | --- |
| `start_1.mp3` | Oh, du lebst! Gut. Allein mit dem Wrack wäre es langweilig geworden. |
| `start_2.mp3` | Aufgewacht? Schön. Das Schiff ist hin, aber deine Frisur hat es überstanden. |
| `zurueck_1.mp3` | Da bist du ja wieder. Ich habe auf alles aufgepasst. Also, zugeschaut. |
| `zurueck_2.mp3` | Du bist zurück! Die Steine haben dich vermisst. Ich natürlich nicht. |
| `erstes_holz_1.mp3` | Du hast einen Baum besiegt. Er hat sich kaum gewehrt. |
| `erster_stein_1.mp3` | Ein Stein! Davon gibt es hier ja kaum welche. |
| `erstes_eisen_1.mp3` | Eisen! Endlich etwas, das mehr kann als herumliegen. |
| `erste_kohle_1.mp3` | Kohle! Schwarz, staubig und brennt länger als jedes Stück Holz. |
| `erste_kohle_2.mp3` | Jetzt hast du schwarze Finger. Aber dein Generator wird sich freuen. |
| `erste_hoehle_1.mp3` | Eine Höhle. Dunkel, feucht, unheimlich. Du gehst vor. |
| `erste_hoehle_2.mp3` | Schau dich gut um. Hier unten gibt es mehr Eisen als oben. Und Kohle. |
| `laser_1.mp3` | Ein Laser. Bitte nicht auf mich zielen. |
| `holzaxt_1.mp3` | Eine Axt aus Holz, um Holz zu hacken. Mutig. |
| `steinaxt_1.mp3` | Eine Axt aus Stein! Jetzt siehst du fast aus, als hättest du einen Plan. |
| `holzspitzhacke_1.mp3` | Eine Spitzhacke aus Holz. Der Stein lacht schon. |
| `steinspitzhacke_1.mp3` | Stein gegen Stein. Das spitze Ende gehört nach vorn, nur so als Tipp. |
| `generator_gebaut_1.mp3` | Hübscher Kasten. Mit Holz drin wäre er sogar nützlich. |
| `generator_gebaut_2.mp3` | Noch ein Generator? Du magst wohl das Brummen. |
| `generator_an_1.mp3` | Er läuft! Jetzt noch ein Kabel, dann hat auch jemand etwas davon. |
| `generator_an_2.mp3` | Warm, hell, laut. Fast wie ein Zuhause. |
| `generator_aus_1.mp3` | Hörst du das? Genau, nichts. Dein Generator ist aus. |
| `generator_aus_2.mp3` | Der Generator hat Hunger. Er mag Holz. |
| `kabel_1.mp3` | Stecker drin. Sogar auf beiden Seiten. Ich bin beeindruckt. |
| `kein_strom_1.mp3` | Ohne Strom ist das nur ein teurer Briefbeschwerer. Sieh nach dem Kabel. |
| `wand_1.mp3` | Eine Wand. Der Wind ist beleidigt. |
| `wand_2.mp3` | Steht fast gerade. Ich sage nichts. |
| `dach_1.mp3` | Ein Dach über dem Kopf. Jetzt fehlt nur noch schlechtes Wetter. |
| `abgerissen_1.mp3` | Weg damit. Hat mir sowieso nicht gefallen. |
| `abgerissen_2.mp3` | Architektur ist eben ein Prozess. |
| `drohne_1.mp3` | Du hast jemanden gebaut, der für dich arbeitet? Ich bin fast stolz. |
| `drohne_2.mp3` | Die Drohne ist fleißiger als du. Nur eine Beobachtung. |
| `drohne_3.mp3` | Noch eine Drohne! Bitte bring ihnen nicht das Reden bei. Das ist mein Job. |
| `verbesserung_1.mp3` | Besser. Nicht gut, aber besser. |
| `verbesserung_2.mp3` | Oh, das merkt man. Ein bisschen. |
| `verbesserung_3.mp3` | Du wirst ja richtig brauchbar. |
| `luft_knapp_1.mp3` | Dein Sauerstoff wird knapp. Ich erwähne es nur, falls du an Atmen hängst. |
| `luft_knapp_2.mp3` | Kleiner Hinweis: Die blaue Kuppel ist die mit der Luft. |
| `luft_knapp_3.mp3` | Du wirst ein bisschen blau. Steht dir nicht. |
| `husten_1.mp3` | Du hustest. Das ist kein gutes Zeichen. |
| `husten_2.mp3` | Luft! Du brauchst sofort Luft! |
| `husten_3.mp3` | Ins Schiff oder in ein Kraftfeld. Jetzt! |
| `gestorben_1.mp3` | Ich habe dich zurückgeschleppt. Deinen Rucksack leider nicht. |
| `gestorben_2.mp3` | Da bist du ja wieder. Dein Gepäck liegt irgendwo da draußen. |
| `gestorben_3.mp3` | Atmen, weißt du noch? Ein, aus. Wir üben das. |
| `sturz_1.mp3` | Der Boden war schneller als du. |
| `sturz_2.mp3` | Autsch. Fliegen ist mein Ding, nicht deins. |
| `sturz_3.mp3` | Runter geht es auch langsam. Nur so als Idee. |
| `voll_1.mp3` | Dein Rucksack ist voll. Mehr trägst du nicht. |
| `voll_2.mp3` | Da passt nichts mehr rein. Räum mal auf. |
| `voll_3.mp3` | Voll. Bring etwas ins Lager, dann geht es weiter. |
| `unrein_1.mp3` | Das Zeug ist verunreinigt. Es geht auch so, aber du brauchst viel mehr davon. |
| `reinigungsmaschine_1.mp3` | Eine Waschmaschine für Steine. Jetzt habe ich wirklich alles gesehen. |
| `fahrzeug_1.mp3` | Du hast ein Fahrzeug gebaut! Darf ich vorn sitzen? |
| `kraftfeldgenerator_1.mp3` | Ein Kraftfeld! So viel Luft, und alles nur für dich. |
| `kohleverdichter_1.mp3` | Er drückt so lange auf die Kohle, bis sie aufgibt. |
| `kohleverdichter_2.mp3` | Eine Maschine, die Kohle quetscht. Frag nicht, wer auf so etwas kommt. |
| `teil_geladen_1.mp3` | Hängt. Fahr vorsichtig, das war teuer. |
| `teil_geladen_2.mp3` | Aufgeladen! Und jetzt keine scharfen Kurven. |
| `teil_geladen_3.mp3` | Der Kran kann mehr als du. Nur eine Beobachtung. |
| `weit_draussen_1.mp3` | Je weiter weg vom Schiff, desto weiter der Weg zurück. Ein Kraftfeld hier draußen wäre schlau. |
| `teil_gefunden_1.mp3` | Das gehört zum Schiff! Und jetzt schön langsam, nicht fallen lassen. |
| `teil_gefunden_2.mp3` | Noch ein Teil! Das Schiff hat sich wirklich Mühe gegeben beim Kaputtgehen. |
| `teil_gefunden_3.mp3` | Schwer? Ich würde ja helfen, aber ich habe keine Arme. |
| `teil_geborgen_1.mp3` | Da liegt es gut. Einbauen musst du es aber noch. |
| `teil_verloren_1.mp3` | Du lebst, das Teil liegt wieder da draußen. Fairer Tausch, finde ich. |
| `teil_eingebaut_1.mp3` | Passt! Es wackelt nur ein bisschen. |
| `teil_eingebaut_2.mp3` | Langsam sieht es wieder nach Raumschiff aus. Und weniger nach Unfall. |
| `teil_eingebaut_3.mp3` | Wieder ein Loch weniger. Ich zähle mit. |
| `alle_teile_1.mp3` | Das war das letzte Teil. Es ist ... fertig. Du hast es wirklich geschafft. |
| `herumstehen_1.mp3` | Ich schwebe hier einfach weiter. Lass dir Zeit. |
| `herumstehen_2.mp3` | Denkst du nach, oder ist das dein normales Gesicht? |
| `herumstehen_3.mp3` | Wir könnten auch etwas tun. Nur so eine Idee. |
| `herumstehen_4.mp3` | Schöne Aussicht. Grün, mit viel Grün. |
| `rat_holzaxt_1.mp3` | Da bin ich. Hol dir etwas Holz von einem Baum. Dann baust du dir eine Axt. |
| `rat_holzspitzhacke_1.mp3` | Du hast gerufen? Eine Spitzhacke wäre jetzt gut. Mit den Händen dauern Steine ewig. |
| `rat_steinwerkzeuge_1.mp3` | Hol dir bessere Werkzeuge. Mit Stein geht alles schneller. |
| `rat_generator_1.mp3` | Bau einen Generator. Er macht Strom, und ohne Strom läuft hier gar nichts. |
| `rat_brennholz_1.mp3` | Dein Generator ist aus. Leg Holz hinein, dann hast du wieder Strom. |
| `rat_kraftfeld_1.mp3` | Bau einen Kraftfeldgenerator. Dann kannst du draußen atmen, ohne umzufallen. |
| `rat_kabel_1.mp3` | Verbinde das Kraftfeld mit dem Generator. Das Kabel findest du im Baumenü. |
| `rat_drohne_1.mp3` | Bau dir eine Drohnenstation. Dann arbeitet endlich jemand hier. |
| `rat_suchen_1.mp3` | Uns fehlen noch Schiffsteile. Folge einem der orangen Lichter. |
| `rat_fahrzeug_1.mp3` | Die anderen Teile sind zu schwer für dich. Bau ein Fahrzeug mit Kran. |
| `rat_fahren_1.mp3` | Fahr zu den orangen Lichtern. Der Kran hebt die schweren Teile für dich. |
| `rat_tragen_1.mp3` | Du hast da etwas Wichtiges dabei. Bring es zurück zum Schiff. |
| `rat_einbauen_1.mp3` | Das Teil liegt schon am Schiff. Sammle genug Holz und Stein, dann bau es ein. |
| `rat_abflug_1.mp3` | Das Schiff ist fertig. Steig ein, ich komme mit. |
| `rat_ausfall_1.mp3` | Das Triebwerk ist hin. Geh raus und sieh hinten rechts am Schiff nach, da fehlt ein Teil. |
| `rat_ausprobieren_1.mp3` | Probier einfach alles aus. |
| `ankunft_2.mp3` | Halt kurz still. Ich sehe mir dein Schiff an. |
| `ankunft_3.mp3` | Es fehlen sechs Teile. Sie liegen da draußen verstreut. Folge den orangen Lichtern. |
| `abheben_1.mp3` | Der Boden kam ganz schön schnell auf uns zu letztes Mal. Vielleicht gucken wir diesmal vorher aufs Display. |
| `abheben_2.mp3` | Ich hab die Absturzstelle übrigens markiert. Nicht als Erinnerung, sondern als Warnung an dich. |
| `abheben_3.mp3` | Schön, dass wir wieder zusammen fliegen. Bitte, nur ein bisschen weniger Bodenkontakt als beim letzten Mal. |
| `abheben_4.mp3` | [Platzhalter: neue Zeile für den Abflug] |
| `ende_1.mp3` | Es fliegt. Es fliegt wirklich! |
| `ende_2.mp3` | Danke, dass du mich mitnimmst. |
| `geschichte_1.mp3` | Weißt du, es ist gut, wieder mit jemandem zu reden. Auch wenn du nie antwortest. |
| `geschichte_2.mp3` | Es war hier sehr lange still, bevor du kamst. ... Egal. Da drüben steht ein Baum. |
| `geschichte_3.mp3` | Ich habe schon einmal auf jemanden aufgepasst. Diesmal mache ich es besser. |
| `geschichte_4.mp3` | Wenn das Schiff wieder fliegt, dann ... nein. Reparier es erst mal. |
| `geschichte_5.mp3` | Falls ich es nicht oft genug sage: Ich bin froh, dass du es bist. |

Verknüpft mit [[space-game]] und [[space-game-spieler]].
