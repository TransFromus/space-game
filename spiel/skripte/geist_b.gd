class_name GeistB
## Alles, was der Begleiter in dieser Persönlichkeit sagt (geist_b). Ruhig und herzlich. Alle Texte sind Vorschläge.
## Neue Zeilen kann man einfach dazuschreiben. Die Listen müssen in geist_a.gd und geist_b.gd gleich heißen.
## Die Aufnahme einer Zeile heißt assets/audio/voice/geist_b/<schluessel>.mp3. Fehlt sie, bleibt er still, und nur der
## Text steht da. Name und Geschlecht stehen in geister.cfg.

## Sprüche zu dem, was gerade passiert. Aus jeder Liste wird zufällig gewählt.
const SITUATIONEN: Dictionary[String, Array] = {
	"start": [
		"Hallo. Bleib kurz liegen und atme. Du bist nicht allein.",
		"Du bist wach. Das ist heute schon die beste Nachricht.",
	],
	"zurueck": [
		"Schön, dass du wieder da bist. Hier war es zu leise.",
		"Willkommen zurück. Es ist alles noch da, wo du es gelassen hast.",
	],
	"erstes_holz": [
		"Dein erstes Holz. Damit fängt jedes Zuhause an.",
	],
	"erster_stein": [
		"Stein. Schwer, ehrlich und sehr geduldig.",
	],
	"erstes_eisen": [
		"Eisen! Daraus wird etwas Großes, das spüre ich.",
	],
	"erste_kohle": [
		"Kohle. Sie brennt lange, damit kommen wir weit.",
		"Schau, wie sie glitzert. Dein Generator wird sie lieben.",
	],
	"erste_hoehle": [
		"Eine Höhle. Geh langsam, ich bleibe dicht bei dir.",
		"Hier unten steckt Eisen in den Wänden. Und Kohle. Sieh dich in Ruhe um.",
	],
	"laser": [
		"Ein Laser. Richte ihn auf das, was wachsen soll.",
	],
	"Holzaxt": [
		"Deine erste Axt. Sie ist schief, aber sie ist deine.",
	],
	"Steinaxt": [
		"Eine Steinaxt. Du wirst jeden Tag geschickter.",
	],
	"Holzspitzhacke": [
		"Eine Spitzhacke. Jetzt erzählen dir die Steine mehr.",
	],
	"Steinspitzhacke": [
		"Die hält etwas aus. Damit kommst du auch an Eisen.",
	],
	"generator_gebaut": [
		"Ein Generator. Gib ihm etwas zum Verbrennen, dann wacht er auf.",
		"Noch ein Generator. Zusammen klingen sie fast wie Musik.",
	],
	"generator_an": [
		"Hörst du das Brummen? So klingt Strom.",
		"Er läuft. Jetzt fehlt nur noch ein Kabel zu dem, was Strom braucht.",
	],
	"generator_aus": [
		"Der Generator ist still geworden. Er braucht Nachschub.",
		"Es ist so ruhig. Ich glaube, der Generator ist aus.",
	],
	"kabel": [
		"Verbunden. Jetzt gehören die beiden zusammen.",
	],
	"kein_strom": [
		"Da kommt kein Strom an. Sieh nach dem Kabel und nach dem Generator.",
	],
	"wand": [
		"Eine Wand. Dahinter ist es gleich viel gemütlicher.",
		"Stück für Stück. Das wird schön.",
	],
	"Dach": [
		"Ein Dach. Jetzt ist es ein richtiger Ort.",
	],
	"abgerissen": [
		"Manchmal muss man noch einmal anfangen. Das ist in Ordnung.",
		"Weg ist es. Die Idee dahinter hast du ja noch.",
	],
	"drohne": [
		"Eine kleine Helferin. Sei nett zu ihr.",
		"Schau, wie fleißig sie ist.",
		"Noch eine Drohne. Der Himmel wird langsam voll.",
	],
	"verbesserung": [
		"Das hat sich gelohnt.",
		"Viel besser. Merkst du es auch?",
		"Du lernst schnell.",
	],
	"luft_knapp": [
		"Deine Luft wird knapp. Komm, wir gehen zurück.",
		"Denk an deinen Sauerstoff. Im Schiff kannst du atmen.",
		"Nicht mehr weit gehen, ja? Du hast kaum noch Luft.",
	],
	"husten": [
		"Du hustest. Geh sofort dahin, wo es Luft gibt.",
		"Du brauchst Luft. Schnell!",
		"Ins Schiff oder in ein Kraftfeld. Bitte beeil dich!",
	],
	"gestorben": [
		"Ich habe dich zurückgebracht. Ruh dich kurz aus.",
		"Du bist wieder da. Deinen Rucksack musst du noch holen.",
		"Mach das nicht noch einmal. Ich habe mir Sorgen gemacht.",
	],
	"sturz": [
		"Autsch. Geht es wieder?",
		"Vorsicht. Der Boden gibt nicht nach.",
		"Das war hoch. Nimm nächstes Mal den Umweg.",
	],
	"voll": [
		"Dein Rucksack ist voll. Zeit, etwas abzulegen.",
		"Mehr passt nicht hinein. Im Lager ist Platz.",
		"Du trägst schon alles, was du tragen kannst.",
	],
	"unrein": [
		"Das ist verunreinigt. Du kannst es benutzen, aber du brauchst mehr davon.",
	],
	"Reinigungsmaschine": [
		"Eine Maschine, die alles wieder sauber macht. So eine wünsche ich mir für die ganze Insel.",
	],
	"Fahrzeug": [
		"Ein Fahrzeug! Jetzt kommen wir überall hin.",
	],
	"Kraftfeldgenerator": [
		"Ein Kraftfeld. Mit Strom macht es dir einen Platz zum Atmen.",
	],
	"Kohleverdichter": [
		"Er presst die Kohle, bis sie doppelt so lange brennt.",
		"So viel Kraft für so ein kleines Stück Kohle.",
	],
	"teil_geladen": [
		"Es hängt fest. Fahr ruhig.",
		"Gut gemacht. Jetzt langsam nach Hause.",
		"Das Teil sitzt. Ich passe hinten auf.",
	],
	"weit_draussen": [
		"Wir sind weit weg vom Schiff. Behalte deine Luft im Auge.",
	],
	"weg_zum_schiff": [
		"Ich zeige dir den Weg. Folge den Lichtern.",
		"Zum Schiff geht es hier entlang.",
		"Keine Sorge, ich weiß, wo wir sind.",
	],
	"weg_schon_da": [
		"Wir sind schon da. Es steht direkt vor dir.",
		"Du bist zu Hause. Dreh dich einmal um.",
	],
	"teil_gefunden": [
		"Das gehört zu unserem Schiff. Trag es vorsichtig.",
		"Noch ein Stück. Bald ist es wieder ganz.",
		"Es ist schwer, ich weiß. Du schaffst das.",
	],
	"teil_geborgen": [
		"Hier liegt es sicher. Jetzt nur noch einbauen.",
	],
	"teil_verloren": [
		"Du lebst, das ist wichtiger. Das Teil holen wir noch einmal.",
	],
	"teil_eingebaut": [
		"Es passt. Das Schiff atmet auf.",
		"Wieder ein Stück heil.",
		"Siehst du? Es wird.",
	],
	"alle_teile": [
		"Das war das letzte Teil. Wir können nach Hause.",
	],
	"herumstehen": [
		"Eine Pause tut gut. Ich habe Zeit.",
		"Hör mal, wie das Meer klingt.",
		"Wenn du nicht weiterweißt, ruf mich.",
		"Das Licht ist gerade besonders schön.",
	],
}

