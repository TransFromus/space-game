class_name Gelaende
extends StaticBody3D
## Berechnet die Landschaft: Hügel, Berge, Flüsse, Strand und Meer.
## Die Höhen stehen in einem Raster, alles andere (Netz, Kollision, Wasser) entsteht daraus.

## Abstand zwischen zwei Rasterpunkten in Metern.
const SCHRITT := 2.0
## Rasterpunkte pro Seite. 301 Punkte ergeben 600 Meter.
const PUNKTE := 301
const BREITE := (PUNKTE - 1) * SCHRITT
## Weiter als so viele Meter vom Raumschiff kommt man nicht, dort ist nur noch Meer.
const WELTRAND := 292.0
## Höhe des Wasserspiegels.
const WASSER := 0.0
## So hoch liegt die flache Wiese in der Mitte, auf der das Raumschiff steht.
const LANDEPLATZ := 3.0
## Die Mittellinie des Raumschiffs von der Nase bis zum Heck (x und z).
const SCHIFF: Array[Vector2] = [Vector2(0, -16), Vector2(0, 0)]

## Gleiche Zahl, gleiche Landschaft.
@export var startzahl: int = 7

## Berge: Mitte (x und z), Radius und Höhe in Metern. Der letzte ist der felsige Hügel mit der ersten Höhle.
const BERGE: Array[Vector4] = [
	Vector4(165, -150, 100, 58), Vector4(-190, -70, 75, 34), Vector4(105, 165, 60, 20), Vector4(-70, 205, 50, 15),
	Vector4(-2, 110, 40, 13),
]
## Seen: Mitte (x und z) und Radius.
const SEEN: Array[Vector3] = [Vector3(-92, 62, 20), Vector3(74, -66, 13)]
## Die Flüsse als Linien von der Quelle bis ins Meer (x und z in Metern).
const FLUESSE: Array[Dictionary] = [
	{"breite": 5.0, "linie": [Vector2(74, -66), Vector2(56, -44), Vector2(42, -18), Vector2(44, 12), Vector2(32, 42), Vector2(46, 76), Vector2(38, 118), Vector2(60, 160), Vector2(52, 210), Vector2(74, 295)]},
	{"breite": 3.5, "linie": [Vector2(-62, -150), Vector2(-48, -108), Vector2(-66, -70), Vector2(-50, -30), Vector2(-62, 8), Vector2(-92, 62), Vector2(-138, 88), Vector2(-190, 92), Vector2(-292, 130)]},
]

## So hoch ist die Felskante zwei Meter hinter einem Höhleneingang, bei 0, 2, 4 und so weiter Metern Abstand zur Mitte.
## Dieselben Zahlen stehen in werkzeuge/hoehlen.py, damit die Felsen am Eingang genau in den Hang passen.
const KLIPPE: Array[float] = [5.4, 5.0, 3.6, 1.8, 0.6, 0.0]

var _hoehen := PackedFloat32Array()
## Felder des Rasters, in denen ein Höhleneingang offen ist (Nummer der Ecke links oben).
var _offen: Dictionary[int, bool] = {}
## Die Rasterpunkte in der Mitte dieser Eingänge. Dort hat die Höhenform für die Kollision ein Loch.
var _loecher: Dictionary[int, bool] = {}
var _wald := FastNoiseLite.new()
var _huegel := FastNoiseLite.new()
var _fein := FastNoiseLite.new()


func _init() -> void:
	add_to_group("gelaende")


## Die Landschaft ohne Höhlen. Danach steht fest, welche Hänge zu einer Höhle passen.
func hoehen_berechnen() -> void:
	_huegel.seed = startzahl
	_huegel.frequency = 0.012
	_huegel.fractal_octaves = 3
	_fein.seed = startzahl + 1
	_fein.frequency = 0.05
	_fein.fractal_octaves = 2
	_wald.seed = startzahl + 2
	_wald.frequency = 0.016
	_wald.fractal_octaves = 2
	_hoehen.resize(PUNKTE * PUNKTE)
	for z in PUNKTE:
		for x in PUNKTE:
			var ort := Vector2(x, z) * SCHRITT - Vector2.ONE * BREITE / 2.0
			_hoehen[z * PUNKTE + x] = _hoehe_berechnen(ort)


## Muss vor allem anderen laufen, damit Bäume und Teile wissen, wie hoch der Boden ist.
func bauen() -> void:
	if _hoehen.is_empty():
		hoehen_berechnen()
	for eintrag in Hoehlen.lage:
		_eingang_formen(eintrag)
	_netz_bauen()
	_kollision_bauen()
	_wasser_bauen()


