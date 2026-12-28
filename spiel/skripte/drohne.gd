class_name Drohne
extends Node3D
## Die Drohne einer Station: zum Rohstoff fliegen, abbauen, zurück zur Station, abladen.

const SCHLAGPAUSE := 1.0
## Mit so vielen Schlägen ist ein ganzer Baum oder Stein abgebaut.
const SCHLAEGE := 5
## Hier landet sie, von der Mitte der Station aus gesehen.
const LANDEPLATZ := Vector3(0, 0.215, 0.28)
## Hat sie nichts gefunden, sucht sie erst nach so vielen Sekunden wieder.
const SUCHPAUSE := 1.0

## Diese Werte setzt drohnenstation.gd.
var station: Drohnenstation
var tempo: float = 4.0
var ertrag: int = 5
var wartet_auf_platz: bool = false

var _ziel: Rohstoff
var _ladung: int = 0
var _ladung_art: String = ""
var _pause: float = 0.0
var _summen: AudioStreamPlayer3D


func _ready() -> void:
	# Sie fliegt frei herum und nicht mit der Station mit.
	top_level = true
	global_position = _heimat()
	_summen = Klang.dauerton_im_raum("drohne", 25.0)
	add_child(_summen)


func _exit_tree() -> void:
	_loslassen()


func _heimat() -> Vector3:
	return station.global_transform * LANDEPLATZ


func _physics_process(delta: float) -> void:
	# Ohne Strom und auf ihrem Platz ist sie still.
	var fliegt := not global_position.is_equal_approx(_heimat())
	if fliegt != _summen.playing:
		_summen.playing = fliegt
	if not station.hat_saft():
		_loslassen()
		if _fliegen(_heimat(), delta):
			_abladen()
		return
	if _ziel:
		station.verbrauchen(delta)
		if _ziel.uebrig > 0.0 and station.sammelt in ["", _ziel.art]:
			if _fliegen(_ziel.global_position + Vector3.UP * 2.0, delta):
				_zuschlagen(delta)
			return
		# Alles abgebaut, vielleicht auch vom Spieler: Rohstoff wieder freigeben.
		_loslassen()
	if _fliegen(_heimat(), delta):
		_abladen()
		# Bei vollem Speicher wartet sie, bis jemand etwas herausnimmt.
		wartet_auf_platz = _ladung > 0 or not station.hat_platz()
		_pause -= delta
		if not wartet_auf_platz and _pause <= 0.0:
			_ziel_suchen()


func _loslassen() -> void:
	if is_instance_valid(_ziel):
		_ziel.vergeben = false
	_ziel = null


func _abladen() -> void:
	if _ladung > 0:
		_ladung = station.speicher.hineinlegen(_ladung_art, _ladung)


## Fliegt ein Stück und gibt true zurück, sobald die Drohne angekommen ist.
func _fliegen(punkt: Vector3, delta: float) -> bool:
	if global_position.is_equal_approx(punkt):
		return true
	var flach := Vector3(punkt.x, global_position.y, punkt.z)
	if global_position.distance_to(flach) > 0.1:
		look_at(flach)
	global_position = global_position.move_toward(punkt, tempo * delta)
	# Über Hügel fliegt sie hinweg. Nur über der Station darf sie tiefer sinken.
	var weg := Vector2(global_position.x - _heimat().x, global_position.z - _heimat().z).length()
	var gelaende := station.spieler.gelaende
	var mindestens := gelaende.hoehe(global_position.x, global_position.z) + 1.5
	if weg > 0.05:
		global_position.y = maxf(global_position.y, lerpf(_heimat().y, mindestens, clampf(weg / 2.0, 0.0, 1.0)))
	return global_position.is_equal_approx(punkt)


func _zuschlagen(delta: float) -> void:
	_pause -= delta
	if _pause > 0.0:
		return
	_pause = SCHLAGPAUSE
	_ladung += _ziel.abbauen(1.0 / SCHLAEGE, ertrag)
	_ladung_art = _ziel.material_name()


## Was sie gerade holt, oder ein leerer Text.
func holt() -> String:
	return _ziel.art if _ziel else _ladung_art if _ladung > 0 else ""


## Wählt den freien Rohstoff, der sich am meisten lohnt: Er liegt nah, und der Spieler hat wenig davon.
## Ein Meter Weg zählt so viel wie ein Stück Vorrat. In Höhlen fliegt sie nicht.
func _ziel_suchen() -> void:
	_pause = SUCHPAUSE
	var vorrat: Dictionary[String, int] = {}
	for art: String in Planeten.rohstoffe():
		vorrat[art] = station.vorrat(art)
	var bester := INF
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		if rohstoff.vergeben or rohstoff.hoehle or not rohstoff.ist_ganz() or not station.will(rohstoff):
			continue
		var wert := station.global_position.distance_to(rohstoff.global_position) + vorrat[rohstoff.art]
		if wert < bester:
			bester = wert
			_ziel = rohstoff
	if _ziel:
		_ziel.vergeben = true
		_pause = SCHLAGPAUSE
