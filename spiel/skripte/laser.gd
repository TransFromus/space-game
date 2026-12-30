class_name Laser
extends Node3D
## Das Lasergerät und seine Laser. Das Gerät allein kann nichts. Laser schaltet man an der Werkbank frei und baut sie dort.
## Mit gehaltenem Mausrad wählt man im Laser-Rad aus, welcher Laser im Gerät steckt. Die rechte Maustaste schaltet ihn ein.

signal geaendert

const GERAET := "Lasergerät"
const REICHWEITE := 12.0
## So nah muss der Strahl an der Mitte der Stelle sein, in Metern.
const TREFFER := 1.6

## art ist der Rohstoff, bei dem der Laser wirkt, titel sein Name im Spiel, bild sein Zeichen. Die Farben sind Luft und Moos aus der
## Palette (farben.gd), so hell wie Licht.
## Chronostrahl ist ein Arbeitstitel: Für einen anderen Namen reicht es, hier den titel zu ändern.
const LISTE: Dictionary[String, Dictionary] = {
	"Chronostrahl": {
		"titel": "Chronostrahl", "art": "Stein", "farbe": Color("52e6da"), "bild": preload("res://icons/laser_chrono.svg"), "ton": "laser_stein", "text": "Dreht bei abgebauten Steinen die Zeit zurück.",
		"freischalten": {"Stein": 60, "Eisen": 30}, "kosten": {"Stein": 40, "Eisen": 20},
	},
	"Baumstrahl": {
		"titel": "Baumstrahl", "art": "Holz", "farbe": Color("9bed6c"), "bild": preload("res://icons/laser_baum.svg"), "ton": "laser_holz", "text": "Lässt auf einem Baumstumpf wieder einen Baum wachsen.",
		"freischalten": {"Holz": 60, "Eisen": 30}, "kosten": {"Holz": 40, "Eisen": 20},
	},
}
## Ohne Laser leuchtet das Gerät in Signal-Orange.
const OHNE_LASER := Color("ff9a55")
const GERAET_KOSTEN := {"Stein": 30, "Eisen": 20}

var freigeschaltet: Array[String] = []
var hergestellt: Array[String] = []
## Der gewählte Laser. Leer heißt: Das Gerät leuchtet nur.
var aktiv: String = ""
var rad_offen: bool = false
## Wohin die Maus im Laser-Rad zeigt.
var zeiger := Vector2.ZERO
## Worauf der Strahl gerade wirkt, oder null.
var ziel: Rohstoff
## Hat man die Taste für den Laser gedrückt? Bricht man mit derselben Taste das Bauen ab, zählt das nicht.
var _eingeschaltet: bool = false

## Der Strahl gehört zum Gerät in der Hand.
var _strahl: Laserstrahl:
	get:
		return spieler.hand.lasergeraet.strahl
## Für jeden Laser ein eigenes Summen. Unter dem leeren Namen summt das Gerät ohne Laser.
var _summen: Dictionary[String, AudioStreamPlayer] = {}

@onready var spieler: Spieler = owner


func _ready() -> void:
	geaendert.connect(func() -> void: spieler.hand.lasergeraet.zeigen(aktiv))
	_summen[""] = Klang.dauerton("reinigung")
	_summen[""].pitch_scale = 2.2
	_summen[""].volume_linear = 0.2
	for name_ in LISTE:
		_summen[name_] = Klang.dauerton(LISTE[name_].ton)
	for ton: AudioStreamPlayer in _summen.values():
		add_child(ton)


func hat_geraet() -> bool:
	return spieler.inventar.werkzeuge.has(GERAET)


## Die Farbe dieses Lasers. Ein leerer Name heißt: kein Laser im Gerät.
static func farbe_von(name_: String) -> Color:
	return LISTE[name_].farbe if LISTE.has(name_) else OHNE_LASER


func waehlen(name_: String) -> void:
	if spieler.traegt_teil:
		return
	aktiv = name_
	spieler.hotbar.nehmen(GERAET)
	geaendert.emit()


## Die Felder im Laser-Rad. Mit zwei Lasern ist jedes die Hälfte.
func felder() -> Array[String]:
	return hergestellt


## Nummer des Feldes, auf das die Maus zeigt, oder -1. Das erste Feld liegt links, von dort geht es im Uhrzeigersinn.
func gewaehltes_feld() -> int:
	if felder().is_empty() or zeiger.length() < 12.0:
		return -1
	return int(fposmod(zeiger.angle() - PI / 2.0, TAU) / TAU * felder().size())


