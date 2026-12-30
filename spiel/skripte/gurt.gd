class_name Gurt
extends Node3D
## Ein Anschnallgurt. Offen liegt er auf dem Polster, geschlossen liegt er um den, der dort sitzt.
## Beide Modelle baut werkzeuge/schiff.py, zu sehen ist immer nur eines.

## Wer sich hinsetzt, ist nach so vielen Sekunden angeschnallt. Der Ton fängt etwas früher an, denn erst läuft das Band heraus.
const DAUER := 0.75
const TON_VORHER := 0.4

var zu: bool = false

var _offen := MeshInstance3D.new()
var _geschlossen := MeshInstance3D.new()
var _ablauf: Tween


func _init(offen: String, geschlossen: String) -> void:
	_offen.mesh = Modelle.netz(offen)
	_geschlossen.mesh = Modelle.netz(geschlossen)
	_geschlossen.hide()
	for bild: MeshInstance3D in [_offen, _geschlossen]:
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bild.layers = Innenraum.EBENE
		add_child(bild)


func anlegen() -> void:
	_abbrechen()
	_ablauf = create_tween()
	_ablauf.tween_interval(DAUER - TON_VORHER)
	_ablauf.tween_callback(Klang.spielen.bind("gurt_zu"))
	_ablauf.tween_interval(TON_VORHER)
	_ablauf.tween_callback(stellen.bind(true))


func loesen() -> void:
	_abbrechen()
	if zu:
		Klang.spielen("gurt_auf")
		stellen(false)


func _abbrechen() -> void:
	if _ablauf:
		_ablauf.kill()


## Sofort und ohne Ton, zum Beispiel wenn man im Bett aufwacht.
func stellen(neu: bool) -> void:
	zu = neu
	_offen.visible = not zu
	_geschlossen.visible = zu
