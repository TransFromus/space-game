extends CanvasLayer
## Zeigt Inventar, Sauerstoff, Bauliste, das nächste Ziel und Hinweise auf dem Bildschirm.

var _bauzeilen: Array[Label] = []

@onready var spieler: Spieler = get_parent()
@onready var inventar: Inventar = $"../Inventar"
@onready var sauerstoff: Sauerstoff = $"../Sauerstoff"
@onready var baumeister: Baumeister = $"../Baumeister"
## Fehlt im Testraum, dort gibt es kein Raumschiff.
@onready var reparatur: Reparatur = get_node_or_null("../../Reparatur")
@onready var inventar_text: Label = $Rand/Liste/Inventar
@onready var balken: ProgressBar = $Rand/Liste/Balken
@onready var bauliste: VBoxContainer = $Bauliste
@onready var ziel: Label = $Ziel
@onready var hinweis: Label = $Hinweis


func _ready() -> void:
	for rezept in Rezepte.LISTE:
		var zeile := Label.new()
		# Ein dunkler Rand macht die Schrift auch vor hellem Boden lesbar.
		zeile.add_theme_constant_override("outline_size", 5)
		bauliste.add_child(zeile)
		_bauzeilen.append(zeile)
	inventar.geaendert.connect(_inventar_zeigen)
	if reparatur:
		reparatur.geaendert.connect(_inventar_zeigen)
	# Erst zeigen, wenn die ganze Szene bereit ist.
	_inventar_zeigen.call_deferred()


func _process(_delta: float) -> void:
	balken.max_value = sauerstoff.maximum
	balken.value = sauerstoff.vorrat
	# Unter einem Viertel wird der Balken rot.
	balken.modulate = Color(1.0, 0.35, 0.3) if sauerstoff.ist_knapp() else Color(0.45, 0.8, 1.0)
	hinweis.text = _hinweis_text()
	ziel.text = "Ziel: " + _ziel_text()
	for i in _bauzeilen.size():
		_bauzeilen[i].modulate = _zeilenfarbe(Rezepte.LISTE[i])


func _inventar_zeigen() -> void:
	var zeilen: PackedStringArray = []
	for art in inventar.mengen:
		zeilen.append("%s: %d" % [art, inventar.mengen[art]])
	if reparatur:
		zeilen.append("Schiffsteile: %d von %d" % [reparatur.anzahl("eingebaut"), reparatur.zustand.size()])
	inventar_text.text = "\n".join(zeilen)
	for i in _bauzeilen.size():
		var rezept := Rezepte.LISTE[i]
		var preis := Rezepte.kosten_text(rezept.kosten)
		if inventar.werkzeuge.has(rezept.name):
			preis = "vorhanden"
		_bauzeilen[i].text = "%d  %s (%s)" % [i + 1, rezept.name, preis]


## Gelb ist ausgewählt, weiß ist bezahlbar, grau ist zu teuer oder schon vorhanden.
func _zeilenfarbe(rezept: Dictionary) -> Color:
	if baumeister.auswahl == rezept:
		return Color(1, 0.85, 0.3)
	if inventar.werkzeuge.has(rezept.name) or not inventar.reicht_fuer(rezept.kosten):
		return Color(1, 1, 1, 0.45)
	return Color.WHITE


func _hinweis_text() -> String:
	if not baumeister.auswahl.is_empty():
		if baumeister.hindernis.is_empty():
			return "Linksklick: %s bauen, Rechtsklick: abbrechen" % baumeister.auswahl.name
		return baumeister.hindernis + " (Rechtsklick: abbrechen)"
	var ding := spieler.angesehenes()
	if ding and ding.has_method("hinweis_text"):
		return ding.hinweis_text(spieler)
	return ""


## Schlägt den nächsten sinnvollen Schritt vor.
func _ziel_text() -> String:
	if reparatur and (reparatur.getragen() >= 0 or reparatur.anzahl("geborgen") > 0 or reparatur.fertig()):
		return _reparatur_ziel()
	if not inventar.werkzeuge.has("Axt"):
		return "Sammle Holz und Steine und baue eine Axt (Taste 1)"
	if not inventar.werkzeuge.has("Spitzhacke"):
		return "Baue eine Spitzhacke (Taste 2)"
	var generatoren := 0
	var laeuft := false
	var dach := false
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		if bauteil is Generator:
			generatoren += 1
			laeuft = laeuft or bauteil.brennzeit > 0.0
		dach = dach or bauteil.rezept.art == "dach"
	if generatoren == 0:
		return "Baue einen Generator (Taste 3)"
	if not laeuft:
		return "Lege Holz in den Generator (ansehen und E drücken)"
	if not dach:
		return "Baue eine Basis: erst Wände (Taste 5), dann ein Dach (Taste 7)"
	if spieler.verbesserungen.stufe("Sammeldrohne") == 0:
		return "Öffne mit Tab das Menü und kaufe eine Sammeldrohne"
	return _reparatur_ziel()


func _reparatur_ziel() -> String:
	if reparatur == null:
		return "Probiere alles aus"
	if reparatur.fertig():
		return "Alles repariert! Sieh das Raumschiff an und drücke E"
	if reparatur.getragen() >= 0:
		return "Bring das Teil zum Raumschiff"
	if reparatur.anzahl("geborgen") > 0:
		return "Sammle genug Rohstoffe und baue das Teil am Raumschiff ein"
	return "Suche Schiffsteile, die orangen Lichtstrahlen zeigen dir den Weg"
