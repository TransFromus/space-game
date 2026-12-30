class_name Inventar
extends Node
## Was der Spieler dabeihat: Materialien in Fächern und seine Werkzeuge. Dazu der Inhalt des Lagergeräts.

## Wird gesendet, sobald sich etwas ändert. Die Anzeige hört darauf.
signal geaendert
## Wird gesendet, wenn etwas nicht mehr hineinpasst.
signal voll
## Wird gesendet, wenn ein besseres Werkzeug ein altes ablöst. Die Hotbar gibt ihm dann denselben Platz.
signal werkzeug_ersetzt(altes: String, neues: String)

## So viele Fächer hat der Rucksack am Anfang.
const FAECHER := 6
## So viele hat das Lager, bevor man es ausbaut.
const LAGERFAECHER := 9
## So nah (in Metern) muss man am Lagergerät sein, damit beim Bauen auch das Lager zählt.
const LAGER_REICHWEITE := 14.0
## So viel gilt als da, wenn etwas unendlich ist.
const GENUG := 1000000
## Werkzeuge, von denen es bessere gibt, das beste zuerst.
const WERKZEUGE: Dictionary[String, Array] = {
	"Axt": ["Eisenaxt", "Steinaxt", "Holzaxt"],
	"Spitzhacke": ["Eisenspitzhacke", "Steinspitzhacke", "Holzspitzhacke"],
}

var rucksack := Faecher.new(FAECHER)
## Benutzen kann man es erst, wenn das Gerät "Lager" gebaut ist.
var lager := Faecher.new(LAGERFAECHER)
var werkzeuge: Array[String] = []
## Nur in der Entwicklerversion an, vor dem Release entfernen (siehe entwickler.gd): Material reicht dann immer, und
## beim Kaufen wird nichts abgezogen. Was man abbaut, kommt trotzdem ganz normal in den Rucksack.
var unendlich: bool = false

## Alles im Rucksack, zusammengezählt nach Art.
var mengen: Dictionary[String, int]:
	get:
		var summe: Dictionary[String, int] = {}
		for art: String in Planeten.rohstoffe():
			summe[art] = 0
		for fach in rucksack.inhalt:
			if not fach.is_empty():
				summe[fach.art] = summe.get(fach.art, 0) + fach.anzahl
		return summe


func _ready() -> void:
	rucksack.geaendert.connect(geaendert.emit)
	lager.geaendert.connect(geaendert.emit)


## Legt etwas in den Rucksack und gibt zurück, wie viel nicht gepasst hat.
func hinzufuegen(art: String, anzahl: int = 1) -> int:
	var rest := rucksack.hineinlegen(art, anzahl)
	if rest > 0:
		voll.emit()
	return rest


func lager_ist_nah() -> bool:
	var spieler := get_parent() as Spieler
	return get_tree().get_nodes_in_group("bauteile").any(func(bauteil: Bauteil) -> bool:
		return bauteil is Lager and bauteil.global_position.distance_to(spieler.global_position) < LAGER_REICHWEITE)


## Verunreinigtes ist nie unendlich, davon zählt immer nur, was wirklich da ist.
func ist_unendlich(art: String) -> bool:
	return unendlich and not Rohstoffe.ist_unrein(art)


## Die Menge für die Anzeigen. Ist etwas unendlich, steht dort ∞.
func mengentext(art: String, menge: int) -> String:
	return "∞" if ist_unendlich(art) else str(menge)


func verfuegbar(art: String) -> int:
	if ist_unendlich(art):
		return GENUG
	return rucksack.anzahl(art) + (lager.anzahl(art) if lager_ist_nah() else 0)


## Fehlt rohes Material, zählt auch verunreinigtes. Davon braucht man aber deutlich mehr.
func reicht_fuer(kosten: Dictionary) -> bool:
	for art: String in kosten:
		var fehlt: int = kosten[art] - verfuegbar(art)
		if fehlt * Rohstoffe.MEHRBEDARF > maxi(verfuegbar(art + Rohstoffe.UNREIN), 0) and fehlt > 0:
			return false
	return true


## Zieht die Kosten ab. Gibt false zurück und nimmt nichts, wenn es nicht reicht.
func bezahlen(kosten: Dictionary) -> bool:
	if not reicht_fuer(kosten):
		return false
	if unendlich:
		return true
	for art: String in kosten:
		var fehlt: int = kosten[art] - _nehmen(art, kosten[art])
		if fehlt > 0:
			_nehmen(art + Rohstoffe.UNREIN, fehlt * Rohstoffe.MEHRBEDARF)
	return true


## Nimmt erst aus dem Rucksack und dann aus dem Lager, wenn es nah genug ist.
func _nehmen(art: String, anzahl: int) -> int:
	var genommen := rucksack.herausnehmen(art, anzahl)
	if genommen < anzahl and lager_ist_nah():
		genommen += lager.herausnehmen(art, anzahl - genommen)
	return genommen


## Ein besseres Werkzeug ersetzt das alte derselben Sorte: Aus der Holzaxt wird die Steinaxt.
## Das alte verschwindet dabei. Das ist so gewollt.
func werkzeug_geben(werkzeug: String) -> void:
	werkzeuge.append(werkzeug)
	for sorte in WERKZEUGE:
		for altes: String in WERKZEUGE[sorte]:
			if WERKZEUGE[sorte].has(werkzeug) and altes != werkzeug and werkzeuge.has(altes):
				werkzeuge.erase(altes)
				werkzeug_ersetzt.emit(altes, werkzeug)
	geaendert.emit()


## Hat der Spieler dieses Werkzeug oder schon ein besseres derselben Sorte?
func hat_mindestens(werkzeug: String) -> bool:
	for sorte in WERKZEUGE:
		var rang: int = WERKZEUGE[sorte].find(werkzeug)
		if rang >= 0:
			return WERKZEUGE[sorte].slice(0, rang + 1).any(werkzeuge.has)
	return werkzeuge.has(werkzeug)


## Das beste Werkzeug dieser Sorte ("Axt" oder "Spitzhacke"), oder ein leerer Text.
func bestes(sorte: String) -> String:
	for werkzeug: String in WERKZEUGE[sorte]:
		if werkzeuge.has(werkzeug):
			return werkzeug
	return ""
