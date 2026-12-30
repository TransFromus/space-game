class_name Spieler
extends CharacterBody3D
## Spielfigur mit Ego-Kamera.
## Laufen: WASD oder Pfeiltasten. Rennen: Umschalttaste. Umsehen: Maus. Springen: Leertaste. Abbauen: linke Maustaste (gedrückt halten).
## Benutzen: E, für ein Schiffsteil zwei Sekunden halten. Geräte öffnen und Laser: rechte Maustaste.
## Gebaut wird im Skript baumeister.gd.

## Meldet, wenn etwas Besonderes passiert. Der Begleiter hört darauf.
signal erlebnis(name: String)

## Laufgeschwindigkeit in Metern pro Sekunde.
@export var tempo: float = 4.2
## Wie schnell die Figur ihr Tempo ändert (Meter pro Sekunde, pro Sekunde).
@export var beschleunigung: float = 40.0
## Absprung-Tempo in Metern pro Sekunde. 5 ergibt etwa 1,3 Meter Sprunghöhe.
@export var sprungkraft: float = 5.0
## Drehung in Radiant pro Pixel Mausbewegung.
@export var maus_empfindlichkeit: float = 0.0025
## Wie weit man nach oben und unten schauen kann, in Grad.
@export var max_blickwinkel: float = 85.0

## Sekunden zwischen zwei Schlägen beim Sammeln.
@export var schlagpause: float = 0.35
## So viel schneller ist man mit der Umschalttaste.
@export var renn_faktor: float = 1.75
## Über Stufen bis zu dieser Höhe (in Metern) läuft man einfach hinweg.
@export var stufenhoehe: float = 0.55
## Im Wasser kommt man langsamer voran.
@export var wasser_faktor: float = 0.55
## So tief steht man im Wasser, bevor man anfängt zu schwimmen.
@export var schwimmtiefe: float = 1.1

## So viele Sekunden muss man die Taste halten, um ein Schiffsteil aufzuheben.
const HEBEDAUER := 2.0
const AUGENHOEHE := 1.6
const KOERPER_RADIUS := 0.35
## So viele Sekunden zu früh oder zu spät darf man die Sprungtaste drücken.
const SPRUNG_NACHSICHT := 0.12

var startpunkt: Transform3D
## Mit einem Schiffsteil in den Händen läuft man langsamer.
var traegt_teil: bool = false
## Wie weit das Aufheben schon ist, von 0 bis 1. Die Anzeige zeichnet daraus den Kreis in der Bildmitte.
var hebt: float = 0.0
## Rennt die Figur gerade? Das kostet mehr Sauerstoff.
var rennt: bool = false
## Nach dem Tod kann man nichts tun, bis man im Raumschiff wieder aufgestanden ist.
var tot: bool = false
## Vor dem offenen Kleiderschrank steht die Figur still, obwohl das Spiel weiterläuft.
var beschaeftigt: bool = false
## Das Fahrzeug, in dem man gerade sitzt, oder null.
var fahrzeug: Fahrzeug
## Der Platz im Schiff, auf dem man gerade sitzt oder liegt, oder null. Im Pilotensitz ist das das Cockpit.
var sitz: Sitz
var _pause: float = 0.0
var _schrittweg: float = 0.0
var _seit_boden: float = 0.0
var _seit_sprungtaste: float = INF
var _kamera_hoehe: float = 0.0
## So viele Sekunden gleitet die Kamera noch weich eine Stufe hinauf.
var _gleitzeit: float = 0.0
## Höhe des Wassers dort, wo die Figur steht: draußen das Meer, in einer Höhle der See.
var _wasser: float = Gelaende.WASSER

