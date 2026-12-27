extends CanvasLayer
## Zeigt Inventar, Sauerstoff, Bauliste, das nächste Ziel und Hinweise auf dem Bildschirm.

var _bauzeilen: Array[Label] = []

@onready var spieler: CharacterBody3D = get_parent()
@onready var inventar: Inventar = $"../Inventar"
@onready var sauerstoff: Sauerstoff = $"../Sauerstoff"
@onready var baumeister: Baumeister = $"../Baumeister"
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
	_inventar_zeigen()


func _process(_delta: float) -> void:
	balken.max_value = sauerstoff.maximum
	balken.value = sauerstoff.vorrat
	# Unter einem Viertel wird der Balken rot.
	var knapp := sauerstoff.vorrat < sauerstoff.maximum * 0.25
	balken.modulate = Color(1.0, 0.35, 0.3) if knapp else Color(0.45, 0.8, 1.0)
	hinweis.text = _hinweis_text()
	ziel.text = "Ziel: " + _ziel_text()
	for i in _bauzeilen.size():
		_bauzeilen[i].modulate = _zeilenfarbe(Rezepte.LISTE[i])


func _inventar_zeigen() -> void:
	var zeilen: PackedStringArray = []
	for art in inventar.mengen:
		zeilen.append("%s: %d" % [art, inventar.mengen[art]])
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
	var ding: Object = spieler.angesehenes()
	if ding is Rohstoff:
		return "E: %s sammeln" % ding.art
	if ding is Generator:
		var befehl := "E: 1 Holz nachlegen" if ding.hat_platz() else "Voll"
		return "%s (läuft noch %d s), X: abreißen" % [befehl, ceili(ding.brennzeit)]
	if ding is Bauteil:
		return "X: %s abreißen" % ding.rezept.name
	return ""


## Schlägt den nächsten sinnvollen Schritt vor.
func _ziel_text() -> String:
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
	return "Kaufe Verbesserungen (Tab) und halte den Generator am Laufen"
