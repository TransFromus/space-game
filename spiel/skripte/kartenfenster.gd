class_name Kartenfenster
extends Fenster
## Die Karte der Insel als kleines 3D-Modell. Sie dreht sich langsam von selbst, bis man sie anhält.
## Linke Maustaste ziehen: drehen und kippen. Mausrad: näher heran. Rechte Maustaste: Wegpunkt setzen.
## Entdeckte Höhlen haben ein Zeichen auf der Karte. Wer es anklickt, setzt dort einen Wegpunkt.
## Rechts stehen alle Wegpunkte. Der angeklickte erscheint auf dem Kompass und in der Welt.

const BILD := Vector2(690, 470)
const NAH := 60.0
const WEIT := 760.0
const DREHTEMPO := 0.12
## Näher als so viele Bildpunkte an einem Wegpunkt trifft man ihn mit der Maus.
const TREFFER := 16.0
## Halbe Breite der Rauten: Was zur Insel gehört, hat eine große mit einem Bild darin, ein Wegpunkt eine kleine, leere.
const GROSS := 16.0
const KLEIN := 7.0
## So hoch steht eine große Raute über ihrem Ort. Darunter bleibt frei, was sie zeigt.
const STIEL := 27.0

var dreht_sich: bool = true
## Drehung und Neigung der Kamera in Radiant, und ihr Abstand zur Mitte der Insel.
var drehung: float = 0.5
var neigung: float = 0.75
var abstand: float = 640.0
## Diese Stelle ist in der Mitte des Bildes.
var mitte := Vector3.ZERO

var _raum := SubViewport.new()
var _kamera := Camera3D.new()
var _insel: Kartenmodell
var _bild := TextureRect.new()
var _zeichen := Control.new()
var _raute := StyleBoxFlat.new()
var _anhalten: Button
var _liste := VBoxContainer.new()
var _gezogen: float = 0.0
var _haelt: bool = false
## Der Name des Zeichens unter der Maus.
var _unter_maus: String = ""
## Die Nummer des Wegpunkts, dessen Name gerade geändert wird, sonst -1.
var _benennt: int = -1

@onready var gelaende: Gelaende = $"../Boden"
@onready var wegpunkte: Wegpunkte = $"../Wegpunkte"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var cockpit: Cockpit = $"../Cockpit"


func _ready() -> void:
	super()
	titel.text = "Karte der Insel"
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 14)
	inhalt.add_child(reihe)
	_raum.size = BILD * 1.5
	_raum.own_world_3d = true
	_raum.msaa_3d = Viewport.MSAA_4X
	_raum.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_raum)
	_bild.custom_minimum_size = BILD
	_bild.texture = _raum.get_texture()
	_bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bild.mouse_filter = Control.MOUSE_FILTER_STOP
	_bild.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_bild.gui_input.connect(_auf_maus)
	reihe.add_child(_bild)
	_zeichen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_zeichen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zeichen.clip_contents = true
	_zeichen.draw.connect(_zeichnen)
	_bild.add_child(_zeichen)
	_raute.border_color = Farben.TINTE_TIEF
	_raute.set_border_width_all(2)
	_raute.set_corner_radius_all(3)
	var rechts := VBoxContainer.new()
	rechts.custom_minimum_size.x = 290
	rechts.add_theme_constant_override("separation", 7)
	reihe.add_child(rechts)
	_anhalten = knopf(rechts, func() -> void: dreht_sich = not dreht_sich)
	var hier := knopf(rechts, func() -> void: _setzen(spieler.global_position))
	hier.text = "Wegpunkt hier setzen, wo ich stehe"
	rechts.add_child(schild("Wegpunkte", "Ueberschrift"))
	_liste.add_theme_constant_override("separation", 4)
	rechts.add_child(_liste)


func _input(event: InputEvent) -> void:
	if not visible:
		if event.is_action_pressed("karte") and darf_auf():
			get_viewport().set_input_as_handled()
			aufmachen()
		return
	# Beim Schreiben eines Namens schließt kein Buchstabe das Fenster, nur Esc bricht ab.
	if _benennt >= 0:
		if event.is_action_pressed("menue"):
			get_viewport().set_input_as_handled()
			_benennt = -1
			auffrischen()
		return
	if event.is_action_pressed("karte"):
		get_viewport().set_input_as_handled()
		schliessen()
		return
	super(event)


