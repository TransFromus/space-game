class_name Fach
extends Panel
## Ein Fach im Rucksack, im Lager oder in einer Station, mit Bild und Zahl.

const GROESSE := Vector2(56, 56)

var _bild := TextureRect.new()
var _zahl := Label.new()


func _init(mit_rahmen: bool = true) -> void:
	custom_minimum_size = GROESSE
	size = GROESSE
	theme_type_variation = "Fach" if mit_rahmen else "FachOhneRahmen"
	_bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bild.position = Vector2(8, 4)
	_bild.size = Vector2(40, 40)
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bild)
	_zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_zahl.position = Vector2(4, 30)
	_zahl.size = Vector2(47, 24)
	_zahl.theme_type_variation = "AnzeigeKlein"
	_zahl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_zahl)


## inhalt ist leer oder hat eine art und eine anzahl.
func zeigen(inhalt: Dictionary) -> void:
	_bild.texture = null if inhalt.is_empty() else Rohstoffe.icon(inhalt.art)
	_zahl.text = "" if inhalt.is_empty() else str(inhalt.anzahl)
	tooltip_text = "" if inhalt.is_empty() else inhalt.art