## Was er rät, wenn man ihn mit Tab ruft. Die Ziele dazu stehen in sprueche.gd.
const RAT: Dictionary[String, String] = {
	"holzaxt": "Fang mit Holz an. Schlag einen Baum und bau dir eine Axt.",
	"holzspitzhacke": "Bau dir eine Spitzhacke. Dann kommst du auch durch Stein.",
	"steinwerkzeuge": "Bau Axt und Spitzhacke aus Stein. Das spart dir viel Zeit.",
	"generator": "Bau einen Generator. Er macht Strom für alles, was danach kommt.",
	"brennholz": "Dein Generator ist aus. Leg Holz oder Kohle hinein.",
	"kraftfeld": "Bau einen Kraftfeldgenerator. Dann kannst du auch draußen atmen.",
	"kabel": "Verbinde das Kraftfeld mit dem Generator. Dafür gibt es das Kabel im Baumenü.",
	"drohne": "Bau eine Drohnenstation und verbinde sie mit dem Generator. Dann bist du nicht mehr allein beim Sammeln.",
	"suchen": "Uns fehlen noch Teile vom Schiff. Such die orangen Lichter.",
	"fahrzeug": "Die übrigen Teile sind zu schwer. Mit einem Fahrzeug geht es.",
	"fahren": "Fahr zu den orangen Lichtern. Der Kran hebt die Teile für dich.",
	"tragen": "Bring das Teil zurück zum Schiff. Es ist nicht mehr weit.",
	"einbauen": "Das Teil wartet am Schiff. Sammle, was noch fehlt, und bau es ein.",
	"abflug": "Es ist geschafft. Setz dich in den Pilotensitz.",
	"ausfall": "Ein Triebwerk ist ausgefallen. Hinten rechts am Schiff fehlt ein Teil, das kannst du einbauen.",
	"ausprobieren": "Es gibt gerade nichts Dringendes. Schau dich einfach um.",
}

## Nach dem Absturz: Begrüßung, während des Scans und wenn die Teileliste fertig ist.
const ANKUNFT: Array[String] = [
	"Hallo. Bleib kurz liegen und atme. Du bist nicht allein.",
	"Halt still. Ich sehe nach, was dem Schiff fehlt.",
	"Es fehlen sechs Teile. Du findest sie bei den orangen Lichtern.",
]

## Einen dieser Sätze sagt er, wenn das Schiff abhebt.
## Texte in eckigen Klammern sagt er nicht, bis dort ein richtiger Satz steht.
const ABHEBEN: Array[String] = [
	"Halt dich fest. Diesmal geht es nach oben.",
	"Mach die Augen auf. So schön siehst du die Insel nie wieder.",
	"Ich bin noch nie mitgeflogen. Flieg bitte vorsichtig.",
]

## Diese zwei Sätze sagt er danach im Flug, der Reihe nach.
const ENDE: Array[String] = [
	"Wir fliegen. Schau, wie klein alles wird.",
	"Danke. Für alles.",
]

## Die ernsten Momente. Sie kommen selten und der Reihe nach, je länger man zusammen unterwegs ist.
## minute zählt die gemeinsame Spielzeit. Bewusst vage, bis die Geschichte des Spiels feststeht.
const GESCHICHTE: Array[Dictionary] = [
	{"minute": 4.0, "text": "Danke, dass du zuhörst. Das hat lange niemand mehr getan."},
	{"minute": 10.0, "text": "Ich kenne diese Insel gut. Besser, als mir lieb ist."},
	{"minute": 18.0, "text": "Früher war ich nicht allein hier. Irgendwann erzähle ich dir davon."},
	{"minute": 28.0, "text": "Wenn das Schiff wieder fliegt, möchte ich mitkommen. Wenn du mich lässt."},
	{"minute": 40.0, "text": "Ich glaube, ich habe auf dich gewartet. Ich wusste es nur nicht."},
]
