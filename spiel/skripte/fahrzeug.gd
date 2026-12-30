class_name Fahrzeug
extends CharacterBody3D
## Der Transporter mit kleinem Kran. Man steigt mit E ein und aus und fährt mit den Lauftasten.
## Der Kran lädt mittlere Schiffsteile auf die Ladefläche. Große hängt er an, die zieht das Fahrzeug hinterher.
## Überall in der Ablegezone rund um das Raumschiff setzt er sie wieder ab.
##
## Das Fahrzeug fährt nicht mit echter Reifenphysik: Es bewegt sich waagerecht, und die Höhe und Neigung
## kommen aus dem Gelände unter den vier Rädern. So kann es nie umkippen oder stecken bleiben.
## Die Räder zeigen trotzdem genau, wohin es fährt: Beim Lenken schlagen die vorderen in die Kurve ein und die hinteren dagegen.

@export var hoechsttempo: float = 11.0
@export var beschleunigung: float = 6.0
@export var bremse: float = 14.0
## Drehung in Radiant pro Sekunde bei vollem Lenkeinschlag.
@export var lenkung: float = 1.5

## So weit reicht der Kran in Metern.
const KRAN_REICHWEITE := 7.0
## Tieferes Wasser (Höhe des Bodens in Metern) geht nicht.
const TIEFSTES_WASSER := -1.9
const RADSTAND := Vector2(0.85, 1.5)
const RADRADIUS := 0.46
## So schnell schlagen die Räder ein: volle Einschläge pro Sekunde.
const EINSCHLAGTEMPO := 4.5
## Unter diesem Tempo in m/s wird die Kurve nicht mehr enger.
const KURVENTEMPO := 4.0
## Ruhelage der Kranspitze und Platz der Ladung, vom Fahrzeug aus.
const KRAN_RUHE := Vector3(0, 2.75, 1.5)
const LADEPLATZ := Vector3(0, 1.14, 1.0)
const SCHLEPPPLATZ := Vector3(0, 0, 4.6)

var rezept: Dictionary = {}
var fahrer: Spieler
var kran_laeuft: bool = false

var _tempo: float = 0.0
var _gier: float = 0.0
## Wie weit die Räder eingeschlagen sind: -1 ist ganz links, 1 ganz rechts.
var _einschlag: float = 0.0
var _blick := Vector2(0.0, -0.28)
var _spitze := KRAN_RUHE
var _seil: float = 0.35
var _last: Node3D
var _am_haken: bool = false

@onready var gelaende: Gelaende = $"../Boden"
@onready var spieler: Spieler = $"../Spieler"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var kamera: Camera3D = $Kamera
@onready var raeder: Node3D = $Raeder
@onready var drehkranz: Node3D = $Drehkranz
@onready var ausleger: Node3D = $Drehkranz/Ausleger
@onready var haken: Node3D = $Haken
@onready var seil: MeshInstance3D = $Seil
@onready var schleppseil: MeshInstance3D = $Schleppseil
@onready var motor: AudioStreamPlayer3D = $Motor


func _ready() -> void:
	add_to_group("fahrzeuge")
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	add_collision_exception_with(gelaende)
	(motor.stream as AudioStreamOggVorbis).loop = true
	kamera.top_level = true
	kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_gier = global_rotation.y
	_an_boden_anlegen(1.0)
	reset_physics_interpolation()
	_kran_stellen()
	last_wiederherstellen()
	spieler.verbesserungen.geaendert.connect(_anbauten_zeigen)
	_anbauten_zeigen()


## Jede Stufe vom stärkeren Motor sieht man an einer Energiezelle hinter der Kanzel.
func _anbauten_zeigen() -> void:
	Anbauten.auffrischen(self, "Fahrzeug", spieler.verbesserungen.stufen)


func hinweis_text(_spieler: Spieler) -> String:
	return "{benutzen}: einsteigen, {abreissen}: abreißen"


func benutzen(wer: Spieler) -> void:
	if wer.traegt_teil or kran_laeuft:
		return
	fahrer = wer
	_blick = Vector2(0.0, -0.28)
	wer.einsteigen(self)
	motor.play()
	_kamera_fuehren()
	kamera.current = true


