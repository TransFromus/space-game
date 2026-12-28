class_name Hotbarleiste
extends HBoxContainer
## Zeigt die neun Plätze der Hotbar. Es gibt sie unten im Bild und im Inventar.

signal geklickt(platz: int)

const PLATZ := Vector2(50, 50)

## Der Platz, der gerade umrandet ist.
var markiert: int = 0
var _bilder: Array[Vorschau] = []
var _spieler: Spieler


func _init(spieler: Spieler) -> void:
	_spieler = spieler
	add_theme_constant_override("separation", 4)
	for i in Hotbar.PLAETZE:
		var fach := Panel.new()
		fach.custom_minimum_size = PLATZ
		fach.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				geklickt.emit(i))
		var bild := Vorschau.new(PLATZ - Vector2(6, 6))
		bild.position = Vector2(3, 3)
		fach.add_child(bild)
		_bilder.append(bild)
		var nummer := Fenster.schild(str(i + 1), 11)
		nummer.position = Vector2(5, 1)
		nummer.modulate = Color(1, 1, 1, 0.7)
		nummer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fach.add_child(nummer)
		add_child(fach)


func auffrischen() -> void:
	var stufen := _spieler.verbesserungen.stufen
	for i in Hotbar.PLAETZE:
		var werkzeug := _spieler.hotbar.plaetze[i]
		var farbe := Color(1.0, 0.82, 0.35) if i == markiert else Color(0.42, 0.46, 0.54)
		(get_child(i) as Panel).add_theme_stylebox_override("panel", Fach.rahmen(farbe))
		(get_child(i) as Panel).tooltip_text = werkzeug
		if werkzeug.is_empty():
			_bilder[i].zeigen("", Callable())
		elif werkzeug == Laser.GERAET:
			_bilder[i].zeigen(werkzeug + _spieler.laser.aktiv, Aussehen.laser.bind(_spieler.laser.aktiv), Vorschaubilder.LASERBLICK)
		else:
			var glanz := "%s %d %d" % [werkzeug, stufen.get("Scharfe Klingen", 0), stufen.get("Gehärtetes Eisen", 0)]
			_bilder[i].zeigen(glanz, Aussehen.werkzeug.bind(werkzeug, stufen), Vorschau.VORN)
