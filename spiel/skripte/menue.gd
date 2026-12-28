class_name Menue
extends CanvasLayer
## Pausenmenü mit den Einstellungen. Esc öffnet und schließt es, das Spiel steht so lange.

@onready var spielstand: Spielstand = $"../Spielstand"
@onready var abflug: Abflug = $"../Abflug"
@onready var baumenue: Baumenue = $"../Baumenue"


func _ready() -> void:
	visible = false
	$Mitte/Kasten/Rand/Liste/Knoepfe/Weiter.pressed.connect(umschalten)
	$Mitte/Kasten/Rand/Liste/Knoepfe/Titelbild.pressed.connect(_zum_titelbild)


func _input(event: InputEvent) -> void:
	# Ist das Baumenü offen, schließt Esc zuerst das.
	if event.is_action_pressed("menue") and not abflug.laeuft and not baumenue.visible:
		umschalten()
		get_viewport().set_input_as_handled()


func umschalten() -> void:
	visible = not visible
	get_tree().paused = visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	Klang.spielen("klick")


func _zum_titelbild() -> void:
	spielstand.speichern()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://szenen/titel.tscn")
