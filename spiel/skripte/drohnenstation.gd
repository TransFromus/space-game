class_name Drohnenstation
extends Bauteil
## Eine Station für genau eine Drohne. Rechtsklick öffnet ihr Fenster.
## Strom hat sie nur in der Kuppel eines laufenden Generators, dazu verbrennt sie selbst Holz.
## Die Drohne legt alles, was sie sammelt, in den Speicher der Station.

## Aufgebaut wie die Liste in verbesserungen.gd. Jede Station wird für sich ausgebaut.
const VERBESSERUNGEN: Array[Dictionary] = [
	{"name": "Drohnenmotor", "text": "Die Drohne fliegt 25 % schneller.", "kosten": {"Holz": 15, "Stein": 30}, "teurer": 1.6, "hoechstens": 5},
	{"name": "Drohnengreifer", "text": "Die Drohne holt aus jedem Baum, Stein oder Erz 2 mehr.", "kosten": {"Holz": 30, "Stein": 15}, "teurer": 1.7, "hoechstens": 5},
	{"name": "Speicher", "text": "1 Fach mehr in der Station.", "kosten": {"Holz": 30, "Stein": 30}, "teurer": 1.6, "hoechstens": 4},
]
const FAECHER := 1
## So viel Holz passt in den Tank.
const TANK := 20
## So viele Sekunden arbeitet die Drohne mit einem Holz.
const BRENNDAUER := 45.0

var stufen: Dictionary[String, int] = {}
## Diesen Rohstoff soll die Drohne holen. Leer heißt: Sie wählt selbst.
var sammelt: String = ""
var speicher := Faecher.new(FAECHER)
var holz: int = 0
var brennrest: float = 0.0
var drohne: Drohne
var _licht := StandardMaterial3D.new()
var _hell: bool = true

@onready var spieler: Spieler = get_tree().get_first_node_in_group("spieler")


func _ready() -> void:
	super()
	_licht.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	$Lampe.material_override = _licht
	drohne = preload("res://szenen/drohne.tscn").instantiate()
	drohne.station = self
	add_child(drohne)
	_anwenden()


func _process(_delta: float) -> void:
	var saft := hat_saft()
	_licht.albedo_color = Farben.MOOS if saft else Farben.SIGNAL
	if saft != _hell:
		_hell = saft
		for ding: Node in [$Modell, drohne]:
			Modelle.beleuchten(ding, 1.0, 1.0 if saft else 0.12)


func stufe(titel: String) -> int:
	return stufen.get(titel, 0)


func kaufen(eintrag: Dictionary) -> bool:
	var bisher := stufe(eintrag.name)
	if bisher >= eintrag.hoechstens or not spieler.inventar.bezahlen(Verbesserungen.kosten_fuer(eintrag, bisher)):
		return false
	stufen[eintrag.name] = bisher + 1
	_anwenden()
	Klang.spielen("kaufen")
	spieler.erlebnis.emit("verbesserung")
	return true


func _anwenden() -> void:
	speicher.groesse_setzen(FAECHER + stufe("Speicher"))
	drohne.tempo = 4.0 * (1.0 + 0.25 * stufe("Drohnenmotor"))
	drohne.ertrag = Werkzeuge.HAND_ERTRAG + 2 * stufe("Drohnengreifer")
	Anbauten.auffrischen(self, "Drohnenstation", stufen)
	Anbauten.auffrischen(drohne, "Drohne", stufen)


## Der Strom kommt nur vom Generator, nicht vom Kraftfeld und nicht vom Raumschiff.
func hat_strom() -> bool:
	return get_tree().get_nodes_in_group("bauteile").any(func(bauteil: Bauteil) -> bool:
		return bauteil is Generator and bauteil.luftzone.enthaelt(global_position))


## Kann die Drohne arbeiten?
func hat_saft() -> bool:
	return (holz > 0 or brennrest > 0.0) and hat_strom()


## Läuft, solange die Drohne unterwegs ist.
func verbrauchen(delta: float) -> void:
	brennrest -= delta
	if brennrest <= 0.0 and holz > 0:
		holz -= 1
		brennrest += BRENNDAUER


func holz_einfuellen(menge: int) -> void:
	menge = mini(menge, TANK - holz)
	if menge > 0 and spieler.inventar.bezahlen({"Holz": menge}):
		holz += menge
		Klang.spielen("holz_nachlegen")


## Darf und kann die Drohne das hier holen?
func will(rohstoff: Rohstoff) -> bool:
	return (sammelt.is_empty() or rohstoff.art == sammelt) and speicher.hat_platz(rohstoff.material_name())


## Hat der Speicher noch Platz für irgendetwas, das die Drohne holen darf?
func hat_platz() -> bool:
	for art: String in Planeten.rohstoffe() if sammelt.is_empty() else [sammelt]:
		if speicher.hat_platz(art) or speicher.hat_platz(art + Rohstoffe.UNREIN):
			return true
	return false


## Wie viel der Spieler von einem Rohstoff schon hat: im Rucksack, im Lager und in allen Stationen, roh und verunreinigt.
func vorrat(art: String) -> int:
	var orte: Array[Faecher] = [spieler.inventar.rucksack, spieler.inventar.lager]
	for bauteil in get_tree().get_nodes_in_group("bauteile"):
		if bauteil is Drohnenstation:
			orte.append(bauteil.speicher)
	var summe := 0
	for ort in orte:
		summe += ort.anzahl(art) + ort.anzahl(art + Rohstoffe.UNREIN)
	return summe


## Was gerade los ist, für das Fenster und den Hinweis.
func lage() -> String:
	if not hat_strom():
		return "Kein Strom. Die Station muss in der Kuppel eines laufenden Generators stehen."
	if holz == 0 and brennrest <= 0.0:
		return "Der Tank ist leer. Die Station braucht Holz."
	if drohne.wartet_auf_platz:
		return "Der Speicher ist voll. Die Drohne wartet."
	var beute := drohne.holt()
	return "Die Drohne findet gerade nichts." if beute.is_empty() else "Die Drohne holt %s." % beute


func hinweis_text(_spieler: Spieler) -> String:
	return "%s\n{abbrechen}: Station öffnen, {abreissen}: abreißen" % lage()


func oeffnen(wer: Spieler) -> void:
	(wer.get_node("../Stationsfenster") as Stationsfenster).zeigen(self)


func daten() -> Dictionary:
	return {"stufen": stufen, "sammelt": sammelt, "speicher": speicher.inhalt, "holz": holz, "brennrest": brennrest}


func daten_laden(neu: Dictionary) -> void:
	for titel: String in neu.get("stufen", {}):
		stufen[titel] = int(neu.stufen[titel])
	sammelt = neu.get("sammelt", sammelt)
	holz = int(neu.get("holz", 0))
	brennrest = neu.get("brennrest", 0.0)
	speicher.laden(neu.get("speicher", []))
	_anwenden()


## Beim Abreißen kommen Inhalt, Tank und Ausbau zurück.
func abgerissen(wer: Spieler) -> void:
	for fach in speicher.inhalt:
		if not fach.is_empty():
			wer.inventar.hinzufuegen(fach.art, fach.anzahl)
	if holz > 0:
		wer.inventar.hinzufuegen("Holz", holz)
	for eintrag in VERBESSERUNGEN:
		for i in stufe(eintrag.name):
			var kosten := Verbesserungen.kosten_fuer(eintrag, i)
			for art: String in kosten:
				wer.inventar.hinzufuegen(art, kosten[art])
