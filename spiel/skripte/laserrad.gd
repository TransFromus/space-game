class_name Laserrad
extends Control
## Das Laser-Rad, solange das Mausrad gedrückt ist. Jeder Laser hat ein gleich großes Feld mit einem Bild davon, was sein Strahl macht.
## Der Name steht nur klein darunter.
##
## Die Felder sind wie alles im Spiel aus ebenen Dreiecken gefaltet. Dazu kommt ein Muster, das zum Laser passt:
## beim Chronostrahl ein Zifferblatt, beim Baumstrahl Jahresringe.

const RADIUS := 156.0
const LOCH := 46.0
## Halbe Lücke zwischen zwei Feldern und wie weit das gewählte hervortritt, in Bildpunkten
const LUECKE := 3.0
const VOR := 9.0
const BILD := 92.0
const SCHRIFT := 13
## Von hier kommt das Licht auf die gefalteten Flächen.
const LICHT := Vector2(-0.5, -0.86)

## Wie weit jedes Feld schon gewählt ist, von 0 bis 1. So springt nichts, wenn man die Maus bewegt.
var _gewaehlt: Dictionary[int, float] = {}
## Die Dreiecke eines Feldes, wenn es bei 0 Grad beginnt: immer drei Ecken und ihr Farbton.
var _falten: Array[Dictionary] = []
var _falten_fuer: float = 0.0

@onready var laser: Laser = $"../../Laser"


func _process(delta: float) -> void:
	visible = laser.rad_offen
	if visible:
		for i in laser.felder().size():
			_gewaehlt[i] = move_toward(_gewaehlt.get(i, 0.0), 1.0 if i == laser.gewaehltes_feld() else 0.0, delta * 9.0)
		queue_redraw()
	else:
		_gewaehlt.clear()


func _draw() -> void:
	var mitte := size / 2.0
	var felder := laser.felder()
	_rand_zeichnen(mitte)
	if felder.is_empty():
		_feld_zeichnen(mitte, 0.0, TAU, Farben.TINTE_HELL, 0.0, "")
		_schreiben(mitte + Vector2(0, 5), "Noch kein Laser", 16)
		return
	var stueck := TAU / felder.size()
	for i in felder.size():
		var eintrag := Laser.LISTE[felder[i]]
		var wie_sehr := smoothstep(0.0, 1.0, _gewaehlt.get(i, 0.0) as float)
		var von := PI / 2.0 + i * stueck
		var hin := Vector2.from_angle(von + stueck / 2.0)
		var ort := mitte + hin * (LUECKE + VOR * wie_sehr if felder.size() > 1 else 0.0)
		_feld_zeichnen(ort, von, stueck, eintrag.farbe, wie_sehr, eintrag.art)
		var platz := ort + hin * (RADIUS + LOCH) / 2.0 - Vector2(0, 9)
		# Auf einem dunklen Kreis sieht man die Farben des Bildes am besten.
		draw_circle(platz, BILD * 0.56, Color(Farben.TINTE_TIEF, 0.55 + 0.2 * wie_sehr), true, -1.0, true)
		draw_arc(platz, BILD * 0.56, 0.0, TAU, 48, Color(eintrag.farbe, 0.4 + 0.6 * wie_sehr), 1.5 + wie_sehr, true)
		var gross := Vector2.ONE * BILD * (0.9 + 0.1 * wie_sehr)
		draw_texture_rect(eintrag.bild, Rect2(platz - gross / 2.0, gross), false)
		_schreiben(platz + Vector2(0, BILD * 0.56 + 16.0), eintrag.titel, SCHRIFT)
	_nabe_zeichnen(mitte, felder)


## Der dunkle Ring hinter den Feldern, mit Strichen wie an einem Drehknopf.
func _rand_zeichnen(mitte: Vector2) -> void:
	draw_circle(mitte, RADIUS + 15.0, Color(Farben.TINTE_TIEF, 0.92), true, -1.0, true)
	draw_arc(mitte, RADIUS + 12.5, 0.0, TAU, 96, Farben.TINTE_RAND, 1.5, true)
	for i in 72:
		var hin := Vector2.from_angle(i * TAU / 72.0)
		draw_line(mitte + hin * (RADIUS + 4.0), mitte + hin * (RADIUS + (10.0 if i % 6 == 0 else 7.0)), Farben.TINTE_RAND, 1.5, true)


