class_name Kleiderschrankfenster
extends Fenster
## Der Charakter-Editor. Links steht die Figur mit dem Begleiter, man dreht sie mit der Maus. Rechts sucht man Helm und
## Farben aus. Was es gibt, steht in kleidung.gd. Jede Änderung sieht man sofort, beim Schließen wird gespeichert.

signal geschlossen

## So viel Platz bekommt die Figur im Bild. Die Mitte liegt auf ihrer Achse, damit sie beim Drehen nicht wandert.
const RAHMEN := AABB(Vector3(-0.45, -0.03, -0.35), Vector3(0.9, 1.98, 0.7))
const BLICK := Vector3(-0.42, 0.14, -1.0)
const BEGLEITER_ORT := Vector3(0.5, 1.6, -0.12)

## Wer vor dem Schrank steht: Lobbyfigur oder Spieler.
var traeger: Node3D
var _figur := Vorschau.new(Vector2(330, 456), true)
var _drehung: float = 0.0
var _felder: Dictionary[String, Array] = {}
var _namen: Dictionary[String, Label] = {}
var _helme: Dictionary[String, Button] = {}


func _ready() -> void:
	super()
	titel.text = "Kleiderschrank"
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 20)
	inhalt.add_child(reihe)
	_figur.mouse_filter = Control.MOUSE_FILTER_STOP
	_figur.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_figur.gui_input.connect(_drehen)
	# Vor dem mittleren Blau erkennt man weiße und dunkle Anzüge gleich gut.
	var buehne := PanelContainer.new()
	var flaeche := StyleBoxFlat.new()
	flaeche.bg_color = Farben.TINTE_RAND
	flaeche.set_corner_radius_all(6)
	buehne.add_theme_stylebox_override("panel", flaeche)
	buehne.add_child(_figur)
	reihe.add_child(buehne)
	var rechts := VBoxContainer.new()
	rechts.add_theme_constant_override("separation", 5)
	reihe.add_child(rechts)
	var gruppe := ""
	for slot in Kleidung.SLOTS:
		if Kleidung.SLOTS[slot].gruppe != gruppe:
			gruppe = Kleidung.SLOTS[slot].gruppe
			rechts.add_child(schild(gruppe, "Ueberschrift"))
			if gruppe == "Raumanzug":
				_helme_anlegen(rechts)
		_farben_anlegen(rechts, slot)
	rechts.add_child(schild("Fertig zusammengestellt", "Ueberschrift"))
	var fertige := HBoxContainer.new()
	rechts.add_child(fertige)
	for name_ in Kleidung.FERTIGE:
		_wahlknopf(fertige, Kleidung.anziehen.bind(Kleidung.FERTIGE[name_])).text = name_
	_wahlknopf(fertige, Kleidung.wuerfeln).text = "Zufällig"
	var unten := HBoxContainer.new()
	unten.alignment = BoxContainer.ALIGNMENT_END
	unten.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	rechts.add_child(unten)
	var fertig := Button.new()
	fertig.text = "Fertig"
	fertig.custom_minimum_size.x = 130
	fertig.focus_mode = Control.FOCUS_NONE
	fertig.pressed.connect(schliessen)
	unten.add_child(fertig)


## Eine Zeile mit der Beschriftung links. Zurück kommt der Platz für die Auswahl.
func _zeile(wohin: Control, text: String) -> HBoxContainer:
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 4)
	var name_ := schild(text)
	name_.custom_minimum_size.x = 160
	zeile.add_child(name_)
	wohin.add_child(zeile)
	return zeile


func _wahlknopf(wohin: Control, aktion: Callable) -> Button:
	return knopf(wohin, func() -> void:
		aktion.call()
		Klang.spielen("klick"))


func _helme_anlegen(wohin: Control) -> void:
	var zeile := _zeile(wohin, "Helm")
	for helm in Kleidung.HELME:
		var neu := _wahlknopf(zeile, Kleidung.helm_aufsetzen.bind(helm))
		neu.text = Kleidung.HELME[helm].titel
		neu.toggle_mode = true
		_helme[helm] = neu


func _farben_anlegen(wohin: Control, slot: String) -> void:
	var zeile := _zeile(wohin, Kleidung.SLOTS[slot].titel)
	var farben: Dictionary[String, Color] = Kleidung.SLOTS[slot].farben
	_felder[slot] = []
	for farbe in farben:
		var feld := Farbfeld.new(farbe, farben[farbe])
		feld.pressed.connect(func() -> void:
			Kleidung.faerben(slot, farbe)
			Klang.spielen("klick")
			auffrischen())
		zeile.add_child(feld)
		_felder[slot].append(feld)
	# Der Name der gewählten Farbe steht immer an derselben Stelle, auch wenn es weniger Farben gibt.
	var name_ := schild("", "Klein")
	name_.custom_minimum_size.x = 76
	name_.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zeile.add_child(name_)
	_namen[slot] = name_


func standardinfo() -> String:
	return Tasten.einsetzen("Zieh die Figur mit der Maus, um sie zu drehen. {benutzen} oder {menue}: fertig. Gilt für alle Spielstände.")


func darf_auf() -> bool:
	return not get_tree().paused and not (traeger is Spieler and traeger.tot)


func aufmachen() -> void:
	_drehung = 0.0
	super()


func schliessen() -> void:
	Kleidung.speichern()
	super()
	geschlossen.emit()


func _drehen(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_drehung += event.relative.x * 0.012
		_figur.drehen(_drehung)


## Das Material des Spielers zählt hier nicht, deshalb ohne super().
func auffrischen() -> void:
	for slot in _felder:
		for feld: Farbfeld in _felder[slot]:
			feld.gewaehlt = feld.tooltip_text == Kleidung.wahl[slot]
		_namen[slot].text = Kleidung.wahl[slot]
	for helm in _helme:
		_helme[helm].set_pressed_no_signal(helm == Kleidung.wahl.helm)
	var stufen: Dictionary = traeger.verbesserungen.stufen if traeger is Spieler else {}
	_figur.zeigen(Kleidung.merkmal() + str(stufen), _bauen.bind(stufen), BLICK, RAHMEN)
	_figur.drehen(_drehung)


func _bauen(stufen: Dictionary) -> Node3D:
	var ding := Aussehen.figur(stufen)
	var begleiter := Aussehen.begleiter()
	begleiter.position = BEGLEITER_ORT
	begleiter.scale = Vector3.ONE * Begleiter.GROESSE_AUF_DER_HAND
	ding.add_child(begleiter)
	return ding