@onready var gelaende: Gelaende = $"../Boden"
@onready var kopf: Node3D = $Kopf
@onready var kamera: Camera3D = $Kopf/Kamera
@onready var anzeige: CanvasLayer = $Anzeige
@onready var greifstrahl: RayCast3D = $Kopf/Kamera/Greifstrahl
@onready var dachstrahl: RayCast3D = $Dachstrahl
@onready var hand: Hand = $Kopf/Kamera/Hand
@onready var linke_hand: LinkeHand = $Kopf/Kamera/LinkeHand
## Diese vier fehlen im Testraum.
@onready var raumschiff: Raumschiff = get_node_or_null("../Raumschiff")
@onready var begleiter: Begleiter = get_node_or_null("../Begleiter")
@onready var reparatur: Reparatur = get_node_or_null("../Reparatur")
@onready var hoehlen: Hoehlen = get_node_or_null("../Hoehlen")
@onready var inventar: Inventar = $Inventar
@onready var sauerstoff: Sauerstoff = $Sauerstoff
@onready var gesundheit: Gesundheit = $Gesundheit
@onready var verbesserungen: Verbesserungen = $Verbesserungen
@onready var baumeister: Baumeister = $Baumeister
@onready var hotbar: Hotbar = $Hotbar
@onready var laser: Laser = $Laser
@onready var maler: Maler = $Maler
@onready var helmlampen: Helmlampen = $Kopf/Kamera/Helmlampen


func _ready() -> void:
	# Schritt 1: Die Maus im Fenster festhalten, damit sie nur den Blick steuert.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	global_position = gelaende.auf_boden(global_position) + Vector3.UP * 0.1
	startpunkt = global_transform
	# An Bäumen und Felsen vorbeigleiten, statt an ihnen hängen zu bleiben.
	floor_block_on_wall = false
	# Der Kopf wird in _process selbst bewegt, siehe dort.
	kopf.top_level = true
	kopf.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	greifstrahl.add_exception(self)
	dachstrahl.add_exception(self)
	add_to_group("spieler")
	gesundheit.gestorben.connect(_sterben)
	inventar.voll.connect(erlebnis.emit.bind("voll"))


func _unhandled_input(event: InputEvent) -> void:
	if tot or beschaeftigt:
		return
	# Schritt 2: Umsehen. Links/rechts dreht die ganze Figur, hoch/runter nur den Kopf.
	# So läuft "vorwärts" immer dorthin, wohin die Figur schaut, ohne vom Boden abzuheben.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var empfindlichkeit := maus_empfindlichkeit * Einstellungen.maus
		if fahrzeug:
			fahrzeug.umsehen(event.screen_relative * empfindlichkeit)
			return
		if sitz:
			sitz.umsehen(event.screen_relative * empfindlichkeit)
			return
		rotate_y(-event.screen_relative.x * empfindlichkeit)
		var grenze := deg_to_rad(max_blickwinkel)
		kopf.rotation.x = clampf(
			kopf.rotation.x - event.screen_relative.y * empfindlichkeit, -grenze, grenze
		)
	elif event.is_action_pressed("benutzen"):
		_benutzen()
	elif sitzt() and event.is_action_pressed("abbauen") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if fahrzeug:
			fahrzeug.kran_benutzen()
		else:
			sitz.druecken()
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if tot:
		return
	if fahrzeug:
		global_position = fahrzeug.global_position + Vector3.UP * 1.2
		return
	if sitz:
		global_position = sitz.platz()
		return
	# Schritt 3: Schwerkraft zieht die Figur nach unten, solange sie in der Luft ist.
	# In tiefem Wasser trägt stattdessen der Auftrieb.
	_seit_boden = 0.0 if is_on_floor() else _seit_boden + delta
	_seit_sprungtaste = 0.0 if Input.is_action_just_pressed("springen") and not beschaeftigt else _seit_sprungtaste + delta
	_wasser = hoehlen.wasserspiegel(global_position) if hoehlen else Gelaende.WASSER
	if global_position.y < _wasser - schwimmtiefe:
		var auftrieb := (_wasser - schwimmtiefe - global_position.y) * 3.0
		velocity.y = move_toward(velocity.y, minf(auftrieb, 2.5), 15.0 * delta)
	elif not is_on_floor():
		velocity += get_gravity() * delta
	# Ein Sprung klappt auch kurz nach einer Kante oder kurz vor der Landung.
	if _seit_sprungtaste < SPRUNG_NACHSICHT and _seit_boden < SPRUNG_NACHSICHT:
		velocity.y = sprungkraft
		_seit_sprungtaste = INF
		_seit_boden = INF

	# Schritt 4: Tasten lesen und in eine Richtung aus Sicht der Figur umrechnen.
	# In Godot zeigt -Z nach vorn, deshalb ist "vorwaerts" die negative Y-Achse.
	var eingabe := Vector2.ZERO if beschaeftigt else Input.get_vector("links", "rechts", "vorwaerts", "zurueck")
	var richtung := transform.basis * Vector3(eingabe.x, 0.0, eingabe.y)

	# Schritt 5: Das Tempo weich an das Ziel angleichen. Ohne Eingabe bremst die Figur.
	var ziel := richtung * tempo
	if im_wasser():
		ziel *= wasser_faktor
	elif traegt_teil:
		ziel *= 0.7
	rennt = Input.is_action_pressed("rennen") and not eingabe.is_zero_approx() and not traegt_teil and not im_wasser()
	if rennt:
		ziel *= renn_faktor
	# In der Luft lenkt man schwächer als am Boden.
	var kraft := beschleunigung if _seit_boden < SPRUNG_NACHSICHT else beschleunigung * 0.35
	var flach := Vector2(velocity.x, velocity.z).move_toward(Vector2(ziel.x, ziel.z), kraft * delta)
	velocity.x = flach.x
	velocity.z = flach.y

	# Schritt 6: Bewegen. Godot lässt die Figur dabei an Wänden entlanggleiten.
	_stufe_steigen(delta)
	var fallend := -velocity.y if not is_on_floor() else 0.0
	move_and_slide()
	if is_on_floor() and global_position.y > _wasser - 0.5:
		gesundheit.landen(fallend)
	_am_weltrand_halten()

	_sammeln(delta)
	_heben(delta)
	_schritte(delta)

	var ueber_kopf := dachstrahl.get_collider() as Bauteil
	sauerstoff.unter_dach = ueber_kopf != null and ueber_kopf.rezept.art == "dach"