## Auf die Karte schaut man auch im Fahrzeug und im Pilotensitz.
func darf_auf() -> bool:
	return offenes == null and not get_tree().paused and not abflug.laeuft and not ankunft.visible and not spieler.tot


func standardinfo() -> String:
	return "Ziehen: drehen    Mausrad: Zoom    Mittlere Maustaste ziehen: verschieben    Rechtsklick: Wegpunkt setzen"


func aufmachen() -> void:
	if _insel == null:
		_welt_bauen()
	_benennt = -1
	_insel.auffrischen(get_tree().get_nodes_in_group("rohstoffe"), reparatur, get_tree().get_nodes_in_group("schiffsteile"))
	_raum.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	super()
	_kamera_stellen()


func schliessen() -> void:
	_raum.render_target_update_mode = SubViewport.UPDATE_DISABLED
	super()


func _process(delta: float) -> void:
	if not visible:
		return
	if dreht_sich and not _haelt and _benennt < 0:
		drehung = fposmod(drehung + delta * DREHTEMPO, TAU)
	_kamera_stellen()
	_zeichen.queue_redraw()


func auffrischen() -> void:
	_anhalten.text = "Drehung anhalten" if dreht_sich else "Karte wieder drehen lassen"
	for kind in _liste.get_children():
		kind.queue_free()
	if wegpunkte.liste.is_empty():
		var leer := schild("Noch keine. Klicke mit der rechten\nMaustaste auf die Karte.", "Klein")
		_liste.add_child(leer)
	for nummer in wegpunkte.liste.size():
		_zeile(nummer)


## Eine Zeile der Liste: Name zum Anklicken, umbenennen, entfernen.
func _zeile(nummer: int) -> void:
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 4)
	_liste.add_child(reihe)
	if nummer == _benennt:
		var feld := LineEdit.new()
		feld.text = wegpunkte.liste[nummer].name
		feld.max_length = Wegpunkte.LAENGSTER_NAME
		feld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		feld.text_submitted.connect(_benennen)
		reihe.add_child(feld)
		feld.grab_focus()
		feld.select_all()
		var fertig := knopf(reihe, func() -> void: _benennen(feld.text))
		fertig.text = "OK"
		return
	var ort: Vector3 = wegpunkte.liste[nummer].ort
	var name_ := knopf(reihe, wegpunkte.waehlen.bind(nummer))
	name_.text = "%s  (%d m)" % [wegpunkte.liste[nummer].name, roundi(ort.distance_to(spieler.global_position))]
	name_.toggle_mode = true
	name_.set_pressed_no_signal(nummer == wegpunkte.gewaehlt)
	name_.alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_.clip_text = true
	name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_.add_theme_font_size_override("font_size", 14)
	var stift := knopf(reihe, func() -> void: _benennt = nummer)
	stift.icon = preload("res://icons/stift.svg")
	stift.tooltip_text = "Umbenennen"
	var weg := knopf(reihe, wegpunkte.entfernen.bind(nummer))
	weg.icon = preload("res://icons/weg.svg")
	weg.tooltip_text = "Entfernen"


func _benennen(neu: String) -> void:
	if _benennt >= 0:
		wegpunkte.umbenennen(_benennt, neu)
	_benennt = -1
	auffrischen()


func _setzen(ort: Vector3, name_: String = "") -> void:
	if not wegpunkte.setzen(ort, name_):
		info.text = "Mehr als %d Wegpunkte gehen nicht. Entferne zuerst einen." % Wegpunkte.HOECHSTENS


