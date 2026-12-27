class_name Verbesserungen
extends Node
## Alles, was man im Menü mehrfach kaufen kann. Jede Stufe kostet mehr als die vorige.

signal geaendert

## kosten gilt für Stufe 1, jede weitere Stufe kostet teurer-mal so viel.
const LISTE: Array[Dictionary] = [
	{"name": "Sammeldrohne", "text": "Fliegt los und sammelt von selbst.", "kosten": {"Holz": 25, "Stein": 25}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Drohnenmotor", "text": "Drohnen fliegen 25 % schneller.", "kosten": {"Holz": 15, "Stein": 30}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Drohnengreifer", "text": "Drohnen bringen pro Schlag 1 mehr.", "kosten": {"Holz": 30, "Stein": 15}, "teurer": 1.7, "hoechstens": 5},
	{"name": "Sauerstoffflasche", "text": "25 mehr Sauerstoff.", "kosten": {"Holz": 10, "Stein": 20}, "teurer": 1.5, "hoechstens": 8},
	{"name": "Scharfe Klingen", "text": "Axt und Spitzhacke geben 1 mehr.", "kosten": {"Holz": 20, "Stein": 20}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Leichte Stiefel", "text": "Du läufst 8 % schneller.", "kosten": {"Holz": 20, "Stein": 10}, "teurer": 1.5, "hoechstens": 5},
	{"name": "Sparsamer Generator", "text": "Ein Holz brennt 5 Sekunden länger.", "kosten": {"Holz": 20, "Stein": 30}, "teurer": 1.5, "hoechstens": 5},
	{"name": "Dünger", "text": "Alles wächst schneller nach, sogar Steine.", "kosten": {"Holz": 30, "Stein": 30}, "teurer": 1.6, "hoechstens": 5},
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


func kaufen(eintrag: Dictionary) -> bool:
	if ist_voll(eintrag) or not inventar.bezahlen(kosten(eintrag)):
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
