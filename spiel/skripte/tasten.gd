class_name Tasten
## Welche Taste was auslöst. Die Belegung lässt sich in den Einstellungen ändern (siehe tastenfeld.gd).
## In Texten steht statt der Taste ein Platzhalter wie {benutzen}. einsetzen() macht daraus "E".

## Aktion und Beschreibung, in der Reihenfolge der Einstellungen.
const LISTE: Dictionary[String, String] = {
	"vorwaerts": "Vorwärts", "zurueck": "Rückwärts", "links": "Nach links", "rechts": "Nach rechts",
	"springen": "Springen", "rennen": "Rennen",
	"abbauen": "Abbauen, Bauteil setzen, Kran", "abbrechen": "Gerät öffnen, Laser, Bauen abbrechen",
	"benutzen": "Benutzen, Schiffsteil (halten)", "abreissen": "Bauteil abreißen", "drehen": "Bauteil drehen",
	"baumenue": "Bauen und Verbessern", "inventar": "Inventar", "begleiter": "Begleiter rufen", "karte": "Karte der Insel",
	"helmlampen": "Helmlampen an und aus", "menue": "Pause",
	"hotbar_vor": "Voriger Platz", "hotbar_zurueck": "Nächster Platz", "laserrad": "Laser-Rad (halten), Gebäude kopieren",
	"wahl_1": "Platz 1", "wahl_2": "Platz 2", "wahl_3": "Platz 3",
	"wahl_4": "Platz 4", "wahl_5": "Platz 5", "wahl_6": "Platz 6",
	"wahl_7": "Platz 7", "wahl_8": "Platz 8", "wahl_9": "Platz 9",
}

const DEUTSCH: Dictionary[int, String] = {
	KEY_SPACE: "Leertaste", KEY_SHIFT: "Umschalttaste", KEY_CTRL: "Strg", KEY_ALT: "Alt", KEY_TAB: "Tab",
	KEY_ESCAPE: "Esc", KEY_ENTER: "Enter", KEY_BACKSPACE: "Rücktaste", KEY_DELETE: "Entf",
	KEY_UP: "Pfeil hoch", KEY_DOWN: "Pfeil runter", KEY_LEFT: "Pfeil links", KEY_RIGHT: "Pfeil rechts",
	KEY_CAPSLOCK: "Feststelltaste",
}
const MAUS: Dictionary[int, String] = {
	MOUSE_BUTTON_LEFT: "Linke Maustaste", MOUSE_BUTTON_RIGHT: "Rechte Maustaste", MOUSE_BUTTON_MIDDLE: "Mittlere Maustaste",
	MOUSE_BUTTON_WHEEL_UP: "Mausrad hoch", MOUSE_BUTTON_WHEEL_DOWN: "Mausrad runter",
}


## Der Name der Taste, so wie er auf der Tastatur steht.
static func name_von(aktion: String) -> String:
	var ereignisse := InputMap.action_get_events(aktion)
	return "?" if ereignisse.is_empty() else ereignis_name(ereignisse[0])


static func ereignis_name(ereignis: InputEvent) -> String:
	if ereignis is InputEventMouseButton:
		return MAUS.get(ereignis.button_index, "Maustaste %d" % ereignis.button_index)
	var platz: int = ereignis.physical_keycode
	if DEUTSCH.has(platz):
		return DEUTSCH[platz]
	# Auf einer deutschen Tastatur liegt zum Beispiel das Z an einer anderen Stelle als auf einer englischen.
	var beschriftung := DisplayServer.keyboard_get_keycode_from_physical(platz)
	return OS.get_keycode_string(beschriftung if beschriftung != KEY_NONE else platz)


static func einsetzen(text: String) -> String:
	for aktion in LISTE:
		text = text.replace("{%s}" % aktion, name_von(aktion))
	return text


## Legt eine Aktion auf eine neue Taste. War die Taste schon vergeben, tauschen die beiden.
static func belegen(aktion: String, neu: InputEvent) -> void:
	var alt := InputMap.action_get_events(aktion)
	for andere in LISTE:
		if andere != aktion and InputMap.action_has_event(andere, neu):
			_setzen(andere, alt)
	_setzen(aktion, [neu])


static func _setzen(aktion: String, ereignisse: Array) -> void:
	InputMap.action_erase_events(aktion)
	for ereignis: InputEvent in ereignisse:
		InputMap.action_add_event(aktion, ereignis)


static func zuruecksetzen() -> void:
	InputMap.load_from_project_settings()


## Macht aus der Belegung kurze Texte zum Speichern, zum Beispiel "taste:69" oder "maus:1".
static func als_text(aktion: String) -> String:
	var teile: PackedStringArray = []
	for ereignis in InputMap.action_get_events(aktion):
		if ereignis is InputEventMouseButton:
			teile.append("maus:%d" % ereignis.button_index)
		elif ereignis is InputEventKey:
			teile.append("taste:%d" % ereignis.physical_keycode)
	return ",".join(teile)


static func aus_text(aktion: String, text: String) -> void:
	var ereignisse := []
	for teil in text.split(",", false):
		var nummer := teil.get_slice(":", 1).to_int()
		if teil.begins_with("maus:"):
			var maus := InputEventMouseButton.new()
			maus.button_index = nummer as MouseButton
			ereignisse.append(maus)
		elif teil.begins_with("taste:"):
			var taste := InputEventKey.new()
			taste.physical_keycode = nummer as Key
			ereignisse.append(taste)
	if not ereignisse.is_empty():
		_setzen(aktion, ereignisse)