## Die Insel und das Licht bleiben gleich und werden nur einmal gebaut.
func _welt_bauen() -> void:
	_insel = Kartenmodell.new()
	_raum.add_child(_insel)
	_insel.bauen(gelaende, raumschiff, $"../Startplatz")
	var umgebung := Environment.new()
	umgebung.background_mode = Environment.BG_COLOR
	umgebung.background_color = Farben.TINTE_TIEF
	umgebung.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	umgebung.ambient_light_color = Color(0.98, 0.9, 0.88)
	umgebung.ambient_light_energy = 0.7
	_kamera.environment = umgebung
	_kamera.fov = 40.0
	_kamera.near = 5.0
	_kamera.far = 2500.0
	_kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_raum.add_child(_kamera)
	_kamera.make_current()
	var sonne := DirectionalLight3D.new()
	sonne.basis = Basis.looking_at(Vector3(0.7, -0.75, -0.6))
	sonne.light_color = Color(1.0, 0.88, 0.74)
	sonne.light_energy = 1.1
	_raum.add_child(sonne)


func _kamera_stellen() -> void:
	var richtung := Vector3(sin(drehung) * cos(neigung), sin(neigung), cos(drehung) * cos(neigung))
	_insel.entfernung_melden(abstand)
	_kamera.position = mitte + richtung * abstand
	_kamera.basis = Basis.looking_at(-richtung)


