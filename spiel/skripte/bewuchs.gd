class_name Bewuchs
extends Node3D
## Gras, Blumen, Büsche und Pilze. Reine Dekoration ohne Kollision.
## Alles steckt in MultiMeshes: Ein MultiMesh zeichnet tausende gleiche Modelle auf einmal.

## Kantenlänge einer Kachel in Metern. Nur Kacheln in der Nähe werden gezeichnet.
const KACHEL := 20.0
const GRAS_JE_KACHEL := 600
const HALME := 9
## So weit um den Spieler herum wird bepflanzt.
const UMKREIS := 150.0

## Modell, Versuche pro Kachel, Sichtweite bei mittlerer Grafik und wo es wächst.
const PFLANZEN: Array[Dictionary] = [
	{"modell": "busch_a", "anzahl": 5, "sicht": 130.0, "wo": "wald"},
	{"modell": "busch_b", "anzahl": 4, "sicht": 130.0, "wo": "ueberall"},
	{"modell": "farn", "anzahl": 12, "sicht": 90.0, "wo": "wald"},
	{"modell": "pilz_rot", "anzahl": 2, "sicht": 50.0, "wo": "wald"},
	{"modell": "pilz_braun", "anzahl": 3, "sicht": 50.0, "wo": "wald"},
	{"modell": "stamm", "anzahl": 1, "sicht": 130.0, "wo": "wald"},
	{"modell": "blume_rot", "anzahl": 5, "sicht": 60.0, "wo": "wiese"},
	{"modell": "blume_gelb", "anzahl": 9, "sicht": 60.0, "wo": "wiese"},
	{"modell": "blume_lila", "anzahl": 5, "sicht": 60.0, "wo": "wiese"},
	{"modell": "schilf", "anzahl": 30, "sicht": 110.0, "wo": "ufer"},
	{"modell": "strandstein_a", "anzahl": 3, "sicht": 150.0, "wo": "strand"},
	{"modell": "strandstein_b", "anzahl": 4, "sicht": 150.0, "wo": "strand"},
	{"modell": "strandgras", "anzahl": 7, "sicht": 90.0, "wo": "strand"},
]

## Steine am Fuß der Felsen und vor den Höhlen: Modell und Versuche pro Kachel.
const GEROELL: Dictionary[String, int] = {"geroell_a": 26, "geroell_b": 34}
## So viele Büschel werden je Kachel am Rand der Wiese versucht, wo sie in Sand oder Fels übergeht.
const RANDGRAS_JE_KACHEL := 560

## Unter diesen Flächen wächst nichts, zum Beispiel unter Bodenplatten. Schlüssel ist die Nummer des Bauteils,
## lage und halb sagen, wo es steht und wie groß es ist, weg merkt sich, welche Pflanzen fehlen.
var _flaechen: Dictionary[int, Dictionary] = {}

var _zufall := RandomNumberGenerator.new()
## Für alles, was nur in den Übergängen wächst oder fehlt. So steht auf der Wiese jede Pflanze da, wo sie immer stand.
var _randzufall := RandomNumberGenerator.new()
var _gelaende: Gelaende
var _spieler: Node3D
var _netze: Dictionary[String, Mesh] = {}
var _reihenfolge: Array[Vector2i] = []
var _bepflanzt: Dictionary[Vector2i, bool] = {}
var _fertig_um := Vector2i.MAX
## Mitte der Kachel, bei der nur noch der Übergang fehlt. Er kommt erst im nächsten Bild dran, damit nichts ruckelt.
var _rand_fehlt := Vector3.INF
var _gras: ArrayMesh
var _gras_material := ShaderMaterial.new()


