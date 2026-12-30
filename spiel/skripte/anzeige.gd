extends CanvasLayer
## Zeigt Materialien, Leben, Sauerstoff, das nächste Ziel und Hinweise auf dem Bildschirm.

## Für jedes Material eine Zeile mit Icon und Zahl.
var _zeilen: Dictionary[String, Control] = {}
var _teile_zahl: Label
var _pochen: float = 0.0
var _kreis := Haltekreis.new()
## Eine kurze Nachricht an der Stelle des Hinweises, und wie viele Sekunden sie noch dasteht.
var _meldung: String = ""
var _meldezeit: float = 0.0

@onready var spieler: Spieler = get_parent()
@onready var inventar: Inventar = $"../Inventar"
@onready var sauerstoff: Sauerstoff = $"../Sauerstoff"
@onready var gesundheit: Gesundheit = $"../Gesundheit"
@onready var baumeister: Baumeister = $"../Baumeister"
## Fehlt im Testraum, dort gibt es kein Raumschiff.
@onready var reparatur: Reparatur = get_node_or_null("../../Reparatur")
@onready var cockpit: Cockpit = get_node_or_null("../../Cockpit")
@onready var materialien: VBoxContainer = $Materialien
@onready var luftleiste: ProgressBar = $Leisten/Sauerstoff/Leiste
@onready var lebensleiste: ProgressBar = $Leisten/Leben/Leiste
@onready var ziel: Label = $Ziel
@onready var hinweis: Label = $Hinweis
@onready var tasten: Label = $Tasten
@onready var gefahr: Panel = $Gefahr
@onready var todesbild: ColorRect = $Todesbild
@onready var todestext: Label = $Todesbild/Text
## Den Kompass gibt es nur auf der Insel, nicht im Testraum.
@onready var kompass := Kompass.new(spieler)
@onready var hotbarleiste := Hotbarleiste.new(spieler)


func _ready() -> void:
	todesbild.visible = false
	if reparatur:
		_teile_zahl = _zeile_anlegen(load("res://icons/schiffsteil.svg"), "Schiffsteile").get_node("Zahl")
		reparatur.geaendert.connect(_inventar_zeigen)
	inventar.geaendert.connect(_inventar_zeigen)
	add_child(kompass)
	move_child(kompass, 1)
	add_child(_kreis)
	move_child(_kreis, 1)
	_hotbar_aufbauen.call_deferred()
	# Erst zeigen, wenn die ganze Szene bereit ist.
	_inventar_zeigen.call_deferred()


## Die Hotbar sitzt unten in der Mitte.
func _hotbar_aufbauen() -> void:
	hotbarleiste.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 14)
	hotbarleiste.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(hotbarleiste)
	move_child(hotbarleiste, 1)
	spieler.hotbar.geaendert.connect(_hotbar_zeigen)
	spieler.laser.geaendert.connect(_hotbar_zeigen)
	spieler.verbesserungen.geaendert.connect(_hotbar_zeigen)
	_hotbar_zeigen()


func _hotbar_zeigen() -> void:
	hotbarleiste.markiert = spieler.hotbar.gewaehlt
	hotbarleiste.auffrischen()


