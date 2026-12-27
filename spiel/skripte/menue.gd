class_name Menue
extends CanvasLayer
## Pausenmenü mit den Verbesserungen. Tab oder Esc öffnet und schließt es, das Spiel steht so lange.

var _knoepfe: Array[Button] = []

@onready var spieler: Spieler = $"../Spieler"
@onready var spielstand: Spielstand = $"../Spielstand"
@onready var titel: Label = $Mitte/Kasten/Rand/Liste/Titel
@onready var vorrat: Label = $Mitte/Kasten/Rand/Liste/Vorrat
@onready var angebote: VBoxContainer = $Mitte/Kasten/Rand/Liste/Angebote
@onready var abflug: Abflug = $"../Abflug"
@onready var einstellungsfeld: Control = $Mitte/Kasten/Rand/Liste/Einstellungsfeld


func _ready() -> void:
	visible = false
	for eintrag in Verbesserungen.LISTE:
		var knopf := Button.new()
		knopf.focus_mode = Control.FOCUS_NONE
		knopf.alignment = HORIZONTAL_ALIGNMENT_LEFT
		knopf.pressed.connect(_kaufen.bind(eintrag))
		angebote.add_child(knopf)
		_knoepfe.append(knopf)
	$Mitte/Kasten/Rand/Liste/Knoepfe/Weiter.pressed.connect(umschalten)
	$Mitte/Kasten/Rand/Liste/Knoepfe/Einstellungen.pressed.connect(_einstellungen_umschalten)
	$Mitte/Kasten/Rand/Liste/Knoepfe/Titelbild.pressed.connect(_zum_titelbild)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("menue") and not abflug.laeuft:
		umschalten()
		get_viewport().set_input_as_handled()


func umschalten() -> void:
	visible = not visible
	get_tree().paused = visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	einstellungsfeld.visible = false
	angebote.visible = true
	titel.text = "Verbesserungen"
	Klang.spielen("klick")
	_auffrischen()


func _kaufen(eintrag: Dictionary) -> void:
	spieler.verbesserungen.kaufen(eintrag)
	_auffrischen()


func _auffrischen() -> void:
	var verbesserungen: Verbesserungen = spieler.verbesserungen
	vorrat.text = "Du hast " + Rezepte.kosten_text(spieler.inventar.mengen)
	for i in _knoepfe.size():
		var eintrag := Verbesserungen.LISTE[i]
		var kosten := verbesserungen.kosten(eintrag)
		var voll := verbesserungen.ist_voll(eintrag)
		var preis := "fertig ausgebaut" if voll else Rezepte.kosten_text(kosten)
		_knoepfe[i].text = "%s (%d von %d): %s  [%s]" % [
			eintrag.name, verbesserungen.stufe(eintrag.name), eintrag.hoechstens, eintrag.text, preis
		]
		_knoepfe[i].disabled = voll or not spieler.inventar.reicht_fuer(kosten)


## Zeigt die Einstellungen an der Stelle der Verbesserungen und umgekehrt.
func _einstellungen_umschalten() -> void:
	einstellungsfeld.visible = not einstellungsfeld.visible
	angebote.visible = not einstellungsfeld.visible
	titel.text = "Einstellungen" if einstellungsfeld.visible else "Verbesserungen"
	Klang.spielen("klick")


func _zum_titelbild() -> void:
	spielstand.speichern()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://szenen/titel.tscn")