## Bereitet alles vor und bepflanzt die Umgebung des Raumschiffs. Der Rest wächst nach und nach,
## sobald der Spieler in die Nähe kommt. So startet das Spiel schneller.
func pflanzen(gelaende: Gelaende, spieler: Node3D) -> void:
	_gelaende = gelaende
	_spieler = spieler
	_gras_material.shader = preload("res://shader/gras.gdshader")
	_gras = _grasbueschel()
	for pflanze in PFLANZEN:
		_netze[pflanze.modell] = Modelle.netz(pflanze.modell)
	for modell in GEROELL:
		_netze[modell] = Modelle.netz(modell)
	# Alle Kacheln im Umkreis, die nächsten zuerst.
	var weite := ceili(UMKREIS / KACHEL)
	for x in range(-weite, weite + 1):
		for z in range(-weite, weite + 1):
			if Vector2(x, z).length() * KACHEL <= UMKREIS:
				_reihenfolge.append(Vector2i(x, z))
	Einstellungen.grafik_geaendert.connect(_sichtweiten_setzen)
	_sichtweiten_setzen()
	_reihenfolge.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.length_squared() < b.length_squared())
	while _bepflanzt.size() < 21 or _rand_fehlt.is_finite():
		_naechste_kachel()


func _process(_delta: float) -> void:
	_naechste_kachel()


## Bepflanzt die nächstgelegene Kachel, die noch leer ist. Eine pro Bild, damit nichts ruckelt.
func _naechste_kachel() -> void:
	if _rand_fehlt.is_finite():
		_uebergang_kachel(_rand_fehlt)
		_rand_fehlt = Vector3.INF
		return
	var hier := Vector2i((Vector2(_spieler.global_position.x, _spieler.global_position.z) / KACHEL).floor())
	if hier == _fertig_um:
		return
	for versatz in _reihenfolge:
		var kachel := hier + versatz
		if _bepflanzt.has(kachel):
			continue
		_bepflanzt[kachel] = true
		var mitte := Vector3((kachel.x + 0.5) * KACHEL, 0, (kachel.y + 0.5) * KACHEL)
		if maxf(absf(mitte.x), absf(mitte.z)) > Gelaende.BREITE / 2.0:
			continue
		mitte.y = maxf(_gelaende.hoehe(mitte.x, mitte.z), 0.0)
		# Jede Kachel hat ihre eigene Startzahl und sieht deshalb immer gleich aus.
		_zufall.seed = hash([kachel, _gelaende.startzahl])
		var uebergang := _hat_uebergang(mitte)
		_gras_kachel(mitte, uebergang)
		for pflanze in PFLANZEN:
			_pflanzen_kachel(mitte, pflanze, _netze[pflanze.modell])
		if uebergang:
			_rand_fehlt = mitte
		return
	_fertig_um = hier


func _gras_kachel(mitte: Vector3, uebergang: bool) -> void:
	var lagen: Array[Transform3D] = []
	var farben: Array[Color] = []
	_randzufall.seed = hash([mitte, _gelaende.startzahl])
	for i in GRAS_JE_KACHEL:
		var ort := _zufallsort(mitte)
		var wald := _gelaende.walddichte(ort.x, ort.z)
		if ort.y < 1.8 or ort.y > 24.0 or Raumschiff.im_weg(Vector2(ort.x, ort.z), -1.0) or Hoehlen.im_weg(Vector2(ort.x, ort.z), -2.0) or _zufall.randf() < wald * 0.75 or _gelaende.steigung(ort.x, ort.z) > 0.6:
			continue
		var hoch := _zufall.randf_range(0.6, 1.25)
		var breit := _zufall.randf_range(0.8, 1.3)
		var drehung := Basis(Vector3.UP, _zufall.randf() * TAU).scaled(Vector3(breit, hoch, breit))
		lagen.append(Transform3D(drehung, ort - mitte))
		var farbe := Color(0.66, 0.73, 0.46).lerp(Color(0.84, 0.78, 0.52), _zufall.randf() * 0.7)
		farben.append(farbe.lerp(Color(0.52, 0.63, 0.43), wald).srgb_to_linear())
		# Wo Kies und Fels anfangen, wird das Gras lichter.
		var belag := _gelaende.belag(ort.x, ort.z) if uebergang else Vector3.ZERO
		if _randzufall.randf() < maxf(belag.y * 1.4, smoothstep(0.15, 0.7, belag.z)):
			lagen.pop_back()
			farben.pop_back()
	_multimesh(mitte, _gras, lagen, farben, 0.0)


