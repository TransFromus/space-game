class_name Bewuchs
extends Node3D
## Gras, Blumen, Büsche und Pilze. Reine Dekoration ohne Kollision.
## Alles steckt in MultiMeshes: Ein MultiMesh zeichnet tausende gleiche Modelle auf einmal.

## Kantenlänge einer Kachel in Metern. Nur Kacheln in der Nähe werden gezeichnet.
const KACHEL := 20.0
const GRAS_JE_KACHEL := 900
const GRAS_SICHTWEITE := 55.0

## Modell, Versuche pro Kachel, Sichtweite und wo es wächst.
const PFLANZEN: Array[Dictionary] = [
	{"modell": "busch_a", "anzahl": 5, "sicht": 130.0, "wo": "wald"},
	{"modell": "busch_b", "anzahl": 4, "sicht": 130.0, "wo": "ueberall"},
	{"modell": "farn", "anzahl": 12, "sicht": 90.0, "wo": "wald"},
	{"modell": "pilz_rot", "anzahl": 2, "sicht": 50.0, "wo": "wald"},
	{"modell": "pilz_braun", "anzahl": 3, "sicht": 50.0, "wo": "wald"},
	{"modell": "stumpf", "anzahl": 1, "sicht": 130.0, "wo": "wald"},
	{"modell": "blume_rot", "anzahl": 5, "sicht": 60.0, "wo": "wiese"},
	{"modell": "blume_gelb", "anzahl": 9, "sicht": 60.0, "wo": "wiese"},
	{"modell": "blume_lila", "anzahl": 5, "sicht": 60.0, "wo": "wiese"},
	{"modell": "schilf", "anzahl": 30, "sicht": 110.0, "wo": "ufer"},
]

var _zufall := RandomNumberGenerator.new()
var _gelaende: Gelaende
var _gras: ArrayMesh
var _gras_material := ShaderMaterial.new()


func pflanzen(gelaende: Gelaende) -> void:
	_gelaende = gelaende
	_zufall.seed = gelaende.startzahl
	_gras_material.shader = preload("res://shader/gras.gdshader")
	_gras_material.set_shader_parameter("sichtweite", GRAS_SICHTWEITE)
	_gras = _grasbueschel()
	var netze: Dictionary[String, Mesh] = {}
	for pflanze in PFLANZEN:
		netze[pflanze.modell] = Modelle.netz(pflanze.modell)
	var halb := int(Gelaende.BREITE / KACHEL / 2.0)
	for x in range(-halb, halb):
		for z in range(-halb, halb):
			var mitte := Vector3((x + 0.5) * KACHEL, 0, (z + 0.5) * KACHEL)
			mitte.y = maxf(gelaende.hoehe(mitte.x, mitte.z), 0.0)
			_gras_kachel(mitte)
			for pflanze in PFLANZEN:
				_pflanzen_kachel(mitte, pflanze, netze[pflanze.modell])


func _gras_kachel(mitte: Vector3) -> void:
	var lagen: Array[Transform3D] = []
	var farben: Array[Color] = []
	for i in GRAS_JE_KACHEL:
		var ort := _zufallsort(mitte)
		var wald := _gelaende.walddichte(ort.x, ort.z)
		if ort.y < 1.0 or ort.y > 19.0 or _zufall.randf() < wald * 0.75 or _gelaende.steigung(ort.x, ort.z) > 0.6:
			continue
		var hoch := _zufall.randf_range(0.6, 1.25)
		var breit := _zufall.randf_range(0.8, 1.3)
		var drehung := Basis(Vector3.UP, _zufall.randf() * TAU).scaled(Vector3(breit, hoch, breit))
		lagen.append(Transform3D(drehung, ort - mitte))
		var farbe := Color(0.40, 0.58, 0.23).lerp(Color(0.60, 0.65, 0.30), _zufall.randf() * 0.6)
		farben.append(farbe.lerp(Color(0.28, 0.40, 0.18), wald).srgb_to_linear())
	_multimesh(mitte, _gras, lagen, farben, GRAS_SICHTWEITE + KACHEL)


func _pflanzen_kachel(mitte: Vector3, pflanze: Dictionary, netz: Mesh) -> void:
	var lagen: Array[Transform3D] = []
	for i in pflanze.anzahl:
		var ort := _zufallsort(mitte)
		if not _waechst_hier(pflanze.wo, ort):
			continue
		var groesse := _zufall.randf_range(0.75, 1.35)
		lagen.append(Transform3D(Basis(Vector3.UP, _zufall.randf() * TAU).scaled(Vector3.ONE * groesse), ort - mitte))
	_multimesh(mitte, netz, lagen, [], pflanze.sicht)


func _waechst_hier(wo: String, ort: Vector3) -> bool:
	if wo == "ufer":
		return ort.y > -0.35 and ort.y < 0.25 and Vector2(ort.x, ort.z).length() < 140.0
	if ort.y < 1.3 or ort.y > 17.0 or _gelaende.steigung(ort.x, ort.z) > 0.55 or Vector2(ort.x, ort.z).length() < 7.0:
		return false
	var wald := _gelaende.walddichte(ort.x, ort.z)
	match wo:
		"wald": return wald > 0.5
		"wiese": return wald < 0.2
	return _zufall.randf() < 0.4


func _zufallsort(mitte: Vector3) -> Vector3:
	var halb := KACHEL / 2.0
	var ort := mitte + Vector3(_zufall.randf_range(-halb, halb), 0, _zufall.randf_range(-halb, halb))
	return _gelaende.auf_boden(ort)


func _multimesh(mitte: Vector3, netz: Mesh, lagen: Array[Transform3D], farben: Array[Color], sicht: float) -> void:
	if lagen.is_empty():
		return
	var viele := MultiMesh.new()
	viele.transform_format = MultiMesh.TRANSFORM_3D
	viele.use_colors = not farben.is_empty()
	viele.mesh = netz
	viele.instance_count = lagen.size()
	for i in lagen.size():
		viele.set_instance_transform(i, lagen[i])
		if viele.use_colors:
			viele.set_instance_color(i, farben[i])
	var knoten := MultiMeshInstance3D.new()
	knoten.multimesh = viele
	knoten.position = mitte
	knoten.visibility_range_end = sicht
	if netz == _gras:
		knoten.material_override = _gras_material
		knoten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(knoten)


## Ein Büschel aus fünf spitzen Halmen. Jeder Halm ist ein einziges Dreieck.
func _grasbueschel() -> ArrayMesh:
	var punkte := PackedVector3Array()
	var uv := PackedVector2Array()
	var normalen := PackedVector3Array()
	for i in 5:
		var winkel := i * TAU / 5.0 + 0.4 * (i % 2)
		var fuss := Vector3(cos(winkel), 0, sin(winkel)) * 0.13
		var quer := Vector3(-sin(winkel), 0, cos(winkel)) * 0.035
		var spitze := fuss * 1.9 + Vector3.UP * (0.3 + 0.05 * (i % 3))
		punkte.append_array([fuss - quer, spitze, fuss + quer])
		uv.append_array([Vector2(0, 0), Vector2(0.5, 1), Vector2(1, 0)])
		normalen.append_array([Vector3.UP, Vector3.UP, Vector3.UP])
	var felder := []
	felder.resize(Mesh.ARRAY_MAX)
	felder[Mesh.ARRAY_VERTEX] = punkte
	felder[Mesh.ARRAY_TEX_UV] = uv
	felder[Mesh.ARRAY_NORMAL] = normalen
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder)
	return netz
