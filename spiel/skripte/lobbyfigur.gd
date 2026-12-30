class_name Lobbyfigur
extends CharacterBody3D
## Die Spielfigur im Raumschiff. Sie läuft, springt und benutzt Dinge. Sauerstoff und Inventar gibt es hier nicht.

const AUGENHOEHE := 1.6

@export var tempo: float = 3.4
@export var renn_faktor: float = 1.5
@export var beschleunigung: float = 30.0
@export var sprungkraft: float = 3.6
@export var maus_empfindlichkeit: float = 0.002

## Vor dem offenen Kleiderschrank steht die Figur still, obwohl das Spiel weiterläuft.
var beschaeftigt: bool = false
## Der Platz im Schiff, auf dem man gerade sitzt oder liegt, oder null. Den Pilotensitz macht lobby.gd selbst.
var sitz: Sitz

var _schrittweg: float = 0.0

@onready var kopf: Node3D = $Kopf
@onready var kamera: Camera3D = $Kopf/Kamera
@onready var greifstrahl: RayCast3D = $Kopf/Kamera/Greifstrahl
## Fadenkreuz und Hinweis in der Bildmitte.
@onready var blick: CanvasLayer = $Blick
@onready var hinweis: Label = $Blick/Hinweis


func _ready() -> void:
	# Der Kopf folgt in jedem Bild, siehe _process.
	kopf.top_level = true
	kopf.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	greifstrahl.add_exception(self)


func _unhandled_input(event: InputEvent) -> void:
	if beschaeftigt:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var weg: Vector2 = event.screen_relative * maus_empfindlichkeit * Einstellungen.maus
		if sitz:
			sitz.umsehen(weg)
			return
		rotate_y(-weg.x)
		kopf.rotation.x = clampf(kopf.rotation.x - weg.y, -1.5, 1.5)
	elif sitz:
		if event.is_action_pressed("benutzen"):
			get_viewport().set_input_as_handled()
			sitz.benutzen()
		elif event.is_action_pressed("abbauen") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			sitz.druecken()
	elif event.is_action_pressed("benutzen"):
		var ding := angesehenes()
		if ding and ding.has_method("benutzen"):
			get_viewport().set_input_as_handled()
			ding.benutzen(self)


func _physics_process(delta: float) -> void:
	if sitz:
		global_position = sitz.platz()
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("springen") and not beschaeftigt:
		velocity.y = sprungkraft
	var eingabe := Vector2.ZERO if beschaeftigt else Input.get_vector("links", "rechts", "vorwaerts", "zurueck")
	var ziel := transform.basis * Vector3(eingabe.x, 0.0, eingabe.y) * tempo
	if Input.is_action_pressed("rennen"):
		ziel *= renn_faktor
	var flach := Vector2(velocity.x, velocity.z).move_toward(Vector2(ziel.x, ziel.z), beschleunigung * delta)
	velocity.x = flach.x
	velocity.z = flach.y
	move_and_slide()
	if is_on_floor():
		_schrittweg += flach.length() * delta
		if _schrittweg > 1.7:
			_schrittweg = 0.0
			Klang.spielen("schritt_bau")


func _process(_delta: float) -> void:
	if sitz:
		kopf.global_transform = sitz.augen()
		hinweis.text = ""
		return
	kopf.global_position = get_global_transform_interpolated().origin + Vector3.UP * AUGENHOEHE
	kopf.rotation.y = rotation.y
	var ding := angesehenes()
	hinweis.text = Tasten.einsetzen(ding.hinweis_text(self)) if ding else ""


## Wer sitzt, stößt nirgends an.
func hinsetzen(platz: Sitz) -> void:
	sitz = platz
	velocity = Vector3.ZERO
	$Kollision.disabled = true


## Stellt die Figur neben ihren Platz. Der Blick bleibt dort, wo er im Sitz war, nur gerade.
func aufstehen(lage: Transform3D) -> void:
	var blickrichtung := kopf.global_rotation
	sitz = null
	$Kollision.disabled = false
	kopf.rotation = Vector3(blickrichtung.x, 0.0, 0.0)
	global_transform = Transform3D(Basis(Vector3.UP, blickrichtung.y), lage.origin)
	reset_physics_interpolation()


## Von wo aus die Figur gerade schaut.
func auge() -> Transform3D:
	return sitz.auge() if sitz else kamera.global_transform


## Was die Figur gerade ansieht, wenn es dazu etwas zu sagen gibt, sonst null.
func angesehenes() -> Object:
	var ding := greifstrahl.get_collider()
	return ding if ding and ding.has_method("hinweis_text") else null
