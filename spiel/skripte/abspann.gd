class_name Abspann
extends Control
## Der Abspann rollt von unten nach oben durch das schwarze Bild. Alles in eckigen Klammern ist ein Platzhalter.

## Die letzte Zeile ist oben aus dem Bild gerollt.
signal fertig

## Bildpunkte pro Sekunde.
const TEMPO := 75.0
## Der Text, von oben nach unten: Schriftart aus oberflaeche.tres und Zeile. "{bilanz}" steht für Spielzeit und Bauten.
const ZEILEN: Array[Array] = [
	["Grosstitel", "Geschafft!"],
	["Ueberschrift", "Du hast das Raumschiff repariert und den Planeten verlassen."],
	["Ueberschrift", "{bilanz}"],
	["", ""],
	["Titel", "Space Game"],
	["Klein", "Idee"],
	["Ueberschrift", "[Platzhalter: Name]"],
	["Klein", "Spiel, Modelle und Geräusche"],
	["Ueberschrift", "[Platzhalter: Name]"],
	["Klein", "Musik und Stimmen"],
	["Ueberschrift", "[Platzhalter: Name]"],
	["Klein", "Danke an"],
	["Ueberschrift", "[Platzhalter: Namen]"],
	["", ""],
	["Klein", "Gebaut mit der Godot Engine"],
	["", ""],
	["Titel", "[Platzhalter: letzter Satz]"],
]

@onready var liste: VBoxContainer = $Liste


func _ready() -> void:
	visible = false
	set_process(false)


func rollen(bilanz: String) -> void:
	for zeile in ZEILEN:
		var schild := Label.new()
		schild.theme_type_variation = zeile[0]
		schild.text = zeile[1].replace("{bilanz}", bilanz)
		schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if schild.text.is_empty():
			schild.custom_minimum_size.y = 60.0
		liste.add_child(schild)
	liste.position.y = size.y
	visible = true
	set_process(true)


func _process(delta: float) -> void:
	liste.position.y -= TEMPO * delta
	if liste.position.y + liste.size.y < 0.0:
		set_process(false)
		fertig.emit()
