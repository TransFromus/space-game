class_name Inventarfenster
extends CanvasLayer
## Rucksack und Lager als Fächer. Linksklick nimmt oder legt einen Stapel, Rechtsklick die Hälfte oder ein Stück,
## Umschalt und Klick schiebt einen Stapel auf die andere Seite. Ein Klick neben das Fenster wirft weg.

const SPALTEN := 9
const FACHGROESSE := Vector2(58, 58)

## Was gerade am Mauszeiger hängt: leer oder art und anzahl.
var gehalten: Dictionary = {}
var _mit_lager: bool = false
var _lagerbereich := VBoxContainer.new()
var _lagergitter := GridContainer.new()
var _rucksackgitter := GridContainer.new()
var _zeiger := _fach_bauen(false)

@onready var spieler: Spieler = $"../Spieler"
@onready var abflug: Abflug = $"../Abflug"
@onready var ankunft: Ankunft = $"../Ankunft"


func _ready() -> void:
	layer = 11
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dunkel := ColorRect.new()
	dunkel.color = Color(0, 0, 0, 0.6)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	dunkel.gui_input.connect(_wegwerfen)
	add_child(dunkel)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mitte)
	var kasten := PanelContainer.new()
	mitte.add_child(kasten)
	var rand := MarginContainer.new()
	for seite: String in ["left", "top", "right", "bottom"]:
		rand.add_theme_constant_override("margin_" + seite, 20)
	kasten.add_child(rand)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 14)
	rand.add_child(liste)
	_lagerbereich.add_child(_schild("Lager im Raumschiff", 22))
	_lagerbereich.add_child(_lagergitter)
	liste.add_child(_lagerbereich)
	liste.add_child(_schild("Rucksack", 22))
	liste.add_child(_rucksackgitter)
	liste.add_child(_schild("Links: Stapel nehmen oder legen. Rechts: Hälfte nehmen oder ein Stück legen.\nUmschalt und Klick: auf die andere Seite. Klick neben das Fenster: wegwerfen.", 13))
	for gitter: GridContainer in [_lagergitter, _rucksackgitter]:
		gitter.columns = SPALTEN
	_zeiger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_zeiger)


func _schild(text: String, groesse: int) -> Label:
	var schild := Label.new()
	schild.text = text
	schild.add_theme_font_size_override("font_size", groesse)
	return schild


## Ein Fach mit Bild und Zahl.
func _fach_bauen(mit_rahmen: bool) -> Panel:
	var fach := Panel.new()
	fach.custom_minimum_size = FACHGROESSE
	fach.size = FACHGROESSE
	var stil := StyleBoxFlat.new()
	stil.bg_color = Color(0.16, 0.18, 0.22, 0.95) if mit_rahmen else Color.TRANSPARENT
	stil.border_color = Color(0.42, 0.46, 0.54)
	stil.set_border_width_all(2 if mit_rahmen else 0)
	stil.set_corner_radius_all(4)
	fach.add_theme_stylebox_override("panel", stil)
	var bild := TextureRect.new()
	bild.name = "Bild"
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.position = Vector2(8, 5)
	bild.size = Vector2(42, 42)
	bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fach.add_child(bild)
	var zahl := Label.new()
	zahl.name = "Zahl"
	zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	zahl.position = Vector2(4, 32)
	zahl.size = Vector2(49, 24)
	zahl.add_theme_constant_override("outline_size", 6)
	zahl.add_theme_font_size_override("font_size", 16)
	zahl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fach.add_child(zahl)
	return fach


func _input(event: InputEvent) -> void:
	if visible:
		if event.is_action_pressed("inventar") or event.is_action_pressed("menue") or event.is_action_pressed("benutzen"):
			schliessen()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("inventar") and not get_tree().paused and not abflug.laeuft and not ankunft.visible \
			and not spieler.tot:
		oeffnen(false)
		get_viewport().set_input_as_handled()


func oeffnen(mit_lager: bool) -> void:
	_mit_lager = mit_lager
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Klang.spielen("klick")
	_zeichnen()