## Stellt den Fahrer neben das Fahrzeug, wo gerade Platz ist.
func aussteigen() -> void:
	if fahrer == null or kran_laeuft:
		return
	var wer := fahrer
	fahrer = null
	_tempo = 0.0
	motor.stop()
	wer.kamera.current = true
	wer.aussteigen(_freier_platz(wer))


func _freier_platz(wer: Spieler) -> Vector3:
	var frage := PhysicsShapeQueryParameters3D.new()
	frage.shape = wer.get_node("Kollision").shape
	frage.exclude = [wer.get_rid(), gelaende.get_rid()]
	for seite: Vector3 in [Vector3(-1.8, 0, -1), Vector3(1.8, 0, -1), Vector3(-1.8, 0, 1), Vector3(1.8, 0, 1), Vector3(0, 0, -3.4), Vector3(0, 0, 3.4)]:
		var ort := gelaende.auf_boden(global_transform * seite) + Vector3.UP * 0.1
		frage.transform = Transform3D(Basis.IDENTITY, ort + Vector3.UP * 0.95)
		if get_world_3d().direct_space_state.intersect_shape(frage, 1).is_empty():
			return ort
	return global_position + Vector3.UP * 2.6


func umsehen(maus: Vector2) -> void:
	_blick.x = wrapf(_blick.x - maus.x, -PI, PI)
	_blick.y = clampf(_blick.y - maus.y, -1.2, 0.35)


## Text für die Anzeige, solange jemand fährt.
func fahrhinweis() -> String:
	if kran_laeuft:
		return "Der Kran arbeitet ..."
	var text := "{benutzen}: aussteigen"
	if reparatur.geladen() >= 0:
		var titel: String = Schiffsteile.LISTE[reparatur.geladen()].name
		return text + (", {abbauen}: %s abladen" % titel if _schiff_ist_nah() else ". Bring das Teil zum Raumschiff: %s" % titel)
	var teil := _teil_in_reichweite()
	if teil:
		return text + ", {abbauen}: %s aufladen" % Schiffsteile.titel(teil.nummer)
	return text


func _schiff_ist_nah() -> bool:
	return Raumschiff.in_ablegezone(Vector2(global_position.x, global_position.z))


## Das nächste Schiffsteil, an das der Kran herankommt, oder null.
func _teil_in_reichweite() -> Schiffsteil:
	var naechstes: Schiffsteil = null
	var weite := KRAN_REICHWEITE
	for teil: Schiffsteil in get_tree().get_nodes_in_group("schiffsteile"):
		var abstand := drehkranz.global_position.distance_to(teil.global_position)
		if teil.liegt_hier() and abstand < weite:
			weite = abstand
			naechstes = teil
	return naechstes


func kran_benutzen() -> void:
	if kran_laeuft or absf(_tempo) > 1.0:
		return
	if reparatur.geladen() >= 0:
		if _schiff_ist_nah():
			_abladen(reparatur.geladen())
		return
	var teil := _teil_in_reichweite()
	if teil:
		_aufladen(teil)


## Der ganze Ablauf: ausschwenken, Seil ablassen, anheben, zurückschwenken, ablegen.
func _aufladen(teil: Schiffsteil) -> void:
	kran_laeuft = true
	_tempo = 0.0
	Klang.spielen("kran")
	# Der Haken greift das Teil oben. Auf dem Weg hängt es an einem kurzen Seil, zum Greifen und Ablegen an einem langen.
	var hoehe := Schiffsteile.hoehe(teil.nummer)
	var oben := to_local(teil.global_position + Vector3.UP * (hoehe + 1.8))
	var gross: bool = Schiffsteile.LISTE[teil.nummer].groesse == "gross"
	var ziel := (SCHLEPPPLATZ if gross else LADEPLATZ) + Vector3.UP * (hoehe + 1.2)
	# Über die Seite schwenken und nicht durch das Fahrerhaus.
	var ablauf := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	ablauf.tween_property(self, "_spitze", oben, 1.4).set_trans(Tween.TRANS_SINE)
	ablauf.tween_property(self, "_seil", 1.8, 0.7).set_trans(Tween.TRANS_SINE)
	ablauf.tween_callback(func() -> void:
		_an_den_haken(teil.nummer)
		reparatur.aufladen(teil.nummer))
	ablauf.tween_property(self, "_seil", 0.6, 0.8).set_trans(Tween.TRANS_SINE)
	ablauf.tween_callback(Klang.spielen.bind("kran"))
	ablauf.tween_property(self, "_spitze", ziel, 1.8).set_trans(Tween.TRANS_SINE)
	ablauf.tween_property(self, "_seil", 1.2, 0.5).set_trans(Tween.TRANS_SINE)
	ablauf.tween_callback(last_wiederherstellen)
	ablauf.tween_property(self, "_spitze", KRAN_RUHE, 0.7).set_trans(Tween.TRANS_SINE)
	ablauf.parallel().tween_property(self, "_seil", 0.35, 0.5)
	ablauf.tween_callback(func() -> void: kran_laeuft = false)