func _input(event: InputEvent) -> void:
	if rad_offen:
		if event is InputEventMouseMotion:
			zeiger = (zeiger + event.screen_relative).limit_length(90.0)
			get_viewport().set_input_as_handled()
		elif event.is_action_released("laserrad"):
			rad_offen = false
			var feld := gewaehltes_feld()
			if feld >= 0:
				waehlen(felder()[feld])
				Klang.spielen("klick")


func _unhandled_input(event: InputEvent) -> void:
	# Ohne Lasergerät in der Hand gehört die Taste dem Baumeister: Sie kopiert ein Gebäude.
	if event.is_action_pressed("laserrad") and spieler.hotbar.aktuelles() == GERAET and not spieler.traegt_teil and not spieler.tot \
			and not spieler.sitzt() and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rad_offen = true
		zeiger = Vector2.ZERO


## Die rechte Maustaste, wenn man mit dem Lasergerät in der Hand kein Gerät ansieht. Das entscheidet baumeister.gd.
func einschalten() -> void:
	_eingeschaltet = spieler.hotbar.aktuelles() == GERAET


func schiesst() -> bool:
	_eingeschaltet = _eingeschaltet and Input.is_action_pressed("abbrechen")
	return _eingeschaltet and spieler.hotbar.aktuelles() == GERAET and not spieler.traegt_teil and not spieler.tot \
			and not rad_offen and not spieler.sitzt() and spieler.baumeister.auswahl.is_empty() \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if rad_offen and (spieler.traegt_teil or spieler.tot or spieler.sitzt()):
		rad_offen = false
	var an := schiesst()
	for name_ in _summen:
		var summt := an and name_ == aktiv
		if summt != _summen[name_].playing:
			_summen[name_].playing = summt
	if not an:
		ziel = null
		return
	var neues := _ziel_suchen(_treffpunkt())
	if neues and neues != ziel and aktiv == "Baumstrahl":
		neues.modell_wechseln()
	ziel = neues
	if ziel:
		ziel.zurueckdrehen(delta)
	_strahl.zeichen(ziel, spieler.gelaende, delta)


## Der Strahl hängt am Gerät in der Hand. Wie weit er reicht, wird in jedem Bild neu gerechnet, nicht nur im Takt der Physik.
func _process(_delta: float) -> void:
	if schiesst():
		_strahl.ziehen(_treffpunkt(), spieler.kamera.global_position)
	else:
		_strahl.aus()


func _treffpunkt() -> Vector3:
	var kamera := spieler.kamera.global_transform
	var ende := kamera.origin - kamera.basis.z * REICHWEITE
	var frage := PhysicsRayQueryParameters3D.create(kamera.origin, ende, 0xFFFFFFFF, [spieler.get_rid()])
	var treffer := get_world_3d().direct_space_state.intersect_ray(frage)
	return ende if treffer.is_empty() else treffer.position


## Die nächste abgebaute oder angeschlagene Stelle an diesem Punkt, bei der der Laser wirkt.
func _ziel_suchen(punkt: Vector3) -> Rohstoff:
	if aktiv.is_empty():
		return null
	var bestes: Rohstoff = null
	var weite := TREFFER
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		if rohstoff.art != LISTE[aktiv].art or rohstoff.ist_ganz():
			continue
		var abstand := rohstoff.global_position.distance_to(punkt)
		if abstand < weite and (rohstoff.uebrig > 0.0 or not rohstoff.platz_belegt()):
			weite = abstand
			bestes = rohstoff
	return bestes


func freischalten(name_: String) -> bool:
	if freigeschaltet.has(name_) or not spieler.inventar.bezahlen(LISTE[name_].freischalten):
		return false
	freigeschaltet.append(name_)
	Klang.spielen("kaufen")
	return true


## Baut einen freigeschalteten Laser. Er steckt danach gleich im Gerät.
func herstellen(name_: String) -> bool:
	if not hat_geraet() or not freigeschaltet.has(name_) or hergestellt.has(name_) or not spieler.inventar.bezahlen(LISTE[name_].kosten):
		return false
	hergestellt.append(name_)
	waehlen(name_)
	Klang.spielen("kaufen")
	return true


func geraet_herstellen() -> bool:
	if hat_geraet() or not spieler.inventar.bezahlen(GERAET_KOSTEN):
		return false
	spieler.inventar.werkzeug_geben(GERAET)
	Klang.spielen("kaufen")
	return true


func daten() -> Dictionary:
	return {"freigeschaltet": freigeschaltet, "hergestellt": hergestellt, "aktiv": aktiv}


func laden(neu: Dictionary) -> void:
	freigeschaltet.assign(neu.get("freigeschaltet", []))
	hergestellt.assign(neu.get("hergestellt", []))
	aktiv = neu.get("aktiv", "")
	geaendert.emit()
