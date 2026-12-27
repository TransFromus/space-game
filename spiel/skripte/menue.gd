class_name Menue
extends CanvasLayer
## Pausenmenü mit den Verbesserungen. Tab oder Esc öffnet und schließt es, das Spiel steht so lange.

var _knoepfe: Array[Button] = []
var _neu_bestaetigen: bool = false

@onready var spieler: CharacterBody3D = $"../Spieler"
@onready var spielstand: Spielstand = $"../Spielstand"
@onready var vorrat: Label = $Mitte/Kasten/Rand/Liste/Vorrat
@onready var angebote: VBoxContainer = $Mitte/Kasten/Rand/Liste/Angebote
@onready var neu: Button = $Mitte/Kasten/Rand/Liste/Knoepfe/Neu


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
	$Mitte/Kasten/Rand/Liste/Knoepfe/Beenden.pressed.connect(_beenden)
	neu.pressed.connect(_neu_anfangen)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("menue"):
		umschalten()
		get_viewport().set_input_as_handled()


func umschalten() -> void:
	visible = not visible
	get_tree().paused = visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	_neu_bestaetigen = false
	neu.text = "Neues Spiel"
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


## Fragt beim ersten Klick nach, erst der zweite löscht den Spielstand.
func _neu_anfangen() -> void:
	if not _neu_bestaetigen:
		_neu_bestaetigen = true
		neu.text = "Wirklich alles löschen?"
		return
	spielstand.neu_anfangen()


func _beenden() -> void:
	spielstand.speichern()
	get_tree().quit()
