extends Node3D
## Das Intro: Das Raumschiff fliegt durchs All, etwas geht kaputt, es verliert seine Teile und stürzt ab.
## Das Schiff bleibt dabei in der Mitte stehen. Der Planet kommt näher, so sieht es nach Fliegen aus.

## Zeitplan in Sekunden.
const FEHLFUNKTION := 6.0
const EINTRITT := 13.0
const AUFPRALL := 18.0
const ENDE := 20.5
## Wann welches Teil abreißt. Die Nummern stehen in schiffsteile.gd.
const ABRISSE: Array[Dictionary] = [
	{"sekunde": 6.0, "teil": 5}, {"sekunde": 8.6, "teil": 0}, {"sekunde": 9.8, "teil": 2},
	{"sekunde": 11.2, "teil": 3}, {"sekunde": 12.4, "teil": 4}, {"sekunde": 14.0, "teil": 1},
]

var zeit: float = 0.0
var _naechster_text: int = 0
var _naechster_abriss: int = 0
var _naechster_alarm: float = FEHLFUNKTION
var _aufgeprallt: bool = false
## Abgerissene Teile mit Geschwindigkeit und Drehung.
var _truemmer: Array[Dictionary] = []
var _triebwerk: AudioStreamPlayer
var _wackeln: float = 0.0

@onready var schiff: Raumschiff = $Raumschiff
@onready var planet: Node3D = $Planet
@onready var kamera: Camera3D = $Kamera
@onready var warnlicht: OmniLight3D = $Warnlicht
@onready var glut: Node3D = $Glut
@onready var feuer: ColorRect = $Bild/Feuer
@onready var dunkel: ColorRect = $Bild/Dunkel
@onready var untertitel: Label = $Bild/Untertitel


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Musik.zustand = "lobby"
	untertitel.text = ""
	var farbe := ShaderMaterial.new()
	farbe.shader = preload("res://shader/planet.gdshader")
	$Planet.mesh = Planeten.kugel(100.0, farbe)
	$Bild/Hinweis.text = Tasten.einsetzen("{springen}: überspringen")
	Innenraum.aussperren(warnlicht)
	_triebwerk = Klang.dauerton("triebwerk")
	_triebwerk.volume_linear = 0.35
	add_child(_triebwerk)
	_triebwerk.play()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("springen") or event.is_action_pressed("menue"):
		_beenden()


func _process(delta: float) -> void:
	zeit += delta
	_texte_zeigen()
	if zeit < AUFPRALL:
		Musik.zustand = "lobby" if zeit < FEHLFUNKTION else "gefahr"
		_schiff_bewegen()
		_teile_abreissen(delta)
		_alarm_geben(delta)
		_kamera_fuehren(delta)
	elif not _aufgeprallt:
		_aufgeprallt = true
		_triebwerk.stop()
		Musik.zustand = ""
		Klang.spielen("absturz")
		untertitel.text = ""
	dunkel.color.a = maxf(1.0 - zeit / 1.5, smoothstep(AUFPRALL - 0.12, AUFPRALL, zeit))
	if zeit >= ENDE:
		_beenden()


func _beenden() -> void:
	set_process(false)
	set_process_unhandled_input(false)
	Klang.schweigen()
	Ankunft.abspielen = true
	get_tree().change_scene_to_file("res://szenen/insel.tscn")


func _texte_zeigen() -> void:
	if _naechster_text < Sprueche.INTRO.size() and zeit >= Sprueche.INTRO[_naechster_text].sekunde:
		untertitel.text = "Bordcomputer: " + Sprueche.INTRO[_naechster_text].text
		Klang.computer_meldet("intro_%d" % (_naechster_text + 1), Sprueche.INTRO[_naechster_text].text)
		_naechster_text += 1
	elif _naechster_text == 1 and zeit > 4.5:
		untertitel.text = ""


