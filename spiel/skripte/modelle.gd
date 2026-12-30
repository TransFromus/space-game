class_name Modelle
## Holt das Netz aus einer Modelldatei in res://modelle/. Jedes Netz wird nur einmal geladen.

## Pflanzen und Steine haben mehrere Feinheitsstufen. Je größer die Zahl, desto weiter weg wechselt das Spiel zur nächsten:
## Eine Stufe gilt, sobald so viele Meter am Modell im Bild kleiner als ein Bildpunkt sind.
const STUFENWEITEN: Array[float] = [0.026, 0.09]

static var _netze: Dictionary[String, Mesh] = {}
static var _formen: Dictionary[Mesh, Shape3D] = {}
static var _dicken: Dictionary[Mesh, float] = {}
static var _hoehen: Dictionary[Mesh, float] = {}


static func netz(name: String) -> Mesh:
	if not _netze.has(name):
		var szene: Node = load("res://modelle/%s.glb" % name).instantiate()
		_netze[name] = _stufen_verbinden((szene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh)
		szene.free()
	return _netze[name]


## Modelle aus werkzeuge/natur.py enthalten jede Feinheitsstufe als eigene Fläche. Daraus wird ein einziges Netz,
## das in der Ferne von selbst gröber wird. Alle anderen Modelle bleiben, wie sie sind.
static func _stufen_verbinden(netz_: Mesh) -> Mesh:
	var stoff := netz_.surface_get_material(0)
	if netz_.get_surface_count() == 1 or netz_.surface_get_material(1) != stoff:
		return netz_
	var felder := netz_.surface_get_arrays(0)
	# Tangenten braucht nur eine Oberfläche mit Reliefbild.
	felder[Mesh.ARRAY_TANGENT] = null
	var stufen := {}
	for stufe in range(1, netz_.get_surface_count()):
		var dazu := netz_.surface_get_arrays(stufe)
		var bisher: int = (felder[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		for art: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
			felder[art] = felder[art] + dazu[art]
		var ecken: PackedInt32Array = dazu[Mesh.ARRAY_INDEX]
		for i in ecken.size():
			ecken[i] += bisher
		stufen[STUFENWEITEN[stufe - 1]] = ecken
	var fertig := ArrayMesh.new()
	fertig.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder, [], stufen)
	fertig.surface_set_material(0, stoff)
	return fertig


## Eine Kollisionsform, die sich wie eine straffe Hülle um das Netz legt.
static func form(netz_: Mesh) -> Shape3D:
	if not _formen.has(netz_):
		_formen[netz_] = netz_.create_convex_shape()
	return _formen[netz_]


## Wie dick ein Baum oder Baumstumpf kurz über dem Boden ist. Zweige, die bis zum Boden hängen, zählen nicht mit.
static func dicke_unten(netz_: Mesh) -> float:
	if not _dicken.has(netz_):
		var weite := 0.05
		var felder := netz_.surface_get_arrays(0)
		var punkte: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
		# UV.y ist bei Holz 0 und bei Nadeln und Blättern größer (werkzeuge/natur.py).
		var uv: PackedVector2Array = felder[Mesh.ARRAY_TEX_UV]
		for i in punkte.size():
			if punkte[i].y < 0.2 and uv[i].y < 0.05:
				weite = maxf(weite, Vector2(punkte[i].x, punkte[i].z).length())
		_dicken[netz_] = weite * 2.0
	return _dicken[netz_]


## Wie hoch ein Baumstumpf in seiner Mitte ist. Dort wächst die Knospe.
static func hoehe_mitte(netz_: Mesh) -> float:
	if not _hoehen.has(netz_):
		var punkte: PackedVector3Array = netz_.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var naechste := punkte[0]
		for punkt in punkte:
			if punkt.y > 0.1 and Vector2(punkt.x, punkt.z).length() < Vector2(naechste.x, naechste.z).length():
				naechste = punkt
		_hoehen[netz_] = naechste.y
	return _hoehen[netz_]


## Macht Feuer (lampen) und Bildschirme eines Geräts heller oder dunkler. 0 ist aus, 1 ist normal.
static func beleuchten(ziel: Node, lampen: float, schirme: float) -> void:
	for bild: GeometryInstance3D in ziel.find_children("*", "GeometryInstance3D", true, false):
		bild.set_instance_shader_parameter("lampen_an", lampen)
		bild.set_instance_shader_parameter("schirme_an", schirme)
