class_name Schleuse
extends Node3D
## Die Schleuse am Heck des Raumschiffs: ein kleiner Raum mit einer Tür nach innen und einer nach draußen. Jede Tür geht auf
## und zu, wenn man sie benutzt, nie von selbst. Ansehen kann man dafür das Blatt, den Rahmen oder den Taster daneben.
##
## Im Schiff ist Luft, draußen kann man nicht atmen. Deshalb ist immer nur eine Tür offen, und dazwischen gleicht die Schleuse
## den Druck aus: Die innere Tür geht nur bei vollem Druck auf, die äußere nur ganz ohne. Kommt man aus dem Schiff und schließt
## die innere Tür, fällt der Druck. Kommt man von draußen und schließt die äußere, steigt er wieder. Benutzt man gleich die
## Tür, durch die man will, schließt sich die andere von selbst, und nach dem Druckausgleich geht die gewünschte auf.
##
## Jede Tür besteht aus zwei Hälften, die zur Seite in die Wand fahren.

signal druck_geaendert

enum Seite { INNEN, AUSSEN }

## Wo die Türen sind, vom Schiff aus gesehen. Dieselben Zahlen stehen in werkzeuge/schiff.py.
const INNEN := 2.5
const AUSSEN := 4.71
## So weit fährt jede Hälfte zur Seite, und so viele Sekunden dauert das.
const WEG := 0.6
const DAUER := 0.55
## So viele Sekunden dauert der ganze Druckausgleich.
const DRUCKDAUER := 4.0
const NAMEN: Array[String] = ["innere Tür", "äußere Tür"]
## Der Rahmen jeder Tür für den Blick, rechts und links davon.
const RAHMEN: Array[AABB] = [AABB(Vector3(0.54, 0.0, 2.33), Vector3(0.24, 2.2, 0.34)), AABB(Vector3(0.54, 0.0, 4.52), Vector3(0.24, 2.2, 0.4))]
## Die Taster: Tür, Ort an der Wand und wohin sie schauen, in Grad um die Hochachse (0 ist nach vorn).
const TASTER: Array[Array] = [
	[Seite.INNEN, Vector3(-1.05, 1.25, 2.398), 0.0], [Seite.INNEN, Vector3(-1.05, 1.25, 2.602), 180.0],
	[Seite.AUSSEN, Vector3(-1.05, 1.25, 4.578), 0.0], [Seite.AUSSEN, Vector3(-1.02, 1.25, 4.822), 180.0],
]
## Aus diesen Düsen kommt beim Druckausgleich weißer Dampf.
const DUESEN: Array[Vector3] = [Vector3(1.5, 0.42, 2.86), Vector3(-1.5, 0.42, 2.86), Vector3(1.5, 0.42, 4.24), Vector3(-1.5, 0.42, 4.24)]

## Diese Figur wird nicht eingeklemmt, und nach ihr richtet sich der Druck.
var figur: Node3D:
	set(neu):
		figur = neu
		herrichten.call_deferred()
## Im Weltraum und beim Fliegen bleibt die äußere Tür zu.
var verriegelt: bool = false
## Wie weit die Türen offen sind, von 0 bis 1.
var innen: float = 0.0
var aussen: float = 0.0
## 1 ist voller Druck wie im Schiff, 0 ist keiner.
var druck: float = 1.0:
	set(neu):
		druck = neu
		druck_geaendert.emit()

## Soll die Tür offen sein? Zuerst die innere.
var _soll: Array[bool] = [false, false]
## Diese Tür geht nach dem Druckausgleich von allein auf. -1 heißt: keine.
var _danach: int = -1
var _zieldruck: float = 1.0
var _taster: Array[Tuertaster] = []
var _dampf: Array[CPUParticles3D] = []
var _zischen := AudioStreamPlayer.new()
var _zeit: float = 0.0

@onready var lichter: Raumlicht = $"../Raumlicht"


func _ready() -> void:
	for seite: Seite in [Seite.INNEN, Seite.AUSSEN]:
		var links := AABB(Vector3(-RAHMEN[seite].end.x, RAHMEN[seite].position.y, RAHMEN[seite].position.z), RAHMEN[seite].size)
		add_child(Griff.aus_kaesten([RAHMEN[seite], links], hinweis.bind(seite), benutzen.bind(seite)))
	for blatt: Griff in [$InnenRechts, $InnenLinks, $AussenRechts, $AussenLinks]:
		var seite := Seite.INNEN if blatt.name.begins_with("Innen") else Seite.AUSSEN
		blatt.hinweis = hinweis.bind(seite)
		blatt.aktion = benutzen.bind(seite)
	for eintrag in TASTER:
		var taster := Tuertaster.new(hinweis.bind(eintrag[0]), benutzen.bind(eintrag[0]))
		taster.an_die_wand(eintrag[1], eintrag[2])
		add_child(taster)
		_taster.append(taster)
	# Der vierte sitzt draußen am Rumpf, dort gilt das Tageslicht.
	for i in 3:
		lichter.fest_beleuchten(_taster[i], _taster[i].position + _taster[i].basis.y * 0.15)
	for bild in Raumlicht.bilder(_taster[3]):
		bild.layers = 1
	lichter.verteilt.connect(_scheiben_beleuchten)
	Druckanzeige.aufhaengen(self)
	for ort in DUESEN:
		_dampf.append(_duese_bauen(ort))
	_zischen.bus = "Effekte"
	_zischen.volume_db = -9.0
	add_child(_zischen)
	stellen()


