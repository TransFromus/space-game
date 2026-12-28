class_name Inventar
extends Node
## Was der Spieler dabeihat: Materialien in Fächern und seine Werkzeuge. Dazu das Lager im Raumschiff.

## Wird gesendet, sobald sich etwas ändert. Die Anzeige hört darauf.
signal geaendert
## Wird gesendet, wenn etwas nicht mehr hineinpasst.
signal voll

## So viele Fächer hat der Rucksack am Anfang.
const FAECHER := 6
## So nah (in Metern) muss man am Raumschiff sein, damit beim Bauen auch das Lager zählt.
const LAGER_REICHWEITE := 14.0
## Welche Werkzeuge es gibt, das beste zuerst.
const WERKZEUGE: Dictionary[String, Array] = {
	"Axt": ["Steinaxt", "Holzaxt"],
	"Spitzhacke": ["Steinspitzhacke", "Holzspitzhacke"],
}

var rucksack := Faecher.new(FAECHER)
## Ohne das Upgrade "Lagerraum" hat es keine Fächer.
var lager := Faecher.new(0)
var werkzeuge: Array[String] = []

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


## Drohnen liefern ins Lager. Ohne Lager oder wenn es voll ist, landet alles im Rucksack.
func anliefern(art: String, anzahl: int) -> int:
	return rucksack.hineinlegen(art, lager.hineinlegen(art, anzahl))


func lager_ist_nah() -> bool:
	var spieler := get_parent() as Spieler
	return not lager.inhalt.is_empty() and spieler.sauerstoff.entfernung() < LAGER_REICHWEITE


func verfuegbar(art: String) -> int:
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


func werkzeug_geben(werkzeug: String) -> void:
	werkzeuge.append(werkzeug)
	geaendert.emit()


## Das beste Werkzeug dieser Sorte ("Axt" oder "Spitzhacke"), oder ein leerer Text.
func bestes(sorte: String) -> String:
	for werkzeug: String in WERKZEUGE[sorte]:
		if werkzeuge.has(werkzeug):
			return werkzeug
	return ""
