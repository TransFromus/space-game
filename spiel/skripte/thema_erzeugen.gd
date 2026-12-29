extends Node
## Werkzeug für Entwickler: baut das Aussehen aller Bedienelemente aus der Palette in farben.gd
## und speichert es als oberflaeche.tres. Im Editor diese Szene öffnen und F6 drücken.

const DATEI := "res://oberflaeche.tres"

var _thema := Theme.new()


func _ready() -> void:
	_thema.default_font_size = 16
	_schriften()
	_knoepfe()
	_flaechen()
	_leisten()
	_regler()
	var fehler := ResourceSaver.save(_thema, DATEI)
	print("Oberfläche gespeichert" if fehler == OK else "Speichern ging nicht: " + error_string(fehler))
	get_tree().quit(fehler)


## Schriftgrößen gibt es nur diese. "Anzeige" ist Schrift, die ohne Fenster direkt über dem Spiel steht.
func _schriften() -> void:
	_thema.set_color("font_color", "Label", Farben.PAPIER)
	_thema.set_color("font_outline_color", "Label", Farben.TINTE_TIEF)
	_schrift("Grosstitel", 56)
	_schrift("Spielname", 56)
	_thema.set_color("font_color", "Spielname", Farben.TINTE)
	_schrift("Titel", 26)
	_schrift("Ueberschrift", 19)
	_schrift("Klein", 13)
	_schrift("Winzig", 11)
	_schrift("Anzeige", 18, 6)
	_schrift("AnzeigeKlein", 15, 5)
	_schrift("Gut", 16)
	_thema.set_color("font_color", "Gut", Farben.MOOS_SCHRIFT)
	_schrift("Warnung", 16)
	_thema.set_color("font_color", "Warnung", Farben.SIGNAL_SCHRIFT)


func _schrift(name_: String, groesse: int, rand: int = 0) -> void:
	_thema.set_type_variation(name_, "Label")
	_thema.set_font_size("font_size", name_, groesse)
	if rand > 0:
		_thema.set_constant("outline_size", name_, rand)


func _knoepfe() -> void:
	for art: String in ["Button", "CheckButton"]:
		_thema.set_color("font_color", art, Farben.PAPIER)
		_thema.set_color("font_hover_color", art, Farben.PAPIER)
		_thema.set_color("font_pressed_color", art, Farben.TINTE_TIEF if art == "Button" else Farben.PAPIER)
		_thema.set_color("font_hover_pressed_color", art, Farben.TINTE_TIEF if art == "Button" else Farben.PAPIER)
		_thema.set_color("font_focus_color", art, Farben.PAPIER)
		_thema.set_color("font_disabled_color", art, Color(Farben.PAPIER, 0.45))
	_thema.set_stylebox("normal", "Button", _kasten(Farben.TINTE_HELL, Farben.TINTE_RAND, 1, 12, 6))
	_thema.set_stylebox("hover", "Button", _kasten(Farben.TINTE_RAND, Farben.PAPIER, 1, 12, 6))
	_thema.set_stylebox("pressed", "Button", _kasten(Farben.SIGNAL, Farben.SIGNAL, 1, 12, 6))
	_thema.set_stylebox("hover_pressed", "Button", _kasten(Farben.SIGNAL, Farben.PAPIER, 1, 12, 6))
	_thema.set_stylebox("disabled", "Button", _kasten(Color(Farben.TINTE_HELL, 0.45), Color(Farben.TINTE_RAND, 0.45), 1, 12, 6))
	_thema.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	_thema.set_type_variation("Grossknopf", "Button")
	_thema.set_font_size("font_size", "Grossknopf", 20)
	for stil: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		_thema.set_stylebox(stil, "CheckButton", StyleBoxEmpty.new())
	_thema.set_icon("checked", "CheckButton", load("res://icons/schalter_an.svg"))
	_thema.set_icon("unchecked", "CheckButton", load("res://icons/schalter_aus.svg"))


