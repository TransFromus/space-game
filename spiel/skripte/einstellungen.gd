extends Node
## Lautstärke, Maus, Tasten und Vollbild. Bleibt gespeichert, auch wenn man ein neues Spiel beginnt.

const PFAD := "user://einstellungen.cfg"

## Alle Werte liegen zwischen 0 und 1, bei der Maus ist 1.0 normal schnell.
var lautstaerke: float = 0.8
var musik: float = 0.6
var sprache_computer: float = 1.0
var sprache_begleiter: float = 1.0
var effekte: float = 1.0
var maus: float = 1.0
var vollbild: bool = false


func _ready() -> void:
	var datei := ConfigFile.new()
	if datei.load(PFAD) == OK:
		lautstaerke = datei.get_value("ton", "lautstaerke", lautstaerke)
		musik = datei.get_value("ton", "musik", musik)
		# Früher gab es für beide Stimmen einen Regler.
		var stimme: float = datei.get_value("ton", "stimme", 1.0)
		sprache_computer = datei.get_value("ton", "sprache_computer", stimme)
		sprache_begleiter = datei.get_value("ton", "sprache_begleiter", stimme)
		effekte = datei.get_value("ton", "effekte", effekte)
		maus = datei.get_value("steuerung", "maus", maus)
		vollbild = datei.get_value("bild", "vollbild", vollbild)
		for aktion in Tasten.LISTE:
			Tasten.aus_text(aktion, datei.get_value("tasten", aktion, ""))
	anwenden()


func anwenden() -> void:
	AudioServer.set_bus_volume_linear(0, lautstaerke)
	var busse := {
		"Musik": musik, "Sprache_Computer": sprache_computer, "Sprache_Begleiter": sprache_begleiter, "Effekte": effekte,
	}
	for bus: String in busse:
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), busse[bus])
	var ist_vollbild := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if vollbild != ist_vollbild:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN if vollbild else DisplayServer.WINDOW_MODE_WINDOWED
		)


func speichern() -> void:
	var datei := ConfigFile.new()
	datei.set_value("ton", "lautstaerke", lautstaerke)
	datei.set_value("ton", "musik", musik)
	datei.set_value("ton", "sprache_computer", sprache_computer)
	datei.set_value("ton", "sprache_begleiter", sprache_begleiter)
	datei.set_value("ton", "effekte", effekte)
	datei.set_value("steuerung", "maus", maus)
	datei.set_value("bild", "vollbild", vollbild)
	for aktion in Tasten.LISTE:
		datei.set_value("tasten", aktion, Tasten.als_text(aktion))
	datei.save(PFAD)
