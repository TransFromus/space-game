class_name Modelle
## Holt das Netz aus einer Modelldatei in res://modelle/. Jedes Netz wird nur einmal geladen.

static var _netze: Dictionary[String, Mesh] = {}
static var _formen: Dictionary[Mesh, Shape3D] = {}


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
