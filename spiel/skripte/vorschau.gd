class_name Vorschau
extends TextureRect
## Ein Bild von einem Modell. Es wird nur dann neu gezeichnet, wenn sich etwas ändert.

## Von hier schaut die Kamera auf das Modell. Werkzeuge sind flach und brauchen den Blick von vorn.
const SCHRAEG := Vector3(-0.75, 0.55, 1.0)
const VORN := Vector3(-0.15, 0.1, 1.0)

static var _umgebung: Environment

var _raum := SubViewport.new()
var _kamera := Camera3D.new()
var _ding: Node3D
var _merkmal: String = ""


## Mit neutral ist das Licht weiß statt abendlich. Das braucht man, um Farben zu vergleichen.
func _init(groesse: Vector2, neutral := false) -> void:
	custom_minimum_size = groesse
	size = groesse
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raum.size = groesse * 2.0
	_raum.own_world_3d = true
	_raum.transparent_bg = true
	_raum.msaa_3d = Viewport.MSAA_4X
	_raum.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_raum)
	if _umgebung == null:
		_umgebung = Environment.new()
		_umgebung.background_mode = Environment.BG_CLEAR_COLOR
		_umgebung.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_umgebung.ambient_light_color = Color(0.98, 0.88, 0.87)
		_umgebung.ambient_light_energy = 0.95
	_kamera.environment = _umgebung
	if neutral:
		_kamera.environment = _umgebung.duplicate()
		_kamera.environment.ambient_light_color = Color(0.93, 0.95, 1.0)
	_kamera.fov = 30.0
	# Sonst gleitet sie von der Lage des vorigen Bildes in die neue.
	_kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_raum.add_child(_kamera)
	var sonne := DirectionalLight3D.new()
	sonne.basis = Basis.looking_at(Vector3(0.6, -1.0, -0.8))
	sonne.light_color = Color(1.0, 0.86, 0.72)
	sonne.light_energy = 1.2
	if neutral:
		# Von vorn, denn die Figur schaut nach -z.
		sonne.basis = Basis.looking_at(Vector3(0.55, -0.8, 1.0))
		sonne.light_color = Color(1.0, 0.98, 0.95)
		sonne.light_energy = 0.9
	_raum.add_child(sonne)
	texture = _raum.get_texture()


## Baut das Modell nur, wenn das Merkmal anders ist als beim letzten Mal.
## Ohne rahmen passt das ganze Modell genau ins Bild, sonst dieser Kasten.
func zeigen(merkmal: String, bauen: Callable, blick := SCHRAEG, rahmen := AABB()) -> void:
	if merkmal == _merkmal:
		return
	_merkmal = merkmal
	if _ding:
		_ding.free()
		_ding = null
	if not merkmal.is_empty():
		_ding = bauen.call()
		_ding.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_raum.add_child(_ding)
		var kasten := rahmen if rahmen.has_volume() else _huelle(_ding, Transform3D.IDENTITY)
		var weite := kasten.size.length() / 2.0 / tan(deg_to_rad(_kamera.fov / 2.0)) * 0.95
		_kamera.position = kasten.get_center() + blick.normalized() * weite
		_kamera.basis = Basis.looking_at(-blick)
	_raum.render_target_update_mode = SubViewport.UPDATE_ONCE


## Dreht das Modell um die Hochachse. Die Kamera bleibt, wo sie ist.
func drehen(winkel: float) -> void:
	if _ding:
		_ding.rotation.y = winkel
		_raum.render_target_update_mode = SubViewport.UPDATE_ONCE


## Der Platz, den alle sichtbaren Teile zusammen brauchen.
func _huelle(knoten: Node3D, lage: Transform3D) -> AABB:
	var ergebnis := AABB()
	if not knoten.visible:
		return ergebnis
	lage *= knoten.transform
	if knoten is MeshInstance3D and knoten.mesh:
		ergebnis = lage * knoten.mesh.get_aabb()
	for kind in knoten.get_children():
		if kind is Node3D:
			var seins := _huelle(kind, lage)
			if seins.has_surface():
				ergebnis = ergebnis.merge(seins) if ergebnis.has_surface() else seins
	return ergebnis
