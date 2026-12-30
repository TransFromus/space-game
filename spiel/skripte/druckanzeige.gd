class_name Druckanzeige
extends Control
## Was auf dem Bildschirm in der Schleuse steht: Druck und Sauerstoff als Balken, und darunter, welche Tür gerade aufgeht.

## Wo der Bildschirm an der Wand hängt und wie groß er ist, wie in werkzeuge/schiff.py (MONITOR).
const ORT := Vector3(-1.532, 1.5, 3.55)
const GROESSE := Vector2(0.52, 0.36)
const RAND := 20.0

var _schleuse: Schleuse
var _schirm: Schiffsschirm
var _stand: Array = []


## Hängt den Bildschirm in die Schleuse.
static func aufhaengen(schleuse: Schleuse) -> void:
	var neu := Druckanzeige.new()
	neu._schleuse = schleuse
	neu._schirm = Schiffsschirm.new(GROESSE, neu)
	neu._schirm.transform = Transform3D(Basis(Vector3.UP, PI / 2.0), ORT)
	schleuse.add_child(neu._schirm)


## Zeichnet nur neu, wenn sich eine Zahl geändert hat.
func _process(_delta: float) -> void:
	var neu := [roundi(_schleuse.druck * 50.0), _meldung()]
	if neu != _stand:
		_stand = neu
		_schirm.neu()


## Was unten steht, und in welcher Farbe.
func _meldung() -> Array:
	if _schleuse.gleicht_aus():
		var rest := ceili(_schleuse.rest())
		return ["Druck %s, noch %d %s" % ["steigt" if _schleuse.steigt() else "sinkt", rest, "Sekunde" if rest == 1 else "Sekunden"], Farben.SIGNAL]
	if _schleuse.ist_offen(Schleuse.Seite.INNEN):
		return ["Innere Tür offen", Farben.MOOS]
	if _schleuse.ist_offen(Schleuse.Seite.AUSSEN):
		return ["Äußere Tür offen, keine Luft", Farben.SIGNAL]
	return ["Innere Tür ist frei", Farben.MOOS] if _schleuse.druck == 1.0 else ["Äußere Tür ist frei", Farben.LUFT]


func _draw() -> void:
	var schrift := get_theme_default_font()
	var druck := _schleuse.druck
	draw_rect(Rect2(Vector2.ZERO, size), Farben.TINTE_TIEF)
	draw_string(schrift, Vector2(RAND, 48), "Schleuse", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Farben.PAPIER)
	_balken(78.0, "Druck", "%d %%" % roundi(druck * 100.0), druck, Farben.LUFT)
	_balken(152.0, "Sauerstoff", "%d %%" % roundi(druck * 21.0), druck, Farben.MOOS)
	var meldung := _meldung()
	draw_rect(Rect2(0, size.y - 54, size.x, 54), meldung[1])
	draw_string(schrift, Vector2(RAND, size.y - 18), meldung[0], HORIZONTAL_ALIGNMENT_LEFT, size.x - 2.0 * RAND, 24, Farben.TINTE_TIEF)


func _balken(y: float, name_: String, wert: String, anteil: float, farbe: Color) -> void:
	var schrift := get_theme_default_font()
	var breit := size.x - 2.0 * RAND
	draw_string(schrift, Vector2(RAND, y + 20), name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Farben.PAPIER)
	draw_string(schrift, Vector2(RAND, y + 20), wert, HORIZONTAL_ALIGNMENT_RIGHT, breit, 24, Farben.PAPIER)
	draw_rect(Rect2(RAND, y + 32, breit, 18), Farben.TINTE)
	draw_rect(Rect2(RAND, y + 32, breit * anteil, 18), farbe)
