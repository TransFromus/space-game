class_name Sprueche
## Alles, was der Begleiter sagt. Neue Zeilen kann man einfach dazuschreiben.
## Die Aufnahme einer Zeile heißt assets/audio/voice/geist/<schluessel>.mp3. Alle Schlüssel stehen in der
## Vault-Notiz space-game-begleiter. Ohne Aufnahme steht nur der Text da.

## Der Name über den Texten. Nur ein Platzhalter, bis der Begleiter seinen eigenen Namen bekommt.
const NAME := "Geist"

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
		"Er läuft! Tief durchatmen. Du, meine ich. Ich brauche das nicht.",
		"Warm, hell, Luft. Fast wie ein Zuhause.",
	],
	"generator_aus": [
		"Hörst du das? Genau, nichts. Dein Generator ist aus.",
		"Der Generator hat Hunger. Er mag Holz.",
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
		"Lauf zur blauen Kuppel. Jetzt!",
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
		"Je weiter weg vom Schiff, desto dünner die Luft. Ein Generator hier draußen wäre schlau.",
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

## Die Ziele im Spiel. ziel steht oben auf dem Bildschirm, rat sagt der Begleiter, wenn man ihn mit Tab ruft.
const ZIELE: Dictionary[String, Dictionary] = {
	"holzaxt": {
		"ziel": "Schlage Holz ({abbauen}) und baue mit {baumenue} eine Holzaxt",
		"rat": "Da bin ich. Hol dir etwas Holz von einem Baum. Dann baust du dir eine Axt.",
	},
	"holzspitzhacke": {
		"ziel": "Baue mit {baumenue} eine Holzspitzhacke",
		"rat": "Du hast gerufen? Eine Spitzhacke wäre jetzt gut. Mit den Händen dauern Steine ewig.",
	},
	"steinwerkzeuge": {
		"ziel": "Baue mit {baumenue} eine Steinaxt und eine Steinspitzhacke",
		"rat": "Hol dir bessere Werkzeuge. Mit Stein geht alles schneller.",
	},
	"generator": {
		"ziel": "Baue mit {baumenue} einen Generator",
		"rat": "Bau einen Generator. Er macht Luft, und Luft ist gerade sehr beliebt.",
	},
	"brennholz": {
		"ziel": "Lege Holz oder Kohle in den Generator (ansehen und {abbrechen})",
		"rat": "Dein Generator ist aus. Leg Holz hinein, dann hast du wieder Luft.",
	},
	"drohne": {
		"ziel": "Baue mit {baumenue} eine Drohnenstation in der Kuppel des Generators",
		"rat": "Bau dir eine Drohnenstation. Dann arbeitet endlich jemand hier.",
	},
	"suchen": {
		"ziel": "Suche die kleinen Schiffsteile bei den orangen Lichtstrahlen und halte {benutzen}, um sie aufzuheben",
		"rat": "Uns fehlen noch Schiffsteile. Folge einem der orangen Lichter.",
	},
	"fahrzeug": {
		"ziel": "Baue mit {baumenue} ein Fahrzeug, die übrigen Teile sind zu schwer zum Tragen",
		"rat": "Die anderen Teile sind zu schwer für dich. Bau ein Fahrzeug mit Kran.",
	},
	"fahren": {
		"ziel": "Hole die schweren Schiffsteile mit dem Fahrzeug",
		"rat": "Fahr zu den orangen Lichtern. Der Kran hebt die schweren Teile für dich.",
	},
	"tragen": {
		"ziel": "Bring das Teil zum Raumschiff",
		"rat": "Du hast da etwas Wichtiges dabei. Bring es zurück zum Schiff.",
	},
	"einbauen": {
		"ziel": "Sammle genug Rohstoffe und baue das Teil am Raumschiff ein",
		"rat": "Das Teil liegt schon am Schiff. Sammle genug Holz und Stein, dann bau es ein.",
	},
	"abflug": {
		"ziel": "Alles repariert! Setz dich im Cockpit auf den Pilotensitz ({benutzen})",
		"rat": "Das Schiff ist fertig. Steig ein, ich komme mit.",
	},
	"ausfall": {
		"ziel": "Ein Triebwerk ist ausgefallen. Bau draußen am Reparaturpunkt das fehlende Teil ein ({benutzen})",
		"rat": "Das Triebwerk ist hin. Geh raus und sieh hinten rechts am Schiff nach, da fehlt ein Teil.",
	},
	"ausprobieren": {"ziel": "Probiere alles aus", "rat": "Probier einfach alles aus."},
}

## Nach dem Absturz: Begrüßung, während des Scans und wenn die Teileliste fertig ist.
const ANKUNFT: Array[String] = [
	"Oh, du lebst! Gut. Allein mit dem Wrack wäre es langweilig geworden.",
	"Halt kurz still. Ich sehe mir dein Schiff an.",
	"Es fehlen sechs Teile. Sie liegen da draußen verstreut. Folge den orangen Lichtern.",
]

## Der Bordcomputer im Intro, mit der Sekunde, in der er spricht.
## Fehlfunktion und Vorgeschichte sind noch offen, deshalb stehen dort Platzhalter.
const INTRO: Array[Dictionary] = [
	{"sekunde": 1.0, "text": "Kurs stabil. Alle Systeme normal."},
	{"sekunde": 6.4, "text": "Warnung! [Platzhalter: Art der Fehlfunktion]"},
	{"sekunde": 10.4, "text": "[Platzhalter: Vorgeschichte] Wir verlieren Teile!"},
	{"sekunde": 14.4, "text": "Achtung, Aufprall in wenigen Sekunden."},
]

## Was der Bordcomputer sonst noch meldet. Die Texte sind Platzhalter, bis es endgültige gibt. Stehen zu einem Ereignis
## mehrere da, wechselt er ab. Die Aufnahme zum ersten Satz heißt assets/audio/voice/computer/<ereignis>.mp3,
## die zum zweiten <ereignis>_2.mp3 und so weiter.
const COMPUTER: Dictionary[String, Array] = {
	"schiff_status": ["Schiffsstatus: Reparatur nicht abgeschlossen."],
	"schiff_bereit": [
		"Schiffsstatus: Alle Systeme bereit. Start ist möglich.",
		"Alle Teile sind eingebaut. Das Schiff ist startklar.",
	],
	"es_fehlen_6": ["Schiffsstatus: Es fehlen sechs Teile."],
	"es_fehlen_5": ["Schiffsstatus: Es fehlen noch fünf Teile."],
	"es_fehlen_4": ["Schiffsstatus: Es fehlen noch vier Teile."],
	"es_fehlen_3": ["Schiffsstatus: Es fehlen noch drei Teile."],
	"es_fehlen_2": ["Schiffsstatus: Es fehlen noch zwei Teile."],
	"es_fehlen_1": ["Schiffsstatus: Es fehlt noch ein Teil."],
	"sauerstoff_niedrig": [
		"Warnung. Sauerstoff niedrig.",
		"Achtung. Der Sauerstoffvorrat geht zur Neige.",
		"Warnung. Bitte zur nächsten Luftzone zurückkehren.",
	],
	"leben_niedrig": ["Warnung. Lebensenergie niedrig.", "Achtung. Vitalwerte kritisch."],
	"teil_gefunden": ["Schiffsteil gefunden.", "Schiffsteil erkannt. Bergung möglich."],
	"teil_eingebaut": ["Schiffsteil eingebaut. System wird geprüft.", "Einbau bestätigt. Systemprüfung läuft."],
	"weg_aktiv": ["Route zum Schiff ist aktiv.", "Route berechnet. Folge der Markierung."],
	"abflug": ["Triebwerke bereit. Start in drei, zwei, eins."],
	"cockpit_start": ["Triebwerke starten. Systeme werden geprüft."],
	"cockpit_abheben": ["Triebwerke bereit. Start in drei, zwei, eins."],
	"cockpit_grenze": ["Warnung. Grenze der Flugzone. Bitte umkehren."],
	"cockpit_ausfall": ["Warnung. Triebwerk ausgefallen. Notlandung."],
	"cockpit_orbit": ["Kurs auf den Orbit gesetzt. Bitte festhalten."],
	"im_weltraum": ["Atmosphäre verlassen. Alle Systeme stabil."],
	"lobby_willkommen": ["Willkommen an Bord."],
	"lobby_zurueck": ["Willkommen zurück an Bord."],
	"planet_nah": ["Planet in Reichweite."],
	"planet_gesperrt": ["Für dieses Ziel liegt noch keine Flugroute vor."],
	"landeanflug": ["Ziel erfasst. Landeanflug beginnt.", "Kurs gesetzt. Bitte festhalten."],
}

## Einen dieser Sätze sagt der Begleiter, wenn das Schiff abhebt. Der letzte ist ein Platzhalter für die Zeile „noch nie geflogen“.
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

static var _schluessel: Dictionary[String, String] = {}


## Ein zufälliger Satz aus einer Liste, ohne Platzhalter in eckigen Klammern.
static func zufaellig(liste: Array) -> String:
	return liste.filter(func(satz: String) -> bool: return not satz.begins_with("[")).pick_random()


## Der Dateiname einer Zeile, zum Beispiel "sturz_2". Leer, wenn es die Zeile hier nicht gibt.
static func schluessel(text: String) -> String:
	return alle_schluessel().find_key(text) if alle_schluessel().values().has(text) else ""


## Alle Zeilen des Begleiters mit ihrem Schlüssel. Steht eine Zeile an zwei Stellen, zählt nur die erste.
static func alle_schluessel() -> Dictionary[String, String]:
	if _schluessel.is_empty():
		var listen: Dictionary[String, Array] = {}
		listen.assign(SITUATIONEN)
		for ziel in ZIELE:
			listen["rat_" + ziel] = [ZIELE[ziel].rat]
		listen["ankunft"] = ANKUNFT
		listen["abheben"] = ABHEBEN
		listen["ende"] = ENDE
		listen["geschichte"] = GESCHICHTE.map(func(teil: Dictionary) -> String: return teil.text)
		for liste in listen:
			for i in listen[liste].size():
				if not _schluessel.values().has(listen[liste][i]):
					_schluessel["%s_%d" % [liste.to_lower(), i + 1]] = listen[liste][i]
	return _schluessel
