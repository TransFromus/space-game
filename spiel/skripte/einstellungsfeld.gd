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
	_schalter("Vollbild", Einstellungen.vollbild, func(an: bool) -> void: Einstellungen.vollbild = an)
	_grafikstufen()
	_schalter("Entwicklermodus", Einstellungen.entwicklermodus, func(an: bool) -> void: Einstellungen.entwicklermodus = an,
			"zeigt Bildrate und Eingabeverzögerung")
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


## Vor dem Schalter kann klein stehen, was er tut.
func _schalter(titel: String, an: bool, setzen: Callable, erklaerung: String = "") -> void:
	_beschriften(titel)
	var schalter := CheckButton.new()
	schalter.focus_mode = Control.FOCUS_NONE
	schalter.button_pressed = an
	schalter.toggled.connect(func(neu: bool) -> void:
		setzen.call(neu)
		_uebernehmen())
	if erklaerung.is_empty():
		add_child(schalter)
		return
	var reihe := HBoxContainer.new()
	var schild := Label.new()
	schild.text = erklaerung
	schild.theme_type_variation = "Klein"
	schild.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reihe.add_child(schild)
	reihe.add_child(schalter)
	add_child(reihe)


## Ein Knopf je Stufe aus grafik.gd. Es ist immer genau einer gedrückt.
func _grafikstufen() -> void:
	_beschriften("Grafik")
	var reihe := HBoxContainer.new()
	var gruppe := ButtonGroup.new()
	for i in Grafik.STUFEN.size():
		var knopf := Button.new()
		knopf.text = Grafik.STUFEN[i].name
		knopf.focus_mode = Control.FOCUS_NONE
		knopf.toggle_mode = true
		knopf.button_group = gruppe
		knopf.button_pressed = i == Einstellungen.grafik
		knopf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		knopf.pressed.connect(func() -> void:
			Einstellungen.grafik = i
			_uebernehmen())
		reihe.add_child(knopf)
	add_child(reihe)


func _beschriften(titel: String) -> void:
	var schild := Label.new()
	schild.text = titel
	add_child(schild)


func _uebernehmen() -> void:
	Einstellungen.anwenden()
	Einstellungen.speichern()
