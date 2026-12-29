class_name Laserrad
extends Control
## Zeichnet das Laser-Rad, solange das Mausrad gedrückt ist. Jeder Laser bekommt ein gleich großes Stück.

const RADIUS := 150.0
const LOCH := 46.0

@onready var laser: Laser = $"../../Laser"


func _process(_delta: float) -> void:
	visible = laser.rad_offen
	if visible:
		queue_redraw()


func _draw() -> void:
	var mitte := size / 2.0
	var felder := laser.felder()
	var schrift := get_theme_default_font()
	if felder.is_empty():
		draw_circle(mitte, RADIUS, Color(Farben.TINTE, 0.9))
		_schrift(schrift, mitte, "Noch kein Laser")
		return
	var stueck := TAU / felder.size()
	for i in felder.size():
		var von := PI / 2.0 + i * stueck
		var gewaehlt := i == laser.gewaehltes_feld()
		var farbe: Color = Laser.LISTE[felder[i]].farbe
		var punkte := PackedVector2Array()
		for k in 33:
			punkte.append(mitte + Vector2.from_angle(von + stueck * k / 32.0) * (RADIUS + (10.0 if gewaehlt else 0.0)))
		for k in 33:
			punkte.append(mitte + Vector2.from_angle(von + stueck * (32 - k) / 32.0) * LOCH)
		draw_colored_polygon(punkte, Color(farbe.darkened(0.25 if gewaehlt else 0.65), 0.88))
		punkte.append(punkte[0])
		draw_polyline(punkte, farbe if gewaehlt else Farben.TINTE_RAND, 2.0, true)
		_schrift(schrift, mitte + Vector2.from_angle(von + stueck / 2.0) * (RADIUS + LOCH) / 2.0, Laser.LISTE[felder[i]].titel)
	draw_circle(mitte + laser.zeiger * 0.4, 5.0, Farben.PAPIER)


func _schrift(schrift: Font, platz: Vector2, text: String) -> void:
	var breite := schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	draw_string_outline(schrift, platz + Vector2(-breite / 2.0, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 6, Farben.TINTE_TIEF)
	draw_string(schrift, platz + Vector2(-breite / 2.0, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Farben.PAPIER)
