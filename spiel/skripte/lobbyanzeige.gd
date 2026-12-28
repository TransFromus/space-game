class_name Lobbyanzeige
extends CanvasLayer
## Alles, was man in der Lobby auf dem Bildschirm sieht: Hinweise, Schilder an den Planeten,
## die Tafel zur Planetenauswahl und das Werbebanner für Erweiterungen.

const GUT := Color(0.55, 0.9, 0.55)
const SCHLECHT := Color(1.0, 0.65, 0.4)

var _schilder: Array[Label] = []
var _gezeigt: int = -1

@onready var lobby: Lobby = $".."
@onready var hinweis: Label = $Hinweis
@onready var ziel: Label = $Ziel
@onready var tasten: Label = $Tasten
@onready var schilder: Control = $Schilder
@onready var tafel: Control = $Tafel
@onready var liste: VBoxContainer = $Tafel/Rand/Liste
@onready var frage: Label = $Tafel/Rand/Liste/Frage
@onready var balken: ProgressBar = $Tafel/Rand/Liste/Balken
@onready var neu: Label = $Tafel/Rand/Liste/Neu
@onready var neu_balken: ProgressBar = $Tafel/Rand/Liste/NeuBalken
@onready var banner: Control = $Banner
@onready var dunkel: ColorRect = $Dunkel


func _ready() -> void:
	tafel.visible = false
	banner.visible = false
	for eintrag in Planeten.LISTE:
		var schild := Label.new()
		schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		schild.add_theme_constant_override("outline_size", 6)
		schild.add_theme_font_size_override("font_size", 18)
		schild.modulate = Color.WHITE if eintrag.spielbar else Color(1.0, 0.85, 0.5)
		schilder.add_child(schild)
		_schilder.append(schild)
	dunkel.color.a = 1.0
	create_tween().tween_property(dunkel, "color:a", 0.0, 1.0)


func _process(_delta: float) -> void:
	if lobby.startet:
		tafel.visible = false
		schilder.visible = false
		hinweis.text = ""
		return
	schilder.visible = lobby.sitzt and lobby.planet < 0
	if lobby.sitzt:
		_schilder_stellen()
	if lobby.planet != _gezeigt:
		_planet_zeigen(lobby.planet)
	balken.value = lobby.anteil_start
	neu_balken.value = lobby.anteil_neu
	_texte_setzen()


func _texte_setzen() -> void:
	ziel.text = "Flieg zu einem Planeten" if lobby.sitzt else "Geh ins Cockpit und setz dich auf den Pilotensitz"
	if lobby.planet >= 0:
		ziel.text = ""
	hinweis.text = ""
	var ding := lobby.figur.angesehenes() if not lobby.sitzt else null
	if ding:
		hinweis.text = Tasten.einsetzen(ding.hinweis_text())
	tasten.text = Tasten.einsetzen("Maus: lenken\n{vorwaerts}/{zurueck}: vor und zurück\n{rennen}: schneller\n{benutzen}: aufstehen"
			if lobby.sitzt else "{menue}: Pause")


## Setzt Name und Entfernung über jeden Planeten. Liegt er außerhalb des Bildes, bleibt das Schild am Rand.
func _schilder_stellen() -> void:
	var kamera := lobby.pilotenkamera
	var bild := Vector2(schilder.size)
	var belegt: Array[Rect2] = []
	for i in _schilder.size():
		var eintrag := Planeten.LISTE[i]
		var schild := _schilder[i]
		schild.text = "%s\n%s\n%d km" % [eintrag.name, eintrag.schild, maxi(roundi(lobby.abstand(i)), 0)]
		schild.reset_size()
		var mitte: Vector3 = lobby.weltall.transform * eintrag.ort
		var platz := kamera.unproject_position(mitte + Vector3.UP * eintrag.radius)
		if kamera.is_position_behind(mitte):
			# Hinter der Kamera ist das Bild gespiegelt. Das Schild kommt an die Seite, zu der man lenken muss.
			platz = Vector2(0.0 if mitte.x < 0.0 else bild.x, bild.y * 0.5)
		platz -= Vector2(schild.size.x / 2.0, schild.size.y)
		schild.position = platz.clamp(Vector2(16, 60), bild - schild.size - Vector2(16, 130))
		schild.visible = i != lobby.planet
		if not schild.visible:
			continue
		# Schilder dürfen sich nicht überdecken, das spätere rutscht nach unten.
		for anderes in belegt:
			if anderes.intersects(schild.get_rect()):
				schild.position.y = anderes.end.y + 6.0
		belegt.append(schild.get_rect())


func _planet_zeigen(nummer: int) -> void:
	_gezeigt = nummer
	tafel.visible = nummer >= 0 and Planeten.LISTE[nummer].spielbar
	banner.visible = nummer >= 0 and not tafel.visible
	if nummer < 0:
		return
	Klang.spielen("scan" if tafel.visible else "klick")
	var eintrag := Planeten.LISTE[nummer]
	if banner.visible:
		$Banner/Rand/Liste/Name.text = eintrag.name
		$Banner/Rand/Liste/Text.text = eintrag.text
		banner.pivot_offset = banner.size / 2.0
		banner.scale = Vector2.ONE * 0.6
		create_tween().tween_property(banner, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	$Tafel/Rand/Liste/Name.text = eintrag.name
	$Tafel/Rand/Liste/Text.text = eintrag.text
	_punkte_zeigen($Tafel/Rand/Liste/Vorteile, "+ ", eintrag.vorteile, GUT)
	_punkte_zeigen($Tafel/Rand/Liste/Nachteile, "- ", eintrag.nachteile, SCHLECHT)
	var werte: PackedStringArray = []
	for name_: String in eintrag.werte:
		werte.append("%s: %s" % [name_, eintrag.werte[name_]])
	$Tafel/Rand/Liste/Werte.text = "\n".join(werte)
	var stand := Spielstand.stand()
	var taste := Tasten.einsetzen("{benutzen} halten: ")
	frage.text = "Willst du diesen Planeten wirklich spielen?\n" + taste
	frage.text += "los geht's" if stand == Spielstand.Stand.NEU else "dort weiterspielen"
	neu.visible = stand != Spielstand.Stand.NEU
	neu_balken.visible = neu.visible
	neu.text = Tasten.einsetzen("{abreissen} halten: von vorn anfangen (löscht deinen Spielstand)")


func _punkte_zeigen(kasten: VBoxContainer, zeichen: String, punkte: Array, farbe: Color) -> void:
	for alt in kasten.get_children():
		alt.queue_free()
	for punkt: String in punkte:
		var zeile := Label.new()
		zeile.text = zeichen + punkt
		zeile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		zeile.add_theme_color_override("font_color", farbe)
		kasten.add_child(zeile)


## Blendet alles aus und wartet, bis es dunkel ist.
func abdunkeln() -> void:
	var ablauf := create_tween()
	ablauf.tween_property(dunkel, "color:a", 1.0, 1.4)
	await ablauf.finished