## Umgekehrt wie beim Aufladen: anheben, zur Seite schwenken und auf den Boden setzen. Was am Seil hängt, bleibt einfach liegen.
func _abladen(nummer: int) -> void:
	Klang.spielen("kran")
	var richtung := global_rotation.y
	var platz: Variant = gelaende.auf_boden(_last.global_position) if _schleppt() else _abladestelle(nummer)
	if platz == null or _schleppt():
		reparatur.bergen(nummer, platz, richtung)
		last_wiederherstellen()
		return
	kran_laeuft = true
	_tempo = 0.0
	var hoehe := Schiffsteile.hoehe(nummer)
	var ablauf := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	ablauf.tween_property(self, "_spitze", LADEPLATZ + Vector3.UP * (hoehe + 1.2), 0.9).set_trans(Tween.TRANS_SINE)
	ablauf.parallel().tween_property(self, "_seil", 1.2, 0.9).set_trans(Tween.TRANS_SINE)
	ablauf.tween_callback(_an_den_haken.bind(nummer))
	ablauf.tween_property(self, "_seil", 0.6, 0.6).set_trans(Tween.TRANS_SINE)
	ablauf.tween_property(self, "_spitze", to_local(platz + Vector3.UP * (hoehe + 1.8)), 1.6).set_trans(Tween.TRANS_SINE)
	ablauf.tween_property(self, "_seil", 1.8, 0.9).set_trans(Tween.TRANS_SINE)
	ablauf.tween_callback(func() -> void:
		reparatur.bergen(nummer, platz, richtung)
		last_wiederherstellen())
	ablauf.tween_property(self, "_spitze", KRAN_RUHE, 0.9).set_trans(Tween.TRANS_SINE)
	ablauf.parallel().tween_property(self, "_seil", 0.35, 0.6)
	ablauf.tween_callback(func() -> void: kran_laeuft = false)


## Ein freier Platz neben oder hinter dem Fahrzeug, an den der Kran heranreicht. null, wenn rundherum alles voll ist.
func _abladestelle(nummer: int) -> Variant:
	var masse := Schiffsteile.masse(nummer) + Vector3(0.4, 0.0, 0.4)
	var neben := 1.4 + masse.x / 2.0
	for stelle: Vector3 in [Vector3(neben, 0, 0.8), Vector3(-neben, 0, 0.8), Vector3(neben, 0, -1.6), Vector3(-neben, 0, -1.6), Vector3(0, 0, 4.4)]:
		var ort := gelaende.auf_boden(global_transform * stelle)
		if reparatur.ist_frei(ort, masse, global_rotation.y, [get_rid()]):
			return ort
	return null


func _an_den_haken(nummer: int) -> void:
	if _last:
		_last.queue_free()
	_last = _bild_der_last(nummer)
	haken.add_child(_last)
	_last.position = Vector3.DOWN * Schiffsteile.hoehe(nummer)
	_am_haken = true
	Klang.spielen("teil")


func _bild_der_last(nummer: int) -> Node3D:
	var halter := Node3D.new()
	halter.add_child(Schiffsteile.einzeln(nummer))
	return halter


