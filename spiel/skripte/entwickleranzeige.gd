class_name Entwickleranzeige
extends CanvasLayer
## Zeigt oben rechts Bildrate und Eingabeverzögerung. Einschalten: Einstellungen, "Entwicklermodus". Sonst ist beides aus.
## Für flüssige 60 Bilder darf keines länger als 16,7 ms dauern.
##
## Die Eingabeverzögerung ist die Zeit von einem Klick bis zum fertigen Bild. Sie besteht aus drei Teilen: Im Schnitt wartet eine
## Eingabe ein halbes Bild lang, bis das Spiel sie abholt. Dann rechnet das Spiel, und zum Schluss zeichnet die Grafikkarte.
## Maus, Tastatur und Bildschirm brauchen auch noch etwas Zeit. Die kann das Spiel nicht messen.

const TAKT := 0.5

var _schild := Label.new()
var _bild: RID
var _zeit: float = 0.0
var _bilder: int = 0
var _laengstes: float = 0.0
## Wann die erste Eingabe für dieses Bild ankam und wann das vorige Bild fertig war, in Mikrosekunden. 0 heißt: noch nicht.
var _eingabe: int = 0
var _fertig: int = 0
## Alle Verzögerungen seit der letzten Anzeige in Millisekunden.
var _verzoegerungen := PackedFloat32Array()
var _eingabetext: String = "noch keine Eingabe"


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_schild.theme_type_variation = "AnzeigeKlein"
	_schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	_schild.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(_schild)
	_bild = get_tree().root.get_viewport_rid()
	visibility_changed.connect(_umschalten)
	_umschalten()


## Ausgeschaltet wird auch nichts gemessen.
func _umschalten() -> void:
	set_process(visible)
	RenderingServer.viewport_set_measure_render_time(_bild, visible)
	if visible == get_tree().root.window_input.is_connected(_auf_eingabe):
		return
	if visible:
		get_tree().root.window_input.connect(_auf_eingabe)
		RenderingServer.frame_post_draw.connect(_auf_fertiges_bild)
	else:
		get_tree().root.window_input.disconnect(_auf_eingabe)
		RenderingServer.frame_post_draw.disconnect(_auf_fertiges_bild)
		_eingabe = 0
		_fertig = 0


func _auf_eingabe(_ereignis: InputEvent) -> void:
	if _eingabe == 0:
		_eingabe = Time.get_ticks_usec()


func _auf_fertiges_bild() -> void:
	var jetzt := Time.get_ticks_usec()
	if _eingabe > 0 and _fertig > 0:
		var gewartet := (jetzt - _fertig) / 2.0
		_verzoegerungen.append((gewartet + jetzt - _eingabe) / 1000.0 + RenderingServer.viewport_get_measured_render_time_gpu(_bild))
	_eingabe = 0
	_fertig = jetzt


func _process(delta: float) -> void:
	_zeit += delta
	_bilder += 1
	_laengstes = maxf(_laengstes, delta)
	if _zeit < TAKT:
		return
	if not _verzoegerungen.is_empty():
		var summe := 0.0
		for eine in _verzoegerungen:
			summe += eine
		_eingabetext = _millisekunden(summe / _verzoegerungen.size())
		_verzoegerungen.clear()
	_schild.text = "Bildrate: %d Bilder pro Sekunde\nLangsamstes Bild: %s\nEingabeverzögerung: %s" \
			% [roundi(_bilder / _zeit), _millisekunden(_laengstes * 1000.0), _eingabetext]
	_zeit = 0.0
	_bilder = 0
	_laengstes = 0.0


static func _millisekunden(zahl: float) -> String:
	return ("%.1f ms" % zahl).replace(".", ",")
