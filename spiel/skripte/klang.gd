extends Node
## Spielt alle Töne ab. Von überall aufrufbar, zum Beispiel mit Klang.spielen("holz").
## Die Töne selbst hat das Skript werkzeuge/toene.py berechnet.

const NAMEN: Array[String] = [
	"holz", "stein", "schritt", "bauen", "abreissen", "kaufen", "teil", "knapp", "ersticken", "klick",
	"stimme",
]

var _toene: Dictionary[String, AudioStream] = {}
var _spieler: Array[AudioStreamPlayer] = []
var _naechster: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for ton in NAMEN:
		_toene[ton] = load("res://klaenge/%s.wav" % ton)
	# Acht Abspieler reichen, damit sich mehrere Töne überlagern können.
	for i in 8:
		var abspieler := AudioStreamPlayer.new()
		add_child(abspieler)
		_spieler.append(abspieler)
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, "Musik")
	var musik := AudioStreamPlayer.new()
	var stueck: AudioStreamOggVorbis = load("res://klaenge/musik.ogg")
	stueck.loop = true
	musik.stream = stueck
	musik.bus = "Musik"
	add_child(musik)
	musik.play()
	Einstellungen.anwenden()


## hoehe verändert die Tonhöhe. Ein bisschen Zufall sorgt dafür, dass nichts eintönig klingt.
func spielen(ton: String, hoehe: float = 1.0) -> void:
	var abspieler := _spieler[_naechster]
	_naechster = (_naechster + 1) % _spieler.size()
	abspieler.stream = _toene[ton]
	abspieler.pitch_scale = hoehe * randf_range(0.94, 1.06)
	abspieler.play()
