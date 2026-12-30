class_name Kartenfenster
extends Fenster
## Die Karte der Insel als kleines 3D-Modell. Sie dreht sich langsam von selbst, bis man sie anhält.
## Linke Maustaste ziehen: drehen und kippen. Mausrad: näher heran. Rechte Maustaste: Wegpunkt setzen.
## Rechts stehen alle Wegpunkte. Der angeklickte erscheint auf dem Kompass und in der Welt.

const BILD := Vector2(690, 470)
## Die Höhen sind auf der Karte etwas übertrieben, sonst sähe die Insel fast flach aus.
const UEBERHOEHT := 1.6
const NAH := 130.0
const WEIT := 760.0
const DREHTEMPO := 0.12
## Näher als so viele Bildpunkte an einem Wegpunkt trifft man ihn mit der Maus.
const TREFFER := 16.0

var dreht_sich: bool = true
## Drehung und Neigung der Kamera in Radiant, und ihr Abstand zur Mitte der Insel.
var drehung: float = 0.5
var neigung: float = 0.75
var abstand: float = 640.0
## Diese Stelle ist in der Mitte des Bildes.
var mitte := Vector3.ZERO

var _raum := SubViewport.new()
var _kamera := Camera3D.new()
var _insel: Node3D
var _bild := TextureRect.new()
var _zeichen := Control.new()
var _anhalten: Button
var _liste := VBoxContainer.new()
var _gezogen: float = 0.0
var _haelt: bool = false
## Die Nummer des Wegpunkts, dessen Name gerade geändert wird, sonst -1.
var _benennt: int = -1

@onready var gelaende: Gelaende = $"../Boden"
@onready var wegpunkte: Wegpunkte = $"../Wegpunkte"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var reparatur: Reparatur = $"../Reparatur"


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
	_dinge_aufstellen()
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


func _setzen(ort: Vector3) -> void:
	if not wegpunkte.setzen(ort):
		info.text = "Mehr als %d Wegpunkte gehen nicht. Entferne zuerst einen." % Wegpunkte.HOECHSTENS


## Die Insel, das Meer und das Licht bleiben gleich und werden nur einmal gebaut.
func _welt_bauen() -> void:
	_insel = Node3D.new()
	_insel.scale.y = UEBERHOEHT
	_insel.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_raum.add_child(_insel)
	var laender: Array[MeshInstance3D] = []
	for stueck: MeshInstance3D in gelaende.get_node("Netz").get_children():
		var land := MeshInstance3D.new()
		land.mesh = stueck.mesh
		land.material_override = stueck.material_override
		_insel.add_child(land)
		laender.append(land)
	var wasser := MeshInstance3D.new()
	var scheibe := CylinderMesh.new()
	scheibe.top_radius = 330.0
	scheibe.bottom_radius = 330.0
	scheibe.height = 0.1
	scheibe.radial_segments = 48
	wasser.mesh = scheibe
	var meer := StandardMaterial3D.new()
	meer.albedo_color = Color(0.36, 0.66, 0.68, 0.82)
	meer.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	meer.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	wasser.material_override = meer
	_insel.add_child(wasser)
	var sockel := MeshInstance3D.new()
	var rand := CylinderMesh.new()
	rand.top_radius = 330.0
	rand.bottom_radius = 318.0
	rand.height = 14.0
	rand.radial_segments = 48
	rand.cap_top = false
	sockel.mesh = rand
	sockel.position.y = -7.0
	var holz := StandardMaterial3D.new()
	holz.albedo_color = Farben.TINTE_HELL
	sockel.material_override = holz
	_insel.add_child(sockel)
	# Der viereckige Meeresboden schaut unter der runden Scheibe hervor, deshalb schneidet ihn ein eigenes Material ab.
	var boden: ShaderMaterial = laender[0].material_override.duplicate()
	boden.shader = preload("res://shader/karte.gdshader")
	for land in laender:
		land.material_override = boden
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


