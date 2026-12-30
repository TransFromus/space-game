class_name Lobby
extends Node3D
## Die Lobby: das eigene Raumschiff im Weltraum. Vom Pilotensitz aus fliegt man zu den Planeten und wählt einen aus.
##
## Das Raumschiff bleibt dabei immer am selben Platz stehen. Stattdessen bewegt sich der ganze Weltraum
## um das Schiff herum. So kann man drinnen laufen, ohne dass der Boden unter den Füßen wegfliegt.
##
## Hier lenkt die Maus das Schiff, einen Knopf kann man vom Sitz aus nicht drücken. Deshalb wacht das Cockpit auf, wenn man sich
## zum ersten Mal hineinsetzt. Kommt man von einem Planeten, ist es schon an.

## Planet, von dem man gerade zurückkommt, oder -1.
static var zurueck_von: int = -1

## So lange muss man die Taste halten, in Sekunden.
const HALTEN_START := 1.2
const HALTEN_NEU := 2.5
## Kürzer gedrückt heißt: aufstehen.
const KURZ := 0.3
## So viel vom normalen Tempo stellt der Hebel am Pult ein. Die Taste zum Rennen fliegt immer am schnellsten.
const TEMPOSTUFEN: Array[float] = [0.5, 1.0, 1.7]

## Meter pro Sekunde. Mit der Renntaste fliegt man schneller.
@export var flugtempo: float = 160.0
@export var schub: float = 3.5
@export var beschleunigung: float = 220.0
## Höchstens so schnell dreht sich das Schiff, in Radiant pro Sekunde.
@export var drehtempo: float = 0.9
## Ab diesem Abstand zur Oberfläche geht die Tafel eines Planeten auf.
@export var naehe: float = 240.0
## Näher kommt man nicht heran.
@export var mindestabstand: float = 110.0

var sitzt: bool = false
## Planet, dem man gerade nah ist, oder -1.
var planet: int = -1
## Wo das Schiff im Weltraum ist und wohin es zeigt (Drehung nach links und nach oben).
var ort := Vector3.ZERO
var gier: float = 0.0
var neigung: float = 0.0
var tempo: float = 0.0
## Wie weit die Taste schon gehalten wurde, von 0 bis 1.
var anteil_start: float = 0.0
var anteil_neu: float = 0.0
var startet: bool = false

var _ziel_gier: float = 0.0
var _ziel_neigung: float = 0.0
var _gehalten: float = 0.0
## Nach dem Hinsetzen muss man die Taste erst loslassen.
var _taste_frei: bool = false
var _abflugzeit: float = 0.0
var _triebwerk: AudioStreamPlayer
var _kugeln: Array[MeshInstance3D] = []

@onready var raum: Innenraum = $Innenraum
@onready var figur: Lobbyfigur = $Figur
@onready var weltall: Node3D = $Weltall
@onready var pilotenkamera: Camera3D = $Pilotenkamera
@onready var umgebung: Umgebung = $Umgebung
@onready var _sonne: Basis = umgebung.sonne.basis
@onready var _fuelllicht: Basis = umgebung.fuelllicht.basis
@onready var anzeige: Lobbyanzeige = $Anzeige


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Musik.zustand = "lobby"
	pilotenkamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	raum.steuer = self
	raum.figur = figur
	raum.begehbar_machen()
	raum.schleuse.verriegelt = true
	raum.pult.werte_gefragt.connect(_werte_eintragen)
	raum.strom.geaendert.connect(_pult_stellen)
	raum.strom.grund = "Das Cockpit ist aus. Setz dich erst in den Pilotensitz"
	_pult_stellen()
	add_child(Innenraum.einfacher_schatten("schatten_rumpf", [$Aussenhaut]))
	for eintrag in Planeten.LISTE:
		_kugeln.append(_planet_bauen(eintrag))
	_triebwerk = Klang.dauerton("triebwerk")
	_triebwerk.volume_linear = 0.12
	add_child(_triebwerk)
	_triebwerk.play()
	if zurueck_von >= 0:
		_vom_planeten_wegfliegen(Planeten.LISTE[zurueck_von])
		# Dass er in Reichweite ist, muss der Bordcomputer jetzt nicht melden.
		planet = zurueck_von
		zurueck_von = -1
		Klang.computer_meldet("im_weltraum")
	else:
		raum.strom.ausschalten(true)
		Klang.computer_meldet("lobby_willkommen" if Spielstand.stand() == Spielstand.Stand.NEU else "lobby_zurueck")
	_weltall_stellen()


func _planet_bauen(eintrag: Dictionary) -> MeshInstance3D:
	var kugel := MeshInstance3D.new()
	var farbe := ShaderMaterial.new()
	farbe.shader = preload("res://shader/planet.gdshader")
	for name_: String in eintrag.farben:
		farbe.set_shader_parameter(name_, eintrag.farben[name_])
	kugel.mesh = Planeten.kugel(eintrag.radius, farbe)
	kugel.position = eintrag.ort
	kugel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weltall.add_child(kugel)
	return kugel


