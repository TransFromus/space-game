extends CanvasLayer
## Zeigt Inventar, Sauerstoff, Tasten, das nächste Ziel und Hinweise auf dem Bildschirm.

@onready var spieler: Spieler = get_parent()
@onready var inventar: Inventar = $"../Inventar"
@onready var sauerstoff: Sauerstoff = $"../Sauerstoff"
@onready var baumeister: Baumeister = $"../Baumeister"
## Fehlt im Testraum, dort gibt es kein Raumschiff.
@onready var reparatur: Reparatur = get_node_or_null("../../Reparatur")
@onready var inventar_text: Label = $Rand/Liste/Inventar
@onready var balken: ProgressBar = $Rand/Liste/Balken
@onready var ziel: Label = $Ziel
@onready var hinweis: Label = $Hinweis
@onready var tasten: Label = $Tasten


func _ready() -> void:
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
	hinweis.text = Tasten.einsetzen(_hinweis_text())
	ziel.text = "Ziel: " + Tasten.einsetzen(Sprueche.ZIELE[naechstes_ziel()].ziel)
	tasten.text = Tasten.einsetzen("{baumenue}: Bauen und Verbessern\n{begleiter}: Begleiter rufen")


func _inventar_zeigen() -> void:
	var zeilen: PackedStringArray = []
	for art in inventar.mengen:
		zeilen.append("%s: %d" % [art, inventar.mengen[art]])
	if reparatur:
		zeilen.append("Schiffsteile: %d von %d" % [reparatur.anzahl("eingebaut"), reparatur.zustand.size()])
	inventar_text.text = "\n".join(zeilen)


func _hinweis_text() -> String:
	if not baumeister.auswahl.is_empty():
		if baumeister.hindernis.is_empty():
			return "{abbauen}: %s setzen, {abbrechen}: abbrechen" % baumeister.auswahl.name
		return baumeister.hindernis + " ({abbrechen}: abbrechen)"
	if spieler.begleiter and spieler.begleiter.ist_da():
		return "{benutzen}: Weg zum Raumschiff zeigen, {begleiter}: wegschicken"
	var ding := spieler.angesehenes()
	if ding and ding.has_method("hinweis_text"):
		return ding.hinweis_text(spieler)
	return ""


## Der nächste sinnvolle Schritt. Die Texte dazu stehen in sprueche.gd unter ZIELE.
func naechstes_ziel() -> String:
	if reparatur and (reparatur.getragen() >= 0 or reparatur.anzahl("geborgen") > 0 or reparatur.fertig()):
		return _reparatur_ziel()
	if not inventar.werkzeuge.has("Axt"):
		return "axt"
	if not inventar.werkzeuge.has("Spitzhacke"):
		return "spitzhacke"
	var generatoren := 0
	var laeuft := false
	var dach := false
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		if bauteil is Generator:
			generatoren += 1
			laeuft = laeuft or bauteil.brennzeit > 0.0
		dach = dach or bauteil.rezept.art == "dach"
	if generatoren == 0:
		return "generator"
	if not laeuft:
		return "brennholz"
	if not dach:
		return "basis"
	if spieler.verbesserungen.stufe("Sammeldrohne") == 0:
		return "drohne"
	return _reparatur_ziel()


func _reparatur_ziel() -> String:
	if reparatur == null:
		return "ausprobieren"
	if reparatur.fertig():
		return "abflug"
	if reparatur.getragen() >= 0:
		return "tragen"
	if reparatur.anzahl("geborgen") > 0:
		return "einbauen"
	return "suchen"