## Die Nummer des Rasterpunkts an dieser Stelle. ort muss auf dem Raster liegen (gerade Zahlen).
func _nummer(ort: Vector2) -> int:
	var i := Vector2i(((ort + Vector2.ONE * BREITE / 2.0) / SCHRITT).round()).clampi(0, PUNKTE - 1)
	return i.y * PUNKTE + i.x


## Die Höhe genau an einem Rasterpunkt. Schneller als hoehe().
func punkthoehe(ort: Vector2) -> float:
	return _hoehen[_nummer(ort)]


## Höhe des Bodens an einer Stelle, genau so wie das Netz dort verläuft.
func hoehe(x: float, z: float) -> float:
	var spalte := clampf((x + BREITE / 2.0) / SCHRITT, 0.0, PUNKTE - 1.001)
	var zeile := clampf((z + BREITE / 2.0) / SCHRITT, 0.0, PUNKTE - 1.001)
	var i := int(zeile) * PUNKTE + int(spalte)
	var u := fmod(spalte, 1.0)
	var v := fmod(zeile, 1.0)
	# Jedes Feld besteht aus zwei Dreiecken, die Kante läuft von rechts oben nach links unten.
	if u + v < 1.0:
		return _hoehen[i] + (_hoehen[i + 1] - _hoehen[i]) * u + (_hoehen[i + PUNKTE] - _hoehen[i]) * v
	var ecke := _hoehen[i + PUNKTE + 1]
	return ecke + (_hoehen[i + PUNKTE] - ecke) * (1.0 - u) + (_hoehen[i + 1] - ecke) * (1.0 - v)


## Der Punkt auf dem Boden unter oder über dieser Stelle.
func auf_boden(ort: Vector3) -> Vector3:
	return Vector3(ort.x, hoehe(ort.x, ort.z), ort.z)


## In welche Richtung der Boden hier zeigt. Auf ebenem Boden genau nach oben.
func normale(x: float, z: float) -> Vector3:
	return Vector3(hoehe(x - 1.0, z) - hoehe(x + 1.0, z), 2.0, hoehe(x, z - 1.0) - hoehe(x, z + 1.0)).normalized()


## Wie steil es hier ist: 0 ist eben, 1 sind 45 Grad.
func steigung(x: float, z: float) -> float:
	return Vector2(hoehe(x + 1.0, z) - hoehe(x - 1.0, z), hoehe(x, z + 1.0) - hoehe(x, z - 1.0)).length() / 2.0


## Wie dicht der Wald hier ist, von 0 (Wiese) bis 1 (tiefer Wald).
func walddichte(x: float, z: float) -> float:
	var abstand := Vector2(x, z).length()
	return smoothstep(0.02, 0.2, _wald.get_noise_2d(x, z)) * smoothstep(12.0, 24.0, abstand)


## Meter bis zum Ufer des nächsten Flusses oder Sees. Im Wasser ist die Zahl negativ.
func abstand_zum_fluss(ort: Vector2) -> float:
	var bester := INF
	for see in SEEN:
		bester = minf(bester, ort.distance_to(Vector2(see.x, see.y)) - see.z)
	for fluss in FLUESSE:
		var linie: Array = fluss.linie
		for i in linie.size() - 1:
			var punkt := Geometry2D.get_closest_point_to_segment(ort, linie[i], linie[i + 1])
			bester = minf(bester, ort.distance_to(punkt) - fluss.breite)
	return bester


func _hoehe_berechnen(ort: Vector2) -> float:
	var abstand := ort.length()
	var rauh := _fein.get_noise_2dv(ort)
	var land := 4.2 + _huegel.get_noise_2dv(ort) * 7.0 + rauh * 1.2
	for berg in BERGE:
		var naehe := 1.0 - smoothstep(0.0, berg.z, ort.distance_to(Vector2(berg.x, berg.y)))
		land += berg.w * naehe * naehe * (1.0 + 0.7 * _huegel.get_noise_2dv(ort * 2.2) + 0.35 * rauh)
	land = maxf(land, 1.6 + rauh * 0.5)
	# Rund um das Raumschiff ist es flach. Es ist lang, deshalb zählt der Abstand zu seiner Mittellinie.
	var zum_schiff := ort.distance_to(Geometry2D.get_closest_point_to_segment(ort, SCHIFF[0], SCHIFF[1]))
	land = lerpf(LANDEPLATZ, land, smoothstep(11.0, 30.0, zum_schiff))
	# Die Flüsse schlängeln sich etwas: Das Rauschen verschiebt den Punkt, an dem gemessen wird.
	var versatz := Vector2(_huegel.get_noise_2d(ort.x * 2.0, ort.y * 2.0 + 500.0), _huegel.get_noise_2d(ort.x * 2.0 + 900.0, ort.y * 2.0)) * 9.0
	var fluss := abstand_zum_fluss(ort + versatz)
	land = lerpf(-1.1 + rauh * 0.3, land, smoothstep(-2.0, 11.0 + maxf(land, 0.0) * 0.6, fluss))
	# Zum Rand hin fällt das Land über einen Strand ins Meer ab.
	var kueste := 250.0 + _huegel.get_noise_2dv(ort * 0.6) * 60.0
	land = lerpf(land, minf(land, 0.9), smoothstep(kueste - 34.0, kueste - 14.0, abstand))
	return lerpf(land, -8.0, smoothstep(kueste - 16.0, kueste + 22.0, abstand))


