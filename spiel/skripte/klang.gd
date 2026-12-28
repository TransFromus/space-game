extends Node
## Spielt alle Töne ab. Von überall aufrufbar, zum Beispiel mit Klang.spielen("holz").
## Woher die Aufnahmen stammen, steht in vault/areas/space-game-quellen.md.

## Name des Tons und wie viele Varianten es gibt. Bei 0 heißt die Datei wie der Ton,
## sonst holz_1.ogg, holz_2.ogg und so weiter.
const TOENE: Dictionary[String, int] = {
	"holz": 3, "baum_faellt": 0, "stein": 4, "stein_bricht": 0, "holz_nachlegen": 0,
	"schritt_gras": 4, "schritt_fels": 4, "schritt_bau": 3, "schritt_wasser": 3,
	"bauen": 0, "abreissen": 0, "kaufen": 0, "teil": 0, "knapp": 0, "ersticken": 0, "klick": 0,
	"scan": 0, "absturz": 0, "stoerung": 0, "alarm": 0,
	"husten": 3, "schmerz": 2, "kran": 0, "kraftfeld": 0, "tuer": 0,
}

var _varianten: Dictionary[String, Array] = {}
var _spieler: Array[AudioStreamPlayer] = []
var _naechster: int = 0
var _stimme := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for ton in TOENE:
		_varianten[ton] = []
		if TOENE[ton] == 0:
			_varianten[ton].append(load("res://klaenge/%s.ogg" % ton))
		for i in TOENE[ton]:
			_varianten[ton].append(load("res://klaenge/%s_%d.ogg" % [ton, i + 1]))
	# Acht Abspieler reichen, damit sich mehrere Töne überlagern können.
	for i in 8:
		var abspieler := AudioStreamPlayer.new()
		add_child(abspieler)
		_spieler.append(abspieler)
	for bus: String in ["Musik", "Stimme"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	_stimme.bus = "Stimme"
	# Wer das Menü öffnet, hält auch den Satz an.
	_stimme.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_stimme)
	var musik := dauerton("musik")
	musik.bus = "Musik"
	musik.volume_linear = 0.6
	add_child(musik)
	musik.play()
	Einstellungen.anwenden()


## hoehe verändert die Tonhöhe. Ein bisschen Zufall sorgt dafür, dass nichts eintönig klingt.
func spielen(ton: String, hoehe: float = 1.0) -> void:
	var abspieler := _spieler[_naechster]
	_naechster = (_naechster + 1) % _spieler.size()
	abspieler.stream = _varianten[ton].pick_random()
	abspieler.pitch_scale = hoehe * randf_range(0.94, 1.06)
	abspieler.play()


## Spricht einen Text und gibt die Länge in Sekunden zurück. Ohne Aufnahme bleibt es still, die Länge ist dann 0.
## Die Aufnahmen macht werkzeuge/stimme.py. Der Dateiname ist eine Prüfsumme des Textes.
func sprechen(text: String) -> float:
	_stimme.stop()
	var pfad := _aufnahme(text)
	if not ResourceLoader.exists(pfad):
		return 0.0
	_stimme.stream = load(pfad)
	_stimme.play()
	return _stimme.stream.get_length()


## So viele Sekunden dauert die Aufnahme. 0, wenn es keine gibt.
func sprechdauer(text: String) -> float:
	var pfad := _aufnahme(text)
	return load(pfad).get_length() if ResourceLoader.exists(pfad) else 0.0


func _aufnahme(text: String) -> String:
	return "res://stimme/%s.ogg" % text.md5_text().left(12)


## Hört sofort auf zu sprechen, zum Beispiel beim Überspringen.
func schweigen() -> void:
	_stimme.stop()


## Ein Abspieler für einen Ton, der sich endlos wiederholt.
func dauerton(ton: String) -> AudioStreamPlayer:
	var abspieler := AudioStreamPlayer.new()
	var stueck: AudioStreamOggVorbis = load("res://klaenge/%s.ogg" % ton)
	stueck.loop = true
	abspieler.stream = stueck
	return abspieler