func schliessen() -> void:
	# Was noch am Mauszeiger hängt, kommt zurück in den Rucksack oder ins Lager.
	if not gehalten.is_empty():
		spieler.inventar.anliefern(gehalten.art, spieler.inventar.rucksack.hineinlegen(gehalten.art, gehalten.anzahl))
		gehalten = {}
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Klang.spielen("klick")


func _process(_delta: float) -> void:
	_zeiger.visible = visible and not gehalten.is_empty()
	_zeiger.position = _zeiger.get_global_mouse_position() - FACHGROESSE / 2.0


func _zeichnen() -> void:
	_lagerbereich.visible = _mit_lager
	_gitter_zeichnen(_rucksackgitter, spieler.inventar.rucksack)
	_gitter_zeichnen(_lagergitter, spieler.inventar.lager)
	_fach_zeichnen(_zeiger, gehalten)


func _gitter_zeichnen(gitter: GridContainer, faecher: Faecher) -> void:
	while gitter.get_child_count() < faecher.inhalt.size():
		var fach := _fach_bauen(true)
		fach.gui_input.connect(_fach_geklickt.bind(faecher, gitter.get_child_count()))
		gitter.add_child(fach)
	for i in faecher.inhalt.size():
		_fach_zeichnen(gitter.get_child(i), faecher.inhalt[i])


func _fach_zeichnen(fach: Control, inhalt: Dictionary) -> void:
	fach.get_node("Bild").texture = null if inhalt.is_empty() else Rohstoffe.icon(inhalt.art)
	fach.get_node("Zahl").text = "" if inhalt.is_empty() else str(inhalt.anzahl)
	fach.tooltip_text = "" if inhalt.is_empty() else inhalt.art


func _fach_geklickt(event: InputEvent, faecher: Faecher, nummer: int) -> void:
	if not event is InputEventMouseButton or not event.pressed:
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		if event.shift_pressed:
			hinueber(faecher, nummer)
		else:
			links(faecher, nummer)
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		rechts(faecher, nummer)
	faecher.geaendert.emit()
	_zeichnen()


## Linksklick: Stapel nehmen, ablegen, zusammenlegen oder tauschen.
func links(faecher: Faecher, nummer: int) -> void:
	var fach := faecher.inhalt[nummer]
	if not gehalten.is_empty() and not fach.is_empty() and fach.art == gehalten.art:
		var dazu := mini(gehalten.anzahl, Faecher.STAPEL - fach.anzahl)
		fach.anzahl += dazu
		_vom_zeiger_nehmen(dazu)
		return
	faecher.inhalt[nummer] = gehalten
	gehalten = fach


## Rechtsklick: die Hälfte nehmen oder ein Stück ablegen.
func rechts(faecher: Faecher, nummer: int) -> void:
	var fach := faecher.inhalt[nummer]
	if gehalten.is_empty():
		if fach.is_empty():
			return
		var haelfte := ceili(fach.anzahl / 2.0)
		gehalten = {"art": fach.art, "anzahl": haelfte}
		fach.anzahl -= haelfte
		if fach.anzahl == 0:
			faecher.inhalt[nummer] = {}
	elif fach.is_empty():
		faecher.inhalt[nummer] = {"art": gehalten.art, "anzahl": 1}
		_vom_zeiger_nehmen(1)
	elif fach.art == gehalten.art and fach.anzahl < Faecher.STAPEL:
		fach.anzahl += 1
		_vom_zeiger_nehmen(1)


## Umschalt und Klick: den Stapel auf die andere Seite schieben.
func hinueber(faecher: Faecher, nummer: int) -> void:
	var fach := faecher.inhalt[nummer]
	if fach.is_empty() or not _mit_lager:
		return
	var inventar := spieler.inventar
	var andere := inventar.lager if faecher == inventar.rucksack else inventar.rucksack
	var rest := andere.hineinlegen(fach.art, fach.anzahl)
	faecher.inhalt[nummer] = {} if rest == 0 else {"art": fach.art, "anzahl": rest}


func _vom_zeiger_nehmen(menge: int) -> void:
	gehalten.anzahl -= menge
	if gehalten.anzahl <= 0:
		gehalten = {}


func _wegwerfen(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not gehalten.is_empty():
		gehalten = {}
		Klang.spielen("abreissen")
		_zeichnen()
