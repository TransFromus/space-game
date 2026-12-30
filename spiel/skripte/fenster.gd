class_name Fenster
extends CanvasLayer
## Grundlage für alle Fenster im Spiel: links oben der Titel, rechts oben das eigene Material.
## Solange ein Fenster offen ist, steht das Spiel, nur beim Kleiderschrank läuft es weiter (haelt_an).
## Die Karten der Vorschaugalerie legt karte_anlegen() an.

## Das Fenster, das gerade offen ist, oder null.
static var offenes: Fenster

## Hier hinein kommt, was das Fenster zeigt.
var inhalt := VBoxContainer.new()
var titel := schild("", "Titel")
var bestand := HBoxContainer.new()
var info := schild("", "Klein")
var dunkel := ColorRect.new()
## Hält dieses Fenster das Spiel an?
var haelt_an: bool = true

## Diese drei gibt es nur auf einem Planeten. Der Kleiderschrank hat sein Fenster auch in der Lobby.
@onready var spieler: Spieler = get_node_or_null("../Spieler")
@onready var abflug: Abflug = get_node_or_null("../Abflug")
@onready var ankunft: Ankunft = get_node_or_null("../Ankunft")


func _ready() -> void:
	layer = 11
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	dunkel.color = Color(Farben.TINTE_TIEF, 0.6)
	dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dunkel)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mitte)
	var kasten := PanelContainer.new()
	mitte.add_child(kasten)
	var rand := MarginContainer.new()
	for seite: String in ["left", "top", "right", "bottom"]:
		rand.add_theme_constant_override("margin_" + seite, 14)
	kasten.add_child(rand)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 7)
	rand.add_child(liste)
	var kopf := HBoxContainer.new()
	titel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bestand.add_theme_constant_override("separation", 5)
	kopf.add_theme_constant_override("separation", 30)
	kopf.add_child(titel)
	kopf.add_child(bestand)
	liste.add_child(kopf)
	inhalt.add_theme_constant_override("separation", 7)
	liste.add_child(inhalt)
	info.custom_minimum_size.y = 22
	liste.add_child(info)


## stil ist eine Schriftart aus dem Thema, zum Beispiel "Ueberschrift". Alle stehen in thema_erzeugen.gd.
static func schild(text: String, stil: String = "") -> Label:
	var neu := Label.new()
	neu.text = text
	neu.theme_type_variation = stil
	return neu


## Eine Reihe in der Galerie. Passt nicht alles nebeneinander, geht es darunter weiter.
func galerie(spalten: int, wohin: Control = inhalt) -> GridContainer:
	var gitter := GridContainer.new()
	gitter.columns = spalten
	gitter.add_theme_constant_override("h_separation", 5)
	gitter.add_theme_constant_override("v_separation", 5)
	wohin.add_child(gitter)
	return gitter


## Ein Knopf, nach dessen Klick sich das Fenster neu füllt.
func knopf(wohin: Control, aktion: Callable) -> Button:
	var neu := Button.new()
	neu.focus_mode = Control.FOCUS_NONE
	neu.pressed.connect(func() -> void:
		aktion.call()
		auffrischen())
	wohin.add_child(neu)
	return neu


func karte_anlegen(gitter: Control, beschreibung: String, aktion: Callable) -> Karte:
	var karte := Karte.new()
	karte.beschreibung = beschreibung
	karte.pressed.connect(func() -> void:
		aktion.call()
		if visible:
			auffrischen())
	karte.mouse_entered.connect(func() -> void: info.text = Tasten.einsetzen(karte.beschreibung))
	karte.mouse_exited.connect(func() -> void: info.text = standardinfo())
	gitter.add_child(karte)
	return karte


## Die Karte einer Verbesserung zeigt, wie die nächste Stufe aussieht.
func verbesserung_zeigen(karte: Karte, eintrag: Dictionary, stufe: int, braucht: String = "") -> void:
	var voll: bool = stufe >= eintrag.hoechstens
	var status := "Stufe %d von %d" % [stufe, eintrag.hoechstens]
	if not braucht.is_empty():
		status = "braucht\n" + braucht
	var naechste: int = mini(stufe + 1, eintrag.hoechstens)
	karte.bild_setzen(eintrag.name, naechste)
	karte.zeigen(eintrag.name, {} if voll else Verbesserungen.kosten_fuer(eintrag, stufe),
			"fertig ausgebaut" if voll else status, braucht.is_empty(), spieler.inventar)


## Macht aus Sekunden zum Beispiel "85 Sekunden" oder "5:20 Minuten".
static func dauer_text(sekunden: float) -> String:
	var ganze := ceili(sekunden)
	return "%d Sekunden" % ganze if ganze < 100 else "%d:%02d Minuten" % [floori(ganze / 60.0), ganze % 60]


## Steht unten, solange die Maus auf keiner Karte ist.
func standardinfo() -> String:
	return ""


## Füllt das Fenster neu. Jedes Fenster ergänzt hier seinen eigenen Inhalt.
func auffrischen() -> void:
	for kind in bestand.get_children():
		kind.free()
	var inventar := spieler.inventar
	for art: String in Planeten.rohstoffe() + Rohstoffe.ERZEUGNISSE.keys():
		for name_: String in [art, art + Rohstoffe.UNREIN]:
			var menge := inventar.verfuegbar(name_)
			if menge > 0 or Planeten.rohstoffe().has(name_):
				bestand.add_child(Karte.icon(name_, 26))
				bestand.add_child(schild(inventar.mengentext(name_, menge), "Ueberschrift"))
	bestand.tooltip_text = "Rucksack und Lager" if inventar.lager_ist_nah() else "Rucksack"
	if inventar.unendlich:
		bestand.tooltip_text = "Unendlich viel, nur in der Entwicklerversion"


## Darf man jetzt ein Fenster öffnen?
func darf_auf() -> bool:
	return offenes == null and not get_tree().paused and not abflug.laeuft and not ankunft.visible and not spieler.tot and not spieler.sitzt()


func aufmachen() -> void:
	visible = true
	offenes = self
	if haelt_an:
		get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Klang.spielen("klick")
	info.text = standardinfo()
	auffrischen()


func schliessen() -> void:
	visible = false
	offenes = null
	if haelt_an:
		get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Klang.spielen("klick")


func _exit_tree() -> void:
	if offenes == self:
		offenes = null


func _input(event: InputEvent) -> void:
	if not visible:
		return
	for aktion: String in ["menue", "benutzen", "baumenue", "inventar"]:
		if event.is_action_pressed(aktion):
			get_viewport().set_input_as_handled()
			schliessen()
			return
