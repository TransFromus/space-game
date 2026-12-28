class_name Stationsfenster
extends Fenster
## Das Fenster einer Drohnenstation: ihr Tank, ihr Speicher und Verbesserungen für ihre Drohne.
## Die Drohne wählt selbst, was sie holt. Wer etwas Bestimmtes braucht, kann es ihr hier vorgeben.

var station: Drohnenstation
var _lage := schild("")
var _wahl: Dictionary[String, Button] = {}
var _tank := schild("")
var _einfuellen := Button.new()
var _speicher := HBoxContainer.new()
var _karten: Array[Karte] = []


func _ready() -> void:
	super()
	titel.text = "Drohnenstation"
	inhalt.add_child(_lage)
	var sammeln := _reihe("Die Drohne sammelt")
	var gruppe := ButtonGroup.new()
	# Der erste Knopf ist die Voreinstellung: Ohne Vorgabe entscheidet die Drohne.
	for art: String in [""] + Planeten.rohstoffe():
		var knopf := Button.new()
		knopf.text = art if art else "Selbst wählen"
		if art:
			knopf.icon = Rohstoffe.icon(art)
			knopf.expand_icon = true
		knopf.custom_minimum_size = Vector2(110, 40)
		knopf.focus_mode = Control.FOCUS_NONE
		knopf.toggle_mode = true
		knopf.button_group = gruppe
		knopf.pressed.connect(_sammeln_lassen.bind(art))
		sammeln.add_child(knopf)
		_wahl[art] = knopf
	var tanken := _reihe("Tank")
	tanken.add_child(_tank)
	_einfuellen.focus_mode = Control.FOCUS_NONE
	_einfuellen.pressed.connect(func() -> void:
		station.holz_einfuellen(_passt_in_den_tank())
		auffrischen())
	tanken.add_child(_einfuellen)
	_reihe("Speicher").add_child(_speicher)
	inhalt.add_child(schild("Drohne und Station verbessern", "Ueberschrift"))
	var reihe := galerie(3)
	for eintrag in Drohnenstation.VERBESSERUNGEN:
		_karten.append(karte_anlegen(reihe, eintrag.text, func() -> void: station.kaufen(eintrag)))


func _reihe(text: String) -> HBoxContainer:
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 10)
	var name_ := schild(text, "Ueberschrift")
	name_.custom_minimum_size.x = 170
	reihe.add_child(name_)
	inhalt.add_child(reihe)
	return reihe


func zeigen(neue: Drohnenstation) -> void:
	station = neue
	aufmachen()


func standardinfo() -> String:
	return "Klick auf ein Fach nimmt den Inhalt in den Rucksack. Wählt die Drohne selbst, holt sie Nahes, von dem du wenig hast."


func _sammeln_lassen(art: String) -> void:
	station.sammelt = art
	Klang.spielen("klick")
	auffrischen()


## Zehn auf einmal, oder so viel, wie noch passt und wie man hat.
func _passt_in_den_tank() -> int:
	return mini(mini(10, Drohnenstation.TANK - station.holz), maxi(spieler.inventar.verfuegbar("Holz"), 1))


func herausnehmen(nummer: int) -> void:
	var fach := station.speicher.inhalt[nummer]
	if fach.is_empty():
		return
	var rest := spieler.inventar.hinzufuegen(fach.art, fach.anzahl)
	station.speicher.inhalt[nummer] = {} if rest == 0 else {"art": fach.art, "anzahl": rest}
	Klang.spielen("klick")


func auffrischen() -> void:
	super()
	_lage.text = station.lage()
	for art in _wahl:
		_wahl[art].set_pressed_no_signal(art == station.sammelt)
	_tank.text = "%d von %d Holz" % [station.holz, Drohnenstation.TANK]
	_einfuellen.text = "%d Holz einfüllen" % _passt_in_den_tank()
	_einfuellen.disabled = _passt_in_den_tank() <= 0 or not spieler.inventar.reicht_fuer({"Holz": _passt_in_den_tank()})
	for kind in _speicher.get_children():
		kind.queue_free()
	for i in station.speicher.inhalt.size():
		var fach := Fach.new()
		fach.zeigen(station.speicher.inhalt[i])
		fach.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.pressed:
				herausnehmen(i)
				auffrischen())
		_speicher.add_child(fach)
	for i in _karten.size():
		var eintrag := Drohnenstation.VERBESSERUNGEN[i]
		verbesserung_zeigen(_karten[i], eintrag, station.stufe(eintrag.name))
