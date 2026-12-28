extends Node
## Die Musik. Für jeden Zustand gibt es ein Stück in assets/audio/music/, zwischen ihnen wird übergeblendet.
## Fehlt ein Stück, ist es in diesem Zustand still. Im Spiel wählt musikwahl.gd den Zustand.

const ZUSTAENDE: Array[String] = ["erkundung", "bau", "gefahr", "ruhe"]
## So viele Sekunden dauert der Wechsel.
const UEBERBLENDEN := 2.0
## Etwas leiser als alles andere.
const LAUTSTAERKE := 0.6

var zustand: String = "erkundung"
var spieler: Dictionary[String, AudioStreamPlayer] = {}


func _ready() -> void:
	# Die Musik läuft auch in Menüs weiter.
	process_mode = Node.PROCESS_MODE_ALWAYS
	for name_ in ZUSTAENDE:
		var stueck := Assets.ton("audio/music/" + name_)
		if stueck:
			_anlegen(name_, stueck)


func _anlegen(name_: String, stueck: AudioStream) -> void:
	var abspieler := AudioStreamPlayer.new()
	abspieler.stream = _schleife(stueck)
	abspieler.bus = "Musik"
	abspieler.volume_linear = 0.0
	add_child(abspieler)
	spieler[name_] = abspieler


## Schaltet die Wiederholung ein. Bei WAV-Dateien heißt sie anders.
func _schleife(stueck: AudioStream) -> AudioStream:
	if stueck is AudioStreamWAV:
		stueck.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stueck.loop_end = roundi(stueck.get_length() * stueck.mix_rate)
	else:
		stueck.loop = true
	return stueck


func _process(delta: float) -> void:
	for name_ in spieler:
		var abspieler := spieler[name_]
		var ziel := LAUTSTAERKE if name_ == zustand else 0.0
		abspieler.volume_linear = move_toward(abspieler.volume_linear, ziel, delta * LAUTSTAERKE / UEBERBLENDEN)
		# Ist ein Stück ganz leise, hält es an und macht später an derselben Stelle weiter.
		var still := ziel == 0.0 and abspieler.volume_linear == 0.0
		if abspieler.stream_paused != still:
			abspieler.stream_paused = still
		if not still and not abspieler.playing:
			abspieler.play()
