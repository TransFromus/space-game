class_name Wegpunkte
extends Node3D
## Die Wegpunkte des Spielers. Gesetzt, umbenannt und entfernt werden sie auf der Karte (kartenfenster.gd).
## Der angeklickte steht als Lichtsäule mit Namen in der Welt und als Zeichen auf dem Kompass (kompass.gd).

signal geaendert

const HOECHSTENS := 12
const LAENGSTER_NAME := 20
## So nah am Wegpunkt verschwindet die Säule, damit sie nicht im Weg steht (Meter).
const DA := 4.0
## Oben an der Säule schwebt das Zeichen mit dem Namen.
const HOEHE := 26.0

## Jeder Wegpunkt ist ein Dictionary mit name und ort.
var liste: Array[Dictionary] = []
## Die Nummer des angeklickten Wegpunkts, sonst -1.
var gewaehlt: int = -1

var _saeule := MeshInstance3D.new()
var _name := Label3D.new()

@onready var spieler: Spieler = $"../Spieler"


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var form := CylinderMesh.new()
	form.top_radius = 0.2
	form.bottom_radius = 0.45
	form.height = HOEHE
	form.radial_segments = 6
	form.cap_top = false
	form.cap_bottom = false
	var stoff := ShaderMaterial.new()
	stoff.shader = preload("res://shader/wegpunkt.gdshader")
	stoff.set_shader_parameter("farbe", Farben.LUFT)
	stoff.set_shader_parameter("hoehe", HOEHE)
	_saeule.mesh = form
	_saeule.material_override = stoff
	_saeule.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_saeule.position.y = HOEHE / 2.0
	add_child(_saeule)
	# Das Schild ist immer gleich groß und auch hinter Bergen zu sehen.
	_name.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name.no_depth_test = true
	_name.fixed_size = true
	_name.pixel_size = 0.0011
	_name.font_size = 30
	_name.outline_size = 9
	_name.modulate = Farben.PAPIER
	_name.outline_modulate = Farben.TINTE_TIEF
	add_child(_name)
	_zeigen()


## Setzt einen neuen Wegpunkt und wählt ihn gleich aus. Ohne Namen heißt er nach der nächsten freien Zahl.
## Gibt false zurück, wenn schon zu viele da sind.
func setzen(ort: Vector3, name_: String = "") -> bool:
	if liste.size() >= HOECHSTENS:
		return false
	liste.append({"name": _freier_name() if name_.is_empty() else name_, "ort": ort})
	gewaehlt = liste.size() - 1
	_zeigen()
	return true


## Wegpunkt 1, Wegpunkt 2 und so weiter, immer die kleinste freie Zahl.
func _freier_name() -> String:
	var nummer := 1
	while liste.any(func(punkt: Dictionary) -> bool: return punkt.name == "Wegpunkt %d" % nummer):
		nummer += 1
	return "Wegpunkt %d" % nummer


## Ein leerer Name ändert nichts.
func umbenennen(nummer: int, neu: String) -> void:
	neu = neu.strip_edges().left(LAENGSTER_NAME)
	if not neu.is_empty():
		liste[nummer].name = neu
	_zeigen()


func entfernen(nummer: int) -> void:
	liste.remove_at(nummer)
	if gewaehlt == nummer:
		gewaehlt = -1
	elif gewaehlt > nummer:
		gewaehlt -= 1
	_zeigen()


## Wählt einen Wegpunkt aus. Noch einmal derselbe schaltet ihn wieder aus.
func waehlen(nummer: int) -> void:
	gewaehlt = -1 if nummer == gewaehlt else nummer
	_zeigen()


## Die Nummer des Wegpunkts genau an diesem Ort, sonst -1.
func bei(ort: Vector3) -> int:
	return liste.find_custom(func(punkt: Dictionary) -> bool: return punkt.ort.distance_to(ort) < 1.0)


## Der ausgewählte Wegpunkt oder ein leeres Dictionary.
func ziel() -> Dictionary:
	return liste[gewaehlt] if gewaehlt >= 0 else {}


func _zeigen() -> void:
	visible = gewaehlt >= 0
	set_process(visible)
	if visible:
		global_position = liste[gewaehlt].ort
		_process(0.0)
	geaendert.emit()


func _process(_delta: float) -> void:
	var augen := spieler.kopf.global_position
	var weit := Vector2(augen.x - global_position.x, augen.z - global_position.z).length()
	_saeule.visible = weit > DA
	_name.text = "%s\n%d m" % [liste[gewaehlt].name, roundi(weit)]
	# Von Weitem steht der Name oben an der Säule, aus der Nähe in Augenhöhe.
	_name.position.y = lerpf(2.4, HOEHE * 0.6, smoothstep(6.0, 90.0, weit))


func daten() -> Dictionary:
	return {"gewaehlt": gewaehlt, "liste": liste.map(func(punkt: Dictionary) -> Dictionary:
		return {"name": punkt.name, "ort": [punkt.ort.x, punkt.ort.y, punkt.ort.z]})}


func laden(gespeichert: Dictionary) -> void:
	liste.clear()
	for punkt: Dictionary in gespeichert.get("liste", []):
		liste.append({"name": str(punkt.name), "ort": Vector3(punkt.ort[0], punkt.ort[1], punkt.ort[2])})
	gewaehlt = clampi(int(gespeichert.get("gewaehlt", -1)), -1, liste.size() - 1)
	_zeigen()
