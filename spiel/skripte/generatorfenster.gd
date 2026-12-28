class_name Generatorfenster
extends Fenster
## Das Fenster des Generators. Hier legt man von Hand Holz ein, sieht, wie lange es noch reicht, und baut ihn aus.
## Klick auf Holz im Rucksack legt ein Stück ein, Umschalt und Klick macht voll.

var generator: Generator
var _lage := schild("")
var _glut := ProgressBar.new()
var _eins := Button.new()
var _voll := Button.new()
var _rucksack := GridContainer.new()
var _ausbau: Dictionary = Verbesserungen.finden("Sparsamer Generator")
var _karte: Karte


func _ready() -> void:
	super()
	titel.text = "Generator"
	inhalt.add_child(_lage)
	_glut.show_percentage = false
	_glut.theme_type_variation = "Glutleiste"
	_glut.custom_minimum_size = Vector2(560, 20)
	inhalt.add_child(_glut)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 10)
	for knopf: Button in [_eins, _voll]:
		knopf.focus_mode = Control.FOCUS_NONE
		reihe.add_child(knopf)
	_eins.pressed.connect(_einlegen.bind(1))
	_voll.pressed.connect(func() -> void: _einlegen(_passt()))
	inhalt.add_child(reihe)
	inhalt.add_child(schild("Rucksack", "Ueberschrift"))
	_rucksack.columns = Inventarfenster.SPALTEN
	inhalt.add_child(_rucksack)
	inhalt.add_child(schild("Generator verbessern", "Ueberschrift"))
	_karte = karte_anlegen(galerie(1), _ausbau.text, func() -> void: spieler.verbesserungen.kaufen(_ausbau))


func zeigen(neuer: Generator) -> void:
	generator = neuer
	aufmachen()


func standardinfo() -> String:
	return "Klick auf Holz im Rucksack legt ein Stück ein, Umschalt und Klick macht voll."


## So viel Holz passt hinein und ist auch da.
func _passt() -> int:
	return mini(generator.platz(spieler), spieler.inventar.verfuegbar("Holz"))


func _einlegen(menge: int) -> void:
	generator.einlegen(spieler, menge)
	auffrischen()


func _fach_geklickt(event: InputEvent, nummer: int) -> void:
	if not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var fach := spieler.inventar.rucksack.inhalt[nummer]
	if not fach.is_empty() and fach.art == "Holz":
		_einlegen(_passt() if event.shift_pressed else 1)


func auffrischen() -> void:
	super()
	_lage.text = generator.lage()
	_glut.max_value = generator.hoechstzeit
	_glut.value = generator.brennzeit
	_eins.text = "1 Holz einlegen"
	_voll.text = "Voll machen (%d Holz)" % _passt()
	_eins.disabled = _passt() < 1
	_voll.disabled = _passt() < 2
	var inhalt_ := spieler.inventar.rucksack.inhalt
	while _rucksack.get_child_count() < inhalt_.size():
		var fach := Fach.new()
		fach.gui_input.connect(_fach_geklickt.bind(_rucksack.get_child_count()))
		_rucksack.add_child(fach)
	for i in inhalt_.size():
		(_rucksack.get_child(i) as Fach).zeigen(inhalt_[i])
	verbesserung_zeigen(_karte, _ausbau, spieler.verbesserungen.stufe(_ausbau.name))
