class_name Baumenue
extends Fenster
## Bauen und Verbessern als Galerie. Q öffnet und schließt sie.
## Was der Spieler an sich selbst verbessert, steht im Inventar (inventarfenster.gd).

## Mehr Karten passen bei einem Bildschirm im Format 16 zu 9 nicht nebeneinander.
const SPALTEN := 9

var _baukarten: Array[Karte] = []
var _kaufkarten: Array[Karte] = []
var _angebote: Array[Dictionary] = []


func _ready() -> void:
	super()
	titel.text = "Bauen und Verbessern"
	var bauen := galerie(SPALTEN)
	for rezept in Rezepte.LISTE:
		_baukarten.append(karte_anlegen(bauen, rezept.text, _bauen.bind(rezept)))
	inhalt.add_child(schild("Geräte verbessern", "Ueberschrift"))
	var verbessern := galerie(SPALTEN)
	for eintrag in Verbesserungen.LISTE:
		if eintrag.ort == "geraet":
			_angebote.append(eintrag)
			_kaufkarten.append(karte_anlegen(verbessern, eintrag.text, spieler.verbesserungen.kaufen.bind(eintrag)))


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
	var altes := inventar.bestes(Werkzeuge.LISTE[name_].sorte)
	return "" if altes.is_empty() else "ersetzt " + altes
