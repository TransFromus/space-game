class_name Haltekreis
extends Control
## Der Kreis um die Bildmitte. Er füllt sich, solange man eine Taste hält, zum Beispiel beim Aufheben eines Schiffsteils.

const RADIUS := 24.0

## Von 0 (leer, dann ist er nicht zu sehen) bis 1 (voll).
var anteil: float = 0.0:
	set(neu):
		if neu != anteil:
			anteil = neu
			visible = neu > 0.0
			queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER)
	visible = false


func _draw() -> void:
	draw_arc(Vector2.ZERO, RADIUS, 0.0, TAU, 48, Color(Farben.TINTE_TIEF, 0.6), 8.0, true)
	draw_arc(Vector2.ZERO, RADIUS, -PI / 2.0, -PI / 2.0 + TAU * anteil, 48, Farben.PAPIER, 5.0, true)