## Nach einem Planeten sitzt man schon am Steuer, und das Schiff steigt gerade von ihm auf.
func _vom_planeten_wegfliegen(eintrag: Dictionary) -> void:
	var weg: Vector3 = (Vector3.ZERO - eintrag.ort).normalized()
	ort = eintrag.ort + weg * (eintrag.radius + mindestabstand)
	gier = atan2(-weg.x, -weg.z)
	_ziel_gier = gier
	_abflugzeit = 3.0
	hinsetzen()


func sitz_hinweis() -> String:
	return "{benutzen}: anschnallen und fliegen"


func hinsetzen() -> void:
	if sitzt:
		return
	sitzt = true
	_taste_frei = false
	_gehalten = 0.0
	figur.process_mode = Node.PROCESS_MODE_DISABLED
	figur.blick.hide()
	pilotenkamera.current = true
	Klang.spielen("holz_nachlegen", 0.8)
	raum.pilotengurt.anlegen()
	raum.pult.lenkt = Bedienpult.Lenkt.PILOT
	if not raum.strom.wach:
		raum.strom.starten()


func aufstehen() -> void:
	sitzt = false
	planet = -1
	anteil_start = 0.0
	anteil_neu = 0.0
	figur.process_mode = Node.PROCESS_MODE_INHERIT
	figur.blick.show()
	figur.position = raum.pilotensitz.dahinter()
	figur.velocity = Vector3.ZERO
	figur.reset_physics_interpolation()
	figur.kamera.current = true
	raum.pilotengurt.loesen()
	raum.pult.lenkt = Bedienpult.Lenkt.NIEMAND


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if sitzt and not startet:
			raum.pilotensitz.rad(event)
	elif event is InputEventMouseMotion and sitzt and not startet and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var weg: Vector2 = event.screen_relative * 0.0016 * Einstellungen.maus
		# Das Ziel darf der Nase nur ein Stück voraus sein, sonst dreht sich das Schiff ewig weiter.
		_ziel_gier = clampf(_ziel_gier - weg.x, gier - 1.2, gier + 1.2)
		_ziel_neigung = clampf(_ziel_neigung - weg.y, -1.2, 1.2)


func _process(delta: float) -> void:
	# Die Kamera sitzt am Pilotensitz fest, und der lässt sich schieben.
	pilotenkamera.position = raum.pilotensitz.augen()
	_fliegen(delta)
	if sitzt and not startet:
		var vorher := planet
		planet = _naher_planet()
		if planet >= 0 and planet != vorher:
			Klang.computer_meldet("planet_nah" if Planeten.LISTE[planet].spielbar else "planet_gesperrt")
		_tasten_halten(delta)
	_weltall_stellen()
	_triebwerk.pitch_scale = 0.7 + tempo / flugtempo * 0.25
	_triebwerk.volume_linear = 0.12 + minf(absf(tempo) / flugtempo, 2.0) * 0.12


func _fliegen(delta: float) -> void:
	var ziel := 0.0
	if _abflugzeit > 0.0:
		_abflugzeit = maxf(_abflugzeit - delta, 0.0)
		if _abflugzeit == 0.0:
			# Nach dem Start dreht das Schiff um, damit man die Planeten wieder sieht.
			_ziel_gier = gier + PI
	if startet:
		ziel = flugtempo * 0.6
	elif _abflugzeit > 0.0:
		ziel = flugtempo
	elif sitzt:
		ziel = Input.get_axis("zurueck", "vorwaerts") * flugtempo
		if ziel < 0.0:
			ziel *= 0.4
		elif Input.is_action_pressed("rennen"):
			ziel *= schub
		else:
			ziel *= TEMPOSTUFEN[raum.pult.schub.stufe]
		_ziel_gier += Input.get_axis("rechts", "links") * drehtempo * delta
	# Bremsen geht schneller als Beschleunigen.
	tempo = move_toward(tempo, ziel, beschleunigung * (2.0 if absf(ziel) < absf(tempo) else 1.0) * delta)
	gier += clampf((_ziel_gier - gier) * 3.0, -drehtempo, drehtempo) * delta
	neigung += clampf((_ziel_neigung - neigung) * 3.0, -drehtempo, drehtempo) * delta
	ort += _lage().basis * Vector3.FORWARD * tempo * delta
	if startet:
		return
	for eintrag in Planeten.LISTE:
		var weg: Vector3 = ort - eintrag.ort
		var grenze: float = eintrag.radius + mindestabstand
		if weg.length() < grenze:
			ort = eintrag.ort + weg.normalized() * grenze


func _lage() -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(neigung, gier, 0)), ort)


