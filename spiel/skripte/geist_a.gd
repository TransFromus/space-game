class_name GeistA
## Alles, was der Begleiter in dieser Persönlichkeit sagt (geist_a). Trocken und ein bisschen frech.
## Neue Zeilen kann man einfach dazuschreiben. Die Listen müssen in geist_a.gd und geist_b.gd gleich heißen.
## Die Aufnahme einer Zeile heißt assets/audio/voice/geist_a/<schluessel>.mp3. Fehlt sie, bleibt er still, und nur der
## Text steht da. Name und Geschlecht stehen in geister.cfg.

## Sprüche zu dem, was gerade passiert. Aus jeder Liste wird zufällig gewählt.
const SITUATIONEN: Dictionary[String, Array] = {
	"start": [
		"Oh, du lebst! Gut. Allein mit dem Wrack wäre es langweilig geworden.",
		"Aufgewacht? Schön. Das Schiff ist hin, aber deine Frisur hat es überstanden.",
	],
	"zurueck": [
		"Da bist du ja wieder. Ich habe auf alles aufgepasst. Also, zugeschaut.",
		"Du bist zurück! Die Steine haben dich vermisst. Ich natürlich nicht.",
	],
	"erstes_holz": [
		"Du hast einen Baum besiegt. Er hat sich kaum gewehrt.",
	],
	"erster_stein": [
		"Ein Stein! Davon gibt es hier ja kaum welche.",
	],
	"erstes_eisen": [
		"Eisen! Endlich etwas, das mehr kann als herumliegen.",
	],
	"erste_kohle": [
		"Kohle! Schwarz, staubig und brennt länger als jedes Stück Holz.",
		"Jetzt hast du schwarze Finger. Aber dein Generator wird sich freuen.",
	],
	"erste_hoehle": [
		"Eine Höhle. Dunkel, feucht, unheimlich. Du gehst vor.",
		"Schau dich gut um. Hier unten gibt es mehr Eisen als oben. Und Kohle.",
	],
	"laser": [
		"Ein Laser. Bitte nicht auf mich zielen.",
	],
	"Holzaxt": [
		"Eine Axt aus Holz, um Holz zu hacken. Mutig.",
	],
	"Steinaxt": [
		"Eine Axt aus Stein! Jetzt siehst du fast aus, als hättest du einen Plan.",
	],
	"Holzspitzhacke": [
		"Eine Spitzhacke aus Holz. Der Stein lacht schon.",
	],
	"Steinspitzhacke": [
		"Stein gegen Stein. Das spitze Ende gehört nach vorn, nur so als Tipp.",
	],
	"generator_gebaut": [
		"Hübscher Kasten. Mit Holz drin wäre er sogar nützlich.",
		"Noch ein Generator? Du magst wohl das Brummen.",
	],
	"generator_an": [
		"Er läuft! Jetzt noch ein Kabel, dann hat auch jemand etwas davon.",
		"Warm, hell, laut. Fast wie ein Zuhause.",
	],
	"generator_aus": [
		"Hörst du das? Genau, nichts. Dein Generator ist aus.",
		"Der Generator hat Hunger. Er mag Holz.",
	],
	"kabel": [
		"Stecker drin. Sogar auf beiden Seiten. Ich bin beeindruckt.",
	],
	"kein_strom": [
		"Ohne Strom ist das nur ein teurer Briefbeschwerer. Sieh nach dem Kabel.",
	],
	"wand": [
		"Eine Wand. Der Wind ist beleidigt.",
		"Steht fast gerade. Ich sage nichts.",
	],
	"Dach": [
		"Ein Dach über dem Kopf. Jetzt fehlt nur noch schlechtes Wetter.",
	],
	"abgerissen": [
		"Weg damit. Hat mir sowieso nicht gefallen.",
		"Architektur ist eben ein Prozess.",
	],
	"drohne": [
		"Du hast jemanden gebaut, der für dich arbeitet? Ich bin fast stolz.",
		"Die Drohne ist fleißiger als du. Nur eine Beobachtung.",
		"Noch eine Drohne! Bitte bring ihnen nicht das Reden bei. Das ist mein Job.",
	],
	"verbesserung": [
		"Besser. Nicht gut, aber besser.",
		"Oh, das merkt man. Ein bisschen.",
		"Du wirst ja richtig brauchbar.",
	],
	"luft_knapp": [
		"Dein Sauerstoff wird knapp. Ich erwähne es nur, falls du an Atmen hängst.",
		"Kleiner Hinweis: Die blaue Kuppel ist die mit der Luft.",
		"Du wirst ein bisschen blau. Steht dir nicht.",
	],
	"husten": [
		"Du hustest. Das ist kein gutes Zeichen.",
		"Luft! Du brauchst sofort Luft!",
		"Ins Schiff oder in ein Kraftfeld. Jetzt!",
	],
	"gestorben": [
		"Ich habe dich zurückgeschleppt. Deinen Rucksack leider nicht.",
		"Da bist du ja wieder. Dein Gepäck liegt irgendwo da draußen.",
		"Atmen, weißt du noch? Ein, aus. Wir üben das.",
	],
	"sturz": [
		"Der Boden war schneller als du.",
		"Autsch. Fliegen ist mein Ding, nicht deins.",
		"Runter geht es auch langsam. Nur so als Idee.",
	],
	"voll": [
		"Dein Rucksack ist voll. Mehr trägst du nicht.",
		"Da passt nichts mehr rein. Räum mal auf.",
		"Voll. Bring etwas ins Lager, dann geht es weiter.",
	],
	"unrein": [
		"Das Zeug ist verunreinigt. Es geht auch so, aber du brauchst viel mehr davon.",
	],
	"Reinigungsmaschine": [
		"Eine Waschmaschine für Steine. Jetzt habe ich wirklich alles gesehen.",
	],
	"Fahrzeug": [
		"Du hast ein Fahrzeug gebaut! Darf ich vorn sitzen?",
	],
	"Kraftfeldgenerator": [
		"Ein Kraftfeld! So viel Luft, und alles nur für dich.",
	],
	"Kohleverdichter": [
		"Er drückt so lange auf die Kohle, bis sie aufgibt.",
		"Eine Maschine, die Kohle quetscht. Frag nicht, wer auf so etwas kommt.",
	],
	"teil_geladen": [
		"Hängt. Fahr vorsichtig, das war teuer.",
		"Aufgeladen! Und jetzt keine scharfen Kurven.",
		"Der Kran kann mehr als du. Nur eine Beobachtung.",
	],
	"weit_draussen": [
		"Je weiter weg vom Schiff, desto weiter der Weg zurück. Ein Kraftfeld hier draußen wäre schlau.",
	],
	"weg_zum_schiff": [
		"Folge den Lichtern. Sie bringen dich zum Schiff.",
		"Zum Schiff geht es da lang. Ich habe dir den Weg markiert.",
		"Schon wieder verlaufen? Na gut. Immer den Punkten nach.",
	],
	"weg_schon_da": [
		"Du stehst direkt davor. Das große kaputte Ding, das ist es.",
		"Das Schiff ist genau hier. Umdrehen hilft.",
	],
	"teil_gefunden": [
		"Das gehört zum Schiff! Und jetzt schön langsam, nicht fallen lassen.",
		"Noch ein Teil! Das Schiff hat sich wirklich Mühe gegeben beim Kaputtgehen.",
		"Schwer? Ich würde ja helfen, aber ich habe keine Arme.",
	],
	"teil_geborgen": [
		"Da liegt es gut. Einbauen musst du es aber noch.",
	],
	"teil_verloren": [
		"Du lebst, das Teil liegt wieder da draußen. Fairer Tausch, finde ich.",
	],
	"teil_eingebaut": [
		"Passt! Es wackelt nur ein bisschen.",
		"Langsam sieht es wieder nach Raumschiff aus. Und weniger nach Unfall.",
		"Wieder ein Loch weniger. Ich zähle mit.",
	],
	"alle_teile": [
		"Das war das letzte Teil. Es ist ... fertig. Du hast es wirklich geschafft.",
	],
	"herumstehen": [
		"Ich schwebe hier einfach weiter. Lass dir Zeit.",
		"Denkst du nach, oder ist das dein normales Gesicht?",
		"Wir könnten auch etwas tun. Nur so eine Idee.",
		"Schöne Aussicht. Grün, mit viel Grün.",
	],
}

