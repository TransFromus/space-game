class_name Baumenue
extends CanvasLayer
## Bauen und Verbessern. Q öffnet und schließt das Menü, das Spiel steht so lange.
## Links stehen die Bauteile und Werkzeuge, rechts die Verbesserungen.

var _bauknoepfe: Array[Button] = []
var _kaufknoepfe: Array[Button] = []

@onready var spieler: Spieler = $"../Spieler"
@onready var abflug: Abflug = $"../Abflug"
@onready var ankunft: Ankunft = $"../Ankunft"
@onready var vorrat: Label = $Mitte/Kasten/Rand/Liste/Vorrat
@onready var bauen: VBoxContainer = $Mitte/Kasten/Rand/Liste/Spalten/Bauen
@onready var angebote: VBoxContainer = $Mitte/Kasten/Rand/Liste/Spalten/Verbesserungen


func _ready() -> void:
	visible = false
	for rezept in Rezepte.LISTE:
		_bauknoepfe.append(_knopf(bauen, _bauen.bind(rezept)))
	for eintrag in Verbesserungen.LISTE:
		_kaufknoepfe.append(_knopf(angebote, _kaufen.bind(eintrag)))


func _knopf(liste: Control, aktion: Callable) -> Button:
	var knopf := Button.new()
	knopf.focus_mode = Control.FOCUS_NONE
	knopf.alignment = HORIZONTAL_ALIGNMENT_LEFT
	knopf.pressed.connect(aktion)
	liste.add_child(knopf)
	return knopf


func _input(event: InputEvent) -> void:
	var zu := visible and event.is_action_pressed("menue")
	var auf := event.is_action_pressed("baumenue") and not abflug.laeuft and not ankunft.visible \
			and not spieler.tot and spieler.fahrzeug == null
	# Während der Pause mit Esc bleibt Q ohne Wirkung.
	if zu or (auf and (visible or not get_tree().paused)):
		umschalten()
		get_viewport().set_input_as_handled()


func umschalten() -> void:
	visible = not visible
	get_tree().paused = visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	Klang.spielen("klick")
	_auffrischen()


## Werkzeuge gibt es sofort. Bei Bauteilen schließt sich das Menü, damit man den Platz aussuchen kann.
func _bauen(rezept: Dictionary) -> void:
	spieler.baumeister.abbrechen()
	spieler.baumeister.waehlen(rezept)
	if rezept.art == "werkzeug":
		_auffrischen()
	else:
		umschalten()


func _kaufen(eintrag: Dictionary) -> void:
	spieler.verbesserungen.kaufen(eintrag)
	_auffrischen()


func _verfuegbares() -> Dictionary:
	var summe := {}
	for art: String in Planeten.rohstoffe():
		summe[art] = spieler.inventar.verfuegbar(art)
		var unrein := spieler.inventar.verfuegbar(art + Rohstoffe.UNREIN)
		if unrein > 0:
			summe[art + Rohstoffe.UNREIN] = unrein
	return summe


func _auffrischen() -> void:
	var inventar := spieler.inventar
	$Mitte/Kasten/Rand/Liste/Tasten.text = Tasten.einsetzen(
			"{baumenue} schließt das Menü. Die Schnellwahl {wahl_1} bis {wahl_9} geht auch ohne Menü.")
	vorrat.text = "Du hast " + Rezepte.kosten_text(_verfuegbares()) + (" (mit Lager)" if inventar.lager_ist_nah() else "") \
			+ ". Unreines Material zählt auch, du brauchst aber %d-mal so viel." % Rohstoffe.MEHRBEDARF
	for i in _bauknoepfe.size():
		var rezept := Rezepte.LISTE[i]
		var vorhanden: bool = inventar.werkzeuge.has(rezept.name) or spieler.baumeister.schon_da(rezept)
		var preis := "vorhanden" if vorhanden else Rezepte.kosten_text(rezept.kosten)
		var nummer := "%d  " % (i + 1) if i < 9 else ""
		_bauknoepfe[i].text = "%s%s  [%s]" % [nummer, rezept.name, preis]
		_bauknoepfe[i].disabled = vorhanden or not inventar.reicht_fuer(rezept.kosten)
	for i in _kaufknoepfe.size():
		var eintrag := Verbesserungen.LISTE[i]
		var kosten := spieler.verbesserungen.kosten(eintrag)
		var voll := spieler.verbesserungen.ist_voll(eintrag)
		var frei := spieler.verbesserungen.ist_frei(eintrag)
		var preis := "fertig ausgebaut" if voll else Rezepte.kosten_text(kosten)
		if not frei:
			preis = "braucht: " + eintrag.braucht
		_kaufknoepfe[i].text = "%s (%d von %d): %s  [%s]" % [
			eintrag.name, spieler.verbesserungen.stufe(eintrag.name), eintrag.hoechstens, eintrag.text, preis
		]
		_kaufknoepfe[i].disabled = voll or not frei or not inventar.reicht_fuer(kosten)