func _auf_maus(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoomen(1.0 / 1.12)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoomen(1.12)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			var marke := _marke_bei(event.position)
			var ort := stelle(event.position)
			if not marke.is_empty():
				# Mit rechts schaltet man einen Wegpunkt nur ein und nie wieder aus.
				if marke.wegpunkt < 0 or marke.wegpunkt != wegpunkte.gewaehlt:
					_anklicken(marke)
			elif ort != Vector3.INF:
				_setzen(ort)
				auffrischen()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_haelt = event.pressed
			if event.pressed:
				_gezogen = 0.0
			elif _gezogen < 5.0:
				_anklicken(_marke_bei(event.position))
	elif event is InputEventMouseMotion:
		_beschreiben(_marke_bei(event.position))
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_gezogen += event.relative.length()
			drehung = fposmod(drehung - event.relative.x * 0.008, TAU)
			neigung = clampf(neigung + event.relative.y * 0.006, 0.25, 1.5)
		elif event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			var quer := Vector3(cos(drehung), 0.0, -sin(drehung))
			var tief := Vector3(sin(drehung), 0.0, cos(drehung))
			mitte -= (quer * event.relative.x + tief * event.relative.y) * abstand * 0.0016
			mitte = mitte.limit_length(260.0)


func zoomen(faktor: float) -> void:
	abstand = clampf(abstand * faktor, NAH, WEIT)


## Ein Klick auf einen Wegpunkt wählt ihn aus, genau wie in der Liste. Eine Höhle ohne Wegpunkt bekommt dabei einen.
func _anklicken(marke: Dictionary) -> void:
	if marke.is_empty():
		return
	Klang.spielen("klick")
	if marke.wegpunkt >= 0:
		wegpunkte.waehlen(marke.wegpunkt)
	else:
		_setzen(marke.ort, marke.name)
	auffrischen()


## Der Wegpunkt oder die Höhle unter der Maus, sonst leer. Am Raumschiff gibt es nichts anzuklicken, es steht immer auf dem Kompass.
func _marke_bei(wo: Vector2) -> Dictionary:
	for marke in _marken().slice(1):
		if marke.platz.distance_to(wo) < TREFFER:
			return marke
	return {}


## Unter der Karte steht, was ein Klick hier bewirkt.
func _beschreiben(marke: Dictionary) -> void:
	_bild.mouse_default_cursor_shape = Control.CURSOR_DRAG if marke.is_empty() else Control.CURSOR_POINTING_HAND
	var neu: String = marke.get("name", "")
	if neu == _unter_maus:
		return
	_unter_maus = neu
	info.text = standardinfo() if neu.is_empty() else "%s: Anklicken zeigt den Weg dorthin oder blendet ihn wieder aus" % neu


## Wo ein Ort der Insel im Kartenbild liegt.
func im_bild(ort: Vector3) -> Vector2:
	return _kamera.unproject_position(ort * Vector3(1, Kartenmodell.UEBERHOEHT, 1)) / 1.5


## Welcher Ort der Insel an dieser Stelle im Bild liegt. INF, wenn dort keine Insel und kein Wasser ist.
func stelle(wo: Vector2) -> Vector3:
	var von := _kamera.project_ray_origin(wo * 1.5)
	var strahl := _kamera.project_ray_normal(wo * 1.5)
	for i in 1200:
		von += strahl
		if von.y > 150.0:
			continue
		if Vector2(von.x, von.z).length() < Gelaende.WELTRAND:
			var hoch := maxf(gelaende.hoehe(von.x, von.z), Gelaende.WASSER)
			if von.y <= hoch * Kartenmodell.UEBERHOEHT:
				return Vector3(von.x, hoch, von.z)
	return Vector3.INF


## Alle Zeichen auf der Karte, das wichtigste zuerst: das Raumschiff, der ausgewählte Wegpunkt, die Höhlen, die anderen Wegpunkte.
## Jedes hat ort (auf der Insel), fuss (die Stelle im Bild, auf die es zeigt), platz (Mitte der Raute im Bild), halb (ihre halbe
## Breite), name, farbe, bild (null bei einem einfachen Wegpunkt) und wegpunkt (seine Nummer, sonst -1).
func _marken() -> Array[Dictionary]:
	var heil := reparatur.fertig()
	var marken: Array[Dictionary] = [_marke(_insel.ueber_dem_schiff(), "Raumschiff" if heil else "Absturzstelle", Farben.SIGNAL_SCHRIFT,
			preload("res://icons/karte_raumschiff.svg") if heil else preload("res://icons/karte_absturz.svg"))]
	# Steht an einer Höhle ein Wegpunkt, haben beide zusammen nur das Zeichen der Höhle.
	var einfache := range(wegpunkte.liste.size())
	for eintrag in Hoehlen.lage:
		if eintrag.entdeckt > 0:
			var nummer := wegpunkte.bei(Hoehlen.vorplatz(eintrag))
			einfache.erase(nummer)
			# Das Zeichen steht oben auf dem Tor, der Wegpunkt davor.
			marken.append(_marke(Hoehlen.platz(eintrag) * Vector3(0, 6.0, -2), Hoehlen.name_von(eintrag), Farben.PAPIER, preload("res://icons/karte_hoehle.svg"), nummer))
			marken[-1].ort = Hoehlen.vorplatz(eintrag)
	for nummer: int in einfache:
		marken.append(_marke(wegpunkte.liste[nummer].ort, "", Farben.PAPIER, null, nummer))
	var ziel := marken.find_custom(func(marke: Dictionary) -> bool: return marke.wegpunkt >= 0 and marke.wegpunkt == wegpunkte.gewaehlt)
	if ziel > 0:
		marken.insert(1, marken.pop_at(ziel))
	return marken


func _marke(ort: Vector3, name_: String, farbe: Color, bild: Texture2D, wegpunkt: int = -1) -> Dictionary:
	if wegpunkt >= 0:
		name_ = wegpunkte.liste[wegpunkt].name
		if wegpunkt == wegpunkte.gewaehlt:
			farbe = Farben.LUFT.lightened(0.35)
	var fuss := im_bild(ort)
	return {"ort": ort, "fuss": fuss, "platz": fuss - Vector2(0, STIEL) if bild else fuss, "halb": GROSS if bild else KLEIN,
			"name": name_, "farbe": farbe, "bild": bild, "wegpunkt": wegpunkt}


## Zeichnet Schiff, Spieler und Wegpunkte mit Namen über die Karte. Das Wichtige liegt oben.
func _zeichnen() -> void:
	var marken := _marken()
	for i in range(marken.size() - 1, -1, -1):
		_raute_zeichnen(marken[i])
	# Der Spieler ist ein Pfeil in Blickrichtung.
	var ort := spieler.global_position
	var spitze := im_bild(ort + (-spieler.kopf.global_basis.z * Vector3(1, 0, 1)).normalized() * 4.0)
	var platz := im_bild(ort)
	var vorn := (spitze - platz).normalized() * 11.0
	var quer := vorn.orthogonal() * 0.65
	var pfeil := PackedVector2Array([platz + vorn, platz - vorn * 0.7 + quer, platz - vorn * 0.35, platz - vorn * 0.7 - quer])
	_zeichen.draw_colored_polygon(pfeil, Farben.SIGNAL)
	pfeil.append(pfeil[0])
	_zeichen.draw_polyline(pfeil, Farben.TINTE_TIEF, 1.5, true)
	# Hier darf kein Name mehr hin: auf die Zeilen unten links, auf eine Raute oder auf einen anderen Namen.
	var belegt: Array[Rect2] = [Rect2(0, BILD.y - 52.0, 460.0, 52.0)]
	for marke in marken:
		belegt.append(Rect2(marke.platz - Vector2.ONE * marke.halb * 0.7, Vector2.ONE * marke.halb * 1.4))
	_name(marken[0].platz - Vector2(0, marken[0].halb + 6.0), marken[0].name, marken[0].farbe, belegt)
	_name(platz + Vector2(0, 26), "Du", Farben.PAPIER, belegt)
	for marke in marken.slice(1):
		_name(marke.platz - Vector2(0, marke.halb + 6.0), marke.name, marke.farbe, belegt)
	_teile_aufzaehlen()


## Unten links steht, was man auch am Modell sieht: welche Teile schon eingebaut sind und welche fehlen.
func _teile_aufzaehlen() -> void:
	var fehlt := PackedStringArray()
	for i in reparatur.zustand.size():
		if reparatur.zustand[i] != "eingebaut":
			fehlt.append(Schiffsteile.LISTE[i].name)
	var ganz := reparatur.zustand.size()
	if fehlt.is_empty():
		var defekt := cockpit.ausgefallen
		_text(Vector2(14, BILD.y - 14), "Raumschiff: Das Haupttriebwerk ist defekt" if defekt else "Raumschiff: alle %d Teile sind eingebaut" % ganz, Farben.SIGNAL_SCHRIFT if defekt else Farben.MOOS_SCHRIFT)
	else:
		_text(Vector2(14, BILD.y - 34), "Raumschiff: %d von %d Teilen eingebaut" % [ganz - fehlt.size(), ganz], Farben.PAPIER)
		_text(Vector2(14, BILD.y - 14), "Fehlt noch: " + ", ".join(fehlt), Color(Farben.PAPIER, 0.75))


func _raute_zeichnen(marke: Dictionary) -> void:
	if marke.bild:
		_zeichen.draw_line(marke.fuss, marke.platz, Farben.TINTE_TIEF, 3.0, true)
	var seite: float = marke.halb * sqrt(2.0) + 3.0
	_raute.bg_color = marke.farbe
	_zeichen.draw_set_transform(marke.platz, PI / 4.0)
	_zeichen.draw_style_box(_raute, Rect2(-seite / 2.0, -seite / 2.0, seite, seite))
	_zeichen.draw_set_transform(Vector2.ZERO)
	if marke.bild:
		_zeichen.draw_texture_rect(marke.bild, Rect2(marke.platz - Vector2.ONE * 11.0, Vector2.ONE * 22.0), false)


## Schreibt einen Namen mittig über oder unter sein Zeichen. Ist dort schon etwas, bleibt er weg, bis die Karte sich weitergedreht hat.
func _name(ort: Vector2, text: String, farbe: Color, belegt: Array[Rect2]) -> void:
	var breite := _zeichen.get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	ort.x -= breite / 2.0
	var platz := Rect2(ort - Vector2(2, 13), Vector2(breite + 4.0, 17.0))
	if belegt.any(func(anderer: Rect2) -> bool: return anderer.intersects(platz)):
		return
	belegt.append(platz)
	_text(ort, text, farbe)


func _text(ort: Vector2, text: String, farbe: Color) -> void:
	var schrift := _zeichen.get_theme_default_font()
	_zeichen.draw_string_outline(schrift, ort, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Farben.TINTE_TIEF)
	_zeichen.draw_string(schrift, ort, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, farbe)