## Die Kamera folgt der Figur in jedem Bild, nicht nur 60-mal pro Sekunde wie die Physik.
## Auf Stufen gleitet sie weich hoch, statt zu springen.
## Im Sitz ist sie am Schiff fest, und der Platz bestimmt, wohin sie schaut.
func _process(delta: float) -> void:
	if sitz:
		kopf.global_transform = sitz.augen()
		return
	var ort := get_global_transform_interpolated().origin
	_gleitzeit = maxf(_gleitzeit - delta, 0.0)
	# Kurz nach einer Stufe folgt die Höhe nur langsam, danach wieder genau.
	var folgen := lerpf(1.0, 1.0 - exp(-14.0 * delta), clampf(_gleitzeit / 0.1, 0.0, 1.0))
	_kamera_hoehe = lerpf(_kamera_hoehe, ort.y, folgen)
	kopf.global_position = Vector3(ort.x, _kamera_hoehe + AUGENHOEHE, ort.z)
	kopf.rotation.y = rotation.y


## Hebt die Figur auf eine Stufe, wenn vor ihr eine ist, die niedrig genug ist.
func _stufe_steigen(delta: float) -> void:
	var weg := Vector3(velocity.x, 0.0, velocity.z) * delta
	if _seit_boden > 0.15 or velocity.y > 0.5 or weg.length() < 0.005 or not test_move(global_transform, weg):
		return
	# Mit einem Strahl von oben nachsehen, wie hoch das Hindernis direkt vor den Füßen ist.
	var vorn := global_position + weg.normalized() * (KOERPER_RADIUS + 0.12)
	var frage := PhysicsRayQueryParameters3D.create(
			vorn + Vector3.UP * (stufenhoehe + 0.05), vorn + Vector3.DOWN * 0.05, collision_mask, [get_rid()])
	var treffer := get_world_3d().direct_space_state.intersect_ray(frage)
	if treffer.is_empty() or treffer.normal.y < cos(floor_max_angle):
		return
	var stufe: float = treffer.position.y - global_position.y + 0.02
	if stufe < 0.04 or test_move(global_transform, Vector3.UP * stufe):
		return
	if test_move(global_transform.translated(Vector3.UP * stufe), weg):
		return
	global_position.y += stufe
	velocity.y = 0.0
	_gleitzeit = 0.35


