class_name Sauerstoff
extends Node
## Vorrat an Sauerstoff. Er sinkt draußen ständig und füllt sich in einer Luftzone wieder auf.

## Wird gesendet, sobald nur noch ein Viertel übrig ist.
signal wird_knapp

@export var maximum: float = 100.0
## Verbrauch pro Sekunde. Bei 100 Vorrat reicht 1.0 für 100 Sekunden.
@export var verbrauch: float = 1.0
## Unter einem Dach wird der Verbrauch mit dieser Zahl malgenommen. 0.5 heißt: halb so viel.
@export var dach_faktor: float = 0.5
## Ab dieser Entfernung vom Raumschiff (in Metern) braucht man mehr Sauerstoff ...
@export var ferne_ab: float = 30.0
## ... und zwar je so viele Meter weiter noch einmal den einfachen Verbrauch dazu.
@export var ferne_schritt: float = 90.0
## Beim Rennen ...
@export var renn_verbrauch: float = 1.8
## ... und beim Tragen eines Schiffsteils verbraucht man mehr, im Fahrzeug weniger.
@export var trage_verbrauch: float = 1.7
@export var fahr_verbrauch: float = 0.6
## Wie viel pro Sekunde in einer Luftzone dazukommt.
@export var auffuellung: float = 25.0

var vorrat: float
## Die Spielfigur trägt hier ein, ob sie gerade ein Dach über dem Kopf hat.
var unter_dach: bool = false
## Steht die Figur gerade in einer Luftzone?
var atmet: bool = false

@onready var spieler: Spieler = get_parent()


func _ready() -> void:
	vorrat = maximum


func _physics_process(delta: float) -> void:
	var luft_ := luft()
	atmet = luft_ >= 0.5
	if luft_ == 1.0:
		vorrat = minf(vorrat + auffuellung * delta, maximum)
		return
	var war_knapp := ist_knapp()
	var faktor := 1.0 + maxf(entfernung() - ferne_ab, 0.0) / ferne_schritt
	if unter_dach:
		faktor *= dach_faktor
	if spieler.fahrzeug:
		faktor *= fahr_verbrauch
	elif spieler.rennt:
		faktor *= renn_verbrauch
	elif spieler.traegt_teil:
		faktor *= trage_verbrauch
	# In der Schleuse geht beides ineinander über: Je weniger Druck, desto mehr kommt die Luft aus dem Anzug.
	vorrat = clampf(vorrat + (auffuellung * luft_ - verbrauch * faktor * (1.0 - luft_)) * delta, 0.0, maximum)
	if ist_knapp() and not war_knapp:
		Klang.spielen("knapp")
		wird_knapp.emit()


func ist_knapp() -> bool:
	return vorrat < maximum * 0.25


## Meter bis zum Raumschiff.
func entfernung() -> float:
	return spieler.global_position.distance_to(spieler.startpunkt.origin)


## Wie viel Luft zum Atmen hier ist, von 0 bis 1.
func luft() -> float:
	var beste := 0.0
	for zone: Luftzone in get_tree().get_nodes_in_group("luftzonen"):
		if zone.enthaelt(spieler.global_position):
			beste = maxf(beste, zone.dichte)
	return beste


func auffuellen() -> void:
	vorrat = maximum
