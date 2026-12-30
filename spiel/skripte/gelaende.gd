class_name Gelaende
extends StaticBody3D
## Berechnet die Landschaft: Hügel, Berge, Flüsse, Strand und Meer.
## Die Höhen werden in einem Raster berechnet. Danach rutscht jede Ecke ein Stück zur Seite, und jedes Feld wird so geteilt,
## wie es am besten passt. So sieht der Boden aus wie gebrochener Fels und nicht wie ein Gitter. Netz und Kollision sind gleich.
## Wo Wiese, Sand und Fels aneinander stoßen, verlaufen sie weich ineinander (boden.gdshaderinc).

## Abstand zwischen zwei Rasterpunkten in Metern.
const SCHRITT := 2.0
## Rasterpunkte pro Seite. 301 Punkte ergeben 600 Meter.
const PUNKTE := 301
const BREITE := (PUNKTE - 1) * SCHRITT
## So viele Felder ist ein Stück Boden breit. PUNKTE - 1 muss sich dadurch teilen lassen.
const STUECK := 50
## Weiter als so viele Meter vom Raumschiff kommt man nicht, dort ist nur noch Meer.
const WELTRAND := 292.0
## So weit rutscht eine Ecke höchstens in jede Richtung, als Anteil von SCHRITT.
const UNRUHE := 0.36
## Rund um einen Höhleneingang bleiben so viele Felder gerade, damit die Felsen genau passen.
const RUHIG := 7
## Höhe des Wasserspiegels.
const WASSER := 0.0
## So hoch liegt die flache Wiese in der Mitte, auf der das Raumschiff steht.
const LANDEPLATZ := 3.0
## Die Mittellinie des Raumschiffs von der Nase bis zum Heck (x und z).
const SCHIFF: Array[Vector2] = [Vector2(0, -16), Vector2(0, 0)]

## Steht im Spielstand. Fehlt sie dort, stammt er aus der Zeit, bevor die Berge am Meer ihre Rückseite bekamen.
const LANDFORM := 2

## Gleiche Zahl, gleiche Landschaft.
@export var startzahl: int = 7

## Berge: Mitte (x und z), Radius und Höhe in Metern. Der letzte ist der felsige Hügel mit der ersten Höhle.
const BERGE: Array[Vector4] = [
	Vector4(165, -150, 100, 58), Vector4(-190, -70, 75, 34), Vector4(105, 165, 60, 20), Vector4(-70, 205, 50, 15),
	Vector4(-2, 110, 40, 13),
]
## Diese Berge (Platz in BERGE) stehen so nah am Meer, dass die Küste sie mitten durchschneidet. Ihre Rückseite formt
## _rueckseiten_formen(), sonst wären sie nur von vorn ein Berg und fielen hinten senkrecht ab wie ein Vorhang.
const AM_MEER: Array[int] = [0, 3]
## So viele Meter vom Raumschiff endet dieser hintere Hang spätestens, damit davor noch ein Strand Platz hat.
const HANGFUSS := 284.0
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
## Die Höhen, bevor die Berge am Meer ihre Rückseite bekamen. Danach richtet sich nur noch, wo Bäume, Steine und Felsen stehen.
## So bleiben sie in alten Spielständen an ihrem Platz.
var _platzhoehen := PackedFloat32Array()
## Felder des Rasters, in denen ein Höhleneingang offen ist (Nummer der Ecke links oben).
var _offen: Dictionary[int, bool] = {}
## Die Ecken des Netzes. Leer, solange bauen() noch nicht lief.
var _ecken := PackedVector3Array()
## Je Feld: 0, wenn die Kante von rechts oben nach links unten läuft, 1 für die andere Richtung.
var _teilung := PackedByteArray()
## Wie viel Sand, Fels und Kies an jedem Rasterpunkt liegt, von 0 bis 1. Dazwischen verlaufen sie weich ineinander.
var _sand := PackedFloat32Array()
var _fels := PackedFloat32Array()
var _kies := PackedFloat32Array()
## Wie sehr die Kanten der Dreiecke hier verschwinden: 0 auf der Wiese und am blanken Fels, 1 mitten in einem Übergang.
var _weich := PackedFloat32Array()
## Ecken, die genau auf dem Raster bleiben.
var _fest: Dictionary[int, bool] = {}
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
	_rueckseiten_formen()
	_ecken_verteilen()
	_anteile_berechnen()
	_netz_bauen()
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
	if _ecken.is_empty():
		return rasterhoehe(x, z)
	var spalte := (x + BREITE / 2.0) / SCHRITT
	var zeile := (z + BREITE / 2.0) / SCHRITT
	if spalte < 1.0 or zeile < 1.0 or spalte >= PUNKTE - 2.0 or zeile >= PUNKTE - 2.0:
		return rasterhoehe(x, z)
	# Meistens liegt die Stelle im eigenen Feld, sonst in einem daneben, weil die Ecken verrutscht sind.
	var feld := int(zeile) * PUNKTE + int(spalte)
	var h := _hoehe_im_feld(feld, x, z)
	if not is_nan(h):
		return h
	var quer := 1 if fmod(spalte, 1.0) > 0.5 else -1
	var laengs := PUNKTE if fmod(zeile, 1.0) > 0.5 else -PUNKTE
	for neben: int in [quer, laengs, quer + laengs, -quer, -laengs, laengs - quer, quer - laengs, -quer - laengs]:
		h = _hoehe_im_feld(feld + neben, x, z)
		if not is_nan(h):
			return h
	return rasterhoehe(x, z)