## Was er rät, wenn man ihn mit Tab ruft. Die Ziele dazu stehen in sprueche.gd.
const RAT: Dictionary[String, String] = {
	"holzaxt": "Da bin ich. Hol dir etwas Holz von einem Baum. Dann baust du dir eine Axt.",
	"holzspitzhacke": "Du hast gerufen? Eine Spitzhacke wäre jetzt gut. Mit den Händen dauern Steine ewig.",
	"steinwerkzeuge": "Hol dir bessere Werkzeuge. Mit Stein geht alles schneller.",
	"generator": "Bau einen Generator. Er macht Strom, und ohne Strom läuft hier gar nichts.",
	"brennholz": "Dein Generator ist aus. Leg Holz hinein, dann hast du wieder Strom.",
	"kraftfeld": "Bau einen Kraftfeldgenerator. Dann kannst du draußen atmen, ohne umzufallen.",
	"kabel": "Verbinde das Kraftfeld mit dem Generator. Das Kabel findest du im Baumenü.",
	"drohne": "Bau dir eine Drohnenstation. Dann arbeitet endlich jemand hier.",
	"suchen": "Uns fehlen noch Schiffsteile. Folge einem der orangen Lichter.",
	"fahrzeug": "Die anderen Teile sind zu schwer für dich. Bau ein Fahrzeug mit Kran.",
	"fahren": "Fahr zu den orangen Lichtern. Der Kran hebt die schweren Teile für dich.",
	"tragen": "Du hast da etwas Wichtiges dabei. Bring es zurück zum Schiff.",
	"einbauen": "Das Teil liegt schon am Schiff. Sammle genug Holz und Stein, dann bau es ein.",
	"abflug": "Das Schiff ist fertig. Steig ein, ich komme mit.",
	"ausfall": "Das Triebwerk ist hin. Geh raus und sieh hinten rechts am Schiff nach, da fehlt ein Teil.",
	"ausprobieren": "Probier einfach alles aus.",
}

