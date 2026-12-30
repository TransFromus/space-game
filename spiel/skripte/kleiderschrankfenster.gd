class_name Kleiderschrankfenster
extends Fenster
## Der Charakter-Editor. Links steht die Figur mit dem Begleiter, man dreht sie mit der Maus. Rechts sucht man Figur, Helm und
## Farben aus, auf der zweiten Seite den Begleiter. Was es gibt, steht in kleidung.gd. Jede Änderung sieht man sofort, beim Schließen wird gespeichert.
##
## Das Spiel läuft dabei weiter. Nur die Figur selbst steht still, solange sie sich umzieht.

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
## Die Knöpfe zu Kleidung.EXTRAS, je Einstellung und Wert.
var _auswahl: Dictionary[String, Dictionary] = {}
var _seiten: Dictionary[String, Dictionary] = {}
## Hier steht ein Satz der gewählten Persönlichkeit, damit man sie kennenlernt.
var _spruch: Label
var _helmknopf: Button
## Ohne Helm sieht man das Gesicht. Das gilt nur für dieses Fenster.
var _mit_helm: bool = true


func _ready() -> void:
	super()
	haelt_an = false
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
	rechts.add_theme_constant_override("separation", 6)
	reihe.add_child(rechts)
	var reiter := HBoxContainer.new()
	rechts.add_child(reiter)
	for gruppe: String in ["Figur", "Begleiter"]:
		var seite := VBoxContainer.new()
		seite.add_theme_constant_override("separation", 5)
		# Beide Seiten sind gleich hoch, sonst springt das Fenster.
		seite.custom_minimum_size.y = 392
		var knopf_ := _wahlknopf(reiter, _seite_zeigen.bind(gruppe))
		knopf_.text = gruppe
		knopf_.toggle_mode = true
		knopf_.custom_minimum_size.x = 130
		_seiten[gruppe] = {"knopf": knopf_, "seite": seite}
		rechts.add_child(seite)
	var figur: Control = _seiten["Figur"].seite
	var begleiter: Control = _seiten["Begleiter"].seite
	_auswahl_anlegen(figur, "Figur", "koerper", Kleidung.KOERPER)
	_auswahl_anlegen(figur, "Helm", "helm", Kleidung.HELME)
	var personen := {}
	for person: String in Sprueche.GEISTER:
		personen[person] = {"titel": "%s (%s)" % [Sprueche.ueber_geist(person, "geschlecht"), Sprueche.ueber_geist(person, "name")]}
	_auswahl_anlegen(begleiter, "Persönlichkeit", "person", personen)
	_spruch = schild("", "Klein")
	_spruch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_spruch.custom_minimum_size = Vector2(560, 44)
	begleiter.add_child(_spruch)
	for slot in Kleidung.SLOTS:
		_farben_anlegen(_seiten[Kleidung.SLOTS[slot].gruppe].seite, slot)
	figur.add_child(schild("Fertig zusammengestellt", "Ueberschrift"))
	var fertige := HBoxContainer.new()
	figur.add_child(fertige)
	for name_ in Kleidung.FERTIGE:
		_wahlknopf(fertige, Kleidung.anziehen.bind(Kleidung.FERTIGE[name_])).text = name_
	_wahlknopf(fertige, Kleidung.wuerfeln).text = "Zufällig"
	var unten := HBoxContainer.new()
	unten.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	rechts.add_child(unten)
	_helmknopf = _wahlknopf(unten, func() -> void: _mit_helm = not _mit_helm)
	var luecke := Control.new()
	luecke.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unten.add_child(luecke)
	var fertig := Button.new()
	fertig.text = "Fertig"
	fertig.custom_minimum_size.x = 130
	fertig.focus_mode = Control.FOCUS_NONE
	fertig.pressed.connect(schliessen)
	unten.add_child(fertig)
	_seite_zeigen("Figur")


func _seite_zeigen(gruppe: String) -> void:
	for name_ in _seiten:
		_seiten[name_].seite.visible = name_ == gruppe
		_seiten[name_].knopf.set_pressed_no_signal(name_ == gruppe)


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


## Eine Zeile mit Knöpfen für etwas aus Kleidung.EXTRAS.
func _auswahl_anlegen(wohin: Control, text: String, extra: String, liste: Dictionary) -> void:
	var zeile := _zeile(wohin, text)
	_auswahl[extra] = {}
	for wert: String in liste:
		var neu := _wahlknopf(zeile, Kleidung.einstellen.bind(extra, wert))
		neu.text = liste[wert].titel
		neu.toggle_mode = true
		_auswahl[extra][wert] = neu


func _farben_anlegen(wohin: Control, slot: String) -> void:
	var zeile := _zeile(wohin, Kleidung.SLOTS[slot].titel)
	var farben: Dictionary[String, Color] = Kleidung.SLOTS[slot].farben
	_felder[slot] = []
	for farbe in farben:
		var feld := Farbfeld.new(farbe, farben[farbe])
		feld.pressed.connect(func() -> void:
			Kleidung.faerben(slot, farbe)
			# Augen sieht man nur ohne Helm, und das Visier nur mit.
			_mit_helm = slot != "augen" and (_mit_helm or slot == "visier")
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
	return offenes == null and not get_tree().paused and not (traeger is Spieler and traeger.tot)


func aufmachen() -> void:
	_drehung = 0.0
	_mit_helm = true
	super()


func schliessen() -> void:
	Kleidung.speichern()
	super()
	traeger.beschaeftigt = false
	geschlossen.emit()


## Das Spiel läuft weiter, deshalb darf keine Taste bis zu ihm durchkommen. Sonst ginge zum Beispiel die Karte auf.
func _input(event: InputEvent) -> void:
	super(event)
	var rad: bool = event is InputEventMouseButton and event.button_index >= MOUSE_BUTTON_WHEEL_UP
	if visible and (rad or not event is InputEventMouse):
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if visible and traeger is Spieler and traeger.tot:
		schliessen()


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
	for extra in _auswahl:
		for wert: String in _auswahl[extra]:
			_auswahl[extra][wert].set_pressed_no_signal(wert == Kleidung.wahl[extra])
	_helmknopf.text = "Helm abnehmen" if _mit_helm else "Helm aufsetzen"
	_spruch.text = "„%s“" % Sprueche.geist().SITUATIONEN["start"][0]
	var stufen: Dictionary = traeger.verbesserungen.stufen if traeger is Spieler else {}
	_figur.zeigen(Kleidung.merkmal() + str(stufen) + str(_mit_helm), _bauen.bind(stufen), BLICK, RAHMEN)
	_figur.drehen(_drehung)


func _bauen(stufen: Dictionary) -> Node3D:
	var ding := Aussehen.figur(stufen, _mit_helm)
	var begleiter := Aussehen.begleiter()
	begleiter.position = BEGLEITER_ORT
	begleiter.scale = Vector3.ONE * Begleiter.GROESSE_AUF_DER_HAND
	ding.add_child(begleiter)
	return ding
