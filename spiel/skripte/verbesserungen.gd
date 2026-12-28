class_name Verbesserungen
extends Node
## Alles, was man im Menü mehrfach kaufen kann. Jede Stufe kostet mehr als die vorige.

signal geaendert

## kosten gilt für Stufe 1, jede weitere Stufe kostet teurer-mal so viel.
## braucht ist das Gebäude, Gerät oder Werkzeug, das man dafür erst haben muss. Leer heißt: nichts.
##
## ort sagt, wo man es kaufen kann: "geraet" im Baumenü, "spieler" im Inventar. Jeder Spieler kauft für sich.
## Wie jede Stufe aussieht, steht in anbauten.gd. Was eine Drohne besser macht, steht in drohnenstation.gd.
const LISTE: Array[Dictionary] = [
	{"name": "Lagerraum", "ort": "geraet", "text": "9 Fächer mehr im Lager.", "braucht": "Lager", "kosten": {"Holz": 30, "Stein": 30}, "teurer": 1.8, "hoechstens": 4},
	{"name": "Rucksack", "ort": "spieler", "text": "3 Fächer mehr.", "braucht": "", "kosten": {"Holz": 25, "Stein": 10}, "teurer": 1.7, "hoechstens": 4},
	{"name": "Leichte Stiefel", "ort": "spieler", "text": "Du läufst 8 % schneller.", "braucht": "", "kosten": {"Holz": 20, "Stein": 10}, "teurer": 1.5, "hoechstens": 5},
	{"name": "Scharfe Klingen", "ort": "spieler", "text": "Mit dem passenden Werkzeug geben Bäume, Steine und Erz 3 mehr.", "braucht": "Steinaxt", "kosten": {"Holz": 20, "Stein": 20}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Gehärtetes Eisen", "ort": "spieler", "text": "Eisenwerkzeuge brauchen nur noch 1 Schlag.", "braucht": "Eisenaxt", "kosten": {"Stein": 60, "Eisen": 40}, "teurer": 1.0, "hoechstens": 1},
	{"name": "Sauerstoffflasche", "ort": "spieler", "text": "25 mehr Sauerstoff.", "braucht": "Generator", "kosten": {"Holz": 10, "Stein": 20}, "teurer": 1.5, "hoechstens": 8},
	{"name": "Helmlampen", "ort": "spieler", "text": "Zwei Lampen am Helm für dunkle Höhlen. {helmlampen} schaltet sie ein und aus.", "braucht": "", "kosten": {"Stein": 20, "Eisen": 8}, "teurer": 1.0, "hoechstens": 1},
	{"name": "Sparsamer Generator", "ort": "geraet", "text": "Holz und Kohle brennen 25 % länger.", "braucht": "Generator", "kosten": {"Holz": 20, "Stein": 30}, "teurer": 1.5, "hoechstens": 5},
	{"name": "Reinigungsfilter", "ort": "geraet", "text": "Die Maschine reinigt 50 % schneller.", "braucht": "Reinigungsmaschine", "kosten": {"Holz": 30, "Stein": 40}, "teurer": 1.6, "hoechstens": 4},
	{"name": "Dünger", "ort": "geraet", "text": "Bäume, Steine und Erz wachsen 25 % schneller nach.", "braucht": "Reinigungsmaschine", "kosten": {"Holz": 30, "Stein": 30}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Stärkerer Motor", "ort": "geraet", "text": "Das Fahrzeug fährt 15 % schneller.", "braucht": "Fahrzeug", "kosten": {"Holz": 50, "Stein": 60}, "teurer": 1.6, "hoechstens": 4},
	{"name": "Größeres Kraftfeld", "ort": "geraet", "text": "4 Meter mehr Luft.", "braucht": "Kraftfeldgenerator", "kosten": {"Holz": 60, "Stein": 80}, "teurer": 1.6, "hoechstens": 4},
	{"name": "Stärkere Presse", "ort": "geraet", "text": "Der Kohleverdichter presst 50 % schneller.", "braucht": "Kohleverdichter", "kosten": {"Stein": 40, "Eisen": 10}, "teurer": 1.6, "hoechstens": 4},
]

var stufen: Dictionary[String, int] = {}

var _grundtempo: float
var _grundvorrat: float

@onready var spieler: Spieler = get_parent()
@onready var inventar: Inventar = $"../Inventar"
@onready var sauerstoff: Sauerstoff = $"../Sauerstoff"


func _ready() -> void:
	_grundtempo = spieler.tempo
	_grundvorrat = sauerstoff.maximum


static func finden(titel: String) -> Dictionary:
	return LISTE[LISTE.find_custom(func(eintrag: Dictionary) -> bool: return eintrag.name == titel)]


func stufe(titel: String) -> int:
	return stufen.get(titel, 0)


func ist_voll(eintrag: Dictionary) -> bool:
	return stufe(eintrag.name) >= eintrag.hoechstens


## Kosten der nächsten Stufe.
func kosten(eintrag: Dictionary) -> Dictionary:
	return kosten_fuer(eintrag, stufe(eintrag.name))


## Was die nächste Stufe kostet, wenn man schon so viele hat.
static func kosten_fuer(eintrag: Dictionary, stufe_: int) -> Dictionary:
	var ergebnis := {}
	for art in eintrag.kosten:
		ergebnis[art] = roundi(eintrag.kosten[art] * pow(eintrag.teurer, stufe_))
	return ergebnis


## Steht das Gebäude oder Gerät schon, zu dem das Upgrade gehört?
func ist_frei(eintrag: Dictionary) -> bool:
	var braucht: String = eintrag.braucht
	return braucht.is_empty() or inventar.hat_mindestens(braucht) or spieler.baumeister.gebaut(braucht)


func kaufen(eintrag: Dictionary) -> bool:
	if not ist_frei(eintrag) or ist_voll(eintrag) or not inventar.bezahlen(kosten(eintrag)):
		return false
	stufen[eintrag.name] = stufe(eintrag.name) + 1
	anwenden()
	Klang.spielen("kaufen")
	spieler.erlebnis.emit("verbesserung")
	return true


## Rechnet alle Werte aus den Stufen neu aus. Läuft nach jedem Kauf und nach dem Laden.
func anwenden() -> void:
	spieler.tempo = _grundtempo * (1.0 + 0.08 * stufe("Leichte Stiefel"))
	sauerstoff.maximum = _grundvorrat + 25.0 * stufe("Sauerstoffflasche")
	inventar.rucksack.groesse_setzen(Inventar.FAECHER + 3 * stufe("Rucksack"))
	inventar.lager.groesse_setzen(Inventar.LAGERFAECHER + 9 * stufe("Lagerraum"))
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		rohstoff.wachstum = 1.0 + 0.25 * stufe("Dünger")
	geaendert.emit()


## So viel länger brennt alles im Generator. 1.0 heißt: ohne Ausbau.
func brennfaktor() -> float:
	return 1.0 + 0.25 * stufe("Sparsamer Generator")