## Stößt in dieser Kachel irgendwo Wiese an Sand, Fels oder Kies? Auf den meisten nicht, dann ist dort nichts zu tun.
func _hat_uebergang(mitte: Vector3) -> bool:
	for x in range(-2, 3):
		for z in range(-2, 3):
			var ort := mitte + Vector3(x, 0, z) * KACHEL / 4.0
			var belag := _gelaende.belag(ort.x, ort.z)
			if (belag.x > 0.02 and _gelaende.rasterhoehe(ort.x, ort.z) > 0.2) or belag.y > 0.02 or belag.z > 0.02:
				return true
	return false


func _uebergang_kachel(mitte: Vector3) -> void:
	_randzufall.seed = hash([mitte, _gelaende.startzahl, "rand"])
	_randgras_kachel(mitte)
	for modell in GEROELL:
		_geroell_kachel(mitte, modell)


## Die Wiese hört nicht auf einmal auf: Zum Sand und zum Fels hin stehen die Büschel weiter auseinander, werden kleiner und trockener.
func _randgras_kachel(mitte: Vector3) -> void:
	var lagen: Array[Transform3D] = []
	var farben: Array[Color] = []
	for i in RANDGRAS_JE_KACHEL:
		var ort := _zufallsort(mitte, _randzufall)
		var steil := _gelaende.steigung(ort.x, ort.z)
		# Höher und flacher wächst schon das gewöhnliche Gras.
		if ort.y < 0.9 or ort.y > 24.0 or (ort.y >= 1.8 and steil <= 0.6) or steil > 1.1:
			continue
		var belag := _gelaende.belag(ort.x, ort.z)
		var dicht := (1.0 - smoothstep(0.1, 0.85, belag.x)) * (1.0 - smoothstep(0.05, 0.75, belag.y)) * (1.0 - smoothstep(0.2, 0.8, belag.z))
		if _randzufall.randf() > dicht * 0.85 or Raumschiff.im_weg(Vector2(ort.x, ort.z), -1.0) or Hoehlen.im_weg(Vector2(ort.x, ort.z), -2.0):
			continue
		var gross := lerpf(1.0, 0.62, belag.x) * _randzufall.randf_range(0.7, 1.2)
		lagen.append(Transform3D(Basis(Vector3.UP, _randzufall.randf() * TAU).scaled(Vector3(gross * 1.1, gross, gross * 1.1)), ort - mitte))
		var farbe := Color(0.68, 0.73, 0.46).lerp(Color(0.85, 0.78, 0.52), clampf(belag.x * 1.5 + _randzufall.randf() * 0.4, 0.0, 1.0))
		farben.append(farbe.srgb_to_linear())
	_multimesh(mitte, _gras, lagen, farben, 0.0)


## Kleine Steine, die vom Fels gefallen sind.
func _geroell_kachel(mitte: Vector3, modell: String) -> void:
	var lagen: Array[Transform3D] = []
	for i in GEROELL[modell]:
		var ort := _zufallsort(mitte, _randzufall)
		if ort.y < 0.1 or _randzufall.randf() > _gelaende.belag(ort.x, ort.z).z * 0.7 or Raumschiff.im_weg(Vector2(ort.x, ort.z), 1.0) \
				or Hoehlen.im_weg(Vector2(ort.x, ort.z), -1.0):
			continue
		# Auf einem Hang liegen die Steine schräg wie der Boden.
		var hoch := _gelaende.normale(ort.x, ort.z)
		var lage := Basis(Quaternion(Vector3.UP, hoch)) * Basis(Vector3.UP, _randzufall.randf() * TAU)
		lagen.append(Transform3D(lage.scaled(Vector3.ONE * _randzufall.randf_range(0.6, 1.3)), ort - mitte))
	_multimesh(mitte, _netze[modell], lagen, [], 90.0)


