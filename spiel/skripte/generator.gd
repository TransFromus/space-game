class_name Generator
extends Bauteil
## Verbrennt Holz und erzeugt dabei eine Luftzone. Rechtsklick öffnet ihn, dort legt man das Holz ein.

## Wird gesendet, wenn das Holz verbraucht ist.
signal ausgegangen

## Ab dieser Restzeit in Sekunden nimmt er kein Holz mehr an.
@export var hoechstzeit: float = 180.0

var brennzeit: float = 0.0
var _auslaufen: Tween
var _glut: float = -1.0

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
	_glut_zeigen()
	if luftzone.aktiv:
		if _auslaufen:
			_auslaufen.kill()
			_auslaufen = null
			brummen.pitch_scale = 1.0
		if not brummen.playing:
			brummen.play()
	elif brummen.playing and _auslaufen == null:
		_auslaufen_lassen()


## Brennt er, flackert das Feuer hinter dem Gitter, und die Anzeige leuchtet.
func _glut_zeigen() -> void:
	var zeit := Time.get_ticks_msec() / 1000.0
	var glut := 1.0 + 0.16 * sin(zeit * 11.0) * sin(zeit * 4.3) if luftzone.aktiv else 0.0
	if glut != _glut:
		_glut = glut
		Modelle.beleuchten($Modell, glut, 1.0 if luftzone.aktiv else 0.12)


## Ohne Holz dreht er langsam aus, statt plötzlich zu schweigen.
func _auslaufen_lassen() -> void:
	_auslaufen = create_tween()
	_auslaufen.tween_property(brummen, "pitch_scale", 0.3, 1.6).set_trans(Tween.TRANS_SINE)
	_auslaufen.tween_callback(brummen.stop)


func daten() -> Dictionary:
	return {"brennzeit": brennzeit}


func daten_laden(neu: Dictionary) -> void:
	brennzeit = neu.get("brennzeit", 0.0)


func hinweis_text(_spieler: Spieler) -> String:
	return "%s\n{abbrechen}: Generator öffnen, {abreissen}: abreißen" % lage()


## Was gerade los ist, für das Fenster und den Hinweis.
func lage() -> String:
	return "Läuft noch %d Sekunden" % ceili(brennzeit) if brennzeit > 0.0 else "Der Generator ist aus. Er braucht Holz"


func oeffnen(spieler: Spieler) -> void:
	(spieler.get_node("../Generatorfenster") as Generatorfenster).zeigen(self)


## So viele Stücke Holz nimmt er noch an.
func platz(spieler: Spieler) -> int:
	return maxi(ceili((hoechstzeit - brennzeit) / spieler.verbesserungen.brenndauer()), 0)


## Legt Holz ein und gibt zurück, wie viel es wirklich war.
func einlegen(spieler: Spieler, menge: int) -> int:
	menge = mini(menge, platz(spieler))
	if menge < 1 or not spieler.inventar.bezahlen({"Holz": menge}):
		return 0
	if brennzeit == 0.0:
		spieler.erlebnis.emit("generator_an")
	brennzeit += menge * spieler.verbesserungen.brenndauer()
	Klang.spielen("holz_nachlegen")
	return menge
