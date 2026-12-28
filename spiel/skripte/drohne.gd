class_name Drohne
extends Node3D
## Sammelt von selbst: zum Rohstoff fliegen, dreimal zuschlagen, zurück zum Raumschiff, abladen.

const SCHLAGPAUSE := 1.0

## Diese Werte setzt verbesserungen.gd.
var tempo: float = 4.0
var ertrag: int = 1
var heimat: Vector3
var inventar: Inventar
var gelaende: Gelaende

var _ziel: Rohstoff
var _ladung: int = 0
var _ladung_art: String = ""
var _pause: float = 0.0


func _physics_process(delta: float) -> void:
	if _ziel:
		if _ziel.uebrig > 0:
			if _fliegen(_ziel.global_position + Vector3.UP * 2.0, delta):
				_zuschlagen(delta)
			return
		# Alles abgebaut, vielleicht auch vom Spieler: Rohstoff wieder freigeben.
		_ziel.vergeben = false
		_ziel = null
	if _fliegen(heimat, delta):
		if _ladung > 0:
			# Ist überall alles voll, wartet sie mit ihrer Ladung.
			_ladung = inventar.anliefern(_ladung_art, _ladung)
		if _ladung == 0:
			_ziel_suchen()


## Fliegt ein Stück und gibt true zurück, sobald die Drohne angekommen ist.
func _fliegen(punkt: Vector3, delta: float) -> bool:
	var flach := Vector3(punkt.x, global_position.y, punkt.z)
	if global_position.distance_to(flach) > 0.1:
		look_at(flach)
	global_position = global_position.move_toward(punkt, tempo * delta)
	# Über Hügel fliegt sie hinweg.
	global_position.y = maxf(global_position.y, gelaende.hoehe(global_position.x, global_position.z) + 1.5)
	return global_position.is_equal_approx(punkt)


func _zuschlagen(delta: float) -> void:
	_pause -= delta
	if _pause > 0.0:
		return
	_pause = SCHLAGPAUSE
	if _ziel.abbauen():
		_ladung += ertrag
		_ladung_art = _ziel.material_name()


func _vorhanden(art: String) -> int:
	return inventar.rucksack.anzahl(art) + inventar.lager.anzahl(art)


## Nimmt den nächsten freien Rohstoff der Art, von der gerade am wenigsten da ist.
func _ziel_suchen() -> void:
	var knapp: String = Planeten.rohstoffe()[0]
	for art: String in Planeten.rohstoffe():
		if _vorhanden(art) < _vorhanden(knapp):
			knapp = art
	var bester := INF
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		if rohstoff.vergeben or rohstoff.uebrig == 0:
			continue
		var weg := heimat.distance_to(rohstoff.global_position)
		if rohstoff.art != knapp:
			weg += 1000.0
		if weg < bester:
			bester = weg
			_ziel = rohstoff
	if _ziel:
		_ziel.vergeben = true
		_pause = SCHLAGPAUSE
