class_name Kompass
extends Control
## Der Kompass oben am Bildschirmrand: eine Leiste mit den Himmelsrichtungen. Norden ist -z.
## Das Raumschiff steht darauf, sobald man in seine Richtung schaut, und der angeklickte Wegpunkt.

const GROESSE := Vector2(520, 52)
## So viele Grad sind auf der Leiste zu sehen.
const WEITE := 120.0
## Näher als so viele Meter braucht man die Zeichen nicht mehr.
const NAH := 6.0
const RICHTUNGEN: Dictionary[int, String] = {
	0: "N", 45: "NO", 90: "O", 135: "SO", 180: "S", 225: "SW", 270: "W", 315: "NW",
}

var _spieler: Spieler
var _wegpunkte: Wegpunkte
var _reparatur: Reparatur
## Die Blickrichtung in Grad, 0 ist Norden, 90 ist Osten.
var blick: float = 0.0
## Was zuletzt gezeichnet wurde.
var _stand: Array = []


func _init(spieler: Spieler) -> void:
	_spieler = spieler
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	offset_left = -GROESSE.x / 2.0
	offset_right = GROESSE.x / 2.0
	offset_top = 10.0
	offset_bottom = 10.0 + GROESSE.y


func _ready() -> void:
	_wegpunkte = _spieler.get_node_or_null("../Wegpunkte")
	_reparatur = _spieler.get_node_or_null("../Reparatur")


func _process(_delta: float) -> void:
	var vorn := -_spieler.kamera.global_basis.z
	# Schaut man genau nach unten oder oben, bleibt die letzte Richtung stehen.
	if Vector2(vorn.x, vorn.z).length() > 0.02:
		blick = richtung(vorn)
	# Nur neu zeichnen, wenn sich etwas ändert, das man sieht.
	var stand: Array = [snappedf(blick, 0.1)]
	for eins in zeichen():
		stand.append_array([eins.name, roundi(eins.meter), snappedf(eins.grad, 0.1), eins.farbe])
	if stand != _stand:
		_stand = stand
		queue_redraw()


## Die Himmelsrichtung eines Wegs in Grad.
static func richtung(weg: Vector3) -> float:
	return fposmod(rad_to_deg(atan2(weg.x, -weg.z)), 360.0)


## Was gerade auf der Leiste steht: name, grad (0 ist die Mitte), meter und farbe.
func zeichen() -> Array[Dictionary]:
	var alle: Array[Dictionary] = []
	if _spieler.raumschiff and _spieler.sitz == null:
		var schiff := _spieler.raumschiff.global_transform * Raumschiff.MITTE
		alle.append(_zeichen("Raumschiff" if _reparatur.fertig() else "Absturzstelle", schiff, Farben.SIGNAL_SCHRIFT))
	if _wegpunkte and not _wegpunkte.ziel().is_empty():
		alle.append(_zeichen(_wegpunkte.ziel().name, _wegpunkte.ziel().ort, Farben.LUFT.lightened(0.35)))
	return alle.filter(func(eins: Dictionary) -> bool: return absf(eins.grad) < WEITE / 2.0 and eins.meter > NAH)


func _zeichen(titel: String, ort: Vector3, farbe: Color) -> Dictionary:
	var weg := ort - _spieler.kamera.global_position
	weg.y = 0.0
	return {"name": titel, "grad": rad_to_deg(angle_difference(deg_to_rad(blick), deg_to_rad(richtung(weg)))),
			"meter": weg.length(), "farbe": farbe}


func _draw() -> void:
	var schrift := get_theme_default_font()
	var mitte := GROESSE.x / 2.0
	var leiste := StyleBoxFlat.new()
	leiste.bg_color = Color(Farben.TINTE, 0.72)
	leiste.set_corner_radius_all(6)
	draw_style_box(leiste, Rect2(0, 0, GROESSE.x, 26))
	# Alle 15 Grad ein Strich, an den Himmelsrichtungen ein Buchstabe. Zum Rand hin wird alles blasser.
	for grad in range(0, 360, 15):
		var weit := rad_to_deg(angle_difference(deg_to_rad(blick), deg_to_rad(grad)))
		if absf(weit) > WEITE / 2.0 - 3.0:
			continue
		var x := mitte + weit / WEITE * GROESSE.x
		var farbe := Color(Farben.PAPIER, 1.0 - smoothstep(WEITE * 0.36, WEITE * 0.5, absf(weit)))
		if RICHTUNGEN.has(grad):
			_schreiben(schrift, Vector2(x, 19), RICHTUNGEN[grad], 17 if grad % 90 == 0 else 13, farbe, false)
		else:
			draw_line(Vector2(x, 9), Vector2(x, 17), Color(farbe, farbe.a * 0.6), 1.5)
	draw_line(Vector2(mitte, -2), Vector2(mitte, 5), Farben.SIGNAL, 3.0)
	# Der Wegpunkt kommt zuletzt und liegt oben. Stehen zwei Namen übereinander, rückt der zweite daneben.
	var frei := -INF
	var liste := zeichen()
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.grad < b.grad)
	for eins in liste:
		var x := mitte + float(eins.grad) / WEITE * GROESSE.x
		var text := "%s %d m" % [eins.name, roundi(eins.meter)]
		var breite := schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		_raute(Vector2(x, 27), 7.0, Farben.TINTE_TIEF)
		_raute(Vector2(x, 27), 4.7, eins.farbe)
		var links := maxf(x - breite / 2.0, frei)
		_schreiben(schrift, Vector2(links + breite / 2.0, 47), text, 14, eins.farbe, true)
		frei = links + breite + 12.0


## Ein gedrehtes Quadrat. Vielecke müsste die Grafikkarte bei jedem Zeichnen neu anlegen, Rechtecke nicht.
func _raute(ort: Vector2, halb: float, farbe: Color) -> void:
	draw_set_transform(ort, PI / 4.0)
	var seite := halb * sqrt(2.0)
	draw_rect(Rect2(-seite / 2.0, -seite / 2.0, seite, seite), farbe)
	draw_set_transform(Vector2.ZERO)


func _schreiben(schrift: Font, ort: Vector2, text: String, groesse: int, farbe: Color, umrandet: bool) -> void:
	ort.x -= schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x / 2.0
	if umrandet:
		draw_string_outline(schrift, ort, text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, 5, Farben.TINTE_TIEF)
	draw_string(schrift, ort, text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe)
