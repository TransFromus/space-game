class_name Aufwachen
extends Sitz
## Nach dem Tod wacht die Figur im Schiff auf: Sie liegt im Bett, macht die Augen auf, schaut aus dem Fenster, setzt sich auf
## die Bettkante und steht auf. Am Ende ist die Kamera genau dort, wo sie auch beim Laufen ist. Deshalb geht es ohne Sprung weiter.
## Mit der Taste zum Springen läuft der Rest schneller ab.

signal fertig

## Das untere Bett in der linken Kabine.
const BETT := Raumlicht.Kreis.KISSEN_LINKS_UNTEN
## Der Weg der Augen: nach wie vielen Sekunden, wo im Schiff, und wohin sie schauen (in Grad: nach oben, zur Seite, geneigt).
## Bei 180 Grad schaut man zu den Füßen, bei 270 Grad zur Tür der Kabine. Den letzten Punkt rechnet _weg_festlegen() aus.
const WEG: Array[Array] = [
	[0.0, Vector3(-2.71, 0.74, -10.14), Vector3(34.0, 184.0, 0.0)],
	[1.1, Vector3(-2.71, 0.74, -10.14), Vector3(26.0, 180.0, 0.0)],
	[2.1, Vector3(-2.71, 0.78, -10.1), Vector3(3.0, 150.0, 3.0)],
	[3.0, Vector3(-2.62, 1.06, -9.72), Vector3(-16.0, 190.0, -2.0)],
	[3.7, Vector3(-2.14, 1.1, -9.47), Vector3(-30.0, 252.0, 3.0)],
]
const DAUER := 4.8
const ENDBLICK := Vector3(-3.0, 270.0, 0.0)
## Wie weit die Augen offen sind (y), zu dieser Zeit (x). Dazwischen blinzelt man einmal.
const LIDER: Array[Vector2] = [Vector2(0.15, 0.0), Vector2(0.6, 0.3), Vector2(0.85, 0.02), Vector2(0.95, 0.02), Vector2(1.6, 1.0)]
## Ab hier sieht man scharf.
const SCHARF := 2.0
## Dann geht der Gurt auf, und dann stehen die Füße auf dem Boden.
const ABSCHNALLEN := 1.9
const SCHRITTE: Array[float] = [3.5, 4.4]
const SCHNELL := 5.0

var raum: Innenraum
var _bett: Sitzplatz
var _zeit: float = 0.0
var _tempo: float = 1.0
## Der Weg mit seinem Ende. Alle drei Listen gehören zusammen.
var _zeiten: PackedFloat32Array
var _orte: PackedVector3Array
var _blicke: PackedVector3Array
var _bild := CanvasLayer.new()
var _lider := ColorRect.new()
var _weiter := Label.new()


func _init(raum_: Innenraum) -> void:
	raum = raum_


func _ready() -> void:
	for platz_ in raum.get_children():
		if platz_ is Sitzplatz and platz_.lampe == BETT:
			_bett = platz_
	# Hinter der Sprechblase, damit man den Begleiter auch mit geschlossenen Augen versteht.
	_bild.layer = 0
	_bild.hide()
	add_child(_bild)
	_lider.material = ShaderMaterial.new()
	_lider.material.shader = load("res://shader/augenlider.gdshader")
	_lider.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.add_child(_lider)
	_weiter.theme_type_variation = "AnzeigeKlein"
	_weiter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	_weiter.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_weiter.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_bild.add_child(_weiter)
	set_process(false)
	set_process_unhandled_input(false)


## Kommt zurück, sobald die Figur steht. Vorher muss das Bild schon zu sein (anzeige.gd), so merkt man vom Umzug ins Bett nichts.
func abspielen() -> void:
	var figur: Spieler = raum.figur
	figur.hinsetzen(self)
	_weg_festlegen()
	_zeit = 0.0
	_tempo = 1.0
	_bett.gurt.stellen(true)
	_weiter.text = Tasten.einsetzen("{springen}: weiter")
	_auge_stellen()
	_bild.show()
	figur.anzeige.hide()
	set_process(true)
	set_process_unhandled_input(true)
	await fertig


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("springen"):
		get_viewport().set_input_as_handled()
		_tempo = SCHNELL