## Die Fenster in der inneren Tür schimmern nur so hell, wie es im Lager und in der Schleuse gerade ist. Im Dunkeln sieht man sie nicht.
func _scheiben_beleuchten() -> void:
	var licht := Vector3.ZERO
	for z: float in [INNEN - 0.3, INNEN + 0.3]:
		licht += lichter.gitter.licht(Vector3(0, 1.6, z), lichter)[1] / 2.0
	for blatt: Node3D in [$InnenRechts, $InnenLinks]:
		for bild in Raumlicht.bilder(blatt):
			bild.set_instance_shader_parameter("drinnen", 1.0)
			bild.set_instance_shader_parameter("raumlicht", licht)


func _duese_bauen(ort: Vector3) -> CPUParticles3D:
	var dampf := CPUParticles3D.new()
	dampf.position = ort
	dampf.emitting = false
	dampf.amount = 44
	dampf.lifetime = 1.1
	dampf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dampf.layers = Innenraum.EBENE_DRINNEN[1][1]
	dampf.direction = Vector3(-signf(ort.x), 0.25, 0.0)
	dampf.spread = 14.0
	dampf.gravity = Vector3(0, 0.5, 0)
	dampf.initial_velocity_min = 0.7
	dampf.initial_velocity_max = 1.3
	dampf.scale_amount_min = 0.7
	dampf.scale_amount_max = 2.2
	# Jedes Wölkchen ist ein Bild, das zum Rand hin durchsichtig wird und immer zur Kamera schaut.
	var weich := GradientTexture2D.new()
	weich.fill = GradientTexture2D.FILL_RADIAL
	weich.fill_from = Vector2(0.5, 0.5)
	weich.fill_to = Vector2(1.0, 0.5)
	weich.width = 64
	weich.height = 64
	weich.gradient = Gradient.new()
	weich.gradient.offsets = [0.0, 0.45, 1.0]
	weich.gradient.colors = [Color.WHITE, Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)]
	var stoff := StandardMaterial3D.new()
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stoff.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	stoff.billboard_keep_scale = true
	stoff.vertex_color_use_as_albedo = true
	stoff.disable_fog = true
	stoff.albedo_texture = weich
	var bild := QuadMesh.new()
	bild.size = Vector2.ONE * 0.2
	bild.material = stoff
	dampf.mesh = bild
	var verlauf := Gradient.new()
	verlauf.offsets = [0.0, 0.15, 1.0]
	verlauf.colors = [Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.34), Color(1, 1, 1, 0.0)]
	dampf.color_ramp = verlauf
	add_child(dampf)
	return dampf


# Türen

func ist_offen(seite: Seite) -> bool:
	return _soll[seite]


func benutzen(seite: Seite) -> void:
	if _soll[seite]:
		_schliessen(seite)
		_danach = -1
		# Aus dem Schiff kommt man, um hinauszugehen, und von draußen, um hineinzugehen.
		if in_der_kammer():
			_zieldruck = 0.0 if seite == Seite.INNEN and not verriegelt else 1.0
		return
	if seite == Seite.AUSSEN and verriegelt:
		Klang.spielen("klick", 0.7)
		return
	var andere := Seite.AUSSEN if seite == Seite.INNEN else Seite.INNEN
	if _soll[andere]:
		_schliessen(andere)
	_danach = seite
	_zieldruck = _druck_fuer(seite)


func _oeffnen(seite: Seite) -> void:
	_soll[seite] = true
	Klang.spielen("tuer_auf", 0.9)


func _schliessen(seite: Seite) -> void:
	_soll[seite] = false
	Klang.spielen("tuer_zu", 0.9)


func _druck_fuer(seite: Seite) -> float:
	return 1.0 if seite == Seite.INNEN else 0.0


## Steht die Figur zwischen den beiden Türen?
func in_der_kammer() -> bool:
	if figur == null:
		return false
	var ort := to_local(figur.global_position)
	return ort.z > INNEN and ort.z < AUSSEN and absf(ort.x) < 1.7 and absf(ort.y) < 2.5


## Wer in der Tür steht, wird nicht eingeklemmt: Dann wartet sie.
func _frei(seite: Seite) -> bool:
	if figur == null:
		return true
	var ort := to_local(figur.global_position)
	return absf(ort.z - (INNEN if seite == Seite.INNEN else AUSSEN)) > 0.42 or absf(ort.x) > 0.95 or absf(ort.y) > 2.5