## Wie hoch das Gelände an einem Höhleneingang wird. natur ist die Höhe ohne Höhle, eben die Höhe der Schwelle,
## seite der Abstand zur Mittellinie und tief, wie weit der Punkt im Berg liegt (alles in Metern).
static func geformt(natur: float, eben: float, seite: float, tief: float) -> float:
	if tief < 1.0:
		# Vor dem Eingang ist ein ebener Platz.
		return lerpf(natur, eben, (1.0 - smoothstep(4.0, 11.0, seite)) * (1.0 - smoothstep(5.0, 15.0, -tief)))
	var stelle := clampf(seite / 2.0, 0.0, KLIPPE.size() - 1.001)
	var fels := eben + lerpf(KLIPPE[int(stelle)], KLIPPE[int(stelle) + 1], fmod(stelle, 1.0))
	if tief < 3.0 and seite < 3.0:
		# Der Rand des Lochs liegt immer genau gleich.
		return fels
	# Nach hinten steigt der Fels noch etwas an, dann übernimmt der Hang dahinter.
	fels += 0.3 * minf(tief - 2.0, 4.0)
	return lerpf(natur, maxf(natur, fels), (1.0 - smoothstep(5.0, 13.0, seite)) * (1.0 - smoothstep(12.0, 26.0, tief)))


## Schneidet einen Höhleneingang in den Hang: davor ein ebener Platz, dahinter eine Felskante mit einem Loch.
func _eingang_formen(eintrag: Dictionary) -> void:
	var mitte := Vector2(eintrag.ort)
	var tief := Vector2(Hoehlen.RICHTUNGEN[eintrag.richtung])
	var quer := Vector2(-tief.y, tief.x)
	for spalte in range(-14, 15):
		for zeile in range(-14, 15):
			var weg := Vector2(spalte, zeile) * SCHRITT
			var i := _nummer(mitte + weg)
			_hoehen[i] = geformt(_hoehen[i], eintrag.hoehe, absf(weg.dot(quer)), weg.dot(tief))
	# Wo die Decke der Höhle fast herausschaut, wird der Berg etwas höher.
	for punkt: Vector3 in Hoehlenplan.LISTE[eintrag.form].decke:
		var i := _nummer(mitte + quer * punkt.x - tief * punkt.y)
		_hoehen[i] = maxf(_hoehen[i], eintrag.hoehe + punkt.z)
	for seite: float in [-1.0, 1.0]:
		_offen[_nummer(mitte + tief + quer * seite - Vector2.ONE)] = true
	_loecher[_nummer(mitte)] = true
	_loecher[_nummer(mitte + tief * SCHRITT)] = true


## Wohin man vom Raumschiff aus zu Fuß kommt, ohne zu klettern. Ein Eintrag je Feld von 4 mal 4 Metern.
func erreichbar() -> Dictionary[Vector2i, bool]:
	var da: Dictionary[Vector2i, bool] = {Vector2i(0, 5): true}
	var rand: Array[Vector2i] = [Vector2i(0, 5)]
	while not rand.is_empty():
		var hier: Vector2i = rand.pop_back()
		var hoch := punkthoehe(Vector2(hier * 4))
		for seite: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var dort := hier + seite
			if da.has(dort) or absi(dort.x) > 62 or absi(dort.y) > 62:
				continue
			var h := punkthoehe(Vector2(dort * 4))
			if h > WASSER - 1.6 and absf(h - hoch) < 2.8:
				da[dort] = true
				rand.append(dort)
	return da