func _process(delta: float) -> void:
	var vorher := _zeit
	# Nach dem Umzug ins Bett kann ein Bild länger dauern. Die Szene überspringt trotzdem nichts.
	_zeit = minf(_zeit + minf(delta, 0.05) * _tempo, DAUER)
	_auge_stellen()
	if vorher < ABSCHNALLEN and _zeit >= ABSCHNALLEN:
		_bett.gurt.loesen()
		Klang.spielen("holz_nachlegen", 1.1)
	for schritt in SCHRITTE:
		if vorher < schritt and _zeit >= schritt:
			Klang.spielen("schritt_bau")
	if _zeit == DAUER:
		_steuerung_geben()


func _steuerung_geben() -> void:
	set_process(false)
	set_process_unhandled_input(false)
	_bild.hide()
	var figur: Spieler = raum.figur
	figur.kopf.global_transform = augen()
	figur.aufstehen(standplatz())
	figur.anzeige.show()
	fertig.emit()


func _auge_stellen() -> void:
	var offen := 1.0
	for i in range(LIDER.size() - 1, 0, -1):
		if _zeit < LIDER[i].x:
			offen = lerpf(LIDER[i - 1].y, LIDER[i].y, smoothstep(LIDER[i - 1].x, LIDER[i].x, _zeit))
	_lider.material.set_shader_parameter("offen", offen)
	_lider.material.set_shader_parameter("unscharf", 1.0 - smoothstep(LIDER[0].x, SCHARF, _zeit))
	_lider.visible = _zeit < SCHARF
	_weiter.visible = _zeit > LIDER[-1].x


## Der letzte Punkt des Wegs ist der Kopf der stehenden Figur. Draußen liegt das Schiff schief, der Kopf ist trotzdem gerade.
func _weg_festlegen() -> void:
	_zeiten.clear()
	_orte.clear()
	_blicke.clear()
	for punkt in WEG:
		_zeiten.append(punkt[0])
		_orte.append(punkt[1])
		_blicke.append(punkt[2] * PI / 180.0)
	var steht := standplatz()
	steht.origin += Vector3.UP * Spieler.AUGENHOEHE
	steht.basis *= Basis(Vector3.RIGHT, deg_to_rad(ENDBLICK.x))
	var ende := raum.global_transform.affine_inverse() * steht
	var blick := ende.basis.get_euler()
	blick.y = ENDBLICK.y * PI / 180.0 + wrapf(blick.y - ENDBLICK.y * PI / 180.0, -PI, PI)
	_zeiten.append(DAUER)
	_orte.append(ende.origin)
	_blicke.append(blick)


func _schiff() -> Node3D:
	return raum


func _augen_im_schiff() -> Transform3D:
	return Transform3D(Basis.from_euler(_auf_dem_weg(_blicke)), _auf_dem_weg(_orte))


## Ein weicher Weg durch alle Punkte. Am Anfang und am Ende steht die Kamera still.
func _auf_dem_weg(punkte: PackedVector3Array) -> Vector3:
	var i := clampi(_zeiten.bsearch(_zeit), 1, _zeiten.size() - 1)
	var dauer := _zeiten[i] - _zeiten[i - 1]
	return punkte[i - 1].bezier_interpolate(
			punkte[i - 1] + _schwung(punkte, i - 1) * dauer / 3.0,
			punkte[i] - _schwung(punkte, i) * dauer / 3.0,
			punkte[i], (_zeit - _zeiten[i - 1]) / dauer)


## Wie schnell es durch diesen Punkt geht: so schnell, wie es vom vorigen zum nächsten nötig ist.
func _schwung(punkte: PackedVector3Array, i: int) -> Vector3:
	if i == 0 or i == punkte.size() - 1:
		return Vector3.ZERO
	return (punkte[i + 1] - punkte[i - 1]) / (_zeiten[i + 1] - _zeiten[i - 1])


## Neben dem Bett, mit dem Blick zur Tür der Kabine. Die Füße stehen genau auf dem Boden, sonst fiele die Figur noch ein Stück.
func standplatz() -> Transform3D:
	var ort := _bett.standplatz().origin
	var frage := PhysicsRayQueryParameters3D.create(ort + Vector3.UP * 0.5, ort + Vector3.DOWN * 0.5, 1, [raum.figur.get_rid()])
	var boden := raum.get_world_3d().direct_space_state.intersect_ray(frage)
	return Transform3D(Basis(Vector3.UP, raum.global_rotation.y + deg_to_rad(ENDBLICK.y)), boden.position if boden else ort)


func platz() -> Vector3:
	return _bett.platz()