func _fahren(seite: Seite, anteil: float, delta: float) -> float:
	if _soll[seite]:
		return minf(anteil + delta / DAUER, 1.0)
	return maxf(anteil - delta / DAUER, 0.0) if _frei(seite) else anteil


func _physics_process(delta: float) -> void:
	_zeit += delta
	var vorher := innen + aussen
	innen = _fahren(Seite.INNEN, innen, delta)
	aussen = _fahren(Seite.AUSSEN, aussen, delta)
	if innen + aussen != vorher:
		stellen()
	_druck_ausgleichen(delta)


## Schiebt die vier Hälften dorthin, wo sie gerade hingehören.
func stellen() -> void:
	for seite: int in [1, -1]:
		var name_ := "Rechts" if seite > 0 else "Links"
		get_node("Innen" + name_).position.x = seite * WEG * smoothstep(0.0, 1.0, innen)
		get_node("Aussen" + name_).position.x = seite * WEG * smoothstep(0.0, 1.0, aussen)
	# Durch eine offene Tür kommt auch Licht: von einem Raum in den anderen und von draußen herein.
	lichter.innen_offen = smoothstep(0.0, 1.0, innen)
	lichter.aussen_offen = smoothstep(0.0, 1.0, aussen)


# Druck

## Läuft gerade ein Druckausgleich?
func gleicht_aus() -> bool:
	return druck != _zieldruck and innen == 0.0 and aussen == 0.0


## So viele Sekunden dauert es noch, bis die Tür aufgeht.
func rest() -> float:
	return absf(_zieldruck - druck) * DRUCKDAUER + maxf(innen, aussen) * DAUER


func steigt() -> bool:
	return _zieldruck > druck


func _druck_ausgleichen(delta: float) -> void:
	var laeuft := gleicht_aus()
	if laeuft:
		if not _zischen.playing:
			_zischen.stream = Klang.tondatei("druck_steigt" if steigt() else "druck_sinkt")
			_zischen.play((druck if steigt() else 1.0 - druck) * DRUCKDAUER)
		druck = move_toward(druck, _zieldruck, delta / DRUCKDAUER)
	elif _zischen.playing and druck != _zieldruck:
		_zischen.stop()
	if druck == _zieldruck and innen == 0.0 and aussen == 0.0 and _danach >= 0:
		_oeffnen(_danach as Seite)
		_danach = -1
	# Solange es läuft, blinkt die Lampe orange, und aus den Düsen kommt Dampf, so hell wie das Licht im Raum.
	lichter.schleusenfarbe = Color.WHITE.lerp(Farben.SIGNAL, 0.55 + 0.45 * sin(_zeit * 6.0)) if laeuft else Color.WHITE
	if _dampf[0].emitting != laeuft:
		for dampf in _dampf:
			dampf.emitting = laeuft
	if laeuft:
		var hell := lichter.kreise[Raumlicht.Bereich.SCHLEUSE][Raumlicht.Kreis.SCHLEUSE]
		for dampf in _dampf:
			dampf.color = Color(hell.x, hell.y, hell.z).lerp(Color.WHITE, 0.08)
	for i in _taster.size():
		var seite: Seite = TASTER[i][0]
		var gesperrt := seite == Seite.AUSSEN and verriegelt
		var sofort := _soll[seite] or (druck == _druck_fuer(seite) and not _soll[1 - seite])
		_taster[i].zeigen(Farben.TINTE_RAND if gesperrt else Farben.MOOS if sofort else Farben.SIGNAL, laeuft and not gesperrt)


# Was man liest

func hinweis(seite: Seite) -> String:
	var name_ := NAMEN[seite]
	if _soll[seite]:
		return "{benutzen}: %s schließen" % name_
	if seite == Seite.AUSSEN and verriegelt:
		return "Die äußere Tür ist verriegelt"
	if _danach == seite:
		return "Druckausgleich, die %s geht in %d Sekunden auf" % [name_, ceili(rest())] if rest() > 1.0 else "Die %s geht auf" % name_
	if druck == _druck_fuer(seite) and not _soll[1 - seite]:
		return "{benutzen}: %s öffnen" % name_
	return "{benutzen}: Druck ausgleichen und %s öffnen" % name_


# Zurückstellen

## Schließt alles sofort bei vollem Druck, zum Beispiel bevor das Schiff losfliegt.
func zu() -> void:
	_soll = [false, false]
	_danach = -1
	innen = 0.0
	aussen = 0.0
	_zieldruck = 1.0
	druck = 1.0
	stellen()


## Nach dem Laden und nach dem Aufwachen: Beide Türen sind zu. Ist die Figur draußen, geht die äußere sofort auf.
func herrichten() -> void:
	zu()
	if figur and is_inside_tree() and not verriegelt and to_local(figur.global_position).z > AUSSEN:
		_zieldruck = 0.0
		druck = 0.0
