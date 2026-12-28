class_name Karte
extends Button
## Eine Karte in der Vorschaugalerie: Bild, Name, Kosten und was noch fehlt.

const GROESSE := Vector2(118, 134)

var bild := TextureRect.new()
## Steht unten im Fenster, solange die Maus auf der Karte ist.
var beschreibung: String = ""
var _name := _schild(13)
var _kosten := HBoxContainer.new()
var _status := _schild(11)


func _init() -> void:
	custom_minimum_size = GROESSE
	focus_mode = Control.FOCUS_NONE
	var liste := VBoxContainer.new()
	liste.set_anchors_preset(Control.PRESET_FULL_RECT)
	liste.offset_left = 5
	liste.offset_right = -5
	liste.offset_top = 4
	liste.offset_bottom = -3
	liste.add_theme_constant_override("separation", 0)
	liste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(liste)
	bild.custom_minimum_size = Vector2(GROESSE.x - 10.0, 55)
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bild.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kosten.alignment = BoxContainer.ALIGNMENT_CENTER
	_kosten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kosten.add_theme_constant_override("separation", 3)
	_status.modulate = Color(1, 1, 1, 0.75)
	for teil: Control in [bild, _name, _kosten, _status]:
		liste.add_child(teil)


static func _schild(groesse: int) -> Label:
	var schild := Label.new()
	schild.add_theme_font_size_override("font_size", groesse)
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.clip_text = true
	schild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return schild


## Setzt den Text und verkleinert die Schrift, bis er in die Karte passt.
static func _einpassen(schild: Label, text: String, groesse: int) -> void:
	schild.text = text
	var schrift := schild.get_theme_font("font")
	while groesse > 8 and schrift.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x > GROESSE.x - 12.0:
		groesse -= 1
	schild.add_theme_font_size_override("font_size", groesse)


func bild_setzen(name_: String, stufe: int = 0) -> void:
	bild.texture = Vorschaubilder.laden(name_, stufe)


## Leere Kosten heißen: Hier gibt es nichts mehr zu kaufen.
func zeigen(titel: String, kosten: Dictionary, status: String, frei: bool, inventar: Inventar) -> void:
	_einpassen(_name, titel, 13)
	_einpassen(_status, status, 11)
	disabled = not frei or kosten.is_empty() or not inventar.reicht_fuer(kosten)
	bild.modulate = Color.WHITE if frei else Color(1, 1, 1, 0.4)
	for kind in _kosten.get_children():
		kind.free()
	for art: String in kosten:
		_kosten.add_child(icon(art, 17))
		var zahl := _schild(13)
		zahl.clip_text = false
		zahl.text = str(kosten[art])
		if not inventar.reicht_fuer({art: kosten[art]}):
			zahl.add_theme_color_override("font_color", Farben.SIGNAL_SCHRIFT)
		_kosten.add_child(zahl)


static func icon(art: String, groesse: float) -> TextureRect:
	var bild_ := TextureRect.new()
	bild_.texture = Rohstoffe.icon(art)
	bild_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild_.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bild_.custom_minimum_size = Vector2(groesse, groesse)
	bild_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bild_