func _netz_bauen() -> void:
	var punkte := PackedVector3Array()
	var normalen := PackedVector3Array()
	var farben := PackedColorArray()
	punkte.resize(PUNKTE * PUNKTE)
	normalen.resize(PUNKTE * PUNKTE)
	farben.resize(PUNKTE * PUNKTE)
	for z in PUNKTE:
		for x in PUNKTE:
			var i := z * PUNKTE + x
			var h := _hoehen[i]
			var ort := Vector2(x, z) * SCHRITT - Vector2.ONE * BREITE / 2.0
			punkte[i] = Vector3(ort.x, h, ort.y)
			var links := _hoehen[i - 1 if x > 0 else i]
			var rechts := _hoehen[i + 1 if x < PUNKTE - 1 else i]
			var vorn := _hoehen[i - PUNKTE if z > 0 else i]
			var hinten := _hoehen[i + PUNKTE if z < PUNKTE - 1 else i]
			var normale := Vector3(links - rechts, 2.0 * SCHRITT, vorn - hinten).normalized()
			normalen[i] = normale
			var sand := 1.0 - smoothstep(0.35, 1.3, h)
			var fels := maxf(1.0 - smoothstep(0.72, 0.86, normale.y), smoothstep(22.0, 32.0, h))
			farben[i] = Color(sand, walddichte(ort.x, ort.y), fels)
	var index := PackedInt32Array()
	index.resize(((PUNKTE - 1) * (PUNKTE - 1) - _offen.size()) * 6)
	var n := 0
	for z in PUNKTE - 1:
		for x in PUNKTE - 1:
			var i := z * PUNKTE + x
			if _offen.has(i):
				continue
			for ecke: int in [i, i + 1, i + PUNKTE, i + 1, i + PUNKTE + 1, i + PUNKTE]:
				index[n] = ecke
				n += 1
	var felder := []
	felder.resize(Mesh.ARRAY_MAX)
	felder[Mesh.ARRAY_VERTEX] = punkte
	felder[Mesh.ARRAY_NORMAL] = normalen
	felder[Mesh.ARRAY_COLOR] = farben
	felder[Mesh.ARRAY_INDEX] = index
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder)
	$Netz.mesh = netz


func _kollision_bauen() -> void:
	# Die Höhenform hat immer einen Meter Abstand zwischen den Punkten. Deshalb wird sie
	# auf das Doppelte vergrößert, und die Höhen werden vorher halbiert.
	var form := HeightMapShape3D.new()
	form.map_width = PUNKTE
	form.map_depth = PUNKTE
	var halbe := PackedFloat32Array()
	halbe.resize(_hoehen.size())
	for i in _hoehen.size():
		halbe[i] = _hoehen[i] / SCHRITT
	# NAN heißt: Hier ist ein Loch. Das betrifft immer alle Dreiecke rund um den Punkt.
	for i in _loecher:
		halbe[i] = NAN
	form.map_data = halbe
	$Kollision.shape = form
	$Kollision.scale = Vector3.ONE * SCHRITT
	_rand_schliessen()


## Das Loch in der Höhenform ist größer als das im Netz. Was dazwischen liegt, kommt hier als eigene Kollision dazu.
func _rand_schliessen() -> void:
	var flaechen := PackedVector3Array()
	var fertig: Dictionary[int, bool] = _offen.duplicate()
	for loch in _loecher:
		for feld: int in [loch, loch - 1, loch - PUNKTE, loch - PUNKTE - 1]:
			if fertig.has(feld):
				continue
			fertig[feld] = true
			for dreieck: Array in [[feld, feld + 1, feld + PUNKTE], [feld + 1, feld + PUNKTE + 1, feld + PUNKTE]]:
				if not dreieck.any(func(ecke: int) -> bool: return _loecher.has(ecke)):
					continue
				for ecke: int in dreieck:
					flaechen.append(Vector3(ecke % PUNKTE * SCHRITT - BREITE / 2.0, _hoehen[ecke], ecke / PUNKTE * SCHRITT - BREITE / 2.0))
	if flaechen.is_empty():
		return
	var form := ConcavePolygonShape3D.new()
	form.set_faces(flaechen)
	var rand := CollisionShape3D.new()
	rand.shape = form
	add_child(rand)


func _wasser_bauen() -> void:
	# Der Wasser-Shader braucht die Höhen als Bild, um die Tiefe zu kennen.
	var bild := Image.create_from_data(PUNKTE, PUNKTE, false, Image.FORMAT_RF, _hoehen.to_byte_array())
	bild.convert(Image.FORMAT_RH)
	var material: ShaderMaterial = $Wasser.material_override
	material.set_shader_parameter("hoehen", ImageTexture.create_from_image(bild))
	material.set_shader_parameter("kartenbreite", PUNKTE * SCHRITT)
	$Wasser.position.y = WASSER