## NAN, wenn die Stelle nicht in diesem Feld liegt.
func _hoehe_im_feld(feld: int, x: float, z: float) -> float:
	var a := _ecken[feld]
	var b := _ecken[feld + 1]
	var c := _ecken[feld + PUNKTE]
	var d := _ecken[feld + PUNKTE + 1]
	if _teilung[feld] == 0:
		var h := _hoehe_im_dreieck(a, b, c, x, z)
		return h if not is_nan(h) else _hoehe_im_dreieck(b, d, c, x, z)
	var h := _hoehe_im_dreieck(a, b, d, x, z)
	return h if not is_nan(h) else _hoehe_im_dreieck(a, d, c, x, z)


static func _hoehe_im_dreieck(a: Vector3, b: Vector3, c: Vector3, x: float, z: float) -> float:
	var ganz := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
	var u := ((b.z - c.z) * (x - c.x) + (c.x - b.x) * (z - c.z)) / ganz
	if u < -0.0001:
		return NAN
	var v := ((c.z - a.z) * (x - c.x) + (a.x - c.x) * (z - c.z)) / ganz
	if v < -0.0001 or u + v > 1.0001:
		return NAN
	return u * a.y + v * b.y + (1.0 - u - v) * c.y


## Die Höhe im geraden Raster. Sie weicht nur wenig von hoehe() ab und ist schneller.
func rasterhoehe(x: float, z: float) -> float:
	return _aus_raster(_hoehen, x, z)


## Die Höhe, nach der Bäume, Steine und Felsen ihren Platz suchen (siehe _platzhoehen).
func platzhoehe(x: float, z: float) -> float:
	return _aus_raster(_platzhoehen, x, z)


static func _aus_raster(hoehen: PackedFloat32Array, x: float, z: float) -> float:
	var spalte := clampf((x + BREITE / 2.0) / SCHRITT, 0.0, PUNKTE - 1.001)
	var zeile := clampf((z + BREITE / 2.0) / SCHRITT, 0.0, PUNKTE - 1.001)
	var i := int(zeile) * PUNKTE + int(spalte)
	var u := fmod(spalte, 1.0)
	var v := fmod(zeile, 1.0)
	# Jedes Feld besteht aus zwei Dreiecken, die Kante läuft von rechts oben nach links unten.
	if u + v < 1.0:
		return hoehen[i] + (hoehen[i + 1] - hoehen[i]) * u + (hoehen[i + PUNKTE] - hoehen[i]) * v
	var ecke := hoehen[i + PUNKTE + 1]
	return ecke + (hoehen[i + PUNKTE] - ecke) * (1.0 - u) + (hoehen[i + 1] - ecke) * (1.0 - v)


## Der Punkt auf dem Boden unter oder über dieser Stelle.
func auf_boden(ort: Vector3) -> Vector3:
	return Vector3(ort.x, hoehe(ort.x, ort.z), ort.z)


## In welche Richtung der Boden hier zeigt. Auf ebenem Boden genau nach oben.
func normale(x: float, z: float) -> Vector3:
	return Vector3(hoehe(x - 1.0, z) - hoehe(x + 1.0, z), 2.0, hoehe(x, z - 1.0) - hoehe(x, z + 1.0)).normalized()