## Weit draußen im Meer schiebt die Strömung die Figur zurück.
func _am_weltrand_halten() -> void:
	var flach := Vector2(global_position.x, global_position.z).limit_length(Gelaende.WELTRAND)
	global_position = Vector3(flach.x, global_position.y, flach.y)


## Mindestens bis zu den Knien im Wasser.
func im_wasser() -> bool:
	return global_position.y < _wasser - 0.3


## Sitzt man im Fahrzeug oder auf einem Platz im Schiff? Dann sind Hände und Beine beschäftigt.
func sitzt() -> bool:
	return fahrzeug != null or sitz != null


## Von wo aus die Figur gerade schaut. Im Flug hinkt die Kamera hinterher, deshalb rechnet der Sitz es im Schiff aus.
func auge() -> Transform3D:
	return sitz.auge() if sitz else kamera.global_transform


## Gibt zurück, was die Figur gerade aus der Nähe ansieht, oder null.
func angesehenes() -> Object:
	if sitz:
		return sitz.angesehenes_teil()
	return ganzes(greifstrahl.get_collider())


## Ein Türblatt ist ein eigener Körper, gehört aber zur Tür. Gemeint ist immer das ganze Bauteil.
static func ganzes(ding: Object) -> Object:
	return ding.owner if ding is AnimatableBody3D and ding.owner is Bauteil else ding


## Beim Bauen setzt dieselbe Taste Bauteile. Nach dem letzten Bauteil muss man sie erst loslassen.
func _darf_abbauen() -> bool:
	if not Input.is_action_pressed("abbauen") or not baumeister.auswahl.is_empty() or laser.rad_offen:
		return false
	# Wer ein Schiffsteil trägt, hat die Hände voll. Mit Lasergerät und Farbroller schlägt man nicht zu.
	if traegt_teil or hotbar.aktuelles() in [Laser.GERAET, Maler.GERAET]:
		return false
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


## Schlägt auf den angesehenen Rohstoff, solange die Taste zum Abbauen gedrückt ist.
func _sammeln(delta: float) -> void:
	_pause = maxf(_pause - delta, 0.0)
	var rohstoff := angesehenes() as Rohstoff
	var werkzeug := hotbar.aktuelles()
	hand.zeigen("" if traegt_teil else werkzeug)
	if rohstoff == null or _pause > 0.0 or not _darf_abbauen():
		return
	if not inventar.rucksack.hat_platz(rohstoff.material_name()):
		_pause = 1.0
		inventar.voll.emit()
		return
	if rohstoff.uebrig <= 0.0:
		return
	var anteil := 1.0 / Werkzeuge.schlaege(werkzeug, rohstoff, self)
	var menge := rohstoff.abbauen(anteil, Werkzeuge.ertrag(werkzeug, rohstoff, self))
	_pause = schlagpause
	hand.schwingen()
	Klang.spielen(Rohstoffe.LISTE[rohstoff.art]["bruch" if rohstoff.uebrig == 0.0 else "schlag"])
	if menge > 0:
		inventar.hinzufuegen(rohstoff.material_name(), menge)


## Schiffsteile hebt man auf, indem man die Taste hält. Lässt man los oder schaut weg, beginnt es von vorn.
func _heben(delta: float) -> void:
	var teil := angesehenes() as Schiffsteil
	if teil == null or not teil.laesst_sich_heben(self) or not Input.is_action_pressed("benutzen"):
		hebt = 0.0
		return
	hebt += delta / HEBEDAUER
	if hebt >= 1.0:
		hebt = 0.0
		teil.aufheben(self)


## Benutzt das Angesehene, zum Beispiel das Fahrzeug oder das Raumschiff. Wer ein Schiffsteil trägt, legt es ab.
func _benutzen() -> void:
	if fahrzeug:
		fahrzeug.aussteigen()
		return
	if sitz:
		sitz.benutzen()
		return
	if traegt_teil:
		reparatur.ablegen()
		return
	var ding := angesehenes()
	if ding is Schiffsteil:
		return
	if ding and ding.has_method("benutzen"):
		ding.benutzen(self)


