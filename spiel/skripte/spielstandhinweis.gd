class_name Spielstandhinweis
extends CanvasLayer
## Ein Fenster, das etwas zum Spielstand sagt. Das Spiel steht so lange, bis man es schließt.

signal geschlossen

var _maus: Input.MouseMode


## Öffnet das Fenster in der Szene von wo. Mit "await hinweis.geschlossen" wartet man, bis es zu ist.
static func zeigen(wo: Node, titel: String, text: String) -> Spielstandhinweis:
	var hinweis: Spielstandhinweis = load("res://szenen/spielstandhinweis.tscn").instantiate()
	hinweis.get_node("Mitte/Kasten/Rand/Liste/Titel").text = titel
	hinweis.get_node("Mitte/Kasten/Rand/Liste/Text").text = text
	wo.add_child(hinweis)
	return hinweis


func _ready() -> void:
	_maus = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	$Mitte/Kasten/Rand/Liste/Verstanden.pressed.connect(schliessen)


func _input(event: InputEvent) -> void:
	# Nur die Maus kommt durch, sie braucht man für den Knopf. Alles andere bleibt hier hängen,
	# damit dahinter kein Menü aufgeht und kein Spiel startet.
	if event is InputEventMouse and not event.is_action("menue"):
		return
	get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		schliessen()


func schliessen() -> void:
	if is_queued_for_deletion():
		return
	Klang.spielen("klick")
	get_tree().paused = false
	Input.mouse_mode = _maus
	geschlossen.emit()
	queue_free()