## Wie steil es hier ist: 0 ist eben, 1 sind 45 Grad.
func steigung(x: float, z: float) -> float:
	return Vector2(rasterhoehe(x + 1.0, z) - rasterhoehe(x - 1.0, z), rasterhoehe(x, z + 1.0) - rasterhoehe(x, z - 1.0)).length() / 2.0


## Dasselbe für die Suche nach einem Platz (siehe platzhoehe).
func platzsteigung(x: float, z: float) -> float:
	return Vector2(platzhoehe(x + 1.0, z) - platzhoehe(x - 1.0, z), platzhoehe(x, z + 1.0) - platzhoehe(x, z - 1.0)).length() / 2.0


## Um so viele Meter liegt der Boden an dieser Stelle höher als vor Nachtrag 10. Fast überall ist das 0.
func gehoben(x: float, z: float) -> float:
	return maxf(rasterhoehe(x, z) - maxf(platzhoehe(x, z), WASSER), 0.0)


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
	return _ins_meer(_landhoehe(ort), ort.length(), _kueste(ort))


## Wie hoch das Land wäre, wenn es kein Meer gäbe. Der Berg am_meer (Platz in BERGE) fällt zum Meer hin steiler-mal so schnell ab.
func _landhoehe(ort: Vector2, am_meer: int = -1, steiler: float = 1.0) -> float:
	var rauh := _fein.get_noise_2dv(ort)
	var land := 4.2 + _huegel.get_noise_2dv(ort) * 7.0 + rauh * 1.2
	for nummer in BERGE.size():
		var berg := BERGE[nummer]
		var weg := ort - Vector2(berg.x, berg.y)
		if nummer == am_meer:
			var hinaus := Vector2(berg.x, berg.y).normalized()
			weg += hinaus * maxf(weg.dot(hinaus), 0.0) * (steiler - 1.0)
		var naehe := 1.0 - smoothstep(0.0, berg.z, weg.length())
		land += berg.w * naehe * naehe * (1.0 + 0.7 * _huegel.get_noise_2dv(ort * 2.2) + 0.35 * rauh)
	land = maxf(land, 1.6 + rauh * 0.5)
	# Rund um das Raumschiff ist es flach. Es ist lang, deshalb zählt der Abstand zu seiner Mittellinie.
	var zum_schiff := ort.distance_to(Geometry2D.get_closest_point_to_segment(ort, SCHIFF[0], SCHIFF[1]))
	land = lerpf(LANDEPLATZ, land, smoothstep(11.0, 30.0, zum_schiff))
	# Die Flüsse schlängeln sich etwas: Das Rauschen verschiebt den Punkt, an dem gemessen wird.
	var versatz := Vector2(_huegel.get_noise_2d(ort.x * 2.0, ort.y * 2.0 + 500.0), _huegel.get_noise_2d(ort.x * 2.0 + 900.0, ort.y * 2.0)) * 9.0
	var fluss := abstand_zum_fluss(ort + versatz)
	return lerpf(-1.1 + rauh * 0.3, land, smoothstep(-2.0, 11.0 + maxf(land, 0.0) * 0.6, fluss))


## So weit vom Raumschiff liegt in dieser Richtung ungefähr das Ufer.
func _kueste(ort: Vector2) -> float:
	return 250.0 + _huegel.get_noise_2dv(ort * 0.6) * 60.0


## Zum Rand hin fällt das Land über einen Strand ins Meer ab.
static func _ins_meer(land: float, abstand: float, kueste: float) -> float:
	land = lerpf(land, minf(land, 0.9), smoothstep(kueste - 34.0, kueste - 14.0, abstand))
	return lerpf(land, -8.0, smoothstep(kueste - 16.0, kueste + 22.0, abstand))


