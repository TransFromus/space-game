class_name Generator
extends Bauteil
## Verbrennt Holz und erzeugt dabei eine Luftzone.

## Wird gesendet, wenn das Holz verbraucht ist.
signal ausgegangen

## Ab dieser Restzeit in Sekunden nimmt er kein Holz mehr an.
@export var hoechstzeit: float = 180.0

var brennzeit: float = 0.0

@onready var luftzone: Luftzone = $Luftzone
@onready var brummen: AudioStreamPlayer3D = $Brummen


func _ready() -> void:
	super()
	(brummen.stream as AudioStreamOggVorbis).loop = true


func _process(delta: float) -> void:
	if brennzeit > 0.0:
		brennzeit = maxf(brennzeit - delta, 0.0)
		if brennzeit == 0.0:
			ausgegangen.emit()
	luftzone.aktiv = brennzeit > 0.0
	if luftzone.aktiv != brummen.playing:
		brummen.playing = luftzone.aktiv


func daten() -> Dictionary:
	return {"brennzeit": brennzeit}


func daten_laden(neu: Dictionary) -> void:
	brennzeit = neu.get("brennzeit", 0.0)


func hinweis_text(_spieler: Spieler) -> String:
	var befehl := "{benutzen}: 1 Holz nachlegen" if brennzeit < hoechstzeit else "Voll"
	return "%s (läuft noch %d s), {abreissen}: abreißen" % [befehl, ceili(brennzeit)]


## Legt ein Holz nach.
func benutzen(spieler: Spieler) -> void:
	if brennzeit >= hoechstzeit or not spieler.inventar.bezahlen({"Holz": 1}):
		return
	if brennzeit == 0.0:
		spieler.erlebnis.emit("generator_an")
	brennzeit += spieler.verbesserungen.brenndauer()
	Klang.spielen("holz_nachlegen")