## Zeigt die Ladung an ihrem Platz. Läuft auch nach dem Laden eines Spielstands.
func last_wiederherstellen() -> void:
	if _last:
		_last.queue_free()
		_last = null
	_am_haken = false
	var nummer := reparatur.geladen()
	if nummer >= 0:
		_last = _bild_der_last(nummer)
		add_child(_last)
		_last.position = SCHLEPPPLATZ if _schleppt() else LADEPLATZ
	schleppseil.visible = _schleppt()


func _schleppt() -> bool:
	return reparatur.geladen() >= 0 and Schiffsteile.LISTE[reparatur.geladen()].groesse == "gross"


func _physics_process(delta: float) -> void:
	_fahren(delta)
	_an_boden_anlegen(1.0 - exp(-12.0 * delta))
	_kran_stellen()
	if _last and not _am_haken and _schleppt():
		var ort := global_transform * SCHLEPPPLATZ
		_last.global_position = gelaende.auf_boden(ort) + Vector3.UP * 0.1
		_strecke(schleppseil, to_local(_last.global_position + Vector3.UP * 0.5), Vector3(0, 0.75, 2.3))
	motor.pitch_scale = 0.7 + absf(_tempo) / hoechsttempo * 0.8


func _fahren(delta: float) -> void:
	var eingabe := Vector2.ZERO
	if fahrer and not kran_laeuft:
		eingabe = Input.get_vector("links", "rechts", "vorwaerts", "zurueck")
	var grenze := hoechsttempo * (1.0 + 0.15 * spieler.verbesserungen.stufe("Stärkerer Motor"))
	if reparatur.geladen() >= 0:
		grenze *= 0.55 if _schleppt() else 0.8
	if global_position.y < Gelaende.WASSER - 0.4:
		grenze *= 0.5
	var ziel := -eingabe.y * grenze * (1.0 if eingabe.y < 0.0 else 0.45)

	var vorn := Vector3(-sin(_gier), 0, -cos(_gier))
	var fahrtrichtung := vorn * (signf(_tempo) if absf(_tempo) > 0.1 else signf(ziel))
	var naechster := global_position + fahrtrichtung * 2.5
	var bodenhoehe := gelaende.hoehe(naechster.x, naechster.z)
	# Bergauf wird es langsamer, sehr steile Hänge schafft es nicht.
	var steigung := (bodenhoehe - gelaende.hoehe(global_position.x, global_position.z)) / 2.5
	ziel *= 1.0 - smoothstep(0.45, 1.0, steigung)
	# Vor tiefem Wasser und vor einem Höhleneingang bleibt es stehen.
	if (bodenhoehe < TIEFSTES_WASSER and steigung < 0.0) or Hoehlen.im_tor(Vector2(naechster.x, naechster.z)):
		ziel = 0.0
		_tempo = 0.0
	var rate := bremse if absf(ziel) < absf(_tempo) or ziel * _tempo < 0.0 else beschleunigung
	_tempo = move_toward(_tempo, ziel, rate * delta)
	_einschlag = move_toward(_einschlag, eingabe.x, EINSCHLAGTEMPO * delta)
	_gier -= _einschlag * lenkung * clampf(_tempo / KURVENTEMPO, -1.0, 1.0) * delta
	_raeder_stellen(_tempo * delta)

	if absf(_tempo) < 0.01:
		velocity = Vector3.ZERO
		return
	velocity = vorn * _tempo
	var vorher := global_position
	move_and_slide()
	# Was wirklich nach vorn ging. An einem Hindernis ist das weniger als gewollt.
	var geschafft := (global_position - vorher).dot(vorn) / delta
	for i in get_slide_collision_count():
		var getroffen := get_slide_collision(i).get_collider()
		if getroffen is Rohstoff and Rohstoffe.LISTE[getroffen.art].faellt_um and absf(_tempo) > 1.5:
			getroffen.umfahren()
			add_collision_exception_with(getroffen)
			get_tree().create_timer(2.0).timeout.connect(_wieder_beachten.bind(getroffen))
			Klang.spielen("baum_faellt")
			_tempo *= 0.8
		elif not getroffen is Rohstoff or absf(_tempo) > 1.5:
			_tempo = clampf(geschafft, -absf(_tempo), absf(_tempo))
	var flach := Vector2(global_position.x, global_position.z).limit_length(Gelaende.WELTRAND)
	global_position = Vector3(flach.x, global_position.y, flach.y)