## Öffnet das Fenster des angesehenen Geräts, zum Beispiel vom Lager. Gibt false zurück, wenn man keins ansieht.
func geraet_oeffnen() -> bool:
	var ding := angesehenes()
	if ding == null or not ding.has_method("oeffnen") or traegt_teil:
		return false
	if ding is Bauteil and ding.braucht_strom() and not ding.hat_strom():
		erlebnis.emit("kein_strom")
	ding.oeffnen(self)
	return true


## Spielt alle zwei Meter ein Schrittgeräusch, passend zum Untergrund.
func _schritte(delta: float) -> void:
	if is_on_floor() or im_wasser():
		_schrittweg += velocity.length() * delta
	if _schrittweg > 2.2:
		_schrittweg = 0.0
		Klang.spielen("schritt_" + _untergrund())


func _untergrund() -> String:
	if global_position.y < _wasser - 0.05:
		return "wasser"
	var kontakt := get_last_slide_collision()
	if kontakt and (kontakt.get_collider() is Bauteil or kontakt.get_collider().owner is Raumschiff
			or kontakt.get_collider().owner is Innenraum):
		return "bau"
	if get_floor_normal().y < 0.8 or global_position.y > 18.0 or (kontakt and kontakt.get_collider() is Hoehle):
		return "fels"
	return "gras"


func einsteigen(wohin: Fahrzeug) -> void:
	fahrzeug = wohin
	_platz_nehmen()


## Setzt die Figur auf einen Platz im Schiff.
func hinsetzen(platz: Sitz) -> void:
	sitz = platz
	_platz_nehmen()


## Wer sitzt, ist nicht zu sehen und stößt nirgends an.
func _platz_nehmen() -> void:
	rennt = false
	velocity = Vector3.ZERO
	baumeister.abbrechen()
	if begleiter and begleiter.ist_da():
		begleiter.wegschicken()
	$Kollision.disabled = true
	hand.hide()


func aussteigen(ort: Vector3) -> void:
	var blick := fahrzeug.global_rotation.y
	fahrzeug = null
	$Kollision.disabled = false
	hand.show()
	versetzen(Transform3D(Basis(Vector3.UP, blick), ort))


## Stellt die Figur neben ihren Platz. Der Blick bleibt dort, wo er im Sitz war, nur gerade.
func aufstehen(lage: Transform3D) -> void:
	var blick := kopf.global_rotation
	sitz = null
	$Kollision.disabled = false
	hand.show()
	kopf.rotation = Vector3(blick.x, 0.0, 0.0)
	versetzen(Transform3D(Basis(Vector3.UP, blick.y), lage.origin))


## Beim Tod ist alles im Rucksack verloren. Werkzeuge, Upgrades und das Lager bleiben.
## Danach wacht man im Raumschiff im Bett auf (aufwachen.gd).
func _sterben() -> void:
	if tot:
		return
	if fahrzeug:
		fahrzeug.kran_laeuft = false
		fahrzeug.aussteigen()
	if sitz:
		sitz.zuruecksetzen()
	tot = true
	rennt = false
	baumeister.abbrechen()
	if begleiter and begleiter.ist_da():
		begleiter.wegschicken()
	inventar.rucksack.leeren()
	Klang.spielen("ersticken")
	erlebnis.emit("gestorben")
	await anzeige.tod_zeigen()
	zurueck_zum_start()
	if raumschiff:
		await raumschiff.aufwachen.abspielen()
	anzeige.todesbild.hide()
	tot = false


## Setzt die Figur neben ihr Bett im Raumschiff, mit vollem Sauerstoff und vollem Leben.
func zurueck_zum_start() -> void:
	versetzen(raumschiff.aufwachen.standplatz() if raumschiff else startpunkt)
	if raumschiff:
		raumschiff.raum.schleuse.herrichten()
	sauerstoff.auffuellen()
	gesundheit.leben = gesundheit.maximum


## Setzt die Figur sofort an eine andere Stelle, ohne dass die Kamera dorthin gleitet.
func versetzen(lage: Transform3D) -> void:
	global_transform = lage
	velocity = Vector3.ZERO
	_gleitzeit = 0.0
	reset_physics_interpolation()
