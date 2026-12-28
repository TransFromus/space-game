class_name Sprecher
extends AudioStreamPlayer
## Eine der beiden Stimmen im Spiel. Sie sprechen auf getrennten Bussen und fallen sich nicht ins Wort:
## Redet die andere gerade, wartet diese kurz.

## Die andere Stimme.
var andere: Sprecher
## Der Satz, der gerade läuft oder wartet.
var satz: String = ""
var _wartet: bool = false


func _init(bus_: StringName) -> void:
	bus = bus_
	# Wer das Menü öffnet, hält auch den Satz an.
	process_mode = Node.PROCESS_MODE_PAUSABLE


## Spricht eine Aufnahme und gibt zurück, nach wie vielen Sekunden sie fertig ist. Ohne Aufnahme bleibt es still.
## Läuft derselbe Satz schon, fängt er nicht noch einmal an.
func sprechen(name_: String, aufnahme: AudioStream) -> float:
	if aufnahme == null:
		return 0.0
	if name_ != satz or not beschaeftigt():
		schweigen()
		satz = name_
		stream = aufnahme
		if andere.playing:
			_wartet = true
		else:
			play()
	return rest() + (andere.rest() if _wartet else 0.0)


func beschaeftigt() -> bool:
	return playing or _wartet


## So viele Sekunden braucht der Satz noch.
func rest() -> float:
	return stream.get_length() - get_playback_position() if playing else (stream.get_length() if _wartet else 0.0)


func schweigen() -> void:
	stop()
	_wartet = false
	satz = ""


func _process(_delta: float) -> void:
	if _wartet and not andere.playing:
		_wartet = false
		play()