## Gibt den Bergen am Meer ihre andere Hälfte: hinten derselbe zerklüftete Hang wie vorn, darunter ein Strand. Dafür rückt das
## Ufer hinter ihnen ein Stück hinaus. Der Boden wird nur höher, nirgends tiefer, und von vorn bleibt alles, wie es war.
func _rueckseiten_formen() -> void:
	_platzhoehen = _hoehen.duplicate()
	for nummer in AM_MEER:
		var berg := BERGE[nummer]
		var mitte := Vector2(berg.x, berg.y)
		var hinaus := mitte.normalized()
		var steiler := maxf(1.0, berg.z / (HANGFUSS - mitte.length()))
		var fuss := minf(mitte.length() + berg.z, HANGFUSS)
		for z in PUNKTE:
			for x in PUNKTE:
				var ort := Vector2(x, z) * SCHRITT - Vector2.ONE * BREITE / 2.0
				var weg := (ort - mitte) / berg.z
				var dahinter := weg.dot(hinaus)
				var seitlich := absf(weg.cross(hinaus))
				if dahinter < -0.6 or seitlich > 1.05:
					continue
				var kueste := _kueste(ort)
				var neues_ufer := maxf(kueste, fuss + 6.0 + (kueste - 250.0) * 0.3)
				kueste = lerpf(kueste, neues_ufer, (1.0 - smoothstep(0.45, 1.05, seitlich)) * smoothstep(-0.6, -0.1, dahinter))
				var neu := _ins_meer(_landhoehe(ort, nummer, steiler), ort.length(), kueste)
				# An einem Höhleneingang bleibt der Hang, wie er ist.
				for eintrag in Hoehlen.lage:
					neu = lerpf(_hoehen[z * PUNKTE + x], neu, smoothstep(22.0, 44.0, ort.distance_to(Vector2(eintrag.ort))))
				_hoehen[z * PUNKTE + x] = maxf(_hoehen[z * PUNKTE + x], neu)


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
	for feld in _luecke(eintrag):
		_offen[feld] = true
	for spalte in range(-RUHIG, RUHIG + 1):
		for zeile in range(-RUHIG, RUHIG + 1):
			_fest[_nummer(mitte + Vector2(spalte, zeile) * SCHRITT)] = true


## Die beiden Felder, die an einem Höhleneingang offen sind.
func _luecke(eintrag: Dictionary) -> Array[int]:
	var tief := Vector2(Hoehlen.RICHTUNGEN[eintrag.richtung])
	var quer := Vector2(-tief.y, tief.x)
	var felder: Array[int] = []
	for seite: float in [-1.0, 1.0]:
		felder.append(_nummer(Vector2(eintrag.ort) + tief + quer * seite - Vector2.ONE))
	return felder


## Die Dreiecke, die an einem Höhleneingang im Boden fehlen. Die Karte macht das Loch damit zu.
func deckel(eintrag: Dictionary) -> PackedVector3Array:
	var punkte := PackedVector3Array()
	for feld in _luecke(eintrag):
		for ecke: int in [0, 1, PUNKTE, 1, PUNKTE + 1, PUNKTE]:
			punkte.append(_ecken[feld + ecke])
	return punkte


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


## Verschiebt die Ecken und teilt jedes Feld in zwei Dreiecke.
func _ecken_verteilen() -> void:
	var zufall := RandomNumberGenerator.new()
	zufall.seed = startzahl + 3
	var ecken := PackedVector3Array()
	ecken.resize(PUNKTE * PUNKTE)
	for z in PUNKTE:
		for x in PUNKTE:
			var i := z * PUNKTE + x
			var versatz := Vector2(zufall.randf_range(-UNRUHE, UNRUHE), zufall.randf_range(-UNRUHE, UNRUHE)) * SCHRITT
			var ort := Vector2(x, z) * SCHRITT - Vector2.ONE * BREITE / 2.0
			if x < 2 or z < 2 or x > PUNKTE - 3 or z > PUNKTE - 3 or _fest.has(i):
				ecken[i] = Vector3(ort.x, _hoehen[i], ort.y)
			else:
				ort += versatz
				ecken[i] = Vector3(ort.x, rasterhoehe(ort.x, ort.y), ort.y)
	_teilung.resize(PUNKTE * PUNKTE)
	for z in PUNKTE - 1:
		for x in PUNKTE - 1:
			var i := z * PUNKTE + x
			_teilung[i] = 0 if _fest.has(i) else _teilen(ecken[i], ecken[i + 1], ecken[i + PUNKTE], ecken[i + PUNKTE + 1])
	_ecken = ecken