func _pflanzen_kachel(mitte: Vector3, pflanze: Dictionary, netz: Mesh) -> void:
	var lagen: Array[Transform3D] = []
	for i in pflanze.anzahl:
		var ort := _zufallsort(mitte)
		if not _waechst_hier(pflanze.wo, ort):
			continue
		var groesse := _zufall.randf_range(0.75, 1.35)
		var lage := Transform3D(Basis(Vector3.UP, _zufall.randf() * TAU).scaled(Vector3.ONE * groesse), ort - mitte)
		# Mitten im Sand und auf blankem Kies wachsen keine Blumen und Pilze.
		if pflanze.wo in ["wald", "wiese"] and maxf(_gelaende.belag(ort.x, ort.z).x, _gelaende.belag(ort.x, ort.z).z) > 0.6:
			continue
		lagen.append(lage)
	_multimesh(mitte, netz, lagen, [], pflanze.sicht)


func _waechst_hier(wo: String, ort: Vector3) -> bool:
	if wo == "ufer":
		return ort.y > -0.35 and ort.y < 0.25 and Vector2(ort.x, ort.z).length() < 215.0
	if wo == "strand":
		return ort.y > 0.15 and ort.y < 1.7 and not Hoehlen.im_weg(Vector2(ort.x, ort.z), 0.0)
	if ort.y < 1.3 or ort.y > 22.0 or _gelaende.steigung(ort.x, ort.z) > 0.55 or Raumschiff.im_weg(Vector2(ort.x, ort.z), 1.0) \
			or Hoehlen.im_weg(Vector2(ort.x, ort.z), -1.0) or Vector2(ort.x, ort.z).length() < 7.0:
		return false
	var wald := _gelaende.walddichte(ort.x, ort.z)
	match wo:
		"wald": return wald > 0.5
		"wiese": return wald < 0.2
	return _zufall.randf() < 0.4


func _zufallsort(mitte: Vector3, zufall: RandomNumberGenerator = _zufall) -> Vector3:
	var halb := KACHEL / 2.0
	var ort := mitte + Vector3(zufall.randf_range(-halb, halb), 0, zufall.randf_range(-halb, halb))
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
	knoten.set_meta("sicht", sicht)
	knoten.set_meta("lagen", lagen)
	# Halme ragen ein Stück zur Seite, Büsche mehr.
	knoten.set_meta("breite", 0.12 if netz == _gras else minf(netz.get_aabb().size.x * 0.4, 0.6))
	for flaeche: Dictionary in _flaechen.values():
		_ausblenden(knoten, flaeche)
	_sichtweite_setzen(knoten)
	if netz == _gras:
		knoten.material_override = _gras_material
		knoten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(knoten)


## Blendet alles aus, was in diesem Kasten wächst. ding steht mitten auf dem Boden des Kastens.
func verdecken(ding: Node3D, groesse: Vector3) -> void:
	var flaeche := {"lage": ding.global_transform.affine_inverse(), "halb": groesse / 2.0, "ort": ding.global_position, "weg": []}
	_flaechen[ding.get_instance_id()] = flaeche
	for knoten: MultiMeshInstance3D in get_children():
		_ausblenden(knoten, flaeche)


## Das Bauteil ist weg, die Pflanzen kommen zurück. Liegt dort noch ein anderes, bleiben sie verborgen.
func aufdecken(nummer: int) -> void:
	if not _flaechen.has(nummer) or not is_inside_tree():
		return
	var weg: Array = _flaechen[nummer].weg
	_flaechen.erase(nummer)
	for eintrag: Array in weg:
		var knoten: MultiMeshInstance3D = eintrag[0]
		var lage: Transform3D = knoten.get_meta("lagen")[eintrag[1]]
		if not _flaechen.values().any(func(flaeche: Dictionary) -> bool: return _liegt_darin(knoten, lage, flaeche)):
			knoten.multimesh.set_instance_transform(eintrag[1], lage)


