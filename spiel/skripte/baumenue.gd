class_name Baumenue
extends Fenster
## Bauen und Verbessern als Galerie mit vier Reitern. Q öffnet und schließt sie.
## Was der Spieler an sich selbst verbessert, steht im Inventar (inventarfenster.gd).

## Mehr Karten passen bei einem Bildschirm im Format 16 zu 9 nicht nebeneinander.
const SPALTEN := 8
const REITER: Array[String] = ["Werkzeuge", "Geräte", "Bauteile", "Verbessern"]

var _baukarten: Array[Karte] = []
var _kaufkarten: Array[Karte] = []
var _angebote: Array[Dictionary] = []
## Zu jedem Reiter sein Knopf und seine Seite.
var _knoepfe: Dictionary[String, Button] = {}
var _seiten: Dictionary[String, GridContainer] = {}


func _ready() -> void:
	super()
	titel.text = "Bauen und Verbessern"
	var leiste := HBoxContainer.new()
	leiste.add_theme_constant_override("separation", 6)
	inhalt.add_child(leiste)
	# Alle Seiten sind gleich groß, sonst springt das Fenster beim Wechseln.
	var platz := MarginContainer.new()
	platz.custom_minimum_size = Vector2(SPALTEN * (Karte.GROESSE.x + 5.0) - 5.0, 2.0 * (Karte.GROESSE.y + 5.0) - 5.0)
	inhalt.add_child(platz)
	for name_ in REITER:
		_knoepfe[name_] = knopf(leiste, func() -> void:
			reiter_zeigen(name_)
			Klang.spielen("klick"))
		_knoepfe[name_].text = name_
		_knoepfe[name_].toggle_mode = true
		_knoepfe[name_].custom_minimum_size.x = 130
		_seiten[name_] = galerie(SPALTEN, platz)
		_seiten[name_].size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	for rezept in Rezepte.LISTE:
		_baukarten.append(karte_anlegen(_seiten[_reiter_von(rezept)], rezept.text, _bauen.bind(rezept)))
	for eintrag in Verbesserungen.LISTE:
		if eintrag.ort == "geraet":
			_angebote.append(eintrag)
			_kaufkarten.append(karte_anlegen(_seiten["Verbessern"], eintrag.text, spieler.verbesserungen.kaufen.bind(eintrag)))
	reiter_zeigen("Werkzeuge")


## Wände, Böden und Dächer stehen für sich, alles mit einer Aufgabe unter Geräte.
static func _reiter_von(rezept: Dictionary) -> String:
	if rezept.art == "werkzeug":
		return "Werkzeuge"
	return "Bauteile" if rezept.art in ["kante", "dach"] or rezept.name == "Boden" else "Geräte"


func reiter_zeigen(welcher: String) -> void:
	for name_ in REITER:
		_seiten[name_].visible = name_ == welcher
		_knoepfe[name_].set_pressed_no_signal(name_ == welcher)


func _input(event: InputEvent) -> void:
	if not visible and event.is_action_pressed("baumenue") and darf_auf():
		get_viewport().set_input_as_handled()
		aufmachen()
	else:
		super(event)


## Werkzeuge gibt es sofort. Bei Bauteilen schließt sich das Menü, damit man den Platz aussuchen kann.
func _bauen(rezept: Dictionary) -> void:
	spieler.baumeister.abbrechen()
	spieler.baumeister.waehlen(rezept)
	if rezept.art != "werkzeug":
		schliessen()


func standardinfo() -> String:
	return "Unreines Material zählt auch, du brauchst aber %d-mal so viel." % Rohstoffe.MEHRBEDARF


func auffrischen() -> void:
	super()
	for i in _baukarten.size():
		var rezept := Rezepte.LISTE[i]
		var status := ""
		if rezept.art == "werkzeug":
			status = _werkzeugstatus(rezept.name)
		elif rezept.has("hoechstens"):
			status = "%d von %d" % [spieler.baumeister.anzahl(rezept.name), rezept.hoechstens]
		var fertig: bool = rezept.art == "werkzeug" and spieler.inventar.hat_mindestens(rezept.name) \
				or spieler.baumeister.schon_da(rezept)
		_baukarten[i].bild_setzen(rezept.name)
		_baukarten[i].zeigen(rezept.name, {} if fertig else rezept.kosten, status, true, spieler.inventar)
	for i in _kaufkarten.size():
		var eintrag := _angebote[i]
		verbesserung_zeigen(_kaufkarten[i], eintrag, spieler.verbesserungen.stufe(eintrag.name),
				"" if spieler.verbesserungen.ist_frei(eintrag) else eintrag.braucht)


## Ein besseres Werkzeug nimmt den Platz des alten ein. Das steht vorher auf der Karte.
func _werkzeugstatus(name_: String) -> String:
	var inventar := spieler.inventar
	if inventar.werkzeuge.has(name_):
		return "vorhanden"
	if inventar.hat_mindestens(name_):
		return "du hast ein besseres"
	if not Inventar.WERKZEUGE.has(Werkzeuge.LISTE[name_].sorte):
		return ""
	var altes := inventar.bestes(Werkzeuge.LISTE[name_].sorte)
	return "" if altes.is_empty() else "ersetzt " + altes