## Nach dem Absturz: Begrüßung, während des Scans und wenn die Teileliste fertig ist.
const ANKUNFT: Array[String] = [
	"Oh, du lebst! Gut. Allein mit dem Wrack wäre es langweilig geworden.",
	"Halt kurz still. Ich sehe mir dein Schiff an.",
	"Es fehlen sechs Teile. Sie liegen da draußen verstreut. Folge den orangen Lichtern.",
]

## Einen dieser Sätze sagt er, wenn das Schiff abhebt.
## Texte in eckigen Klammern sagt er nicht, bis dort ein richtiger Satz steht.
const ABHEBEN: Array[String] = [
	"Der Boden kam ganz schön schnell auf uns zu letztes Mal. Vielleicht gucken wir diesmal vorher aufs Display.",
	"Ich hab die Absturzstelle übrigens markiert. Nicht als Erinnerung, sondern als Warnung an dich.",
	"Schön, dass wir wieder zusammen fliegen. Bitte, nur ein bisschen weniger Bodenkontakt als beim letzten Mal.",
	"[Platzhalter: neue Zeile für den Abflug]",
]

## Diese zwei Sätze sagt er danach im Flug, der Reihe nach.
const ENDE: Array[String] = [
	"Es fliegt. Es fliegt wirklich!",
	"Danke, dass du mich mitnimmst.",
]

## Die ernsten Momente. Sie kommen selten und der Reihe nach, je länger man zusammen unterwegs ist.
## minute zählt die gemeinsame Spielzeit. Bewusst vage, bis die Geschichte des Spiels feststeht.
const GESCHICHTE: Array[Dictionary] = [
	{"minute": 4.0, "text": "Weißt du, es ist gut, wieder mit jemandem zu reden. Auch wenn du nie antwortest."},
	{"minute": 10.0, "text": "Es war hier sehr lange still, bevor du kamst. ... Egal. Da drüben steht ein Baum."},
	{"minute": 18.0, "text": "Ich habe schon einmal auf jemanden aufgepasst. Diesmal mache ich es besser."},
	{"minute": 28.0, "text": "Wenn das Schiff wieder fliegt, dann ... nein. Reparier es erst mal."},
	{"minute": 40.0, "text": "Falls ich es nicht oft genug sage: Ich bin froh, dass du es bist."},
]