func _ausblenden(knoten: MultiMeshInstance3D, flaeche: Dictionary) -> void:
	var weit: float = KACHEL * 0.71 + flaeche.halb.length() + 1.0
	if Vector2(knoten.position.x - flaeche.ort.x, knoten.position.z - flaeche.ort.z).length() > weit:
		return
	var lagen: Array = knoten.get_meta("lagen")
	for i in lagen.size():
		if _liegt_darin(knoten, lagen[i], flaeche):
			knoten.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), lagen[i].origin))
			flaeche.weg.append([knoten, i])


func _liegt_darin(knoten: MultiMeshInstance3D, lage: Transform3D, flaeche: Dictionary) -> bool:
	var ort: Vector3 = flaeche.lage * (knoten.position + lage.origin)
	var rand: float = knoten.get_meta("breite") * lage.basis.x.length()
	return absf(ort.x) < flaeche.halb.x + rand and absf(ort.z) < flaeche.halb.z + rand and ort.y > -3.0 and ort.y < flaeche.halb.y * 2.0


## Wie weit man Gras und Pflanzen sieht, hängt von der Grafikstufe ab.
func _sichtweiten_setzen() -> void:
	_gras_material.set_shader_parameter("sichtweite", Grafik.werte().gras)
	for knoten in get_children():
		_sichtweite_setzen(knoten)


func _sichtweite_setzen(knoten: MultiMeshInstance3D) -> void:
	var ist_gras := knoten.multimesh.mesh == _gras
	knoten.visibility_range_end = Grafik.werte().gras + KACHEL if ist_gras else knoten.get_meta("sicht") * Grafik.werte().pflanzen


## Ein Büschel aus schmalen, gebogenen Halmen. In der Ferne genügen fünf einfache Dreiecke.
func _grasbueschel() -> ArrayMesh:
	var punkte := PackedVector3Array()
	var uv := PackedVector2Array()
	var normalen := PackedVector3Array()
	var ecken: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array()]
	for i in HALME:
		var winkel := i * 2.4
		var aussen := Vector3(cos(winkel), 0, sin(winkel))
		var fuss := aussen * (0.03 + 0.065 * sqrt(i))
		var hoch := 0.40 - 0.03 * (i * 3 % HALME)
		for grob in 2:
			if grob == 1 and i >= 5:
				continue
			var quer := Vector3(-aussen.z, 0, aussen.x) * (0.04 if grob else 0.026)
			var knick := fuss + aussen * hoch * 0.13 + Vector3.UP * hoch * 0.6
			var spitze := fuss + aussen * hoch * 0.48 + Vector3.UP * hoch
			var erste := punkte.size()
			if grob:
				punkte.append_array([fuss - quer, fuss + quer, spitze])
				uv.append_array([Vector2.ZERO, Vector2.ZERO, Vector2.DOWN])
				ecken[1].append_array([erste, erste + 1, erste + 2])
			else:
				punkte.append_array([fuss - quer, fuss + quer, knick - quer * 0.75, knick + quer * 0.75, spitze])
				uv.append_array([Vector2.ZERO, Vector2.ZERO, Vector2(0, 0.6), Vector2(0, 0.6), Vector2.DOWN])
				ecken[0].append_array([erste, erste + 1, erste + 2, erste + 1, erste + 3, erste + 2, erste + 2, erste + 3, erste + 4])
	normalen.resize(punkte.size())
	normalen.fill(Vector3.UP)
	var felder := []
	felder.resize(Mesh.ARRAY_MAX)
	felder[Mesh.ARRAY_VERTEX] = punkte
	felder[Mesh.ARRAY_TEX_UV] = uv
	felder[Mesh.ARRAY_NORMAL] = normalen
	felder[Mesh.ARRAY_INDEX] = ecken[0]
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder, [], {Modelle.STUFENWEITEN[0]: ecken[1]})
	return netz
