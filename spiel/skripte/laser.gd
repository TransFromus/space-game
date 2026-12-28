class_name Laser
extends Node3D
## Das Lasergerät und seine Laser. Das Gerät allein kann nichts. Laser schaltet man an der Werkbank frei und baut sie dort.
## Mit gehaltenem Mausrad wählt man im Laser-Rad aus, welcher Laser im Gerät steckt. Die rechte Maustaste schaltet ihn ein.

signal geaendert

const GERAET := "Lasergerät"
const REICHWEITE := 12.0
## So nah muss der Strahl an der Mitte der Stelle sein, in Metern.
const TREFFER := 1.6

## art ist der Rohstoff, bei dem der Laser wirkt.
const LISTE: Dictionary[String, Dictionary] = {
	"Chronostrahl": {
		"art": "Stein", "farbe": Color(0.35, 0.85, 1.0), "text": "Dreht bei abgebauten Steinen die Zeit zurück.",
		"freischalten": {"Stein": 60, "Eisen": 30}, "kosten": {"Stein": 40, "Eisen": 20},
	},
	"Baumstrahl": {
		"art": "Holz", "farbe": Color(0.45, 1.0, 0.4), "text": "Lässt auf einem Baumstumpf wieder einen Baum wachsen.",
		"freischalten": {"Holz": 60, "Eisen": 30}, "kosten": {"Holz": 40, "Eisen": 20},
	},
}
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

var _strahl := MeshInstance3D.new()
var _farbe := StandardMaterial3D.new()
var _summen: AudioStreamPlayer

@onready var spieler: Spieler = owner


func _ready() -> void:
	var form := CylinderMesh.new()
	form.top_radius = 0.022
	form.bottom_radius = 0.022
	form.height = 1.0
	form.radial_segments = 6
	form.material = _farbe
	_farbe.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_farbe.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_strahl.mesh = form
	_strahl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_strahl.top_level = true
	_strahl.visible = false
	_strahl.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_strahl)
	_summen = Klang.dauerton("reinigung")
	_summen.pitch_scale = 2.2
	_summen.volume_linear = 0.35
	add_child(_summen)


func hat_geraet() -> bool:
	return spieler.inventar.werkzeuge.has(GERAET)


func farbe() -> Color:
	return LISTE[aktiv].farbe if LISTE.has(aktiv) else Color(1.0, 0.45, 0.4)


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
	if event.is_action_pressed("laserrad") and not spieler.traegt_teil and not spieler.tot \
			and spieler.fahrzeug == null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rad_offen = true
		zeiger = Vector2.ZERO


## Die rechte Maustaste, wenn man mit dem Lasergerät in der Hand kein Gerät ansieht. Das entscheidet baumeister.gd.
func einschalten() -> void:
	_eingeschaltet = spieler.hotbar.aktuelles() == GERAET


func schiesst() -> bool:
	_eingeschaltet = _eingeschaltet and Input.is_action_pressed("abbrechen")
	return _eingeschaltet and spieler.hotbar.aktuelles() == GERAET and not spieler.traegt_teil and not spieler.tot \
			and not rad_offen and spieler.fahrzeug == null and spieler.baumeister.auswahl.is_empty() \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if rad_offen and (spieler.traegt_teil or spieler.tot or spieler.fahrzeug):
		rad_offen = false
	var an := schiesst()
	_strahl.visible = an
	if an != _summen.playing:
		_summen.playing = an
	if not an:
		ziel = null
		return
	var punkt := _treffpunkt()
	_strahl_ziehen(punkt)
	var neues := _ziel_suchen(punkt)
	if neues and neues != ziel and aktiv == "Baumstrahl":
		neues.modell_wechseln()
	ziel = neues
	if ziel:
		ziel.zurueckdrehen(delta)


func _treffpunkt() -> Vector3:
	var kamera := spieler.kamera.global_transform
	var ende := kamera.origin - kamera.basis.z * REICHWEITE
	var frage := PhysicsRayQueryParameters3D.create(kamera.origin, ende, 0xFFFFFFFF, [spieler.get_rid()])
	var treffer := get_world_3d().direct_space_state.intersect_ray(frage)
	return ende if treffer.is_empty() else treffer.position


func _strahl_ziehen(punkt: Vector3) -> void:
	var start := spieler.kamera.global_transform * Vector3(0.3, -0.2, -0.75)
	var weg := punkt - start
	if weg.length() < 0.05:
		return
	var y := weg.normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT).normalized()
	_strahl.global_transform = Transform3D(Basis(x, y * weg.length(), x.cross(y)), (start + punkt) / 2.0)
	_farbe.albedo_color = Color(farbe(), 0.75 + 0.2 * sin(Time.get_ticks_msec() * 0.03))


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
