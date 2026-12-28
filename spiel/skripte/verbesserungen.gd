class_name Verbesserungen
extends Node
## Alles, was man im Menü mehrfach kaufen kann. Jede Stufe kostet mehr als die vorige.

signal geaendert

## kosten gilt für Stufe 1, jede weitere Stufe kostet teurer-mal so viel.
## braucht ist das Gebäude, Gerät oder Werkzeug, das man dafür erst haben muss. Das Raumschiff hat man immer.
const LISTE: Array[Dictionary] = [
	{"name": "Lagerraum", "text": "Lager im Raumschiff, 9 Fächer je Stufe.", "braucht": "Raumschiff", "kosten": {"Holz": 30, "Stein": 30}, "teurer": 1.8, "hoechstens": 4},
	{"name": "Rucksack", "text": "3 Fächer mehr.", "braucht": "Raumschiff", "kosten": {"Holz": 25, "Stein": 10}, "teurer": 1.7, "hoechstens": 4},
	{"name": "Leichte Stiefel", "text": "Du läufst 8 % schneller.", "braucht": "Raumschiff", "kosten": {"Holz": 20, "Stein": 10}, "teurer": 1.5, "hoechstens": 5},
	{"name": "Scharfe Klingen", "text": "Werkzeuge geben 1 mehr.", "braucht": "Steinaxt", "kosten": {"Holz": 20, "Stein": 20}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Sauerstoffflasche", "text": "25 mehr Sauerstoff.", "braucht": "Generator", "kosten": {"Holz": 10, "Stein": 20}, "teurer": 1.5, "hoechstens": 8},
	{"name": "Sparsamer Generator", "text": "Ein Holz brennt 5 Sekunden länger.", "braucht": "Generator", "kosten": {"Holz": 20, "Stein": 30}, "teurer": 1.5, "hoechstens": 5},
	{"name": "Sammeldrohne", "text": "Fliegt los und sammelt von selbst.", "braucht": "Generator", "kosten": {"Holz": 25, "Stein": 25}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Drohnenmotor", "text": "Drohnen fliegen 25 % schneller.", "braucht": "Sammeldrohne", "kosten": {"Holz": 15, "Stein": 30}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Drohnengreifer", "text": "Drohnen bringen pro Schlag 1 mehr.", "braucht": "Sammeldrohne", "kosten": {"Holz": 30, "Stein": 15}, "teurer": 1.7, "hoechstens": 5},
	{"name": "Reinigungsfilter", "text": "Die Maschine reinigt 50 % schneller.", "braucht": "Reinigungsmaschine", "kosten": {"Holz": 30, "Stein": 40}, "teurer": 1.6, "hoechstens": 4},
	{"name": "Dünger", "text": "Alles wächst schneller nach.", "braucht": "Reinigungsmaschine", "kosten": {"Holz": 30, "Stein": 30}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Stärkerer Motor", "text": "Das Fahrzeug fährt 15 % schneller.", "braucht": "Fahrzeug", "kosten": {"Holz": 50, "Stein": 60}, "teurer": 1.6, "hoechstens": 4},
	{"name": "Größeres Kraftfeld", "text": "4 Meter mehr Luft.", "braucht": "Kraftfeldgenerator", "kosten": {"Holz": 60, "Stein": 80}, "teurer": 1.6, "hoechstens": 4},
]

const DROHNE := preload("res://szenen/drohne.tscn")

var stufen: Dictionary[String, int] = {}
var drohnen: Array[Drohne] = []

var _grundtempo: float
var _grundvorrat: float
var _grundausbeute: int

@onready var spieler: Spieler = get_parent()
@onready var inventar: Inventar = $"../Inventar"
@onready var sauerstoff: Sauerstoff = $"../Sauerstoff"


func _ready() -> void:
	_grundtempo = spieler.tempo
	_grundvorrat = sauerstoff.maximum
	_grundausbeute = spieler.ausbeute_mit_werkzeug


func stufe(titel: String) -> int:
	return stufen.get(titel, 0)


func ist_voll(eintrag: Dictionary) -> bool:
	return stufe(eintrag.name) >= eintrag.hoechstens


## Kosten der nächsten Stufe.
func kosten(eintrag: Dictionary) -> Dictionary:
	var ergebnis := {}
	for art in eintrag.kosten:
		ergebnis[art] = roundi(eintrag.kosten[art] * pow(eintrag.teurer, stufe(eintrag.name)))
	return ergebnis


## Steht das Gebäude oder Gerät schon, zu dem das Upgrade gehört?
func ist_frei(eintrag: Dictionary) -> bool:
	var braucht: String = eintrag.braucht
	return braucht == "Raumschiff" or inventar.werkzeuge.has(braucht) or stufe(braucht) > 0 \
			or spieler.baumeister.gebaut(braucht)


func kaufen(eintrag: Dictionary) -> bool:
	if not ist_frei(eintrag) or ist_voll(eintrag) or not inventar.bezahlen(kosten(eintrag)):
		return false
	stufen[eintrag.name] = stufe(eintrag.name) + 1
	anwenden()
	Klang.spielen("kaufen")
	spieler.erlebnis.emit("drohne" if eintrag.name == "Sammeldrohne" else "verbesserung")
	return true


## Rechnet alle Werte aus den Stufen neu aus. Läuft nach jedem Kauf und nach dem Laden.
func anwenden() -> void:
	spieler.tempo = _grundtempo * (1.0 + 0.08 * stufe("Leichte Stiefel"))
	spieler.ausbeute_mit_werkzeug = _grundausbeute + stufe("Scharfe Klingen")
	sauerstoff.maximum = _grundvorrat + 25.0 * stufe("Sauerstoffflasche")
	inventar.rucksack.groesse_setzen(Inventar.FAECHER + 3 * stufe("Rucksack"))
	inventar.lager.groesse_setzen(9 * stufe("Lagerraum"))
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		rohstoff.wachstum = 1.0 + 0.25 * stufe("Dünger")
	while drohnen.size() < stufe("Sammeldrohne"):
		var drohne: Drohne = DROHNE.instantiate()
		drohne.inventar = inventar
		drohne.gelaende = spieler.gelaende
		drohne.heimat = spieler.startpunkt.origin + Vector3(drohnen.size() * 0.8 - 1.6, 2.5, -2.0)
		drohne.position = drohne.heimat
		spieler.get_parent().add_child(drohne)
		drohnen.append(drohne)
	for drohne in drohnen:
		drohne.tempo = 4.0 * (1.0 + 0.25 * stufe("Drohnenmotor"))
		drohne.ertrag = 1 + stufe("Drohnengreifer")
	geaendert.emit()


## So viele Sekunden brennt ein Holz im Generator.
func brenndauer() -> float:
	return 20.0 + 5.0 * stufe("Sparsamer Generator")
