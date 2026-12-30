class_name Tuer
extends Bauteil
## Eine Drehtür. Benutzen öffnet sie, immer von einem weg, und schließt sie wieder.

const WEIT := deg_to_rad(100.0)
const DAUER := 0.45

## Winkel im offenen Zustand, 0 heißt zu.
var offen: float = 0.0
var _bewegung: Tween

@onready var blatt: AnimatableBody3D = $Blatt
@onready var form: CollisionShape3D = $Blatt/Form


func hinweis_text(_spieler: Spieler) -> String:
	return "{benutzen}: Tür %s, {abreissen}: abreißen" % ("schließen" if offen != 0.0 else "öffnen")


func benutzen(wer: Spieler) -> void:
	if offen != 0.0:
		offen = 0.0
	else:
		offen = WEIT if to_local(wer.global_position).z > 0.0 else -WEIT
	Klang.spielen("tuer_auf" if offen != 0.0 else "tuer_zu", 0.95)
	# Solange sie schwingt, stößt man nicht an ihr an. So klemmt sie niemanden ein.
	form.disabled = true
	if _bewegung:
		_bewegung.kill()
	_bewegung = create_tween()
	_bewegung.tween_property(blatt, "rotation:y", offen, DAUER).set_trans(Tween.TRANS_SINE)
	_bewegung.tween_callback(func() -> void: form.disabled = false)


func daten() -> Dictionary:
	return {"offen": offen}


func daten_laden(neu: Dictionary) -> void:
	offen = neu.get("offen", 0.0)
	blatt.rotation.y = offen
