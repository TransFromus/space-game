class_name Schiffsschirm
extends MeshInstance3D
## Ein Bildschirm im Schiff. Was darauf zu sehen ist, malt ein Blatt, also ein Control mit _draw().
## Gerechnet wird das Bild nur, wenn das Blatt neu() aufruft. So kosten viele Bildschirme fast nichts.
## Der Bildschirm leuchtet selbst, das Licht im Raum ändert ihn nicht.

## So viele Bildpunkte hat das Blatt je Meter, und so viel feiner wird es gerechnet.
const PUNKTE := 800.0
const FEINHEIT := 1.6

var blatt: Control
## Wie hell er ist, von 0 bis 1.
var helligkeit: float = 1.0:
	set(neu):
		helligkeit = neu
		_stoff.albedo_color = Color(neu, neu, neu)

var _bild := SubViewport.new()
var _stoff := StandardMaterial3D.new()


## Auf einen flachen Bildschirm im Pult schaut man schräg. gestreckt macht die Schrift dort höher, damit sie vom Sitz aus
## richtig aussieht.
func _init(groesse: Vector2, blatt_: Control, gestreckt: float = 1.0, rund: bool = false) -> void:
	blatt = blatt_
	if rund:
		mesh = _kreis(groesse.x / 2.0)
	else:
		mesh = QuadMesh.new()
		(mesh as QuadMesh).size = groesse
	layers = Innenraum.EBENE
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_stoff.disable_fog = true
	_stoff.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material_override = _stoff
	blatt.size = groesse * Vector2(1.0, 1.0 / gestreckt) * PUNKTE
	_bild.disable_3d = true
	_bild.gui_disable_input = true
	_bild.size = Vector2i(groesse * PUNKTE * FEINHEIT)
	_bild.size_2d_override = Vector2i(blatt.size)
	_bild.size_2d_override_stretch = true
	_bild.render_target_update_mode = SubViewport.UPDATE_ONCE
	_bild.add_child(blatt)
	add_child(_bild)


func _ready() -> void:
	_stoff.albedo_texture = _bild.get_texture()


## Eine runde Scheibe, sie zeigt nach +z wie ein QuadMesh.
static func _kreis(radius: float) -> ArrayMesh:
	var bau := SurfaceTool.new()
	bau.begin(Mesh.PRIMITIVE_TRIANGLES)
	bau.set_normal(Vector3.BACK)
	const TEILE := 48
	for i in TEILE:
		for ecke: Vector2 in [Vector2.ZERO, Vector2.from_angle(-TAU * i / TEILE), Vector2.from_angle(-TAU * (i + 1) / TEILE)]:
			bau.set_uv(Vector2(0.5 + ecke.x / 2.0, 0.5 - ecke.y / 2.0))
			bau.add_vertex(Vector3(ecke.x, ecke.y, 0.0) * radius)
	return bau.commit()


## Das Blatt hat sich geändert.
func neu() -> void:
	blatt.queue_redraw()
	_bild.render_target_update_mode = SubViewport.UPDATE_ONCE
