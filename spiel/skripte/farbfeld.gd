class_name Farbfeld
extends Button
## Ein kleines Quadrat in einer Farbe, die man wählen kann. Das gewählte hat einen hellen Rand.

const GROESSE := Vector2(30, 28)

var farbe: Color
var gewaehlt: bool = false:
	set(neu):
		gewaehlt = neu
		queue_redraw()


func _init(name_: String, neue_farbe: Color) -> void:
	farbe = neue_farbe
	tooltip_text = name_
	flat = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = GROESSE
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)


func _draw() -> void:
	var stil := StyleBoxFlat.new()
	stil.bg_color = farbe
	stil.set_corner_radius_all(6)
	stil.set_border_width_all(3 if gewaehlt else 1)
	stil.border_color = Farben.PAPIER if gewaehlt or is_hovered() else Farben.TINTE_RAND
	var platz := Rect2(Vector2.ZERO, size)
	if gewaehlt:
		# Zwischen Farbe und Rand bleibt ein dunkler Spalt, sonst sieht man den Rand auf hellen Farben nicht.
		var spalt := stil.duplicate()
		spalt.bg_color = Farben.TINTE_TIEF
		draw_style_box(spalt, platz)
		platz = platz.grow(-5)
		stil.set_border_width_all(0)
		stil.set_corner_radius_all(3)
	draw_style_box(stil, platz)