## Die kürzere Kante gibt die schöneren Dreiecke. Ist das Viereck eingedellt, geht nur eine der beiden.
static func _teilen(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> int:
	if minf(_flaeche(a, b, c), _flaeche(b, d, c)) < 0.15:
		return 1
	if minf(_flaeche(a, b, d), _flaeche(a, d, c)) < 0.15:
		return 0
	return 0 if b.distance_squared_to(c) < a.distance_squared_to(d) else 1


## Doppelte Fläche von oben gesehen. Negativ heißt: falsch herum.
static func _flaeche(a: Vector3, b: Vector3, c: Vector3) -> float:
	return (b.x - a.x) * (c.z - a.z) - (b.z - a.z) * (c.x - a.x)


## Legt fest, wo Sand, Fels und Kies liegen und wie sie ineinander übergehen. Die Zahlen gelten für die Ecken und nicht für ganze
## Dreiecke, deshalb folgt ein Rand der Landschaft und nicht den Kanten des Netzes.
func _anteile_berechnen() -> void:
	var anzahl := PUNKTE * PUNKTE
	_sand.resize(anzahl)
	_sand.fill(1.0)
	_fels.resize(anzahl)
	_kies.resize(anzahl)
	_kies.fill(0.0)
	_weich.resize(anzahl)
	_weich.fill(0.0)
	var ufer := _ufernaehe()
	for z in range(2, PUNKTE - 2):
		for x in range(2, PUNKTE - 2):
			var i := z * PUNKTE + x
			var h := _hoehen[i]
			if h < -3.0:
				continue
			# Sand liegt am Wasser. In einer Mulde weiter weg ist die Wiese nur trocken und sandig.
			_sand[i] = (1.0 - smoothstep(0.9, 2.3, _ecken[i].y)) * lerpf(0.52, 1.0, ufer[i])
			var steil := Vector2(_hoehen[i + 1] - _hoehen[i - 1], _hoehen[i + PUNKTE] - _hoehen[i - PUNKTE]).length() / (2.0 * SCHRITT)
			_fels[i] = maxf(smoothstep(0.5, 0.95, steil), smoothstep(22.0, 32.0, h))
	_fels = _verwischen(_fels)
	# Kies sammelt sich am Fuß der Felsen, dort ist der Boden hohl gebogen. Oben an der Kante liegen nur einzelne Steine.
	var umgebung_ := _verwischen(_verwischen(_verwischen(_fels)))
	for z in range(2, PUNKTE - 2):
		for x in range(2, PUNKTE - 2):
			var i := z * PUNKTE + x
			if umgebung_[i] < 0.01:
				continue
			var hohl := (_hoehen[i + 2] + _hoehen[i - 2] + _hoehen[i + 2 * PUNKTE] + _hoehen[i - 2 * PUNKTE]) / 4.0 - _hoehen[i]
			_kies[i] = clampf(umgebung_[i] * 1.7, 0.0, 1.0) * lerpf(0.22, 0.9, smoothstep(-0.15, 0.5, hohl)) * (1.0 - smoothstep(0.35, 0.8, _fels[i]))
	for eintrag in Hoehlen.lage:
		_kies_streuen(Vector2(eintrag.ort) - Vector2(Hoehlen.RICHTUNGEN[eintrag.richtung]) * 3.0)
	for i in anzahl:
		if _hoehen[i] > -3.0 and (_sand[i] > 0.0 or _fels[i] > 0.0 or _kies[i] > 0.0):
			_weich[i] = maxf(smoothstep(0.02, 0.3, _sand[i]) * 0.9, maxf(smoothstep(0.02, 0.3, _fels[i]), smoothstep(0.05, 0.4, _kies[i]))) * (1.0 - smoothstep(0.55, 0.95, _fels[i]))


## Vor einer Höhle liegt, was aus dem Berg gefallen ist.
func _kies_streuen(mitte: Vector2) -> void:
	for z in range(-7, 8):
		for x in range(-7, 8):
			var i := _nummer((mitte / SCHRITT).round() * SCHRITT + Vector2(x, z) * SCHRITT)
			var weit := mitte.distance_to(Vector2(_ecken[i].x, _ecken[i].z))
			_kies[i] = maxf(_kies[i], 0.8 * (1.0 - smoothstep(3.0, 13.0, weit)) * (1.0 - smoothstep(0.35, 0.8, _fels[i])))


## 1 heißt: Ein paar Schritte weiter ist Wasser. Gerechnet wird mit dem tiefsten Punkt in Feldern von 8 Metern.
func _ufernaehe() -> PackedFloat32Array:
	const GROB := 4
	var breite := (PUNKTE - 1) / GROB
	var tief := PackedFloat32Array()
	tief.resize(breite * breite)
	for z in breite:
		for x in breite:
			var i := z * GROB * PUNKTE + x * GROB
			tief[z * breite + x] = minf(minf(_hoehen[i], _hoehen[i + 2]), minf(_hoehen[i + 2 * PUNKTE], _hoehen[i + 2 * PUNKTE + 2]))
	var nah := PackedFloat32Array()
	nah.resize(breite * breite)
	nah.fill(1.0)
	for z in range(1, breite - 1):
		for x in range(1, breite - 1):
			var i := z * breite + x
			var t := tief[i]
			for k: int in [-1, 1, -breite, breite, -breite - 1, 1 - breite, breite - 1, breite + 1]:
				t = minf(t, tief[i + k])
			nah[i] = 1.0 - smoothstep(0.3, 1.1, t)
	var ufer := PackedFloat32Array()
	ufer.resize(PUNKTE * PUNKTE)
	ufer.fill(1.0)
	for z in range(GROB, PUNKTE - GROB - 1):
		for x in range(GROB, PUNKTE - GROB - 1):
			var u := float(x) / GROB - 0.5
			var v := float(z) / GROB - 0.5
			var i := int(v) * breite + int(u)
			ufer[z * PUNKTE + x] = lerpf(lerpf(nah[i], nah[i + 1], fmod(u, 1.0)), lerpf(nah[i + breite], nah[i + breite + 1], fmod(u, 1.0)), fmod(v, 1.0))
	return ufer


## Mischt jeden Punkt mit seinen Nachbarn, erst quer, dann längs.
static func _verwischen(werte: PackedFloat32Array) -> PackedFloat32Array:
	var quer := werte.duplicate()
	for i in range(PUNKTE, werte.size() - PUNKTE):
		quer[i] = werte[i] * 0.5 + (werte[i - 1] + werte[i + 1]) * 0.25
	var fertig := quer.duplicate()
	for i in range(PUNKTE, werte.size() - PUNKTE):
		fertig[i] = quer[i] * 0.5 + (quer[i - PUNKTE] + quer[i + PUNKTE]) * 0.25
	return fertig


## Wie viel Sand (x), Fels (y) und Kies (z) an dieser Stelle liegt, jeweils von 0 bis 1.
func belag(x: float, z: float) -> Vector3:
	var spalte := clampf((x + BREITE / 2.0) / SCHRITT, 0.0, PUNKTE - 1.001)
	var zeile := clampf((z + BREITE / 2.0) / SCHRITT, 0.0, PUNKTE - 1.001)
	var i := int(zeile) * PUNKTE + int(spalte)
	var u := fmod(spalte, 1.0)
	var oben := Vector3(_sand[i], _fels[i], _kies[i]).lerp(Vector3(_sand[i + 1], _fels[i + 1], _kies[i + 1]), u)
	i += PUNKTE
	return oben.lerp(Vector3(_sand[i], _fels[i], _kies[i]).lerp(Vector3(_sand[i + 1], _fels[i + 1], _kies[i + 1]), u), fmod(zeile, 1.0))


## Jedes Dreieck hat drei eigene Ecken. So hat es eine eigene Farbe, und nie sehen zwei nebeneinander aus wie ein Viereck.
## Der Boden besteht aus quadratischen Stücken. Was nicht im Bild ist, muss die Grafikkarte dann nicht zeichnen.
func _netz_bauen() -> void:
	var wald := PackedFloat32Array()
	wald.resize(PUNKTE * PUNKTE)
	for i in _ecken.size():
		wald[i] = walddichte(_ecken[i].x, _ecken[i].z)
	var zufall := RandomNumberGenerator.new()
	zufall.seed = startzahl + 4
	var alle := PackedVector3Array()
	for z in range(0, PUNKTE - 1, STUECK):
		for x in range(0, PUNKTE - 1, STUECK):
			alle.append_array(_stueck_bauen(Rect2i(x, z, STUECK, STUECK), wald, zufall))
	var form := ConcavePolygonShape3D.new()
	form.set_faces(alle)
	$Kollision.shape = form


## Baut ein Stück Boden und gibt die Ecken seiner Dreiecke zurück.
func _stueck_bauen(felder: Rect2i, wald: PackedFloat32Array, zufall: RandomNumberGenerator) -> PackedVector3Array:
	var punkte := PackedVector3Array()
	var normalen := PackedVector3Array()
	var farben := PackedColorArray()
	var raender := PackedVector2Array()
	var umriss := PackedVector3Array()
	var reihenfolge := PackedInt32Array()
	var reihe := felder.size.x + 1
	for z in range(felder.position.y, felder.end.y + 1):
		for x in range(felder.position.x, felder.end.x + 1):
			umriss.append(_ecken[z * PUNKTE + x])
	for z in range(felder.position.y, felder.end.y):
		for x in range(felder.position.x, felder.end.x):
			var i := z * PUNKTE + x
			if _offen.has(i):
				continue
			var ecken: PackedInt32Array = [i, i + 1, i + PUNKTE, i + 1, i + PUNKTE + 1, i + PUNKTE]
			if _teilung[i] == 1:
				ecken = [i, i + 1, i + PUNKTE + 1, i, i + PUNKTE + 1, i + PUNKTE]
			for ab: int in [0, 3]:
				var a := _ecken[ecken[ab]]
				var b := _ecken[ecken[ab + 1]]
				var c := _ecken[ecken[ab + 2]]
				var normale := (c - a).cross(b - a).normalized()
				var schatten := (wald[ecken[ab]] + wald[ecken[ab + 1]] + wald[ecken[ab + 2]]) / 3.0
				var farbzufall := zufall.randf()
				punkte.append(a)
				punkte.append(b)
				punkte.append(c)
				for k in 3:
					var nummer := ecken[ab + k]
					# Auf der Wiese und am blanken Fels ist jedes Dreieck eine Fläche für sich. In den Übergängen und im Sand
					# verschwinden die Kanten: Dort zeigt jede Ecke dahin, wohin sich der Boden im Ganzen neigt.
					var weich := _weich[nummer]
					normalen.append(normale.lerp(_rundung(nummer), weich).normalized() if weich > 0.0 else normale)
					farben.append(Color(_sand[nummer], schatten, _fels[nummer], farbzufall))
					raender.append(Vector2(_kies[nummer], weich))
					reihenfolge.append((nummer / PUNKTE - felder.position.y) * reihe + nummer % PUNKTE - felder.position.x)
	if punkte.is_empty():
		return punkte
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _felder({Mesh.ARRAY_VERTEX: punkte, Mesh.ARRAY_NORMAL: normalen, Mesh.ARRAY_COLOR: farben, Mesh.ARRAY_TEX_UV: raender}))
	# Für Schatten zählt nur die Form. Da dürfen sich die Dreiecke ihre Ecken teilen, das ist viel weniger Arbeit.
	netz.shadow_mesh = ArrayMesh.new()
	netz.shadow_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _felder({Mesh.ARRAY_VERTEX: umriss, Mesh.ARRAY_INDEX: reihenfolge}))
	var stueck := MeshInstance3D.new()
	stueck.mesh = netz
	stueck.material_override = $Netz.material_override
	$Netz.add_child(stueck)
	return punkte


## Wohin der Boden an diesem Rasterpunkt im Ganzen zeigt, über vier Meter gemessen.
func _rundung(i: int) -> Vector3:
	if i < PUNKTE or i >= _hoehen.size() - PUNKTE:
		return Vector3.UP
	return Vector3(_hoehen[i - 1] - _hoehen[i + 1], 2.0 * SCHRITT, _hoehen[i - PUNKTE] - _hoehen[i + PUNKTE]).normalized()


static func _felder(inhalt: Dictionary) -> Array:
	var felder := []
	felder.resize(Mesh.ARRAY_MAX)
	for platz: int in inhalt:
		felder[platz] = inhalt[platz]
	return felder


func _wasser_bauen() -> void:
	# Der Wasser-Shader braucht die Höhen als Bild, um die Tiefe zu kennen.
	var bild := Image.create_from_data(PUNKTE, PUNKTE, false, Image.FORMAT_RF, _hoehen.to_byte_array())
	bild.convert(Image.FORMAT_RH)
	var material: ShaderMaterial = $Wasser.material_override
	material.set_shader_parameter("hoehen", ImageTexture.create_from_image(bild))
	material.set_shader_parameter("kartenbreite", PUNKTE * SCHRITT)
	$Wasser.position.y = WASSER