func _flaechen() -> void:
	_thema.set_stylebox("panel", "PanelContainer", _kasten(Color(Farben.TINTE, 0.97), Farben.TINTE_RAND, 1))
	# Unter dem Text, den der Begleiter sagt, soll man die Welt noch ahnen.
	_thema.set_type_variation("Sprechblase", "PanelContainer")
	_thema.set_stylebox("panel", "Sprechblase", _kasten(Color(Farben.TINTE, 0.85), Farben.LUFT, 0))
	_thema.set_type_variation("Banner", "PanelContainer")
	_thema.set_stylebox("panel", "Banner", _kasten(Color(Farben.TINTE, 0.97), Farben.SIGNAL, 3))
	_thema.set_type_variation("Fach", "Panel")
	_thema.set_stylebox("panel", "Fach", _kasten(Color(Farben.TINTE_HELL, 0.9), Farben.TINTE_RAND, 2))
	_thema.set_type_variation("FachGewaehlt", "Panel")
	_thema.set_stylebox("panel", "FachGewaehlt", _kasten(Color(Farben.TINTE_HELL, 0.9), Farben.SIGNAL, 3))
	_thema.set_type_variation("FachOhneRahmen", "Panel")
	_thema.set_stylebox("panel", "FachOhneRahmen", StyleBoxEmpty.new())
	# Der Rahmen um das ganze Bild, wenn man verletzt ist.
	_thema.set_type_variation("Gefahrenrahmen", "Panel")
	var rahmen := _kasten(Farben.SIGNAL, Farben.SIGNAL, 14)
	rahmen.draw_center = false
	rahmen.set_corner_radius_all(0)
	_thema.set_stylebox("panel", "Gefahrenrahmen", rahmen)
	_thema.set_stylebox("panel", "TooltipPanel", _kasten(Farben.TINTE, Farben.TINTE_RAND, 1, 8, 4))
	_thema.set_color("font_color", "TooltipLabel", Farben.PAPIER)
	_thema.set_font_size("font_size", "TooltipLabel", 14)


func _leisten() -> void:
	_thema.set_stylebox("background", "ProgressBar", _kasten(Farben.TINTE, Farben.TINTE_TIEF, 2))
	_thema.set_stylebox("fill", "ProgressBar", _fuellung(Farben.MOOS))
	_thema.set_type_variation("Lebensleiste", "ProgressBar")
	_thema.set_stylebox("fill", "Lebensleiste", _fuellung(Farben.SIGNAL))
	_thema.set_type_variation("Luftleiste", "ProgressBar")
	_thema.set_stylebox("fill", "Luftleiste", _fuellung(Farben.LUFT))
	_thema.set_type_variation("Glutleiste", "ProgressBar")
	_thema.set_stylebox("fill", "Glutleiste", _fuellung(Farben.SIGNAL))


func _regler() -> void:
	var bahn := _kasten(Farben.TINTE_RAND, Farben.TINTE_RAND, 0, 0, 3)
	var voll := _kasten(Farben.LUFT, Farben.LUFT, 0, 0, 3)
	_thema.set_stylebox("slider", "HSlider", bahn)
	_thema.set_stylebox("grabber_area", "HSlider", voll)
	_thema.set_stylebox("grabber_area_highlight", "HSlider", voll)
	for zustand: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		_thema.set_icon(zustand, "HSlider", load("res://icons/regler.svg"))
	_thema.set_stylebox("scroll", "VScrollBar", _kasten(Farben.TINTE_HELL, Farben.TINTE_HELL, 0, 4, 0))
	_thema.set_stylebox("grabber", "VScrollBar", _kasten(Farben.TINTE_RAND, Farben.TINTE_RAND, 0, 4, 0))
	_thema.set_stylebox("grabber_highlight", "VScrollBar", _kasten(Farben.PAPIER, Farben.PAPIER, 0, 4, 0))
	_thema.set_stylebox("grabber_pressed", "VScrollBar", _kasten(Farben.SIGNAL, Farben.SIGNAL, 0, 4, 0))


## Eine einfarbige Fläche mit glattem Rand. Schatten und Verläufe gibt es nirgends.
func _kasten(farbe: Color, rand: Color, dicke: int, innen_x: int = 0, innen_y: int = 0) -> StyleBoxFlat:
	var stil := StyleBoxFlat.new()
	stil.bg_color = farbe
	stil.border_color = rand
	stil.set_border_width_all(dicke)
	stil.set_corner_radius_all(6)
	stil.content_margin_left = innen_x
	stil.content_margin_right = innen_x
	stil.content_margin_top = innen_y
	stil.content_margin_bottom = innen_y
	return stil


## Die Füllung sitzt innerhalb des dunklen Randes der Leiste.
func _fuellung(farbe: Color) -> StyleBoxFlat:
	var stil := _kasten(farbe, Farben.TINTE_TIEF, 2)
	stil.set_corner_radius_all(5)
	return stil
