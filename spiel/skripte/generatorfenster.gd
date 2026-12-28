class_name Generatorfenster
extends Fenster
## Das Fenster des Generators. Hier legt man von Hand Holz oder Kohle ein, sieht, wie lange es noch reicht, und baut ihn aus.
## Klick auf Brennstoff im Rucksack legt ein Stück ein, Umschalt und Klick macht voll.

var generator: Generator
var _lage := schild("")
var _glut := ProgressBar.new()
## Zu jedem Brennstoff, was in seiner Zeile steht: wie viel darin liegt und die beiden Knöpfe.
var _mengen: Dictionary[String, Label] = {}
var _eins: Dictionary[String, Button] = {}
var _voll: Dictionary[String, Button] = {}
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
	var zeilen := galerie(5)
	zeilen.add_theme_constant_override("h_separation", 12)
	for art in Generator.BRENNSTOFFE:
		zeilen.add_child(Karte.icon(art, 34))
		var name_ := schild(art)
		name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		zeilen.add_child(name_)
		_mengen[art] = schild("")
		zeilen.add_child(_mengen[art])
		_eins[art] = _knopf(zeilen, func() -> void: _einlegen(art, 1))
		_eins[art].text = "1 einlegen"
		_voll[art] = _knopf(zeilen, func() -> void: _einlegen(art, _passt(art)))
	inhalt.add_child(schild("Rucksack", "Ueberschrift"))
	_rucksack.columns = Inventarfenster.SPALTEN
	inhalt.add_child(_rucksack)
	inhalt.add_child(schild("Generator verbessern", "Ueberschrift"))
	_karte = karte_anlegen(galerie(1), _ausbau.text, func() -> void: spieler.verbesserungen.kaufen(_ausbau))


func _knopf(wohin: Control, aktion: Callable) -> Button:
	var knopf := Button.new()
	knopf.focus_mode = Control.FOCUS_NONE
	knopf.pressed.connect(aktion)
	wohin.add_child(knopf)
	return knopf


func zeigen(neuer: Generator) -> void:
	generator = neuer
	aufmachen()


func standardinfo() -> String:
	return "Klick auf Holz oder Kohle im Rucksack legt ein Stück ein, Umschalt und Klick macht voll."


## So viel davon passt hinein und ist auch da.
func _passt(art: String) -> int:
	return mini(generator.platz(art), spieler.inventar.verfuegbar(art))


func _einlegen(art: String, menge: int) -> void:
	generator.einlegen(spieler, art, menge)
	auffrischen()


func _fach_geklickt(event: InputEvent, nummer: int) -> void:
	if not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var fach := spieler.inventar.rucksack.inhalt[nummer]
	if not fach.is_empty() and Generator.BRENNSTOFFE.has(fach.art):
		_einlegen(fach.art, _passt(fach.art) if event.shift_pressed else 1)


func auffrischen() -> void:
	super()
	_lage.text = generator.lage() + (". Im Feuer: " + generator.im_feuer if generator.laeuft() else "")
	_glut.max_value = generator.brenndauer(generator.im_feuer) if generator.laeuft() else 1.0
	_glut.value = generator.brennrest
	for art in Generator.BRENNSTOFFE:
		_mengen[art].text = "%d von %d, je %d Sekunden" % [generator.vorrat.get(art, 0), Generator.FASSUNG, roundi(generator.brenndauer(art))]
		_eins[art].disabled = _passt(art) < 1
		_voll[art].text = "Voll machen (%d)" % _passt(art)
		_voll[art].disabled = _passt(art) < 2
	var inhalt_ := spieler.inventar.rucksack.inhalt
	while _rucksack.get_child_count() < inhalt_.size():
		var fach := Fach.new()
		fach.gui_input.connect(_fach_geklickt.bind(_rucksack.get_child_count()))
		_rucksack.add_child(fach)
	for i in inhalt_.size():
		(_rucksack.get_child(i) as Fach).zeigen(inhalt_[i])
	verbesserung_zeigen(_karte, _ausbau, spieler.verbesserungen.stufe(_ausbau.name))
