extends Node3D
## Titelbild. "Spiel starten" oder eine beliebige Taste führt in die Lobby im Weltraum.

@onready var weiter: Button = $Oberflaeche/Liste/Weiter
@onready var einstellungsfeld: Control = $Oberflaeche/Liste/Kasten
## Das Schiff dreht sich langsam um seine Mitte.
@onready var drehpunkt: Node3D = $Drehpunkt


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Hier gibt es keine Insel. Eine winzige Karte heißt: Überall ist tiefes Wasser ohne Schaum.
	var meer: ShaderMaterial = $Meer.material_override.duplicate()
	meer.set_shader_parameter("kartenbreite", 0.001)
	$Meer.material_override = meer
	Musik.zustand = "titel"
	Spielstand.unbrauchbares_melden(self, Spielstand.PFAD)
	# Die Abkürzung zum eigenen Planeten, ohne Umweg über die Lobby. Auch nach dem Ende kann man dort weiterspielen.
	weiter.visible = Spielstand.stand() != Spielstand.Stand.NEU
	einstellungsfeld.visible = false
	$Oberflaeche/Liste/Starten.pressed.connect(_starten)
	weiter.pressed.connect(func() -> void:
		Klang.spielen("klick")
		get_tree().change_scene_to_file("res://szenen/insel.tscn"))
	$Oberflaeche/Liste/Einstellungen.pressed.connect(func() -> void:
		Klang.spielen("klick")
		einstellungsfeld.visible = not einstellungsfeld.visible)
	$Oberflaeche/Liste/Beenden.pressed.connect(Klang.spiel_beenden)


func _process(delta: float) -> void:
	drehpunkt.rotate_y(delta * 0.15)


func _unhandled_key_input(event: InputEvent) -> void:
	# Sondertasten zählen nicht, sonst startet das Spiel zum Beispiel beim Fensterwechsel mit Alt und Tab.
	if not event.pressed or event.echo or event.alt_pressed or event.ctrl_pressed or event.meta_pressed \
			or event.keycode in [KEY_ESCAPE, KEY_ALT, KEY_CTRL, KEY_META, KEY_PRINT] or einstellungsfeld.visible:
		return
	_starten()


func _starten() -> void:
	set_process_unhandled_key_input(false)
	Klang.spielen("klick")
	Lobby.zurueck_von = -1
	get_tree().change_scene_to_file("res://szenen/lobby.tscn")
