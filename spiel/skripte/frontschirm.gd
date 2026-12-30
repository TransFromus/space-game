class_name Frontschirm
extends Control
## Ein vorderer Monitor auf der Brücke. Links die Karte mit der Grenze der Flugzone, rechts der Zustand des Schiffs.
## Er zeichnet sich nur neu, wenn sich etwas geändert hat.

enum Art { FLUGZONE, SYSTEME }

const RAND := 12.0

@export var art: Art = Art.FLUGZONE

var _stand: Array = []
## Die Karte: der Rand der Insel und die Grenze, in Metern.
var _kueste := PackedVector2Array()
var _grenze := PackedVector2Array()
var _ort := Vector2.ZERO
var _gier: float = 0.0
var _rest: float = -1.0
var _warnung: bool = false
var _zeilen: Array = []


## Zeigt, wo das Schiff ist. rest sind die Meter bis zur Grenze, unter 0 steht das Schiff am Boden.
func karte_zeigen(zone: Flugzone, ort: Vector2, gier: float, rest: float, warnung: bool) -> void:
	var neu := [ort.round(), roundi(rad_to_deg(gier)), roundi(rest), warnung, zone.kueste().size()]
	if neu == _stand:
		return
	_stand = neu
	if _kueste.size() != zone.kueste().size():
		_kueste = zone.kueste()
		var weit := Geometry2D.offset_polygon(_kueste, Flugzone.WEITE, Geometry2D.JOIN_ROUND)
		_grenze = weit[0] if weit else PackedVector2Array()
	_ort = ort
	_gier = gier
	_rest = rest
	_warnung = warnung
	_neu()


## Jede Zeile ist [Name, Wert, Farbe].
func systeme_zeigen(zeilen: Array) -> void:
	if zeilen == _stand:
		return
	_stand = zeilen
	_zeilen = zeilen
	_neu()


func _neu() -> void:
	queue_redraw()
	(get_viewport() as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Farben.SIGNAL if _warnung else Farben.TINTE)
	if art == Art.FLUGZONE:
		_karte_malen()
	else:
		_liste_malen()


func _karte_malen() -> void:
	var schrift := get_theme_default_font()
	var hell := Farben.TINTE_TIEF if _warnung else Farben.PAPIER
	draw_string(schrift, Vector2(RAND, 26), "Flugzone", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, hell)
	var mitte := size.y / 2.0
	if _grenze.is_empty():
		draw_string(schrift, Vector2(RAND, mitte + 8), "Wird beim Start vermessen", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, hell)
		return
	draw_string(schrift, Vector2(RAND, mitte + 4), "Bis zur Grenze", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, hell)
	draw_string(schrift, Vector2(RAND, mitte + 34), "%d m" % roundi(_rest) if _rest >= 0.0 else "–", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, hell)
	if _warnung:
		draw_string(schrift, Vector2(RAND, size.y - 14), "Bitte umkehren", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, hell)
	# Die Karte füllt die rechte Seite. Norden ist oben.
	var weite := 1.0
	for punkt in _grenze:
		weite = maxf(weite, maxf(absf(punkt.x), absf(punkt.y)))
	var masstab := (size.y / 2.0 - 8.0) / weite
	draw_set_transform(Vector2(size.x - size.y / 2.0 - 4.0, mitte), 0.0, Vector2.ONE * masstab)
	draw_colored_polygon(_grenze, Farben.TINTE_HELL)
	draw_polyline(_grenze + PackedVector2Array([_grenze[0]]), Farben.PAPIER if _warnung else Farben.SIGNAL, 2.5 / masstab)
	draw_colored_polygon(_kueste, Farben.MOOS)
	draw_set_transform(Vector2(size.x - size.y / 2.0 - 4.0, mitte) + _ort * masstab, -_gier)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -9), Vector2(6, 7), Vector2(0, 3), Vector2(-6, 7)]), Farben.TINTE_TIEF)
	draw_set_transform(Vector2.ZERO)


func _liste_malen() -> void:
	var schrift := get_theme_default_font()
	draw_string(schrift, Vector2(RAND, 26), "Schiff", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Farben.PAPIER)
	for i in _zeilen.size():
		var y := 50.0 + i * 21.5
		draw_circle(Vector2(RAND + 5, y - 5), 4.5, _zeilen[i][2])
		draw_string(schrift, Vector2(RAND + 18, y), _zeilen[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Farben.PAPIER)
		draw_string(schrift, Vector2(size.x / 2.0, y), _zeilen[i][1], HORIZONTAL_ALIGNMENT_RIGHT, size.x / 2.0 - RAND, 15, Farben.PAPIER)
