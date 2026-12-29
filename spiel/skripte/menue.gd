class_name Menue
extends CanvasLayer
## Pausenmenü mit den Einstellungen. Esc öffnet und schließt es, das Spiel steht so lange.

## Diese drei gibt es nur auf einem Planeten, in der Lobby nicht.
@onready var spielstand: Spielstand = get_node_or_null("../Spielstand")
@onready var abflug: Abflug = get_node_or_null("../Abflug")
@onready var baumenue: Baumenue = get_node_or_null("../Baumenue")


func _ready() -> void:
	visible = false
	if spielstand == null:
		$Mitte/Kasten/Rand/Liste/Knoepfe/Titelbild.text = "Zum Titelbild"
	$Mitte/Kasten/Rand/Liste/Knoepfe/Weiter.pressed.connect(umschalten)
	$Mitte/Kasten/Rand/Liste/Knoepfe/Titelbild.pressed.connect(_zum_titelbild)


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("menue") or (abflug and abflug.laeuft):
		return
	# Ist das Baumenü offen, schließt Esc zuerst das.
	if baumenue and baumenue.visible:
		return
	# Steht das Spiel, ohne dass dieses Menü offen ist, dann ist ein Fenster offen, und Esc gehört ihm.
	if get_tree().paused and not visible:
		return
	umschalten()
	get_viewport().set_input_as_handled()


func umschalten() -> void:
	visible = not visible
	get_tree().paused = visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	Klang.spielen("klick")


func _zum_titelbild() -> void:
	if spielstand:
		spielstand.speichern()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://szenen/titel.tscn")
