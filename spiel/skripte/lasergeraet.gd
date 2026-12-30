class_name Lasergeraet
extends Node3D
## Das Lasergerät, wie man es in der Hand hält. Alles Leuchtende daran hat die Farbe des gewählten Lasers, und auf dem kleinen
## Bildschirm hinten steht sein Zeichen. An der Mündung hängt der Strahl. So bleibt er auch beim schnellsten Drehen an der Waffe.

## Die Linse vorn in der Düse (werkzeuge/geraete.py). Dort beginnt der Strahl.
const MUENDUNG := Vector3(0, 0.188, -0.212)
const SCHIRM := Vector3(0, 0.27, 0.082)
const SCHIRM_NEIGUNG := deg_to_rad(-35.0)
const SCHIRM_GROESSE := Vector2(0.054, 0.042)
## So schnell fließt die Energie durch die Röhren: in Ruhe und solange der Strahl an ist, in Metern pro Sekunde.
const FLUSS := Vector2(0.012, 0.3)

var strahl := Laserstrahl.new()

var _netz := MeshInstance3D.new()
var _stoffe: Array[ShaderMaterial] = []
var _kraft: float = 0.0
var _geflossen: float = 0.0


func _init() -> void:
	_netz.mesh = Modelle.netz("lasergeraet")
	var schirm := MeshInstance3D.new()
	var flaeche := QuadMesh.new()
	flaeche.size = SCHIRM_GROESSE
	schirm.mesh = flaeche
	schirm.basis = Basis(Vector3.RIGHT, SCHIRM_NEIGUNG)
	# Knapp vor dem Gehäuse, damit nichts flackert
	schirm.position = SCHIRM + schirm.basis.z * 0.0056
	var bild := ShaderMaterial.new()
	bild.shader = preload("res://shader/laserschirm.gdshader")
	bild.set_shader_parameter("format", SCHIRM_GROESSE.x / SCHIRM_GROESSE.y)
	schirm.material_override = bild
	_stoffe.append(bild)
	for teil: MeshInstance3D in [_netz, schirm]:
		teil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(teil)
	# Eigene Kopien, damit zwei Geräte verschiedene Farben haben können, zum Beispiel auf den Vorschaubildern.
	for i in _netz.mesh.get_surface_count():
		var stoff: ShaderMaterial = _netz.mesh.surface_get_material(i).duplicate()
		_netz.set_surface_override_material(i, stoff)
		_stoffe.append(stoff)
	strahl.position = MUENDUNG
	add_child(strahl)
	zeigen("")


## Stellt das Gerät auf diesen Laser ein. Ein leerer Name heißt: Es steckt keiner darin.
func zeigen(laser: String) -> void:
	var licht := als_licht(Laser.farbe_von(laser))
	for stoff in _stoffe:
		# laserfarbe leuchtet selbst, schirmfarbe ist der Schein davon auf dem Gehäuse.
		stoff.set_shader_parameter("laserfarbe", licht)
		stoff.set_shader_parameter("schirmfarbe", licht)
	_stoffe[0].set_shader_parameter("zeichen", Laser.LISTE[laser].bild if Laser.LISTE.has(laser) else null)
	strahl.einstellen(laser)


## Solange der Strahl an ist, leuchtet alles heller, und die Energie fließt schnell zur Düse.
func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_kraft = move_toward(_kraft, 1.0 if strahl.visible else 0.0, delta * 6.0)
	_geflossen = fmod(_geflossen + lerpf(FLUSS.x, FLUSS.y, _kraft) * delta, 10.0)
	_netz.set_instance_shader_parameter("schirme_an", lerpf(0.7, 1.6, _kraft))
	for stoff in _stoffe:
		stoff.set_shader_parameter("kraft", _kraft)
		stoff.set_shader_parameter("geflossen", _geflossen)


## Eine Farbe so, wie die Grafikkarte mit Licht rechnet.
static func als_licht(farbe: Color) -> Vector3:
	var licht := farbe.srgb_to_linear()
	return Vector3(licht.r, licht.g, licht.b)
