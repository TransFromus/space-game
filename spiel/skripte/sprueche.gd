class_name Sprueche
## Ziele, Meldungen des Bordcomputers und der Zugang zu den Sätzen des Begleiters.
##
## Der Begleiter hat zwei Persönlichkeiten, geist_a und geist_b. Welche mitkommt, sucht man am Kleiderschrank aus.
## Ihre Sätze stehen getrennt in geist_a.gd und geist_b.gd, ihre Namen nur in geister.cfg.

const GEISTER := {"geist_a": preload("geist_a.gd"), "geist_b": preload("geist_b.gd")}
const GEISTERDATEI := "res://geister.cfg"

## Die Ziele im Spiel. Sie stehen oben auf dem Bildschirm. Was der Begleiter dazu rät, steht bei ihm unter RAT.
const ZIELE: Dictionary[String, String] = {
	"holzaxt": "Schlage Holz ({abbauen}) und baue mit {baumenue} eine Holzaxt",
	"holzspitzhacke": "Baue mit {baumenue} eine Holzspitzhacke",
	"steinwerkzeuge": "Baue mit {baumenue} eine Steinaxt und eine Steinspitzhacke",
	"generator": "Baue mit {baumenue} einen Generator",
	"brennholz": "Lege Holz oder Kohle in den Generator (ansehen und {abbrechen})",
	"drohne": "Baue mit {baumenue} eine Drohnenstation und verbinde sie per Stromkabel mit dem Generator",
	"kraftfeld": "Baue mit {baumenue} einen Kraftfeldgenerator. Nur in seiner Kuppel kannst du draußen atmen",
	"kabel": "Verbinde den Kraftfeldgenerator mit dem Generator. Das Stromkabel findest du unter {baumenue}",
	"suchen": "Suche die kleinen Schiffsteile bei den orangen Lichtstrahlen und halte {benutzen}, um sie aufzuheben",
	"fahrzeug": "Baue mit {baumenue} ein Fahrzeug, die übrigen Teile sind zu schwer zum Tragen",
	"fahren": "Hole die schweren Schiffsteile mit dem Fahrzeug",
	"tragen": "Bring das Teil zum Raumschiff",
	"einbauen": "Sammle genug Rohstoffe und baue das Teil am Raumschiff ein",
	"abflug": "Alles repariert! Setz dich im Cockpit auf den Pilotensitz ({benutzen})",
	"ausfall": "Ein Triebwerk ist ausgefallen. Bau draußen am Reparaturpunkt das fehlende Teil ein ({benutzen})",
	"ausprobieren": "Probiere alles aus",
}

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

static var _schluessel: Dictionary[String, Dictionary] = {}
static var _geister: ConfigFile


## Die Sätze der Persönlichkeit, die gerade dabei ist. Darin gibt es SITUATIONEN, RAT, ANKUNFT, ABHEBEN, ENDE, GESCHICHTE.
static func geist() -> Script:
	return GEISTER[Kleidung.wahl.person]


## Ein Eintrag aus geister.cfg, zum Beispiel der Name.
static func ueber_geist(person: String, was: String) -> String:
	if _geister == null:
		_geister = ConfigFile.new()
		_geister.load(GEISTERDATEI)
	return _geister.get_value(person, was, "Geist")


## Ein zufälliger Satz aus einer Liste, ohne Platzhalter in eckigen Klammern.
static func zufaellig(liste: Array) -> String:
	return liste.filter(func(satz: String) -> bool: return not satz.begins_with("[")).pick_random()


## Der Dateiname einer Zeile, zum Beispiel "sturz_2". Leer, wenn der Begleiter diese Zeile nicht hat.
static func schluessel(text: String) -> String:
	var alle := alle_schluessel(Kleidung.wahl.person)
	return alle.find_key(text) if alle.values().has(text) else ""


## Alle Zeilen einer Persönlichkeit mit ihrem Schlüssel. Steht eine Zeile an zwei Stellen, zählt nur die erste.
static func alle_schluessel(person: String) -> Dictionary:
	if not _schluessel.has(person):
		var saetze: Script = GEISTER[person]
		var listen: Dictionary = saetze.SITUATIONEN.duplicate()
		for ziel: String in saetze.RAT:
			listen["rat_" + ziel] = [saetze.RAT[ziel]]
		listen["ankunft"] = saetze.ANKUNFT
		listen["abheben"] = saetze.ABHEBEN
		listen["ende"] = saetze.ENDE
		listen["geschichte"] = saetze.GESCHICHTE.map(func(teil: Dictionary) -> String: return teil.text)
		var alle := {}
		for liste: String in listen:
			for i: int in listen[liste].size():
				if not alle.values().has(listen[liste][i]):
					alle["%s_%d" % [liste.to_lower(), i + 1]] = listen[liste][i]
		_schluessel[person] = alle
	return _schluessel[person]
