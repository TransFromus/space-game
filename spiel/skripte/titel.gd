extends Node3D
## Titelbild: Weiterspielen, neues Spiel, Einstellungen, Beenden.

var _neu_bestaetigen: bool = false

@onready var weiter: Button = $Oberflaeche/Liste/Weiter
@onready var neu: Button = $Oberflaeche/Liste/Neu
@onready var einstellungsfeld: Control = $Oberflaeche/Liste/Einstellungsfeld
@onready var raumschiff: Node3D = $Raumschiff


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	weiter.visible = FileAccess.file_exists(Spielstand.PFAD)
	einstellungsfeld.visible = false
	weiter.pressed.connect(_starten)
	neu.pressed.connect(_neues_spiel)
	$Oberflaeche/Liste/Einstellungen.pressed.connect(func() -> void:
		Klang.spielen("klick")
		einstellungsfeld.visible = not einstellungsfeld.visible)
	$Oberflaeche/Liste/Beenden.pressed.connect(func() -> void: get_tree().quit())


func _process(delta: float) -> void:
	raumschiff.rotate_y(delta * 0.15)


func _starten() -> void:
	Klang.spielen("klick")
	get_tree().change_scene_to_file("res://szenen/insel.tscn")


## Gibt es schon einen Spielstand, löscht ihn erst der zweite Klick.
func _neues_spiel() -> void:
	if weiter.visible and not _neu_bestaetigen:
		_neu_bestaetigen = true
		neu.text = "Alten Spielstand wirklich löschen?"
		Klang.spielen("klick")
		return
	if weiter.visible:
		DirAccess.remove_absolute(Spielstand.PFAD)
	Klang.spielen("klick")
	get_tree().change_scene_to_file("res://szenen/intro.tscn")
