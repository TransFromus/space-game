class_name Abflug
extends CanvasLayer
## Das Ende: Das Raumschiff hebt ab, der Begleiter fliegt mit, danach kommt die Abschlusstafel.

var laeuft: bool = false
## Bleibt im Spielstand gespeichert.
var geschafft: bool = false

var _start: Transform3D

@onready var spieler: Spieler = $"../Spieler"
@onready var begleiter: Begleiter = $"../Begleiter"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var kamera: Camera3D = $Kamera
@onready var dunkel: ColorRect = $Dunkel
@onready var tafel: Control = $Mitte
@onready var bilanz: Label = $Mitte/Liste/Bilanz
@onready var triebwerk: AudioStreamPlayer = $Triebwerk


func _ready() -> void:
	visible = false
	(triebwerk.stream as AudioStreamOggVorbis).loop = true
	$Mitte/Liste/Weiter.pressed.connect(_weiterspielen)
	$Mitte/Liste/Lobby.pressed.connect(_zur_lobby)


func _process(_delta: float) -> void:
	if laeuft:
		var schiffsort := raumschiff.get_global_transform_interpolated().origin
		kamera.look_at(schiffsort + Vector3.UP)
		begleiter.global_position = schiffsort + Vector3(3.8, 3.4, 2.4)
		begleiter.look_at(kamera.global_position)


func starten() -> void:
	if laeuft:
		return
	laeuft = true
	geschafft = true
	$"../Spielstand".speichern()
	spieler.baumeister.abbrechen()
	spieler.process_mode = Node.PROCESS_MODE_DISABLED
	spieler.visible = false
	spieler.anzeige.visible = false
	if begleiter.ist_da():
		begleiter.wegschicken()
	begleiter.set_process(false)
	begleiter.scale = Vector3.ONE
	begleiter.auftreten(true)
	raumschiff.get_node("Luftzone").aktiv = false
	raumschiff.fliegt(true)
	_start = raumschiff.global_transform
	kamera.global_position = _start.origin + Vector3(13, 5.5, 19)
	kamera.look_at(_start.origin + Vector3.UP)
	kamera.current = true
	visible = true
	dunkel.color.a = 0.0
	tafel.visible = false
	triebwerk.volume_linear = 0.0
	triebwerk.play()

	# Der Bordcomputer zählt herunter, dann spricht der Begleiter. Jeder Satz wartet, bis der davor zu Ende ist.
	var zuendung := maxf(Klang.computer_meldet("abflug"), 3.0)
	var abheben: String = Sprueche.zufaellig(Sprueche.ABHEBEN)
	var warten := maxf(0.0, 0.3 + Klang.sprechdauer(abheben) + 0.4 - 3.0)
	var danach := maxf(6.0, warten + Klang.sprechdauer(Sprueche.ENDE[0]) + 0.4)

	var ablauf := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	ablauf.tween_property(triebwerk, "volume_linear", 1.0, zuendung)
	ablauf.parallel().tween_callback(begleiter.sagen.bind(abheben)).set_delay(zuendung + 0.3)
	# Erst aufrichten, dann langsam und immer schneller steigen.
	ablauf.tween_property(raumschiff, "global_position:y", _start.origin.y + 2.4, 3.0).set_trans(Tween.TRANS_SINE)
	ablauf.parallel().tween_property(raumschiff.get_node("Neigung"), "rotation:z", 0.0, 3.0)
	ablauf.tween_property(raumschiff, "global_position", _start.origin + Vector3(0, 90, -160), 11.0) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	ablauf.parallel().tween_callback(begleiter.sagen.bind(Sprueche.ENDE[0])).set_delay(warten)
	ablauf.parallel().tween_callback(begleiter.sagen.bind(Sprueche.ENDE[1])).set_delay(danach)
	ablauf.parallel().tween_property(dunkel, "color:a", 1.0, 3.0).set_delay(8.0)
	ablauf.parallel().tween_property(triebwerk, "volume_linear", 0.0, 3.0).set_delay(8.0)
	ablauf.tween_callback(_tafel_zeigen)


func _tafel_zeigen() -> void:
	triebwerk.stop()
	begleiter.sprechblase.hide()
	var minuten := roundi(begleiter.gemeinsame_zeit / 60.0)
	bilanz.text = "Du hast das Raumschiff repariert und den Planeten verlassen.\n\nSpielzeit: %d Minuten\nDrohnen: %d\nBauteile: %d" % [
		minuten, spieler.baumeister.anzahl("Drohnenstation"), get_tree().get_nodes_in_group("bauteile").size()
	]
	tafel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Stellt alles wieder so hin wie vor dem Abflug.
func _weiterspielen() -> void:
	laeuft = false
	visible = false
	raumschiff.global_transform = _start
	raumschiff.reset_physics_interpolation()
	raumschiff.get_node("Neigung").rotation.z = Raumschiff.NEIGUNG
	raumschiff.get_node("Luftzone").aktiv = true
	raumschiff.fliegt(false)
	spieler.process_mode = Node.PROCESS_MODE_INHERIT
	spieler.visible = true
	spieler.anzeige.visible = true
	spieler.kamera.current = true
	spieler.zurueck_zum_start()
	begleiter.set_process(true)
	begleiter.auftreten(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Der Rückflug endet in der Lobby, gleich neben dem Planeten.
func _zur_lobby() -> void:
	Lobby.zurueck_von = Planeten.aktuell
	get_tree().change_scene_to_file("res://szenen/lobby.tscn")