## Bäume, Gebautes und das Schiff ändern sich, deshalb kommen sie bei jedem Öffnen neu auf die Karte.
func _dinge_aufstellen() -> void:
	for kind in _insel.get_children():
		if kind is MultiMeshInstance3D:
			kind.free()
	var krone := CylinderMesh.new()
	krone.top_radius = 0.0
	krone.bottom_radius = 2.6
	krone.height = 5.5
	krone.radial_segments = 5
	krone.rings = 1
	var baeume := PackedVector3Array()
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		if rohstoff.art == "Holz" and rohstoff.uebrig > 0.0:
			baeume.append(rohstoff.global_position + Vector3.UP * 2.0)
	_viele(krone, baeume, Color(0.42, 0.55, 0.4))
	var klotz := BoxMesh.new()
	klotz.size = Vector3(3.2, 2.2, 3.2)
	var bauten := PackedVector3Array()
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		bauten.append(bauteil.global_position + Vector3.UP)
	_viele(klotz, bauten, Farben.PAPIER)
	var rumpf := CapsuleMesh.new()
	rumpf.radius = 5.0
	rumpf.height = 24.0
	rumpf.radial_segments = 8
	rumpf.rings = 2
	var schiff := _viele(rumpf, PackedVector3Array([Vector3.ZERO]), Color(0.45, 0.5, 0.58))
	var lage := raumschiff.global_transform
	schiff.multimesh.set_instance_transform(0, Transform3D(lage.basis * Basis(Vector3.RIGHT, PI / 2.0), lage * Raumschiff.MITTE + Vector3.UP * 2.0))


func _viele(netz: Mesh, orte: PackedVector3Array, farbe: Color) -> MultiMeshInstance3D:
	var menge := MultiMesh.new()
	menge.transform_format = MultiMesh.TRANSFORM_3D
	menge.mesh = netz
	menge.instance_count = orte.size()
	for i in orte.size():
		menge.set_instance_transform(i, Transform3D(Basis.IDENTITY, orte[i]))
	var bild := MultiMeshInstance3D.new()
	bild.multimesh = menge
	var stoff := StandardMaterial3D.new()
	stoff.albedo_color = farbe
	stoff.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	bild.material_override = stoff
	_insel.add_child(bild)
	return bild


func _kamera_stellen() -> void:
	var richtung := Vector3(sin(drehung) * cos(neigung), sin(neigung), cos(drehung) * cos(neigung))
	_kamera.position = mitte + richtung * abstand
	_kamera.basis = Basis.looking_at(-richtung)


func _auf_maus(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoomen(1.0 / 1.12)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoomen(1.12)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			var ort := stelle(event.position)
			if ort != Vector3.INF:
				_setzen(ort)
				auffrischen()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_haelt = event.pressed
			if event.pressed:
				_gezogen = 0.0
			elif _gezogen < 5.0:
				_anklicken(event.position)
	elif event is InputEventMouseMotion:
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


## Ein kurzer Klick auf einen Wegpunkt wählt ihn aus, genau wie in der Liste.
func _anklicken(wo: Vector2) -> void:
	for nummer in wegpunkte.liste.size():
		if im_bild(wegpunkte.liste[nummer].ort).distance_to(wo) < TREFFER:
			Klang.spielen("klick")
			wegpunkte.waehlen(nummer)
			auffrischen()
			return


## Wo ein Ort der Insel im Kartenbild liegt.
func im_bild(ort: Vector3) -> Vector2:
	return _kamera.unproject_position(ort * Vector3(1, UEBERHOEHT, 1)) / 1.5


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
			if von.y <= hoch * UEBERHOEHT:
				return Vector3(von.x, hoch, von.z)
	return Vector3.INF


## Zeichnet Schiff, Spieler und Wegpunkte mit Namen über die Karte.
func _zeichnen() -> void:
	var schrift := _zeichen.get_theme_default_font()
	_raute(schrift, raumschiff.global_transform * Raumschiff.MITTE + Vector3.UP * 5.0,
			"Raumschiff" if reparatur.fertig() else "Absturzstelle", Farben.SIGNAL_SCHRIFT, true)
	for nummer in wegpunkte.liste.size():
		var ist_ziel := nummer == wegpunkte.gewaehlt
		_raute(schrift, wegpunkte.liste[nummer].ort, wegpunkte.liste[nummer].name,
				Farben.LUFT.lightened(0.35) if ist_ziel else Farben.PAPIER, ist_ziel)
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
	_text(schrift, platz + Vector2(0, 26), "Du", Farben.PAPIER)


func _raute(schrift: Font, ort: Vector3, titel_: String, farbe: Color, gross: bool) -> void:
	var platz := im_bild(ort)
	var r := 9.0 if gross else 7.0
	for eins: Array in [[r + 2.0, Farben.TINTE_TIEF], [r, farbe]]:
		_zeichen.draw_colored_polygon(PackedVector2Array([platz + Vector2(0, -eins[0]), platz + Vector2(eins[0], 0),
				platz + Vector2(0, eins[0]), platz + Vector2(-eins[0], 0)]), eins[1])
	_text(schrift, platz - Vector2(0, r + 6.0), titel_, farbe)


func _text(schrift: Font, ort: Vector2, text: String, farbe: Color) -> void:
	ort.x -= schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / 2.0
	_zeichen.draw_string_outline(schrift, ort, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Farben.TINTE_TIEF)
	_zeichen.draw_string(schrift, ort, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, farbe)