## Jedes Rad zeigt dorthin, wohin es sich in der Kurve wirklich bewegt. Die mittleren bleiben dabei gerade.
## Das Rad innen hat den kürzeren Weg, es schlägt weiter ein und dreht sich langsamer. weg ist die Strecke der Fahrzeugmitte.
func _raeder_stellen(weg: float) -> void:
	# Eins geteilt durch den Abstand zum Mittelpunkt der Kurve, links ist positiv.
	var kruemmung := -_einschlag * lenkung / maxf(absf(_tempo), KURVENTEMPO)
	for achse: Node3D in raeder.get_children():
		var richtung := Vector2(1.0 + kruemmung * achse.position.x, -kruemmung * achse.position.z)
		achse.rotation.y = richtung.angle()
		var rad: Node3D = achse.get_node("Rad")
		rad.rotation.x = wrapf(rad.rotation.x - weg * richtung.length() / RADRADIUS, -PI, PI)


func _wieder_beachten(baum: Node) -> void:
	if is_instance_valid(baum):
		remove_collision_exception_with(baum)


## Höhe und Neigung kommen aus dem Boden unter den vier Rädern.
func _an_boden_anlegen(anteil: float) -> void:
	var flach := Basis(Vector3.UP, _gier)
	var hoehen := PackedFloat32Array()
	for ecke: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var ort := global_position + flach * Vector3(ecke.x * RADSTAND.x, 0, ecke.y * RADSTAND.y)
		hoehen.append(gelaende.hoehe(ort.x, ort.z))
	var mitte := (hoehen[0] + hoehen[1] + hoehen[2] + hoehen[3]) / 4.0
	var hinten := flach * Vector3(0, 0, RADSTAND.y * 2.0) + Vector3.UP * (hoehen[2] + hoehen[3] - hoehen[0] - hoehen[1]) / 2.0
	var rechts := flach * Vector3(RADSTAND.x * 2.0, 0, 0) + Vector3.UP * (hoehen[1] + hoehen[3] - hoehen[0] - hoehen[2]) / 2.0
	var ziel := Basis(rechts.normalized(), hinten.cross(rechts).normalized(), hinten.normalized()).orthonormalized()
	# Die Drehung gilt sofort, nur das Neigen läuft weich.
	global_basis = global_basis.orthonormalized().slerp(ziel, maxf(anteil, 0.35))
	global_position.y = lerpf(global_position.y, mitte, anteil)


func _kran_stellen() -> void:
	var weg := _spitze - drehkranz.position - ausleger.position
	drehkranz.rotation.y = atan2(weg.x, weg.z)
	ausleger.rotation.x = -atan2(weg.y, Vector2(weg.x, weg.z).length())
	# Der Ausleger fährt aus wie ein Teleskop.
	ausleger.scale.z = maxf(weg.length(), 0.5) / 2.1
	haken.position = _spitze + Vector3.DOWN * _seil
	_strecke(seil, haken.position, _spitze)


## Spannt ein Seil zwischen zwei Punkten.
func _strecke(bild: MeshInstance3D, von: Vector3, bis: Vector3) -> void:
	var weg := bis - von
	if weg.length() < 0.01:
		return
	var y := weg.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	bild.transform = Transform3D(Basis(x, y * weg.length(), x.cross(y)), (von + bis) / 2.0)


func _process(_delta: float) -> void:
	if fahrer:
		_kamera_fuehren()


func _kamera_fuehren() -> void:
	var mitte := get_global_transform_interpolated().origin + Vector3.UP * 2.0
	var richtung := Basis.from_euler(Vector3(_blick.y, _gier + _blick.x, 0)) * Vector3.BACK
	var ort := mitte + richtung * 8.0
	ort.y = maxf(ort.y, gelaende.hoehe(ort.x, ort.z) + 0.8)
	kamera.global_position = ort
	kamera.look_at(mitte)


func abgerissen(_wer: Spieler) -> void:
	reparatur.verlieren(reparatur.geladen())