## Ein Feld: Dreiecke in leicht verschiedenen Tönen, darauf das Muster und ein Rand.
func _feld_zeichnen(ort: Vector2, von: float, stueck: float, farbe: Color, wie_sehr: float, art: String) -> void:
	if _falten_fuer != stueck:
		_falten_fuer = stueck
		_falten = _falten_rechnen(stueck)
	var grund := Farben.TINTE.lerp(farbe, 0.14 + 0.36 * wie_sehr)
	draw_set_transform(ort, von)
	for falte in _falten:
		var mitte: Vector2 = (falte.ecken[0] + falte.ecken[1] + falte.ecken[2]) / 3.0
		var ton: float = falte.ton + 0.10 * mitte.rotated(von).normalized().dot(LICHT)
		draw_colored_polygon(falte.ecken, grund.lightened(ton) if ton > 0.0 else grund.darkened(-ton))
	var muster := Color(farbe, 0.28 + 0.25 * wie_sehr)
	if art == "Stein":
		# Striche wie auf einem Zifferblatt, alle fünf Minuten ein langer
		for i in range(1, roundi(stueck / TAU * 60.0)):
			var hin := Vector2.from_angle(i * TAU / 60.0)
			draw_line(hin * (RADIUS - (15.0 if i % 5 == 0 else 9.0)), hin * (RADIUS - 5.0), muster, 2.5 if i % 5 == 0 else 1.5, true)
	elif art == "Holz":
		# Jahresringe, jeder etwas anders gewellt
		for i in 5:
			var ring := PackedVector2Array()
			for k in 49:
				var winkel := stueck * k / 48.0
				ring.append(Vector2.from_angle(winkel) * (LOCH + 14.0 + i * 21.0 + 2.6 * sin(winkel * 5.0 + i * 1.9) + 1.4 * sin(winkel * 11.0 + i)))
			draw_polyline(ring, Color(muster, muster.a * 0.7), 1.5, true)
	var umriss := PackedVector2Array()
	for k in 65:
		umriss.append(Vector2.from_angle(stueck * k / 64.0) * RADIUS)
	for k in 33:
		umriss.append(Vector2.from_angle(stueck * (32 - k) / 32.0) * LOCH)
	umriss.append(umriss[0])
	draw_polyline(umriss, Farben.TINTE_RAND.lerp(farbe, wie_sehr), 2.0 + 1.5 * wie_sehr, true)
	draw_set_transform(Vector2.ZERO)


## In der Mitte zeigt ein Pfeil, wohin die Maus zeigt.
func _nabe_zeichnen(mitte: Vector2, felder: Array[String]) -> void:
	draw_circle(mitte, LOCH - 7.0, Farben.TINTE_TIEF, true, -1.0, true)
	draw_arc(mitte, LOCH - 9.0, 0.0, TAU, 48, Farben.TINTE_RAND, 1.5, true)
	var feld := laser.gewaehltes_feld()
	if feld < 0:
		draw_circle(mitte, 5.0, Farben.PAPIER, true, -1.0, true)
		return
	var farbe: Color = Laser.LISTE[felder[feld]].farbe
	draw_set_transform(mitte, laser.zeiger.angle())
	var pfeil := PackedVector2Array([Vector2(27, 0), Vector2(3, -15), Vector2(9, 0), Vector2(3, 15)])
	draw_colored_polygon(pfeil, farbe)
	pfeil.append(pfeil[0])
	draw_polyline(pfeil, farbe, 1.5, true)
	draw_set_transform(Vector2.ZERO)


## Teilt ein Feld in Dreiecke. Die inneren Ecken sind etwas verschoben, damit es wie gefaltetes Papier aussieht und nicht wie ein Gitter.
func _falten_rechnen(stueck: float) -> Array[Dictionary]:
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 4
	var weiten: Array[float] = [LOCH, 82.0, 120.0, RADIUS]
	var schritte := maxi(roundi(stueck / TAU * 18.0), 3)
	var ecken: Array[PackedVector2Array] = []
	for r in weiten.size():
		var reihe := PackedVector2Array()
		for k in schritte + 1:
			var winkel := stueck * k / schritte
			var weite := weiten[r]
			if k > 0 and k < schritte:
				winkel += zufall.randf_range(-0.3, 0.3) * stueck / schritte
			if r > 0 and r < weiten.size() - 1:
				weite += zufall.randf_range(-11.0, 11.0)
			reihe.append(Vector2.from_angle(winkel) * weite)
		ecken.append(reihe)
	var fertig: Array[Dictionary] = []
	for r in weiten.size() - 1:
		for k in schritte:
			var a := ecken[r][k]
			var b := ecken[r][k + 1]
			var c := ecken[r + 1][k + 1]
			var d := ecken[r + 1][k]
			var quer := zufall.randf() < 0.5
			for dreieck: PackedVector2Array in [PackedVector2Array([a, b, c] if quer else [a, b, d]), PackedVector2Array([a, c, d] if quer else [b, c, d])]:
				fertig.append({"ecken": dreieck, "ton": zufall.randf_range(-0.09, 0.09)})
	return fertig


func _schreiben(platz: Vector2, text: String, gross: int) -> void:
	var schrift := get_theme_default_font()
	var breite := schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross).x
	draw_string_outline(schrift, platz - Vector2(breite / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross, 5, Farben.TINTE_TIEF)
	draw_string(schrift, platz - Vector2(breite / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, gross, Farben.PAPIER)