func _schiff_bewegen() -> void:
	# Erst schwebt es ruhig, nach der Fehlfunktion taumelt es immer stärker und kippt nach vorn.
	var panik := smoothstep(FEHLFUNKTION, EINTRITT, zeit)
	schiff.rotation = Vector3(
			-0.35 * panik + sin(zeit * 2.3) * 0.10 * panik,
			sin(zeit * 1.3) * 0.18 * panik,
			sin(zeit * 0.7) * 0.05 + (zeit - FEHLFUNKTION) * 0.5 * panik)
	# Es dreht sich um seine Mitte, nicht um das Heck.
	schiff.position = Vector3(0, sin(zeit * 1.1) * 0.12, 0) - schiff.basis * Raumschiff.MITTE
	var naehe := smoothstep(FEHLFUNKTION, AUFPRALL + 0.3, zeit)
	planet.position = Vector3(-120, -70, -430).lerp(Vector3(0, -58, -108), naehe * naehe)
	planet.rotation.y = 0.6 + zeit * 0.012
	var hitze := smoothstep(EINTRITT, AUFPRALL, zeit)
	glut.visible = hitze > 0.0
	glut.scale = Vector3.ONE * (0.7 + 0.5 * hitze + randf() * 0.06)
	feuer.color.a = hitze * hitze * 0.55 * randf_range(0.85, 1.0)


func _teile_abreissen(delta: float) -> void:
	if _naechster_abriss < ABRISSE.size() and zeit >= ABRISSE[_naechster_abriss].sekunde:
		var teil: Node3D = schiff.einbau.get_child(ABRISSE[_naechster_abriss].teil)
		var platz := (teil as MeshInstance3D).mesh.get_aabb().get_center()
		# Das Teil bekommt einen Drehpunkt in seiner Mitte und fliegt dann seitlich nach hinten weg.
		var drehpunkt := Node3D.new()
		add_child(drehpunkt)
		drehpunkt.global_transform = teil.global_transform.translated_local(platz)
		var bild := MeshInstance3D.new()
		bild.mesh = (teil as MeshInstance3D).mesh
		bild.position = -platz
		drehpunkt.add_child(bild)
		teil.visible = false
		var seitlich := (drehpunkt.global_position - schiff.to_global(Raumschiff.MITTE)).normalized()
		_truemmer.append({
			"knoten": drehpunkt,
			"tempo": seitlich * 2.0 + Vector3(randf_range(-0.6, 0.6), 1.2, 4.5),
			"drehung": Vector3(randf(), randf(), randf()).normalized() * randf_range(2.0, 4.0),
		})
		$Funken.global_position = drehpunkt.global_position
		$Funken.restart()
		Klang.spielen("stein_bricht" if _naechster_abriss > 0 else "absturz", 1.1)
		_wackeln = 0.5 if _naechster_abriss > 0 else 1.0
		_naechster_abriss += 1
	for stueck in _truemmer:
		stueck.knoten.position += stueck.tempo * delta
		stueck.knoten.rotation += stueck.drehung * delta


func _alarm_geben(delta: float) -> void:
	if zeit < FEHLFUNKTION:
		return
	if zeit >= _naechster_alarm:
		_naechster_alarm += 0.9
		Klang.spielen("alarm", 0.8)
	# Draußen blinkt das Warnlicht am Rumpf, drinnen werden im selben Takt alle Lampen rot.
	var blinken := maxf(1.0 - fmod(zeit - FEHLFUNKTION, 0.9) / 0.6, 0.0)
	warnlicht.light_energy = 5.0 * blinken
	schiff.raum.lichter.alarm = blinken
	_triebwerk.pitch_scale = lerpf(1.0, 0.55, smoothstep(FEHLFUNKTION, FEHLFUNKTION + 2.0, zeit)) \
			+ smoothstep(EINTRITT, AUFPRALL, zeit) * 0.8
	_triebwerk.volume_linear = 0.35 + 0.65 * smoothstep(EINTRITT, AUFPRALL, zeit)
	_wackeln = maxf(_wackeln - delta * 0.9, 0.35 * smoothstep(EINTRITT, AUFPRALL, zeit))


func _kamera_fuehren(delta: float) -> void:
	# Erst seitlich am Schiff vorbei, dann hinter das Schiff mit Blick auf den Planeten.
	var seite := Vector3(8.5, 1.6, -7.5).lerp(Vector3(9.5, 1.8, 5.0), smoothstep(0.0, FEHLFUNKTION + 1.0, zeit))
	var platz := seite.lerp(Vector3(2.5, 4.6, 14.0), smoothstep(FEHLFUNKTION + 1.0, EINTRITT, zeit))
	var ruettel := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * _wackeln * 0.16
	kamera.position = platz + ruettel
	kamera.look_at(Vector3(0, 0.1, 0) + ruettel * 0.5)
	kamera.fov = lerpf(kamera.fov, 55.0 + 20.0 * smoothstep(EINTRITT, AUFPRALL, zeit), minf(delta * 4.0, 1.0))
