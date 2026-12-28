class_name Bildrate
extends CanvasLayer
## Zeigt oben rechts, wie viele Bilder pro Sekunde das Spiel schafft und wie lange das langsamste gedauert hat.
## Einschalten: Einstellungen, "Bildrate anzeigen". Für flüssige 60 Bilder darf keines länger als 16,7 ms dauern.

const TAKT := 0.5

var _schild := Label.new()
var _zeit: float = 0.0
var _bilder: int = 0
var _laengstes: float = 0.0


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_schild.theme_type_variation = "AnzeigeKlein"
	_schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	_schild.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(_schild)


func _process(delta: float) -> void:
	if not visible:
		return
	_zeit += delta
	_bilder += 1
	_laengstes = maxf(_laengstes, delta)
	if _zeit < TAKT:
		return
	_schild.text = "%d Bilder/s, langsamstes %.1f ms" % [roundi(_bilder / _zeit), _laengstes * 1000.0]
	_zeit = 0.0
	_bilder = 0
	_laengstes = 0.0