func _process(delta: float) -> void:
	luftleiste.max_value = sauerstoff.maximum
	luftleiste.value = sauerstoff.vorrat
	lebensleiste.max_value = gesundheit.maximum
	lebensleiste.value = gesundheit.leben
	# Wird der Sauerstoff knapp, blinkt seine Leiste.
	_pochen += delta
	var blinken := 0.55 + 0.45 * sin(_pochen * 7.0) if sauerstoff.ist_knapp() else 1.0
	luftleiste.modulate = Color(1, 1, 1, blinken)
	# Der Rahmen um das Bild wird deutlicher, je weniger Leben man noch hat.
	var wunde := 1.0 - gesundheit.leben / gesundheit.maximum
	gefahr.modulate.a = wunde * (0.8 + 0.2 * sin(_pochen * 4.0))
	_kreis.anteil = spieler.hebt
	_meldezeit = maxf(_meldezeit - delta, 0.0)
	# Beim Fahren steht der Hinweis tiefer, sonst verdeckt er das Fahrzeug. Redet der Begleiter, rückt er über dessen Text.
	hinweis.offset_top = 150.0 if spieler.fahrzeug else 30.0
	if spieler.fahrzeug and spieler.begleiter and spieler.begleiter.sprechblase.visible:
		var bildmitte := hinweis.get_viewport_rect().size.y / 2.0
		hinweis.offset_top = minf(hinweis.offset_top, spieler.begleiter.sprechblase.position.y - bildmitte - 32.0)
	hinweis.text = Tasten.einsetzen(_hinweis_text())
	var im_sitz := spieler.sitz.ziel_text() if spieler.sitz else ""
	ziel.text = "Ziel: " + Tasten.einsetzen(im_sitz if im_sitz else Sprueche.ZIELE[naechstes_ziel()])
	# Mit vollen Händen lässt sich nichts auswählen. Im Cockpit ist dort das Pult.
	hotbarleiste.modulate.a = 0.35 if spieler.traegt_teil or spieler.fahrzeug else 1.0
	hotbarleiste.visible = spieler.sitz == null
	tasten.text = "" if spieler.fahrzeug else Tasten.einsetzen(spieler.sitz.tasten_text() if spieler.sitz else _tasten_text())


func _tasten_text() -> String:
	var text := "{baumenue}: Bauen und Verbessern\n{inventar}: Inventar\n{karte}: Karte\n{begleiter}: Begleiter " + ("wegschicken" if spieler.begleiter and spieler.begleiter.ist_da() else "rufen")
	if spieler.hotbar.aktuelles() == Laser.GERAET and not spieler.traegt_teil:
		text = "{abbrechen}: Laser einschalten\n{laserrad} halten: Laser wählen\n" + text
	if spieler.helmlampen.hat():
		text = "{helmlampen}: Helmlampen\n" + text
	return text


## Zeigt für ein paar Sekunden eine Nachricht.
func melden(text: String) -> void:
	_meldung = text
	_meldezeit = 4.0


func _zeile_anlegen(icon: Texture2D, titel: String) -> Control:
	var zeile := HBoxContainer.new()
	zeile.name = titel
	zeile.add_theme_constant_override("separation", 8)
	var bild := TextureRect.new()
	bild.texture = icon
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.custom_minimum_size = Vector2(36, 36)
	zeile.add_child(bild)
	var zahl := Label.new()
	zahl.name = "Zahl"
	zahl.theme_type_variation = "Anzeige"
	zeile.add_child(zahl)
	materialien.add_child(zeile)
	return zeile


## Rohe Materialien stehen immer da, verunreinigte erst, wenn man welche hat.
func _inventar_zeigen() -> void:
	var mengen := inventar.mengen
	for art in mengen:
		if not _zeilen.has(art):
			_zeilen[art] = _zeile_anlegen(Rohstoffe.icon(art), art)
		var zahl: Label = _zeilen[art].get_node("Zahl")
		zahl.text = inventar.mengentext(art, mengen[art])
		if inventar.unendlich:
			# Das Zeichen ∞ ist in der Schrift viel kleiner als eine Zahl.
			zahl.add_theme_font_size_override("font_size", 30 if inventar.ist_unendlich(art) else 18)
	for art in _zeilen:
		_zeilen[art].visible = mengen.has(art)
	if _teile_zahl:
		_teile_zahl.text = "%d von %d" % [reparatur.anzahl("eingebaut"), reparatur.zustand.size()]


## Das Bild nach dem Tod. Kommt zurück, sobald der Text gelesen ist. Dann ist nur noch die Fläche da, und dahinter kann alles umziehen.
func tod_zeigen() -> void:
	todesbild.modulate.a = 0.0
	todestext.modulate.a = 1.0
	todesbild.show()
	var ablauf := create_tween()
	ablauf.tween_property(todesbild, "modulate:a", 1.0, 0.6)
	ablauf.tween_interval(1.8)
	ablauf.tween_property(todestext, "modulate:a", 0.0, 0.3)
	await ablauf.finished


