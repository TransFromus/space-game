extends GridContainer
## Regler für die Einstellungen. Wird im Titelbild und im Pausenmenü benutzt.

var tastenfeld := Tastenfeld.new()


func _ready() -> void:
	_regler("Gesamtlautstärke", Einstellungen.lautstaerke, 1.0, func(wert: float) -> void: Einstellungen.lautstaerke = wert)
	_regler("Musik", Einstellungen.musik, 1.0, func(wert: float) -> void: Einstellungen.musik = wert)
	_regler("Sprache Begleiter", Einstellungen.sprache_begleiter, 1.0,
			func(wert: float) -> void: Einstellungen.sprache_begleiter = wert)
	_regler("Sprache Computer", Einstellungen.sprache_computer, 1.0,
			func(wert: float) -> void: Einstellungen.sprache_computer = wert)
	_regler("Effekte", Einstellungen.effekte, 1.0, func(wert: float) -> void: Einstellungen.effekte = wert)
	_regler("Maus", Einstellungen.maus, 3.0, func(wert: float) -> void: Einstellungen.maus = maxf(wert, 0.1))
	_beschriften("Vollbild")
	var schalter := CheckButton.new()
	schalter.focus_mode = Control.FOCUS_NONE
	schalter.button_pressed = Einstellungen.vollbild
	schalter.toggled.connect(func(an: bool) -> void:
		Einstellungen.vollbild = an
		_uebernehmen())
	add_child(schalter)
	_beschriften("Steuerung")
	var tasten := Button.new()
	tasten.text = "Tasten ändern"
	tasten.focus_mode = Control.FOCUS_NONE
	tasten.pressed.connect(tastenfeld.oeffnen)
	add_child(tasten)
	add_child(tastenfeld)


func _regler(titel: String, wert: float, hoechstens: float, setzen: Callable) -> void:
	_beschriften(titel)
	var regler := HSlider.new()
	regler.focus_mode = Control.FOCUS_NONE
	regler.custom_minimum_size = Vector2(220, 24)
	regler.max_value = hoechstens
	regler.step = 0.05
	regler.value = wert
	regler.value_changed.connect(func(neu: float) -> void:
		setzen.call(neu)
		_uebernehmen())
	add_child(regler)


func _beschriften(titel: String) -> void:
	var schild := Label.new()
	schild.text = titel
	add_child(schild)


func _uebernehmen() -> void:
	Einstellungen.anwenden()
	Einstellungen.speichern()
