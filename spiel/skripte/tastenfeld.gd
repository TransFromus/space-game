class_name Tastenfeld
extends CanvasLayer
## Liste aller Tasten. Ein Klick auf eine Taste wartet auf die neue.

## Diese Aktion bekommt gerade eine neue Taste. Leer heißt: Es wird auf nichts gewartet.
var wartet_auf: String = ""

var _knoepfe: Dictionary[String, Button] = {}
var _hilfe := Label.new()


func _init() -> void:
	layer = 20
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dunkel := ColorRect.new()
	dunkel.color = Color(Farben.TINTE, 0.97)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dunkel)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(mitte)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 12)
	mitte.add_child(liste)
	var titel := Label.new()
	titel.text = "Tasten"
	titel.theme_type_variation = "Titel"
	liste.add_child(titel)
	liste.add_child(_hilfe)
	var rolle := ScrollContainer.new()
	rolle.custom_minimum_size = Vector2(560, 400)
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	liste.add_child(rolle)
	var gitter := GridContainer.new()
	gitter.columns = 2
	gitter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gitter.add_theme_constant_override("h_separation", 24)
	rolle.add_child(gitter)
	for aktion in Tasten.LISTE:
		var schild := Label.new()
		schild.text = Tasten.LISTE[aktion]
		schild.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gitter.add_child(schild)
		var knopf := _knopf("", _warten.bind(aktion))
		knopf.custom_minimum_size.x = 230
		gitter.add_child(knopf)
		_knoepfe[aktion] = knopf
	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 12)
	unten.add_child(_knopf("Fertig", schliessen))
	unten.add_child(_knopf("Alle zurücksetzen", _zuruecksetzen))
	liste.add_child(unten)


func _knopf(text: String, aktion: Callable) -> Button:
	var knopf := Button.new()
	knopf.text = text
	knopf.focus_mode = Control.FOCUS_NONE
	knopf.pressed.connect(aktion)
	return knopf


func oeffnen() -> void:
	visible = true
	_warten("")


func schliessen() -> void:
	visible = false
	wartet_auf = ""


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var ist_taste: bool = event is InputEventKey and event.pressed and not event.echo
	if wartet_auf.is_empty():
		if ist_taste:
			# Solange die Liste offen ist, darf keine Taste das Spiel dahinter steuern.
			get_viewport().set_input_as_handled()
			if event.physical_keycode == KEY_ESCAPE:
				schliessen()
		return
	if not ist_taste and not (event is InputEventMouseButton and event.pressed):
		return
	get_viewport().set_input_as_handled()
	var neu: InputEvent
	if ist_taste:
		neu = InputEventKey.new()
		neu.physical_keycode = event.physical_keycode
	else:
		neu = InputEventMouseButton.new()
		neu.button_index = event.button_index
	Tasten.belegen(wartet_auf, neu)
	Einstellungen.speichern()
	_warten("")


func _warten(aktion: String) -> void:
	wartet_auf = aktion
	_hilfe.text = "Klicke auf eine Taste, um sie zu ändern." if aktion.is_empty() \
			else "Drücke jetzt die neue Taste für: %s" % Tasten.LISTE[aktion]
	for eintrag in _knoepfe:
		_knoepfe[eintrag].text = "..." if eintrag == aktion else Tasten.name_von(eintrag)


func _zuruecksetzen() -> void:
	Tasten.zuruecksetzen()
	Einstellungen.speichern()
	_warten("")