func _hinweis_text() -> String:
	if spieler.fahrzeug:
		return spieler.fahrzeug.fahrhinweis()
	if spieler.sitz:
		return _meldung if _meldezeit > 0.0 else spieler.sitz.hinweis()
	if spieler.laser.rad_offen:
		return ""
	if _meldezeit > 0.0:
		return _meldung
	if not baumeister.auswahl.is_empty():
		return baumeister.hinweis()
	if spieler.traegt_teil:
		return _tragehinweis()
	var ding := spieler.angesehenes()
	if ding is Rohstoff and not inventar.rucksack.hat_platz(ding.material_name()):
		return "Dein Rucksack ist voll"
	if spieler.hotbar.aktuelles() == Laser.GERAET and (ding is Rohstoff or spieler.laser.schiesst()):
		return "Im Gerät steckt noch kein Laser. Baue einen an der Werkbank" if spieler.laser.aktiv.is_empty() else ""
	if spieler.maler.in_der_hand() and (ding == null or Maler.passt(ding) or not ding.has_method("hinweis_text")):
		return spieler.maler.hinweis(ding)
	if ding and ding.has_method("hinweis_text"):
		return ding.hinweis_text(spieler)
	return ""


func _tragehinweis() -> String:
	var titel: String = Schiffsteile.LISTE[reparatur.getragen()].name
	if reparatur.am_schiff():
		return "{benutzen}: %s beim Raumschiff ablegen" % titel
	return "{benutzen}: %s ablegen" % titel if reparatur.kann_ablegen() else "Hier ist kein Platz zum Ablegen"


## Der nächste sinnvolle Schritt. Die Texte dazu stehen in sprueche.gd unter ZIELE.
func naechstes_ziel() -> String:
	if reparatur and (reparatur.getragen() >= 0 or reparatur.geladen() >= 0 or reparatur.anzahl("geborgen") > 0 or reparatur.fertig()):
		return _reparatur_ziel()
	if inventar.bestes("Axt").is_empty():
		return "holzaxt"
	if inventar.bestes("Spitzhacke").is_empty():
		return "holzspitzhacke"
	if not baumeister.gebaut("Generator"):
		return "generator"
	if not _ein_generator_laeuft():
		return "brennholz"
	if inventar.bestes("Axt").begins_with("Holz") or inventar.bestes("Spitzhacke").begins_with("Holz"):
		return "steinwerkzeuge"
	if not baumeister.gebaut("Kraftfeldgenerator"):
		return "kraftfeld"
	if not _kraftfeld_laeuft():
		return "kabel"
	if not baumeister.gebaut("Drohnenstation"):
		return "drohne"
	return _reparatur_ziel()


func _ein_generator_laeuft() -> bool:
	return get_tree().get_nodes_in_group("bauteile").any(
			func(bauteil: Bauteil) -> bool: return bauteil is Generator and bauteil.laeuft())


func _kraftfeld_laeuft() -> bool:
	return get_tree().get_nodes_in_group("bauteile").any(
			func(bauteil: Bauteil) -> bool: return bauteil is Kraftfeldgenerator and bauteil.hat_strom())


func _reparatur_ziel() -> String:
	if reparatur == null:
		return "ausprobieren"
	if reparatur.fertig():
		return "ausfall" if cockpit.ausgefallen else "abflug"
	if reparatur.getragen() >= 0 or reparatur.geladen() >= 0:
		return "tragen"
	if reparatur.anzahl("geborgen") > 0:
		return "einbauen"
	for i in reparatur.zustand.size():
		if reparatur.zustand[i] == "verloren" and Schiffsteile.LISTE[i].groesse == "klein":
			return "suchen"
	return "fahren" if baumeister.gebaut("Fahrzeug") else "fahrzeug"
