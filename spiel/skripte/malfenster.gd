class_name Malfenster
extends Fenster
## Hier sucht man aus, womit der Farbroller streicht.

var _farben: Dictionary[String, Farbfeld] = {}
var _muster: Dictionary[String, Button] = {}
var _ohne: Button
var _name := schild("", "Klein")
## Eine Wand, wie sie nachher aussieht.
var _probe := Vorschau.new(Vector2(300, 240))


func _ready() -> void:
	super()
	titel.text = "Farbroller"
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 18)
	inhalt.add_child(reihe)
	reihe.add_child(_probe)
	var rechts := VBoxContainer.new()
	rechts.add_theme_constant_override("separation", 8)
	reihe.add_child(rechts)
	rechts.add_child(schild("Farbe", "Ueberschrift"))
	var felder := galerie(6, rechts)
	for farbe in Anstrich.farben():
		var feld := Farbfeld.new(farbe, Anstrich.farben()[farbe])
		feld.custom_minimum_size = Vector2(46, 38)
		feld.pressed.connect(_waehlen.bind("farbe", farbe))
		felder.add_child(feld)
		_farben[farbe] = feld
	_ohne = knopf(rechts, _waehlen.bind("farbe", Anstrich.OHNE))
	_ohne.text = Anstrich.OHNE
	_ohne.toggle_mode = true
	rechts.add_child(schild("Muster", "Ueberschrift"))
	var liste := galerie(3, rechts)
	for muster in Anstrich.MUSTER:
		_muster[muster] = knopf(liste, _waehlen.bind("muster", muster))
		_muster[muster].text = muster
		_muster[muster].toggle_mode = true
		_muster[muster].custom_minimum_size.x = 100
	rechts.add_child(_name)
	knopf(rechts, schliessen).text = "Fertig"


func standardinfo() -> String:
	return Tasten.einsetzen("{abbauen} streicht, was du ansiehst. Gedrückt halten streicht mehrere nacheinander.")


func _waehlen(was: String, wert: String) -> void:
	spieler.maler.waehlen(was, wert)
	Klang.spielen("klick")
	auffrischen()


func auffrischen() -> void:
	if not visible:
		return
	var wahl := spieler.maler.wahl
	for farbe in _farben:
		_farben[farbe].gewaehlt = farbe == wahl.farbe
	for muster in _muster:
		_muster[muster].set_pressed_no_signal(muster == wahl.muster)
	_ohne.set_pressed_no_signal(wahl.farbe == Anstrich.OHNE)
	_name.text = "%s, %s" % [wahl.farbe, wahl.muster]
	_probe.zeigen(str(wahl), func() -> Node3D:
		var wand := Aussehen.bauteil(Rezepte.finden("Wand"))
		Anstrich.zeigen(wand, wahl)
		return wand, Vorschau.SCHRAEG)
