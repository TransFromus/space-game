class_name Modelle
## Holt das Netz aus einer Modelldatei in res://modelle/. Jedes Netz wird nur einmal geladen.

static var _netze: Dictionary[String, Mesh] = {}
static var _formen: Dictionary[Mesh, Shape3D] = {}
static var _dicken: Dictionary[Mesh, float] = {}


static func netz(name: String) -> Mesh:
	if not _netze.has(name):
		var szene: Node = load("res://modelle/%s.glb" % name).instantiate()
		_netze[name] = (szene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		szene.free()
	return _netze[name]


## Eine Kollisionsform, die sich wie eine straffe Hülle um das Netz legt.
static func form(netz_: Mesh) -> Shape3D:
	if not _formen.has(netz_):
		_formen[netz_] = netz_.create_convex_shape()
	return _formen[netz_]


## Wie dick ein Baum oder Baumstumpf kurz über dem Boden ist.
static func dicke_unten(netz_: Mesh) -> float:
	if not _dicken.has(netz_):
		var weite := 0.05
		for punkt in netz_.get_faces():
			if punkt.y < 0.2:
				weite = maxf(weite, Vector2(punkt.x, punkt.z).length())
		_dicken[netz_] = weite * 2.0
	return _dicken[netz_]


## Macht Feuer (lampen) und Bildschirme eines Geräts heller oder dunkler. 0 ist aus, 1 ist normal.
static func beleuchten(ziel: Node, lampen: float, schirme: float) -> void:
	for bild: GeometryInstance3D in ziel.find_children("*", "GeometryInstance3D", true, false):
		bild.set_instance_shader_parameter("lampen_an", lampen)
		bild.set_instance_shader_parameter("schirme_an", schirme)