## Dreht und verschiebt den Weltraum genau andersherum als das Schiff.
func _weltall_stellen() -> void:
	weltall.transform = _lage().affine_inverse()
	umgebung.environment.sky_rotation = weltall.basis.get_euler()
	umgebung.sonne.basis = weltall.basis * _sonne
	umgebung.fuelllicht.basis = weltall.basis * _fuelllicht


## Auch im Weltraum leuchtet das Pult. Starten und landen kann man mit seinen großen Tasten aber nur auf einem Planeten.
func _pult_stellen() -> void:
	var pult := raum.pult
	if raum.strom.wach:
		pult.stellen(pult.starten, Bedienpult.Licht.AN, "", "Die Triebwerke laufen")
	else:
		pult.stellen(pult.starten, Bedienpult.Licht.FREI, "", "Setz dich in den Pilotensitz, dann wacht das Cockpit auf")
	pult.stellen(pult.abheben, Bedienpult.Licht.AUS, "", "Gesperrt: Das geht nur auf einem Planeten")
	pult.stellen(pult.grenze, Bedienpult.Licht.AUS, "", "Gesperrt: Das geht nur auf einem Planeten")
	pult.stellen(pult.orbit, Bedienpult.Licht.AN, "", "Das Schiff ist schon im Weltraum")


func _werte_eintragen() -> void:
	var pult := raum.pult
	var werte := pult.werte
	var naechster := 0
	werte.planeten.clear()
	for i in Planeten.LISTE.size():
		var eintrag := Planeten.LISTE[i]
		var dort: Vector3 = weltall.transform * eintrag.ort
		werte.planeten.append([eintrag.name, Vector2(dort.x, dort.z), eintrag.radius, eintrag.farben.get("land_tief", Farben.MOOS)])
		if abstand(i) < abstand(naechster):
			naechster = i
	werte.titel = "Landeanflug" if startet else "In Reichweite" if planet >= 0 else "Im Weltraum"
	werte.text = "%s, %d km" % [Planeten.LISTE[naechster].name, maxi(roundi(abstand(naechster)), 0)]
	werte.tempo = absf(tempo)
	werte.haupt = 0.1 + 0.9 * minf(absf(tempo) / (flugtempo * schub), 1.0)
	werte.duesen = 0.25 + 0.5 * minf(absf(_ziel_gier - gier) + absf(_ziel_neigung - neigung), 1.0)
	werte.lage = Vector3(neigung, gier, 0.0)
	var licht := raum.lichter.ist_an(Raumlicht.Kreis.BRUECKE)
	werte.systeme = [
		["Schiffsteile", "alle da", Farben.MOOS],
		["Triebwerk", "läuft", Farben.MOOS],
		["Luft", "gut", Farben.MOOS],
		["Licht", "an" if licht else "aus", Farben.MOOS if licht else Farben.TINTE],
		["Scheinwerfer", pult.scheinwerfer.stufen[pult.scheinwerfer.stufe], Farben.MOOS if pult.scheinwerfer.stufe else Farben.TINTE],
		["Tempo", pult.schub.stufen[pult.schub.stufe], Farben.LUFT],
	]


func abstand(nummer: int) -> float:
	return ort.distance_to(Planeten.LISTE[nummer].ort) - Planeten.LISTE[nummer].radius


func _naher_planet() -> int:
	for i in Planeten.LISTE.size():
		if abstand(i) < naehe:
			return i
	return -1


## Lange halten startet den Planeten, kurz drücken heißt aufstehen.
func _tasten_halten(delta: float) -> void:
	var spielbar: bool = planet >= 0 and Planeten.LISTE[planet].spielbar
	if not Input.is_action_pressed("benutzen"):
		if _taste_frei and _gehalten > 0.0 and _gehalten < KURZ:
			aufstehen()
			return
		_taste_frei = true
		_gehalten = 0.0
	elif _taste_frei:
		_gehalten += delta
	anteil_start = clampf((_gehalten - KURZ) / (HALTEN_START - KURZ), 0.0, 1.0) if spielbar else 0.0
	var will_neu := spielbar and Spielstand.stand() != Spielstand.Stand.NEU and Input.is_action_pressed("abreissen")
	anteil_neu = minf(anteil_neu + delta / HALTEN_NEU, 1.0) if will_neu else 0.0
	if anteil_neu >= 1.0:
		DirAccess.remove_absolute(Spielstand.PFAD)
		_starten()
	elif anteil_start >= 1.0:
		_starten()


## Fliegt auf den Planeten zu. Beim ersten Mal kommt danach die Absturzszene, sonst geht es dort weiter.
func _starten() -> void:
	startet = true
	Planeten.aktuell = planet
	Klang.spielen("kraftfeld")
	Klang.computer_meldet("landeanflug")
	var ziel := "res://szenen/intro.tscn" if Spielstand.stand() == Spielstand.Stand.NEU else "res://szenen/insel.tscn"
	await anzeige.abdunkeln()
	get_tree().change_scene_to_file(ziel)
